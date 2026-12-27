<div align="center">

<img src="docs/banner.png" width="820" alt="Emoji from livemoji: a rocket, a fox, a panda, a burger, a gem and others">

# livemoji

**218 emoji for Rust apps that come alive when you touch them.**

</div>

At rest, each emoji is a small still picture. Move the mouse over it and a shader
takes over: it turns to follow the mouse, and a click makes it hop, spin or blink.
It stays sharp while it moves, at any size.

- **Ready for [GPUI](https://www.gpui.rs):** one element for an emoji, one for text with emoji in it.
- **Works in any other Rust app:** you get plain pixels to show however you like.
- **Light at rest:** the graphics device opens at the first touch and closes after 10 idle seconds.
- **Search built in:** find emoji by English or Uzbek words.

## The emoji

| Group | Count | Some of them |
|---|:-:|---|
| **Faces** | 49 | <img src="sprites/smile.small.png" width="32" alt="smile"> <img src="sprites/love.small.png" width="32" alt="love"> <img src="sprites/cool.small.png" width="32" alt="cool"> <img src="sprites/party.small.png" width="32" alt="party"> <img src="sprites/think.small.png" width="32" alt="think"> <img src="sprites/rizz.small.png" width="32" alt="rizz"> |
| **Hands** | 15 | <img src="sprites/thumb.small.png" width="32" alt="thumb"> <img src="sprites/wave.small.png" width="32" alt="wave"> <img src="sprites/clap.small.png" width="32" alt="clap"> <img src="sprites/pray.small.png" width="32" alt="pray"> <img src="sprites/muscle.small.png" width="32" alt="muscle"> <img src="sprites/point.small.png" width="32" alt="point"> |
| **Animals** | 24 | <img src="sprites/cat.small.png" width="32" alt="cat"> <img src="sprites/fox.small.png" width="32" alt="fox"> <img src="sprites/panda.small.png" width="32" alt="panda"> <img src="sprites/unicorn.small.png" width="32" alt="unicorn"> <img src="sprites/penguin.small.png" width="32" alt="penguin"> <img src="sprites/octopus.small.png" width="32" alt="octopus"> |
| **Food** | 18 | <img src="sprites/burger.small.png" width="32" alt="burger"> <img src="sprites/pizza.small.png" width="32" alt="pizza"> <img src="sprites/strawberry.small.png" width="32" alt="strawberry"> <img src="sprites/donut.small.png" width="32" alt="donut"> <img src="sprites/sushi.small.png" width="32" alt="sushi"> <img src="sprites/boba.small.png" width="32" alt="boba"> |
| **Nature** | 17 | <img src="sprites/blossom.small.png" width="32" alt="blossom"> <img src="sprites/sunflower.small.png" width="32" alt="sunflower"> <img src="sprites/cactus.small.png" width="32" alt="cactus"> <img src="sprites/rainbow.small.png" width="32" alt="rainbow"> <img src="sprites/fire.small.png" width="32" alt="fire"> <img src="sprites/globe.small.png" width="32" alt="globe"> |
| **Travel and play** | 25 | <img src="sprites/car.small.png" width="32" alt="car"> <img src="sprites/plane.small.png" width="32" alt="plane"> <img src="sprites/rocket.small.png" width="32" alt="rocket"> <img src="sprites/guitar.small.png" width="32" alt="guitar"> <img src="sprites/dice.small.png" width="32" alt="dice"> <img src="sprites/trophy.small.png" width="32" alt="trophy"> |
| **Things** | 42 | <img src="sprites/bulb.small.png" width="32" alt="bulb"> <img src="sprites/laptop.small.png" width="32" alt="laptop"> <img src="sprites/camera.small.png" width="32" alt="camera"> <img src="sprites/key.small.png" width="32" alt="key"> <img src="sprites/balloon.small.png" width="32" alt="balloon"> <img src="sprites/gem.small.png" width="32" alt="gem"> |
| **Work and signs** | 28 | <img src="sprites/check.small.png" width="32" alt="check"> <img src="sprites/hundred.small.png" width="32" alt="hundred"> <img src="sprites/heart.small.png" width="32" alt="heart"> <img src="sprites/books.small.png" width="32" alt="books"> <img src="sprites/package.small.png" width="32" alt="package"> <img src="sprites/bell.small.png" width="32" alt="bell"> |

To see and touch all of them, clone this repository and run the gallery:

```sh
cargo run --release --example gallery --features gpui
```

## Quick start with GPUI

Add it to `Cargo.toml`. Your app must use the same GPUI version as this crate,
`gpui-pre` `=0.3.12`.

```toml
[dependencies]
gpui = { package = "gpui-pre", version = "=0.3.12" }
livemoji = { git = "https://github.com/pul2es/livemoji", features = ["gpui"] }
```

Then put an emoji anywhere in your view:

```rust
use gpui::px;
use livemoji::{Emoji, gpui::livemoji};

let rocket = Emoji::by_id("rocket").unwrap(); // or Emoji::by_char("🚀")
div().child(livemoji("page-icon", rocket).size(px(20.)))
```

The first argument is an element id and must be unique among its siblings.

| Option | What it does |
|---|---|
| `.size(px(20.))` | sets the size |
| `.still(true)` | keeps it a still picture |
| `.arrived(Some(instant))` | lets an emoji that was just added hop once |

### Emoji inside text

```rust
use livemoji::gpui::emoji_text;

div().child(emoji_text("Go 🚀"))
```

This draws one line of text. If you lay out text yourself, use `Emoji::find` to
locate the emoji, `hide` to leave out the font's glyphs and `place` to learn where
the pictures go.

### Building a picker

```rust
for group in Emoji::groups() {
    println!("{}: {} emoji", group.name, group.emoji.len());
}

let flowers = Emoji::search("gul"); // "gul" is Uzbek for "flower"
```

The groups and search words come from [words.txt](words.txt).

## In any other Rust app

```toml
[dependencies]
livemoji = { git = "https://github.com/pul2es/livemoji" }
```

`Motion` works out how the emoji moves. `Stage` draws it on a thread of its own.

```rust
use livemoji::{Emoji, Motion, Stage};

let emoji = Emoji::by_id("fire").unwrap();
let still = emoji.picture(64); // 64 px wide, BGRA with straight alpha

let mut motion = Motion::default();
let ticket = Stage::global().ticket(emoji);

// On mouse events:
motion.hover(true);
motion.look(&emoji.recipe, 0.4, -0.2); // mouse position from the middle, -1 to 1
motion.poke(&emoji.recipe);            // a click

// On each frame, while motion.live() is true:
let dt = 1.0 / 60.0; // seconds since the last frame
motion.step(&emoji.recipe, dt);
Stage::global().draw(&ticket, motion.pose(), 64);
if let Some(picture) = ticket.take() {
    // Show picture.bgra
}
```

The picture does not contain the whole jump. Move it up by `motion.lift()` times
its height, and stretch its height by `motion.squash() / motion.pose().squash`.

### Only the still pictures

Turn off the default features and no graphics code is built in:

```toml
livemoji = { git = "https://github.com/pul2es/livemoji", default-features = false }
```

## Good to know

| | |
|---|---|
| **Windows** | Direct3D 11, with shaders compiled beforehand |
| **macOS** | Metal, through wgpu |
| **Linux** | Vulkan, through wgpu |
| **First touch** | The still picture hops until the first drawn one is ready. With wgpu, each shader is compiled at its first touch |
| **Slow graphics** | Moving emoji get coarser by themselves |
| **No graphics device** | Emoji stay still pictures |
| **Large sizes** | Still pictures are 256 px wide, so larger ones look blurred until touched |
| **Less motion** | The GPUI element follows the app's setting for less motion |

## Adding or changing emoji

Each emoji is one shader file in [emoji/](emoji). [GUIDE.md](GUIDE.md) shows how to
write one, and [LAWS.md](LAWS.md) explains the light and materials.

| Command | What it does |
|---|---|
| `cargo run --release --example preview --features tools -- rocket` | draws a sheet of one emoji into `preview/` |
| `cargo run --release --example bake --features tools -- rocket` | redraws its still pictures and, on Windows, compiles its shader. Run it after changing a shader; without an id it does all of them |
| `cargo run --release --example weigh --features gpui -- live` | opens a window for measuring memory |

## Licence

The code and the emoji are under the [MIT](LICENSE-MIT) or the [Apache 2.0](LICENSE-APACHE)
licence, as you choose.
