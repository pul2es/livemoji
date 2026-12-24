//! An emoji as an element for GPUI apps.
//!
//! ```ignore
//! use livemoji::{Emoji, gpui::livemoji};
//! div().child(livemoji("page-icon", Emoji::by_char("🚀").unwrap()).size(px(20.)))
//! ```
use std::{
    cell::RefCell,
    collections::HashMap,
    panic::Location,
    rc::Rc,
    sync::Arc,
    time::{Duration, Instant},
};

use gpui::{
    App, Bounds, Corners, Element, ElementId, EntityId, Global, GlobalElementId, Hitbox, HitboxBehavior,
    InspectorElementId, IntoElement, LayoutId, MouseDownEvent, MouseExitEvent, MouseMoveEvent, Pixels,
    RenderImage, Style, Window, point, px, size,
};

#[path = "text.rs"]
mod text;

pub use text::{EmojiText, Look, emoji_text, hide, place};

use crate::{Emoji, Motion, Picture, Stage, Ticket};

/// An emoji that comes alive under the mouse. The id must be unique among its siblings.
#[track_caller]
pub fn livemoji(id: impl Into<ElementId>, emoji: &'static Emoji) -> Livemoji {
    Livemoji { id: id.into(), emoji, size: px(20.), still: false, arrived: None, at: Location::caller() }
}

/// The element made by [`livemoji`].
pub struct Livemoji {
    id: ElementId,
    emoji: &'static Emoji,
    size: Pixels,
    still: bool,
    arrived: Option<Instant>,
    at: &'static Location<'static>,
}

impl Livemoji {
    /// Its width and height. 20 pixels if not set.
    pub fn size(mut self, size: Pixels) -> Self {
        self.size = size;
        self
    }

    /// Whether it stays a still picture, as it does anyway when the app
    /// [asks for less motion](App::reduce_motion).
    pub fn still(mut self, still: bool) -> Self {
        self.still = still;
        self
    }

    /// When it was put here, if that was just now: it does then what it does
    /// after a click, once.
    pub fn arrived(mut self, at: Option<Instant>) -> Self {
        self.arrived = at;
        self
    }
}

/// The still pictures in use, one for each emoji and size.
#[derive(Default)]
struct Stills {
    pictures: HashMap<(&'static str, u32), Arc<RenderImage>>,
    /// The time that new ones took in this frame.
    spent: Duration,
}
impl Global for Stills {}

/// New pictures may take this long in one frame. The others come in the next
/// ones, so that a window with many of them opens at once.
const TIME: Duration = Duration::from_millis(6);

/// The still picture, unless it has to wait for the next frame.
fn still(emoji: &'static Emoji, px: u32, window: &Window, cx: &mut App) -> Option<Arc<RenderImage>> {
    let stills = cx.default_global::<Stills>();
    if let Some(picture) = stills.pictures.get(&(emoji.id, px)) {
        return Some(picture.clone());
    }
    if stills.spent >= TIME {
        window.request_animation_frame();
        return None;
    }
    if stills.spent.is_zero() {
        window.on_next_frame(|_, cx| cx.default_global::<Stills>().spent = Duration::ZERO);
    }
    let start = Instant::now();
    let picture = image(emoji.picture(px));
    stills.pictures.insert((emoji.id, px), picture.clone());
    stills.spent += start.elapsed().max(Duration::from_nanos(1));
    Some(picture)
}

// Moving pictures whose emoji is gone. They wait here to leave the graphics
// memory, for that needs the app.
thread_local!(static GONE: RefCell<Vec<Arc<RenderImage>>> = const { RefCell::new(Vec::new()) });

/// What one emoji on screen remembers between frames.
struct Life {
    emoji: &'static Emoji,
    motion: Motion,
    ticket: Option<Ticket>,
    /// The newest moving picture and its size. It stays after the motion ends,
    /// so that nothing jumps.
    shown: Option<(u32, Arc<RenderImage>)>,
    last: Option<Instant>,
    /// Whether it still waits for the first picture of this motion.
    waits: bool,
    /// How tall the emoji is in the picture shown, and in the one asked for.
    /// The rest of the squash is made by stretching the picture.
    tall: f32,
    asked: f32,
    /// The arrival that it has hopped for.
    greeted: Option<Instant>,
}

impl Life {
    fn new(emoji: &'static Emoji) -> Self {
        Self { emoji, motion: Motion::default(), ticket: None, shown: None, last: None, waits: true, tall: 1., asked: 1., greeted: None }
    }

