//! The list of emoji, read from the headers of the files in `emoji/`.
use std::{collections::HashMap, ops::Range, sync::LazyLock};

use unicode_segmentation::UnicodeSegmentation as _;

pub(crate) struct File {
    pub id: &'static str,
    /// The lines of its header.
    pub head: &'static str,
    /// The whole file, where shaders are compiled from it.
    pub wgsl: &'static str,
    /// The shaders for Direct3D, on Windows.
    pub compiled: &'static [u8],
    pub large: &'static [u8],
    pub small: &'static [u8],
}
include!(concat!(env!("OUT_DIR"), "/files.rs"));

static ALL: LazyLock<Vec<Emoji>> = LazyLock::new(|| {
    FILES
        .iter()
        .map(|f| Emoji {
            id: f.id,
            recipe: Recipe::parse(f.head).unwrap_or_else(|e| panic!("emoji/{}.wgsl: {e}", f.id)),
            wgsl: f.wgsl,
            compiled: f.compiled,
            large: f.large,
            small: f.small,
        })
        .collect()
});

static CHARS: LazyLock<HashMap<String, &'static Emoji>> =
    LazyLock::new(|| ALL.iter().map(|e| (bare(&e.recipe.char), e)).collect());

fn bare(text: &str) -> String {
    text.chars().filter(|&c| c != '\u{fe0f}').collect()
}

/// One emoji of the set.
#[derive(Debug)]
pub struct Emoji {
    /// Its short name, the name of its file.
    pub id: &'static str,
    /// What the header of its file says.
    pub recipe: Recipe,
    #[allow(dead_code)]
    pub(crate) wgsl: &'static str,
    #[allow(dead_code)]
    pub(crate) compiled: &'static [u8],
    pub(crate) large: &'static [u8],
    pub(crate) small: &'static [u8],
}

impl Emoji {
    /// The whole set, sorted by id.
    pub fn all() -> &'static [Emoji] {
        &ALL
    }

    /// Finds an emoji by its id, such as `"smile"`.
    pub fn by_id(id: &str) -> Option<&'static Emoji> {
        ALL.binary_search_by(|e| e.id.cmp(id)).ok().map(|i| &ALL[i])
    }

    /// Finds an emoji by its character, such as `"😊"`. The selector that asks
    /// for the coloured form (U+FE0F) does not matter.
    pub fn by_char(text: &str) -> Option<&'static Emoji> {
        CHARS.get(&bare(text)).copied()
    }

    /// The emoji in a text and where they stand. Those that are
    /// not quite what their character means stay out, and so do signs that ask
    /// for the plain form (U+FE0E).
    pub fn find(text: &str) -> Vec<(Range<usize>, &'static Emoji)> {
        // Most texts have none.
        if !text.chars().any(|c| c >= '\u{2300}') {
            return Vec::new();
        }
        let pieces = text.grapheme_indices(true).filter(|(_, piece)| piece.len() > 2);
        let found = pieces.filter_map(|(at, piece)| {
            let emoji = Self::by_char(piece)?;
            (!OWN.contains(&emoji.id)).then_some((at..at + piece.len(), emoji))
        });
        found.collect()
    }
}

/// They have a character only because every emoji needs one.
const OWN: [&str; 2] = ["chad", "rizz"];

/// Which shared shader an emoji builds on.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    /// A round yellow face with features pressed into it.
    Face,
    /// A solid thing, found by marching rays.
    March,
    /// Draws itself from scratch.
    Free,
}

/// The pushes a click gives.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
#[expect(missing_docs)]
pub struct Poke {
    pub squash: f32,
    pub hop: f32,
    pub act: f32,
    pub spin: f32,
    /// Runs `flip` from 0 to 1 once, in this many seconds.
    pub flip: f32,
}

/// The header of an emoji file.
#[derive(Clone, Debug, PartialEq)]
pub struct Recipe {
    /// The name people read.
    pub name: String,
    /// The character it stands for.
    pub char: String,
    /// The shared shader.
    pub kind: Kind,
    /// Half the height of the picture, in shader units.
    pub zoom: f32,
    /// How far it turns after the mouse, in radians.
    pub turn: f32,
    /// How fast `phase` runs while it is touched.
    pub idle: f32,
    /// What a click does.
    pub poke: Poke,
}

impl Recipe {
    /// Reads the `//! key: value` lines at the top of an emoji file.
    pub fn parse(wgsl: &str) -> Result<Recipe, String> {
        let mut r = Recipe {
            name: String::new(),
            char: String::new(),
            kind: Kind::Free,
            zoom: 1.06,
            turn: 0.4,
            idle: 0.0,
            poke: Poke::default(),
        };
        let number = |s: &str| s.parse::<f32>().map_err(|_| format!("`{s}` is not a number"));
        for line in wgsl.lines().map_while(|l| l.strip_prefix("//!")) {
            let Some((key, value)) = line.split_once(':') else { continue };
            let value = value.trim();
            match key.trim() {
                "name" => r.name = value.to_owned(),
                "char" => r.char = value.to_owned(),
                "kind" => {
                    r.kind = match value {
                        "face" => Kind::Face,
                        "march" => Kind::March,
                        "free" => Kind::Free,
                        _ => return Err(format!("unknown kind `{value}`")),
                    }
                }
                "zoom" => r.zoom = number(value)?,
                "turn" => r.turn = number(value)?,
                "idle" => r.idle = number(value)?,
                "poke" => {
                    for part in value.split_whitespace() {
                        let (k, v) = part.split_once('=').ok_or(format!("`{part}` needs a ="))?;
                        let v = number(v)?;
                        match k {
                            "squash" => r.poke.squash = v,
                            "hop" => r.poke.hop = v,
                            "act" => r.poke.act = v,
                            "spin" => r.poke.spin = v,
                            "flip" => r.poke.flip = v,
                            _ => return Err(format!("unknown push `{k}`")),
                        }
                    }
                }
                other => return Err(format!("unknown key `{other}`")),
            }
        }
        if r.name.is_empty() || r.char.is_empty() {
            return Err("the header needs a name and a char".to_owned());
        }
        Ok(r)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_emoji_is_complete_and_can_be_found() {
        assert!(!Emoji::all().is_empty());
        for e in Emoji::all() {
            assert!(!e.large.is_empty() && !e.small.is_empty(), "{} has no picture, run `bake`", e.id);
            assert_eq!(Emoji::by_id(e.id).unwrap().id, e.id);
            assert_eq!(Emoji::by_char(&e.recipe.char).unwrap().id, e.id, "two emoji share a char");
            let found = Emoji::find(&e.recipe.char).len();
            assert_eq!(found, usize::from(!OWN.contains(&e.id)), "{} is not found in a text", e.id);
        }
    }
}
