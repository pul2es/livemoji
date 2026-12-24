//! name: Dice
//! char: 🎲
//! kind: march
//! zoom: 1.03
//! turn: 0.42
//! poke: squash=-1.4 hop=2.4 flip=1.25

const STEP = .92;
const A = .670;        // half an edge
const ROUND = .180;
// Thrown: whole turns about two axes, quick at first; it lands and rocks until it lies still.
fn pose() -> mat3x3f {
  let f = m.flip; let e = 1. - pow(1. - sat(f / .72), 1.8);
  let rock = .10 * sin((f - .70) * 38.) * exp(-(f - .70) * 13.) * step(.70, f) * sm(1., .92, f);
  return rz(rock + .025 * m.warm * sin(m.time * 2.1)) * rx(TAU * 2. * e) * rz(-TAU * e) * rx(.50 + rock * .6) * ry(-.64);
}
// The face nearest to p: along it (xy), above it (z), and its number.
fn side(p: vec3f) -> vec4f {
  let a = abs(p);
  if (a.y >= a.x && a.y >= a.z) { return vec4f(p.x, p.z, a.y - A, select(2., 5., p.y > 0.)); }
  if (a.x >= a.z) { return vec4f(p.z, p.y, a.x - A, select(4., 3., p.x > 0.)); }
  return vec4f(p.x, p.y, a.z - A, select(6., 1., p.z > 0.));
}
const GAP = .325;
fn size(n: f32) -> f32 { return select(.114, .180, n < 1.5) * (1. + .18 * m.small); }
// How far the middle of the nearest pip is.
fn pip(q: vec2f, n: f32) -> f32 {
  let a = abs(q); let mid = length(q);
  let diag = min(length(q - GAP), length(q + GAP));
  if (n < 1.5) { return mid; }
  if (n < 2.5) { return diag; }
  if (n < 3.5) { return min(mid, diag); }
  let four = length(a - GAP);
  if (n < 4.5) { return four; }
  if (n < 5.5) { return min(four, mid); }
  return min(four, length(vec2f(a.x - GAP, q.y)));
}
fn cube(p: vec3f) -> f32 { return smax(box3(p, vec3f(A), ROUND), length(p) - .965, .06); }
fn map(p: vec3f) -> f32 {
  let s = side(p); let k = size(s.w); let c = pip(s.xy, s.w);
  // Each pip is a shallow bowl: part of a ball that hangs over the face.
  let ball = 1.35 * k; let up = sqrt(ball * ball - k * k);
  return smax(cube(p), ball - length(vec2f(c, s.z - up)), .014);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let s = side(p); let k = size(s.w); let c = pip(s.xy, s.w); let n = h.n;
  let w = dot(n, normalize(vec3f(-.37, .79, .48)));
  // Porcelain: warm white in the light, cool grey in the shade.
  var b = mix(lin(0x777C86u), lin(0xABAFB6u), sm(-.70, .02, w)); b = mix(b, lin(0xDCDEE0u), sm(-.04, .40, w));
  b = mix(b, lin(0xF4F4F2u), sm(.38, .86, w));
  b *= mix(.88, 1.03, sm(-.85, .55, p.y));
  // The turned edges gather light from both sides.
  let flat_ = max(abs(h.nl.x), max(abs(h.nl.y), abs(h.nl.z)));
  b = mix(b, lin(0xF6F7F7u), sat(1.9 * sqrt(max(1. - flat_ * flat_, 0.))) * sm(.15, .75, n.z) * sm(-.55, .3, w) * .72);
  b = mix(b, lin(0x868B96u), pow(h.edge, 3.) * .75);
  b = mix(b, vec3f(1), lamp(h.r, normalize(vec3f(-.55, .62, .56)), vec2f(.50, .13), .24) * .80);
  b *= mix(vec3f(.60, .61, .65), vec3f(1), h.ao);
  // Paint in the bowls, with a gloss of its own.
  let red = s.w < 1.5;
  var d = mix(lin(0x050506u), lin(0x2C2E33u), sm(-.1, .9, w)); var e = mix(lin(0x930509u), lin(0xE01C1Eu), sm(-.2, .75, w));
  let glow = lamp(h.r, normalize(vec3f(-.30, .75, .60)), vec2f(.22, .12), .42);
  d = mix(d, lin(0x8D939Eu), glow * .55); e = mix(e, lin(0xFF7F74u), glow * .6);
  let ink = mix(d, e, select(0., 1., red)) * mix(.55, 1., h.ao);
  return mix(b, ink, sm(.004, -.004, c - k + .006));
}