    fn show(&mut self, new: Option<(u32, Arc<RenderImage>)>) {
        if let Some((_, old)) = std::mem::replace(&mut self.shown, new) {
            // At exit the list may be gone already, and everything else with it.
            let _ = GONE.try_with(|g| g.borrow_mut().push(old));
        }
    }

    /// One step of its motion. Returns whether another frame is needed.
    fn go_on(&mut self, px: u32) -> bool {
        if !self.motion.live() {
            self.ticket = None;
            self.last = None;
            self.waits = true;
            return false;
        }
        let stage = Stage::global();
        let ticket = self.ticket.get_or_insert_with(|| stage.ticket(self.emoji));
        let picture = ticket.take();
        // The first picture takes a moment while the shader compiles. Until
        // then only the hop and the squash run, on the picture already there;
        // the rest would be missed.
        self.waits &= picture.is_none() && !ticket.broken();
        let now = Instant::now();
        let dt = self.last.replace(now).map_or(0.0, |l| (now - l).as_secs_f32());
        if self.waits {
            self.motion.step_still(dt);
        } else {
            self.motion.step(&self.emoji.recipe, dt);
        }
        let asked = self.asked;
        let pose = self.motion.pose();
        if stage.draw(ticket, pose, px) {
            self.asked = pose.squash;
        }
        if let Some(p) = picture {
            self.tall = asked;
            self.show(Some((p.px, image(p))));
        }
        true
    }
}

impl Drop for Life {
    fn drop(&mut self) {
        self.show(None);
    }
}

fn image(mut p: Picture) -> Arc<RenderImage> {
    if p.px <= SMALL {
        outline(&mut p);
    }
    let buffer = image::RgbaImage::from_raw(p.px, p.px, p.bgra).expect("a picture is px * px * 4 bytes");
    Arc::new(RenderImage::new(vec![image::Frame::new(buffer)]))
}

/// Up to this many pixels a white thing gets lost on a light ground.
const SMALL: u32 = 40;

/// Draws a faint line around what is white at its edge. Coloured edges stay as they are.
fn outline(p: &mut Picture) {
    let px = p.px as usize;
    let white: Vec<f32> = p
        .bgra
        .chunks_exact(4)
        .map(|c| {
            let least = f32::from(c[0].min(c[1]).min(c[2])) / 255.;
            f32::from(c[3]) / 255. * ((least - 0.7) / 0.15).clamp(0., 1.)
        })
        .collect();
    for y in 0..px {
        for x in 0..px {
            let c = &mut p.bgra[(y * px + x) * 4..][..4];
            let a = f32::from(c[3]) / 255.;
            if a > 0.99 {
                continue;
            }
            let mut near = 0f32;
            for v in y.saturating_sub(1)..(y + 2).min(px) {
                for u in x.saturating_sub(1)..(x + 2).min(px) {
                    let weight = if u != x && v != y { 0.6 } else { 1. };
                    near = near.max(white[v * px + u] * weight);
                }
            }
            // The line lies below the emoji.
            let line = 0.42 * near * (1. - a);
            if line > 0. {
                let all = a + line;
                for (channel, ink) in c.iter_mut().zip([105., 80., 65.]) {
                    *channel = ((f32::from(*channel) * a + ink * line) / all).round() as u8;
                }
                c[3] = (all * 255.).round() as u8;
            }
        }
    }
}

impl IntoElement for Livemoji {
    type Element = Self;
    fn into_element(self) -> Self {
        self
    }
}

impl Element for Livemoji {
    type RequestLayoutState = ();
    type PrepaintState = Hitbox;

    fn id(&self) -> Option<ElementId> {
        Some(self.id.clone())
    }

    fn source_location(&self) -> Option<&'static Location<'static>> {
        Some(self.at)
    }

    fn request_layout(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        window: &mut Window,
        cx: &mut App,
    ) -> (LayoutId, ()) {
        let style = Style { size: size(self.size.into(), self.size.into()), flex_shrink: 0., ..Style::default() };
        (window.request_layout(style, [], cx), ())
    }

    fn prepaint(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        bounds: Bounds<Pixels>,
        _: &mut (),
        window: &mut Window,
        _: &mut App,
    ) -> Hitbox {
        window.insert_hitbox(bounds, HitboxBehavior::Normal)
    }

