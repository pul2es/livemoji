//! name: Check mark
//! char: ✅
//! kind: march
//! zoom: 1.02
//! turn: 0.42
//! poke: squash=-1.6 hop=1.6 act=5 flip=0.85

const STEP = .85;
const FACE = .15;                       // front of the tile
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 2.2) - .09 * m.act); }
fn slab(d: f32, z: f32, half: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - half) + e;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
fn plate(p: vec2f) -> f32 { return box2(p, vec2f(.93), .40); }
fn tile(p: vec3f) -> f32 { return slab(plate(p.xy), p.z, FACE, .11); }

// The tick is a wedge with a smaller wedge cut out of it, so both corners are sharp.
const A = vec2f(-.515, .085); const B = vec2f(-.150, -.415);
const ONE = .61905; const ALL = 1.75344;               // length up to the corner, and of it all
const U = vec2f(.58961, -.80769); const V = vec2f(.55977, .82864);   // the way down, the way up
// On a click the tick thins to a fine line, and a new stroke is drawn along it that
// springs a little too far.
fn stroke(p: vec2f) -> f32 {
  let i = p - A; let j = p - B; let s = dot(i, U); let e = dot(j, V);
  let x = dot(i, vec2f(-U.y, U.x)); let y = dot(j, vec2f(-V.y, V.x));   // to the inner side
  let w = vec2f(.094, .114 + .026 * e) + .022 * m.small;
  let d = max(max(-x - w.x, -y - w.y), min(x - w.x, y - w.y));
  // The way along it: straight down, round the inner corner, straight up.
  const G = vec2f(.155, .141);
  let a = max(s - ONE + G.x, 0.); let b = max(G.y - e, 0.);
  var t = ONE + e;
  if (s + e < ONE - G.x + G.y) { t = min(s, ONE - G.x); }
  if (a > 0. && b > 0.) { t = ONE + G.y - (G.x + G.y) * b / (a + b); }
  let f = m.flip; let u = sat((f - .17) / .83);
  let thin = .078 * sm(0., .15, f) + .14 * sm(.30, .42, f); let old = max(d, max(-t, t - ALL)) + thin;
  let new_ = (1. - exp(-u * 7.) * cos(u * 11.) * (1. - u)) * ALL;
  // An end that has no length yet must not cast a shade.
  let now = max(d, max(-t, t - new_) + .1 * sm(.1, .0, new_));
  return select(min(old, now), max(d, max(-t, t - ALL)), f >= 1.);
}
fn tick(p: vec3f) -> f32 { return slab(stroke(p.xy), p.z - FACE, .035, .012); }
fn map(p: vec3f) -> f32 { return min(tile(p), tick(p)); }
fn shade(h: Hit) -> vec3f {
  let p = h.p;
  if (tick(p) < tile(p)) {
    let c = mix(lin(0x9CCFABu), lin(0xFFFFFFu), sm(-.40, .15, h.key));
    return c * mix(vec3f(.93, .985, .95), vec3f(1), sm(-.55, .25, p.y));
  }
  // Coloured glass over the front. The lights slide on it when it turns.
  let f = to_world(vec3f(0, 0, 1)); let q = p.xy - f.xy * vec2f(.35, .30) * vec2f(1, -1);
  let ins = -plate(p.xy);
  var c = mix(lin(0x019C27u), lin(0x08C236u), sm(-.95, .55, q.y));
  c = mix(c, lin(0x2BD04Bu), exp(-dot((q + vec2f(0, .62)) * vec2f(.8, 1.5), (q + vec2f(0, .62)) * vec2f(.8, 1.5)) / .30) * .50);
  c = mix(c, lin(0x047A1Du), sm(.17, .02, ins) * .50);
  // One window of light under the top rim.
  let win = box2(p.xy - vec2f(0, .012), vec2f(.865, .845), .345);
  let top = sm(.36, 1.0, p.y - f.y * .5);
  c = mix(c, lin(0xCFFFCFu), sm(.008, -.016, win) * top * .88);
  c = mix(c, lin(0x5FE070u), sm(.0, -.05, win) * sm(-.05, .60, p.y - f.y * .5) * .22);
  // The rim, the wall of the glass.
  c = mix(c, mix(lin(0x046E1Du), lin(0x0B9A2Eu), sm(-.6, .9, p.y)), sm(.056, .026, ins));
  c = mix(c, lin(0x39C257u), sm(.030, .0, ins) * sm(.1, .9, h.n.y) * .7);
  // What stands on it leaves a little shade.
  c *= mix(vec3f(1), vec3f(.35, .62, .42), sm(.050, -.02, stroke(p.xy + vec2f(-.018, .030))) * .55 * step(.5, h.nl.z));
  if (h.nl.z < .3) { c *= mix(.55, 1.1, sm(-.6, .7, h.key)); }
  return c;
}
