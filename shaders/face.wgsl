// kind: face. The file gives:
//   fn pose() -> mat3x3f            how the head is held
//   fn feat(p: vec2f) -> f32        distance to what is pressed into the face
//   fn paint(s: Skin) -> vec3f      usually `return press(s.col, s).col;`
// Everything is drawn on the ball itself, p is its local x and y (-1..1).

struct Skin {
  col: vec3f,   // colour so far
  f: vec2f,     // this point on the face
  par: vec2f,   // where the ray lands `1` deep: features sunk use f + par, raised ones f - par
  up: vec2f,    // where up on the screen points on the face
  q: vec2f,     // this point on the screen, for light that stays put
  px: f32,      // size of a sample, for clean edges: sat(.5 - distance / px)
}
struct Pressed { col: vec3f, inside: f32, floor_at: vec2f }

// Small sizes need bolder strokes.
fn feature(p: vec2f) -> f32 { return feat(p) - .014 * m.small; }

// Presses `feat` into the face: lit lower lip, shaded upper lip, dark floor with
// real depth, so the walls show when the head turns.
fn press(col: vec3f, s: Skin) -> Pressed {
  let d = feature(s.f); let floor_at = s.f + s.par * .050;
  if (d > .16) { return Pressed(col, 0., floor_at); }
  let e = vec2f(.004, 0);
  var g = vec2f(feature(s.f + e.xy) - feature(s.f - e.xy), feature(s.f + e.yx) - feature(s.f - e.yx));
  g /= max(length(g), 1e-5);
  let gy = dot(g, s.up); let o = max(d, 0.);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  let inside = sat(.5 - d / s.px); let fd = feature(floor_at);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feature(floor_at + s.up * .036)));
  let wall = mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10));
  fl = mix(fl, wall, sat(.5 + fd / s.px * .7));
  return Pressed(mix(c, fl, inside), inside, floor_at);
}

// Rosy cheeks: strength 0..1.
fn blush(col: vec3f, f: vec2f, k: f32) -> vec3f {
  let c = (vec2f(abs(f.x), f.y) - vec2f(.635, -.17)) / vec2f(.34, .28);
  return mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * k * 1.25);
}

fn render(at: vec2f, px: f32) -> vec4f {
  var q = squashed(at); let r = length(q); let a = sat((1. - r) / px + .5);
  if (a <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
  let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
  var col = skin(q);
  if (p.z > 0.) {
    let s = Skin(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, q, px * 1.1);
    col = mix(col, paint(s), sm(0., .12, p.z));
  }
  return vec4f(col, 1) * a;
}