    fn paint(
        &mut self,
        id: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        bounds: Bounds<Pixels>,
        _: &mut (),
        hitbox: &mut Hitbox,
        window: &mut Window,
        cx: &mut App,
    ) {
        for old in GONE.with(|g| g.take()) {
            cx.drop_image(old, Some(window));
        }
        let emoji = self.emoji;
        let pixels = ((f32::from(bounds.size.width) * window.scale_factor()).round() as u32).clamp(1, 1024);
        let life = window.with_element_state(id.expect("it has an id"), |old: Option<Rc<RefCell<Life>>>, _| {
            // The same place can come to hold another emoji.
            let life = old.filter(|l| l.borrow().emoji.id == emoji.id).unwrap_or_else(|| {
                Rc::new(RefCell::new(Life::new(emoji)))
            });
            (life.clone(), life)
        });

        let moves = !self.still && !cx.reduce_motion();
        let (mut lift, mut squash) = (0.0, 1.0);
        let mut picture = None;
        if moves {
            let mut now = life.borrow_mut();
            // An old one is no news to an emoji that was out of sight.
            if self.arrived.is_some_and(|at| at.elapsed().as_millis() < 400) && now.greeted != self.arrived {
                now.greeted = self.arrived;
                now.motion.poke(&emoji.recipe);
            }
            if now.motion.live() && !hitbox.is_hovered(window) {
                // It was scrolled away, or something came over it.
                now.motion.hover(false);
            }
            if now.go_on(pixels) {
                window.request_animation_frame();
            }
            picture = now.shown.as_ref().filter(|(px, _)| *px == pixels).map(|(_, i)| i.clone());
            // The springs stop a little before they are quite there.
            if now.motion.live() {
                lift = now.motion.lift();
                squash = now.motion.squash() / if picture.is_some() { now.tall } else { 1. };
            }
            drop(now);
            listen(&life, hitbox, bounds, window);
        }
        let Some(picture) = picture.or_else(|| still(emoji, pixels, window, cx)) else {
            return;
        };
        // At rest it lies on whole pixels, or it would be blurred.
        let mut bounds = bounds;
        if lift == 0. && squash == 1. {
            let scale = window.scale_factor();
            let whole = |v: Pixels| px((f32::from(v) * scale).round() / scale);
            bounds.origin = point(whole(bounds.origin.x), whole(bounds.origin.y));
            bounds.size = size(px(pixels as f32 / scale), px(pixels as f32 / scale));
        }
        // It squashes around the point it stands on.
        let full = bounds.size;
        let foot = 0.5 + 0.5 / emoji.recipe.zoom;
        let wide = 1. / squash.sqrt();
        let place = Bounds {
            origin: point(
                bounds.origin.x - full.width * ((wide - 1.) / 2.),
                bounds.origin.y + full.height * (foot * (1. - squash) - lift),
            ),
            size: size(full.width * wide, full.height * squash),
        };
        let _ = window.paint_image(place, place, Corners::default(), picture, 0, false);
    }
}

fn listen(life: &Rc<RefCell<Life>>, hitbox: &Hitbox, bounds: Bounds<Pixels>, window: &mut Window) {
    let view: EntityId = window.current_view();
    let (l, h) = (life.clone(), hitbox.clone());
    window.on_mouse_event(move |e: &MouseMoveEvent, phase, window, cx| {
        if !phase.bubble() {
            return;
        }
        let over = h.is_hovered(window);
        let mut life = l.borrow_mut();
        let slept = !life.motion.live();
        if !over && slept {
            return;
        }
        life.motion.hover(over);
        if over {
            let at = e.position - bounds.center();
            let half = f32::from(bounds.size.width) / 2.;
            let recipe = &life.emoji.recipe;
            life.motion.look(recipe, f32::from(at.x) / half, f32::from(at.y) / half);
        }
        // While it moves it asks for its own frames.
        if slept {
            cx.notify(view);
        }
    });
    let l = life.clone();
    window.on_mouse_event(move |_: &MouseExitEvent, phase, _, _| {
        if phase.bubble() {
            l.borrow_mut().motion.hover(false);
        }
    });
    let (l, h) = (life.clone(), hitbox.clone());
    window.on_mouse_event(move |_: &MouseDownEvent, phase, window, cx| {
        if phase.bubble() && h.is_hovered(window) {
            let mut life = l.borrow_mut();
            let recipe = &life.emoji.recipe;
            life.motion.poke(recipe);
            cx.notify(view);
        }
    });
}
