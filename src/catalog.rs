//! The groups of a picker and the words that find an emoji, from `words.txt`.
use std::{collections::HashMap, sync::LazyLock};

use crate::Emoji;

/// Emoji that stand together in a picker.
#[derive(Debug)]
pub struct Group {
    /// The name people read.
    pub name: &'static str,
    /// The one that stands for the group.
    pub sign: &'static Emoji,
    /// All of them, in the order to show.
    pub emoji: Vec<&'static Emoji>,
}

struct Catalog {
    groups: Vec<Group>,
    /// By id: first the words of the name, then the others.
    words: HashMap<&'static str, (Vec<String>, Vec<String>)>,
}

static CATALOG: LazyLock<Catalog> = LazyLock::new(|| {
    let mut groups: Vec<Group> = Vec::new();
    let mut words = HashMap::new();
    let mut add = |emoji: &'static Emoji, more: &str| {
        let name = [split(&emoji.recipe.name), split(emoji.id)].concat();
        words.insert(emoji.id, (name, split(more)));
    };
    for line in include_str!("../words.txt").lines() {
        if let Some((name, sign)) = line.strip_prefix("# ").and_then(|l| l.split_once(" | ")) {
            let sign = Emoji::by_id(sign).unwrap_or_else(|| panic!("words.txt: no emoji `{sign}`"));
            groups.push(Group { name, sign, emoji: Vec::new() });
        } else if let Some((id, more)) = line.split_once(": ") {
            let emoji = Emoji::by_id(id).unwrap_or_else(|| panic!("words.txt: no emoji `{id}`"));
            groups.last_mut().expect("words.txt starts with a group").emoji.push(emoji);
            add(emoji, more);
        }
    }
    // One that is not listed yet still shows, at the end.
    let listed: Vec<_> = groups.iter().flat_map(|g| g.emoji.iter().map(|e| e.id)).collect();
    for emoji in Emoji::all().iter().filter(|e| !listed.contains(&e.id)) {
        if let Some(last) = groups.last_mut() {
            last.emoji.push(emoji);
        }
        add(emoji, "");
    }
    Catalog { groups, words }
});

/// The words of `text` in small letters. Apostrophes of any kind are left out,
/// so that `yigi` finds `yig'i`.
fn split(text: &str) -> Vec<String> {
    let quote = |c: char| matches!(c, '\'' | '`' | '\u{2018}' | '\u{2019}' | '\u{2bb}' | '\u{2bc}' | '\u{b4}');
    let text: String = text.to_lowercase().chars().filter(|&c| !quote(c)).collect();
    text.split(|c: char| !c.is_alphanumeric()).filter(|w| !w.is_empty()).map(str::to_owned).collect()
}

impl Emoji {
    /// All emoji in the groups of a picker.
    pub fn groups() -> &'static [Group] {
        &CATALOG.groups
    }

    /// The emoji that have a word starting with each word of `query`, in English
    /// or Uzbek, the best ones first. An emoji itself, such as `"🚀"`, is found
    /// too. Nothing is found by an empty query.
    pub fn search(query: &str) -> Vec<&'static Emoji> {
        if let Some(emoji) = Emoji::by_char(query.trim()) {
            return vec![emoji];
        }
        let query = split(query);
        if query.is_empty() {
            return Vec::new();
        }
        let mut found = Vec::new();
        for emoji in Emoji::groups().iter().flat_map(|g| &g.emoji) {
            let (name, more) = &CATALOG.words[emoji.id];
            // 0 for a whole word of the name, up to 3 for the start of another word.
            let rank = |q: &String| {
                let whole = |w: &String| w == q;
                let start = |w: &String| w.starts_with(q.as_str());
                [name.iter().any(whole), more.iter().any(whole), name.iter().any(start), more.iter().any(start)]
                    .iter()
                    .position(|&hit| hit)
            };
            if let Some(ranks) = query.iter().map(rank).collect::<Option<Vec<_>>>() {
                found.push((ranks.iter().sum::<usize>(), *emoji));
            }
        }
        // Stable, so equal ones keep the order of the groups.
        found.sort_by_key(|(rank, _)| *rank);
        found.into_iter().map(|(_, emoji)| emoji).collect()
    }
}
