# How to add an emoji

An emoji is one file, `emoji/<id>.wgsl`. Nothing else has to be registered.

1. Write the file. The header says how it behaves; `shaders/common.wgsl` holds the shared functions, `shaders/face.wgsl` and `shaders/march.wgsl` say at the top what a file of that kind must give.
2. Look at it: `cargo run --release --example preview --features tools -- <id>` writes `preview/<id>.png`.
3. Bake it: `cargo run --release --example bake --features tools -- <id>` draws the still pictures and, on Windows, compiles the shaders. After changing a file in `shaders/`, bake all of them without an id.
4. Add it to a group in `words.txt`, with words in English and Uzbek for the search. Without that it stands in the last group.

## The header

| Key | Meaning |
|---|---|
| `name`, `char` | What people read, and the character it stands for. `char` must be unique |
| `kind` | `face`, `march` (a solid thing) or `free` (draws itself through `fn render(at: vec2f, px: f32) -> vec4f`, premultiplied) |
| `zoom` | Half the picture in shader units. The thing should almost fill the picture, and never leave it while it turns |
| `turn` | How far it turns after the mouse, in radians |
| `idle` | How fast `m.phase` runs while it is touched |
| `poke` | What a click pushes: `squash` (negative flattens), `hop`, `act`, `spin`, `flip` (seconds of a move that runs once) |

## Rules of the look

`LAWS.md` holds the laws of light and matter: tones, rims, highlights, shadows, and a recipe for each material. Read it before shading anything.

- Clean and smooth above all: soft gradients, one key light from the upper left, crisp edges, no noise that is not a material.
- Every edge drawn by a distance uses `sat(.5 - d / px)`. No hard `if` between two colours in a flat drawing.
- Real things, not toys. A thing is made of a material (brass, enamel, leather, paper, porcelain, glass) and shows it: metal reflects dark and light bands, paper is matt, enamel has one soft window of light. Flat bright plastic with fat round edges looks cheap.
- Crisp shapes: edges are rounded only as much as the real thing has it. Points are pointed. Proportions are those of the real thing, not a baby's version of it.
- Calm colours: a gradient of three or more tones of one hue, deep at the foot, not one saturated tone. Outlines come from shade, never from a drawn line.
- No ornament that says nothing: no star on a cup, no smile on a thing, no glint that is just a white blob.
- Seen from the front or nearly so when that is how people know the thing (a tile, a calendar, a lock).
- Faces use the shared skin and `press`, so all of them look like one family. They are lively: eyes with a small light, brows that speak. Nothing on the skin is pure black.
- Blend with `smin` and `smax`; swell and creases at a tip are the usual fault.
- Lamps must not leave a pale patch with a hard end on coloured plastic. Keep them narrow and soft.
- Draw it yourself. The style is that of glossy emoji; the shapes are our own, never traced from Apple or anyone else.

## Rules of the motion

- At rest (`warm = 0`, `act = 0`, `time = 0`, `phase = 0`, `flip = 1`, `squash = 1`) it must be the best-looking pose: that is the still picture.
- Whatever depends on `m.time` is multiplied by `m.warm` or `m.act`, so that it fades in and out without a jump.
- `m.phase` stops anywhere, so any phase must look right. Never fold it in a way that jumps.
- A click has to be a small delight that fits the thing, and be over in about two seconds.

## Rules of the small size

`m.small` is 1 at 36 pixels and less. Then leave out fine detail and make the main shapes bolder and larger, until it is recognised at 20 pixels on white and on dark.

## Rules of the cost

At most 0.5 ms for a frame of 128 pixels, and 600 ms to compile (the tool prints both; on Windows compiling happens only while baking). `--software` shows how a machine without a graphics card would do. In loops, keep the count fixed and small, and leave early where the shape is far away.

What helps:

- Rays of one pixel share their way through `spot.start`; `march` does it already, a `free` emoji with a costly field can do the same (see `globe`).
- Twin parts computed at once with `vec2f` compile faster. So do loops whose count is not a constant, for the compiler does not unroll them.
- Do not return early inside `map()` for far points: on Direct3D 11 that is slower, and a rough bound there leaves rings in the ambient shade.

## Common faults

- `press` sinks every feature by the same depth. For thin strokes pass it a skin with `par` scaled to about .3, or specks show at their tips.
- A mouth cut from two circles casts streaks past its corners. `smile` shows the way out.
- Faces are clipped to the ball. What stands out past it needs kind `free` (see `party`).
- The preview tool prints CUT OFF where a picture touches its border. Give it more `zoom` or a tamer move.
