//! Draws emoji on the graphics card, without a window.
//!
//! On Windows through Direct3D 11 with shaders translated beforehand: that
//! opens in a moment and takes little memory. Elsewhere through wgpu.
use std::fmt;

use crate::{Emoji, Kind, Picture, Pose, sprite::SMALL};

#[cfg(windows)]
#[path = "render/d3d11.rs"]
mod card;
#[cfg(not(windows))]
#[path = "render/wgpu.rs"]
mod card;
#[cfg(all(windows, feature = "tools"))]
#[path = "render/translate.rs"]
mod translate;

/// Why an emoji could not be drawn.
#[derive(Debug)]
pub enum RenderError {
    /// There is no graphics card, or it cannot be used.
    NoDevice(String),
    /// The shader is wrong; holds the message of the compiler.
    Shader(String),
    /// The card was lost or reset. A new renderer may work.
    Lost(String),
}

impl fmt::Display for RenderError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::NoDevice(m) => write!(f, "no graphics device: {m}"),
            Self::Shader(m) => write!(f, "shader: {m}"),
            Self::Lost(m) => write!(f, "graphics device lost: {m}"),
        }
    }
}
impl std::error::Error for RenderError {}

/// Draws emoji into pictures. Making one takes a moment, so prefer
/// [`Stage`](crate::Stage), which keeps it on a thread of its own.
pub struct Renderer {
    card: card::Card,
}

/// One picture to draw.
#[derive(Clone, Copy)]
pub(crate) struct Job {
    pub emoji: &'static Emoji,
    pub pose: Pose,
    pub px: u32,
    /// Samples along each side of a pixel.
    pub grid: u32,
}

/// What the shader of one picture reads.
type Uniforms = [f32; 16];

/// The whole shader of an emoji: the shared parts and its own file.
#[doc(hidden)]
pub fn assemble(common: &str, face: &str, march: &str, own: &str, kind: Kind) -> String {
    let base = match kind {
        Kind::Face => face,
        Kind::March => march,
        Kind::Free => "",
    };
    format!("{common}\n{base}\n{own}")
}

#[cfg(any(not(windows), all(test, feature = "tools")))]
fn source(emoji: &Emoji) -> String {
    assemble(
        include_str!("../shaders/common.wgsl"),
        include_str!("../shaders/face.wgsl"),
        include_str!("../shaders/march.wgsl"),
        emoji.wgsl,
        emoji.recipe.kind,
    )
}

impl Renderer {
    /// Opens the graphics card, the thrifty one if there are two.
    pub fn new() -> Result<Self, RenderError> {
        Ok(Self { card: card::Card::open(false)? })
    }

    /// Draws on the processor, to see how a weak machine would do.
    #[doc(hidden)]
    pub fn software() -> Result<Self, RenderError> {
        Ok(Self { card: card::Card::open(true)? })
    }

    /// The name of the graphics card in use.
    pub fn adapter(&self) -> &str {
        self.card.name()
    }

    /// Loads the shader of an emoji ahead of its first picture.
    pub fn prepare(&mut self, emoji: &Emoji) -> Result<(), RenderError> {
        if self.card.has(emoji.id) {
            return Ok(());
        }
        #[cfg(windows)]
        return self.card.load(emoji.id, emoji.compiled);
        #[cfg(not(windows))]
        return self.card.compile(emoji.id, &source(emoji));
    }

    /// Compiles a shader under a name of your own, for [`draw_named`](Self::draw_named).
    #[cfg(any(not(windows), feature = "tools"))]
    #[doc(hidden)]
    pub fn compile(&mut self, name: &str, source: &str) -> Result<(), RenderError> {
        #[cfg(windows)]
        return self.card.load(name, &translate::translate(source)?);
        #[cfg(not(windows))]
        return self.card.compile(name, source);
    }

    /// Draws one picture and waits for it.
    pub fn draw(&mut self, emoji: &'static Emoji, pose: Pose, px: u32) -> Result<Picture, RenderError> {
        Ok(self.draw_all(&[Job { emoji, pose, px, grid: live_grid(px) }])?.remove(0))
    }

    /// Draws several pictures in one go.
    pub(crate) fn draw_all(&mut self, jobs: &[Job]) -> Result<Vec<Picture>, RenderError> {
        for j in jobs {
            self.prepare(j.emoji)?;
        }
        let list: Vec<_> = jobs
            .iter()
            .map(|j| (j.emoji.id, j.emoji.recipe.zoom, j.pose, j.px, j.px <= SMALL, j.grid))
            .collect();
        self.draw_named(&list)
    }

    /// Draws compiled shaders: name, zoom, pose, size, small form, samples along a pixel.
    #[doc(hidden)]
    pub fn draw_named(
        &mut self,
        list: &[(&str, f32, Pose, u32, bool, u32)],
    ) -> Result<Vec<Picture>, RenderError> {
        let list: Vec<(&str, u32, Uniforms)> = list
            .iter()
            .map(|&(name, zoom, p, px, small, grid)| {
                let values = [
                    p.look[0], p.look[1], p.time, p.phase, p.spin, p.act, p.squash, p.warm, p.flip,
                    small as u32 as f32, px as f32, zoom, grid as f32, 0.0, 0.0, 0.0,
                ];
                (name, px, values)
            })
            .collect();
        self.card.draw(&list)
    }
}

/// Samples along each side of a pixel while it moves: the smaller, the more it needs.
pub(crate) fn live_grid(px: u32) -> u32 {
    match px {
        0..=48 => 4,
        49..=128 => 3,
        129..=384 => 2,
        _ => 1,
    }
}

/// A shader as Direct3D takes it, for the file in `compiled/`.
#[cfg(all(windows, feature = "tools"))]
#[doc(hidden)]
pub fn compiled(source: &str) -> Result<Vec<u8>, RenderError> {
    translate::translate(source)
}

#[cfg(all(test, windows, feature = "tools"))]
mod tests {
    use super::*;

    #[test]
    fn compiled_shaders_belong_to_their_sources() {
        for e in Emoji::all() {
            assert!(translate::fresh(e.compiled, &source(e)), "emoji/{}.wgsl changed, run `bake`", e.id);
        }
    }
}
