//! How a touched emoji moves: a few springs, free of any toolkit.
use crate::Recipe;

#[derive(Clone, Copy, Debug)]
struct Spring {
    x: f32,
    v: f32,
    to: f32,
    stiffness: f32,
    damping: f32,
}

impl Spring {
    fn new(x: f32, stiffness: f32, damping: f32) -> Self {
        Self { x, v: 0.0, to: x, stiffness, damping }
    }
    fn step(&mut self, dt: f32) {
        self.v += ((self.to - self.x) * self.stiffness - self.v * self.damping) * dt;
        self.x += self.v * dt;
    }
    fn at_rest(&self) -> bool {
        (self.to - self.x).abs() < 0.002 && self.v.abs() < 0.02
    }
}

/// What the shader needs to know to draw one frame.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Pose {
    /// Turn to the right and downwards, in radians.
    pub look: [f32; 2],
    /// Seconds it has been moving.
    pub time: f32,
    /// Its own endless motion: rolling, spinning, waving.
    pub phase: f32,
    /// How fast it spins from clicks.
    pub spin: f32,
    /// Its own action, springs back to 0.
    pub act: f32,
    /// Squash and stretch, 1 at rest.
    pub squash: f32,
    /// 1 while touched, 0 at rest.
    pub warm: f32,
    /// A move that runs once, 0 to 1. 1 at rest.
    pub flip: f32,
}

impl Pose {
    /// The pose of the still picture.
    pub const REST: Pose = Pose {
        look: [0.0; 2],
        time: 0.0,
        phase: 0.0,
        spin: 0.0,
        act: 0.0,
        squash: 1.0,
        warm: 0.0,
        flip: 1.0,
    };
}

/// The state of one moving emoji.
#[derive(Clone, Debug)]
pub struct Motion {
    yaw: Spring,
    pitch: Spring,
    squash: Spring,
    hop: Spring,
    act: Spring,
    warm: Spring,
    spin: f32,
    phase: f32,
    time: f32,
    flip: f32,
    over: bool,
    /// Seconds a click keeps it warm.
    glow: f32,
}

impl Default for Motion {
    fn default() -> Self {
        Self {
            yaw: Spring::new(0.0, 80.0, 12.0),
            pitch: Spring::new(0.0, 80.0, 12.0),
            squash: Spring::new(1.0, 300.0, 11.0),
            hop: Spring::new(0.0, 130.0, 9.0),
            act: Spring::new(0.0, 120.0, 9.0),
            warm: Spring::new(0.0, 60.0, 14.0),
            spin: 0.0,
            phase: 0.0,
            time: 0.0,
            flip: 1.0,
            over: false,
            glow: 0.0,
        }
    }
}

impl Motion {
    /// The mouse came or went.
    pub fn hover(&mut self, over: bool) {
        self.over = over;
        if !over {
            self.yaw.to = 0.0;
            self.pitch.to = 0.0;
        }
    }

    /// Looks at a point, given from the middle: -1 is the left or upper edge, 1 the right or lower.
    pub fn look(&mut self, recipe: &Recipe, x: f32, y: f32) {
        self.yaw.to = x.clamp(-1.0, 1.0) * recipe.turn;
        self.pitch.to = y.clamp(-1.0, 1.0) * recipe.turn * 0.8;
    }

    /// A click.
    pub fn poke(&mut self, recipe: &Recipe) {
        let p = recipe.poke;
        self.squash.v += p.squash;
        self.act.v += p.act;
        // A second click in the air must not throw it out of its picture.
        self.hop.v = self.hop.v.max(p.hop);
        self.spin = (self.spin + p.spin).min(p.spin * 2.0);
        if p.flip > 0.0 && self.flip >= 1.0 {
            self.flip = 0.0;
        }
        self.glow = 0.9;
    }

    /// Moves on by `dt` seconds. `false` once everything has come to rest.
    pub fn step(&mut self, recipe: &Recipe, dt: f32) -> bool {
        let dt = dt.clamp(0.0, 0.05);
        self.glow = (self.glow - dt).max(0.0);
        self.warm.to = if self.over || self.glow > 0.0 { 1.0 } else { 0.0 };
        // Small steps keep the stiff springs steady at any frame rate.
        for _ in 0..4 {
            for s in [
                &mut self.yaw,
                &mut self.pitch,
                &mut self.squash,
                &mut self.hop,
                &mut self.act,
                &mut self.warm,
            ] {
                s.step(dt / 4.0);
            }
        }
        self.time += dt;
        self.spin *= (-1.5 * dt).exp();
        self.phase += dt * (recipe.idle * self.warm.x + self.spin);
        if self.flip < 1.0 {
            self.flip = (self.flip + dt / recipe.poke.flip.max(0.05)).min(1.0);
        }
        self.live()
    }

    /// Whether it still moves and needs frames.
    pub fn live(&self) -> bool {
        self.over
            || self.glow > 0.0
            || self.spin > 0.03
            || self.flip < 1.0
            || ![self.yaw, self.pitch, self.squash, self.hop, self.act, self.warm]
                .iter()
                .all(Spring::at_rest)
    }

    /// How high it is in the air, as a share of its size. The picture itself
    /// does not hold the jump, so the caller moves it.
    pub fn lift(&self) -> f32 {
        self.hop.x.max(-0.02) * 0.32
    }

    /// How tall it is, 1 at rest. The picture holds only a part of a strong
    /// squash, as much as the `squash` of its [`Pose`]; stretch it for the rest.
    pub fn squash(&self) -> f32 {
        self.squash.x.clamp(0.7, 1.06)
    }

    /// Moves on only what a still picture can show by itself, the hop and the
    /// squash. For the moment until the first drawn picture is ready.
    pub fn step_still(&mut self, dt: f32) {
        let dt = dt.clamp(0.0, 0.05);
        for _ in 0..4 {
            self.squash.step(dt / 4.0);
            self.hop.step(dt / 4.0);
        }
    }

    /// What to draw now.
    pub fn pose(&self) -> Pose {
        Pose {
            look: [self.yaw.x, self.pitch.x],
            time: self.time,
            phase: self.phase,
            spin: self.spin,
            act: self.act.x,
            // Beyond this it would grow out of its picture.
            squash: self.squash().clamp(0.92, 1.02),
            warm: self.warm.x.clamp(0.0, 1.0),
            flip: self.flip,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn it_comes_to_rest_after_a_click() {
        for e in crate::Emoji::all() {
            let mut m = Motion::default();
            assert!(!m.live());
            for _ in 0..5 {
                m.poke(&e.recipe);
            }
            let steps = (0..60 * 12).take_while(|_| m.step(&e.recipe, 1.0 / 60.0)).count();
            assert!(steps > 20 && steps < 60 * 10, "{} moved for {steps} frames", e.id);
            let p = m.pose();
            assert!(p.look[0].abs() < 0.01 && p.act.abs() < 0.01 && m.lift().abs() < 0.01);
        }
    }
}
