# livemoji

218 emoji drawn by shaders. At rest each is a small still picture; touch it and
it turns to the mouse, hops, spins or blinks. Sharp at any size while it moves.

## In a GPUI app

```toml
[dependencies]
livemoji = { path = "../livemoji", features = ["gpui"] }
```

```rust
use gpui::px;
use livemoji::{Emoji, gpui::livemoji};

let rocket = Emoji::by_id("rocket").unwrap();   // or Emoji::by_char("🚀")
div().child(livemoji("page-icon", rocket).size(px(20.)))
```

The id must be unique among its siblings. `.still(true)` keeps it a picture.
Needs the same `gpui-pre` version as this crate (`=0.3.12`).

`.arrived(Some(instant))` lets one that was just put there hop once.

## Inside a text

`emoji_text("Go 🚀")` is one line of text with these emoji in it. For a text
with a layout of its own, `Emoji::find` says where they are, `hide` leaves out
the glyphs of the font and `place` says where the pictures go.

## For a picker

`Emoji::groups()` gives all of them in groups with a name and a sign, and
`Emoji::search("gul")` finds them by English and Uzbek words. Both come from
[words.txt](words.txt).

## In any other Rust app

`Motion` holds the springs, `Stage` draws on its own thread:

```rust
use livemoji::{Emoji, Motion, Stage};

let emoji = Emoji::by_id("fire").unwrap();
let still = emoji.picture(64);                  // BGRA, straight alpha

let mut motion = Motion::default();
let ticket = Stage::global().ticket(emoji);

// On mouse events:
motion.hover(true);
motion.look(&emoji.recipe, 0.4, -0.2);          // from the middle, -1..1
motion.poke(&emoji.recipe);                     // a click

// On each frame, while motion.live():
motion.step(&emoji.recipe, dt);
Stage::global().draw(&ticket, motion.pose(), 64);
if let Some(picture) = ticket.take() { /* show it */ }
// Move it up by motion.lift() * its height, and stretch its height by
// motion.squash() / pose.squash.
```

## Only still pictures

```toml
livemoji = { path = "../livemoji", default-features = false }
```

No graphics code is built in then.

## What to know

- One graphics device serves all emoji. It opens at the first touch and closes
  after 10 seconds without work.
- On Windows it is Direct3D 11 with shaders compiled beforehand (`compiled/`),
  elsewhere wgpu (Metal or Vulkan), which compiles a shader at its first touch.
  Until the first picture is ready, the hop and squash run on the still one.
- Where drawing is slow, moving emoji get coarser by themselves.
- Where no graphics device opens, emoji stay still pictures.
- Still pictures are 256 px wide; larger ones are blurred until touched.
- The GPUI element respects the app's setting for less motion.

## Tools

| Command | What it does |
|---|---|
| `cargo run --release --example gallery --features gpui` | all emoji in a window |
| `cargo run --release --example preview --features tools -- rocket` | a sheet of one emoji in `preview/` |
| `cargo run --release --example bake --features tools` | draws the still pictures and, on Windows, compiles the shaders; run it after changing a shader |
| `cargo run --release --example weigh --features gpui -- live` | a window for measuring memory |

[GUIDE.md](GUIDE.md) tells how to add an emoji.
