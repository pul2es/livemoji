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
    time::Instant,
};

use gpui::{
    App, Bounds, Corners, Element, ElementId, EntityId, Global, GlobalElementId, Hitbox, HitboxBehavior,
    InspectorElementId, IntoElement, LayoutId, MouseDownEvent, MouseExitEvent, MouseMoveEvent, Pixels,
    RenderImage, Style, Window, point, px, size,
};

use crate::{Emoji, Motion, Picture, Stage, Ticket};

/// An emoji that comes alive under the mouse. The id must be unique among its siblings.
#[track_caller]
pub fn livemoji(id: impl Into<ElementId>, emoji: &'static Emoji) -> Livemoji {
    Livemoji { id: id.into(), emoji, size: px(20.), still: false, at: Location::caller() }
}

/// The element made by [`livemoji`].
pub struct Livemoji {
    id: ElementId,
    emoji: &'static Emoji,
    size: Pixels,
    still: bool,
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
}

/// The still pictures in use, one for each emoji and size.
#[derive(Default)]
struct Stills(HashMap<(&'static str, u32), Arc<RenderImage>>);
impl Global for Stills {}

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
}

impl Life {
    fn new(emoji: &'static Emoji) -> Self {
        Self { emoji, motion: Motion::default(), ticket: None, shown: None, last: None, waits: true, tall: 1., asked: 1. }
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

fn image(p: Picture) -> Arc<RenderImage> {
    let buffer = image::RgbaImage::from_raw(p.px, p.px, p.bgra).expect("a picture is px * px * 4 bytes");
    Arc::new(RenderImage::new(vec![image::Frame::new(buffer)]))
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
            if now.motion.live() && !hitbox.is_hovered(window) {
                // It was scrolled away, or something came over it.
                now.motion.hover(false);
            }
            if now.go_on(pixels) {
                window.request_animation_frame();
            }
            lift = now.motion.lift();
            picture = now.shown.as_ref().filter(|(px, _)| *px == pixels).map(|(_, i)| i.clone());
            squash = now.motion.squash() / if picture.is_some() { now.tall } else { 1. };
            drop(now);
            listen(&life, hitbox, bounds, window);
        }
        let picture = picture.unwrap_or_else(|| {
            cx.default_global::<Stills>()
                .0
                .entry((emoji.id, pixels))
                .or_insert_with(|| image(emoji.picture(pixels)))
                .clone()
        });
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
