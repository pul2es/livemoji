//! Emoji drawn by shaders.
//!
//! At rest an emoji is a small picture that ships with the crate and costs
//! nothing to show. While it is touched, a shader draws it and it follows the
//! mouse, blinks, spins or jumps; afterwards it is a picture again.
//!
//! - [`Emoji`] finds an emoji and gives its still picture.
//! - [`Motion`] is the state of one moving emoji, free of any toolkit.
//! - [`Stage`] draws moving emoji on a thread of its own (feature `live`).
//! - [`gpui::livemoji`](crate::gpui::livemoji) is a ready element (feature `gpui`).
#![warn(missing_docs)]

mod catalog;
mod emoji;
mod motion;
mod sprite;

#[cfg(feature = "gpui")]
pub mod gpui;
#[cfg(feature = "live")]
mod render;
#[cfg(feature = "live")]
mod stage;

pub use catalog::Group;
pub use emoji::{Emoji, Kind, Poke, Recipe};
pub use motion::{Motion, Pose};
pub use sprite::Picture;
#[cfg(feature = "live")]
pub use render::{RenderError, Renderer, assemble};
#[cfg(all(windows, feature = "tools"))]
#[doc(hidden)]
pub use render::compiled;
#[cfg(feature = "live")]
pub use stage::{Stage, Ticket};
