//! name: Strawberry
//! char: 🍓
//! kind: free
//! zoom: 1.145
//! turn: 0.42
//! poke: squash=-1.3 hop=2.6 act=8 flip=1.4

const KEY = vec3f(-.40, .76, .51);
const MID = -.215;    // middle of the berry
const TALL = .800;    // half its height
const SIDE = .035;    // moves all of it into the middle of the picture
const NECK = .525;    // where the leaves meet
fn pose() -> mat3x3f { return rz(-.40 + .03 * m.warm * sin(m.time * 1.9)) * rx(.34); }

// What the last look at the solid found: distances of berry, leaves and stalk; then of
// a seed: how far from its middle (1 at its edge), and how far down on it.
var<private> found: vec3f;
var<private> seed: vec2f;
var<private> blade: vec2f;    // along a leaf, and across it

fn berry(p: vec3f) -> f32 {
  let y = clamp((p.y - MID) / TALL, -1.2, 1.2); let b = vec2f(p.x + .050 * y * y, p.z); let a = atan2(b.x, b.y);
  let r = length(b) / (1. + .022 * cos(2. * a + .8) + .012 * cos(3. * a));
  let s = .745 * (1. + .33 * y - .15 * y * y); let slope = .745 * (.33 - .30 * y);
  let q = vec2f(r / s, y); let k = length(q);
  let g = vec2f(q.x / s, (y - q.x * q.x / s * slope) / TALL);
  var d = k * (k - 1.) / max(length(g), .4);
  if (d > .10) { return d - .02; }
  // A hollow at the neck.
  d += .06 * exp(-sq(r / .20)) * step(0., y);
  // Seeds stand in rows, each second row half a step on.
  let along = atan2(y, q.x) / .335 + .30; let row = clamp(round(along), -4., 3.);
  let u = a / TAU * 10. + .52 + .5 * abs(row - 2. * floor(row * .5)); let col = fract(u) - .5;
  let size = mix(.62, 1., sm(.10, .55, r)) * (1. + .30 * m.small);
  let e = vec2f(col * TAU / 10. * r, (along - row) * .335 * mix(s, TALL, q.x * q.x)) / size;
  let out = length(e);
  // A drop, pointed above.
  let t = e.y / .058; let w = .036 * (1. - .30 * t);
  let k2 = length(vec2f(e.x / w, t));
  seed = vec2f(k2, t);
  let pit = .038 * exp(-sq(out / .066)) * sm(.132, .085, out);
  return d + size * (pit - .030 * sqrt(max(1. - k2 * k2, 0.)));
}
fn flutter() -> f32 { return m.warm * .10 * sin(m.time * 3.1) + .30 * clamp(m.act, -.7, .7) * cos(m.time * 17.); }
// A ring of n pointed leaves, long as `len`.
fn ring(p: vec3f, n: f32, start: f32, len: f32, wide: f32, rise: vec2f) -> f32 {
  let a = atan2(p.x, p.z) / TAU * n + start; let id = floor(a); let d = (fract(a) - .5) * TAU / n;
  let r = length(p.xz); let h = fract(sin(id * 12.9 + n) * 43.7); let at = (id + .5 - start) * TAU / n;
  let own = len * (.86 + .28 * h); let x = r * cos(d); var t = r * sin(d) - .10 * (h - .5) * x; let k = x / own;
  // Those in front lie on the berry, the others stand up.
  let up = sat(mix(rise.x, rise.y, sm(.80, -.60, cos(at))) + .24 * (h - .5) + flutter() * (.6 + .8 * h));
  let round = sqrt(1. - min(sq(x / .90), .75)); let j = sat(k);
  let low = MID + TALL * round + .012 + .16 * j * j * j; let high = NECK + .02 + .28 * x + .60 * x * x;
  let bend = mix(low, high, up);
  let tilt = mix(-x * TALL / (.81 * round) + .48 * j * j / own, .28 + 1.2 * x, up);
  let w = min(wide * 2.75 * pow(j, .75) * (1. - j) * (1.22 - .45 * j), .03 + .46 * x);
  let sheet = (p.y - bend - .55 * t * t / wide) / sqrt(1. + tilt * tilt);
  let edge = max(abs(t) - w, x - own);
  let thick = .002 + .014 * exp(-sq(t / .026)) * (1. - j) + .010 * sm(.0, .06, -edge) + .006 * m.small;
  let o = max(vec2f(edge, abs(sheet) - thick), vec2f(0));
  if (edge < .02) { blade = vec2f(k, t / max(w, .012)); }
  return length(o) + min(max(edge, abs(sheet) - thick), 0.) - .004;
}
fn stalk(p: vec3f) -> f32 {
  let y = p.y - NECK; let k = clamp(y, -.05, .52);
  let c = vec3f(-.95 * k * k + .10 * k, NECK + k, .12 * k);
  let button = ellipsoid(p - vec3f(0, NECK + .015, 0), vec3f(.105, .045, .105));
  return smin(button, smax(length((p - c) * vec3f(.90, .9, 1.)) - .038 - .10 * k * k - .05 * exp(-sq((k + .05) / .07)), y - .46 - .5 * p.x, .015) * .9, .05);
}
// Dew springs off after a click and falls: three drops, drawn over the rest.
fn dew(q: vec2f, px: f32, back: vec4f) -> vec4f {
  var c = back;
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let k = f32(i); let t = sat((m.flip - .06 - .05 * k) / .52); let s = sm(.0, .12, t) * sm(1., .75, t);
    let way = vec2f(array<f32, 3>(-.62, .30, .80)[i], array<f32, 3>(1.02, 1.12, .75)[i]);
    let at = vec2f(-.18 + .22 * k, .45) + vec2f(way.x * t, way.y * t * 1.9 - 2.3 * t * t);
    let r = (.072 - .010 * k) * s; if (r < .004) { continue; }
    let o = (q - at) / r; let d = length(o); let y = o.y;
    var w = mix(hex(0x1C9FE6u), hex(0x59D7FFu), sm(.5, -.7, y)); w = mix(w, hex(0x0F86D2u), sm(.45, 1., d) * .75);
    w = mix(w, hex(0xE4FCFFu), sm(.36, .10, length((o - vec2f(-.30, .42)) * vec2f(1., 1.5))));
    let a = sat(.5 - (d - 1.) * r / px); c = mix(c, vec4f(w, 1.), a);
  }
  return c;
}
fn map(at: vec3f) -> f32 {
  let a = -TAU * sm(.05, .80, m.flip); let t = turn2(at.xz, a); let p = vec3f(t.x, at.y, t.y);
  let b = berry(p);
  // Beyond this ball neither leaf nor stalk is near enough to count.
  let cap = length(p - vec3f(0, .66, 0)) - .68;
  if (cap < .26 && p.y > .02) { found = vec3f(b, min(ring(p, 7., .10, .63, .150, vec2f(.05, .60)), ring(p, 5., .37, .40, .105, vec2f(.45, 1.))) * .80, stalk(p)); }
  else { let far = max(cap, .30); found = vec3f(b, far, far); }
  return min(found.x, min(found.y, found.z));
}

fn shade(p: vec3f, nl: vec3f, n: vec3f, ao: f32) -> vec3f {
  let edge = 1. - sat(n.z); let key = dot(n, normalize(KEY)); let r = reflect(vec3f(0, 0, -1), n);
  let green = min(found.y, found.z);
  if (green < found.x) {
    var v = .5 + .5 * key; let leaf = found.y < found.z;
    if (leaf) { v += .10 * sm(.0, 1., blade.x) - .10 * abs(blade.y); }
    var c = mix(lin(0x1F5207u), lin(0x3A8210u), sm(.05, .50, v)); c = mix(c, lin(0x66B028u), sm(.42, .80, v));
    c = mix(c, lin(0xA0D85Cu), sm(.74, 1.04, v));
    if (leaf) { c = mix(c, lin(0xBFE88Au), exp(-sq(blade.y / .10)) * sm(1., .4, blade.x) * .55 * (1. - m.small)); }
    else { c = mix(c, lin(0xB9D88Au), sm(.4, .8, nl.y) * sm(.40, .43, p.y - NECK - .5 * p.x)); }
    c = mix(c, lin(0x1F5207u), pow(edge, 3.) * .4);
    return c * mix(vec3f(.36, .40, .18), vec3f(1), ao);
  }
  let v = key + .10 * (p.y - MID);
  var c = mix(lin(0x5C0410u), lin(0x9C0E16u), sm(-.80, -.10, v)); c = mix(c, lin(0xCE2020u), sm(-.30, .42, v));
  c = mix(c, lin(0xEC4438u), sm(.30, .98, v));
  let win = lamp(r, normalize(vec3f(-.40, .62, .68)), vec2f(.16, .11), .38);
  c = mix(c, lin(0xFF9C8Cu), win * .70);
  c += lin(0xB0222Au) * sm(.6, 1., dot(r, normalize(vec3f(.80, -.25, .35)))) * .20;
  c = mix(c, lin(0x6A0412u), pow(edge, 2.6) * .55);
  c *= mix(vec3f(.36, .20, .20), vec3f(1), ao);
  let on = sm(1.04, .92, seed.x);
  if (on > 0.) {
    var g = mix(lin(0xA85A10u), lin(0xE6A93Au), sm(-.3, .45, key)); g = mix(g, lin(0xFFE08Cu), sm(.40, .95, key - .25 * seed.y));
    c = mix(c, g * mix(vec3f(.6, .42, .3), vec3f(1), ao), on);
  }
  return c * mix(vec3f(.42, .30, .26), vec3f(1), sm(.0, .12, green));
}

var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  let c = solid(at, px); if (m.flip < 1.) { return dew(at, px, c); }
  return c;
}
fn solid(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f((at.x + SIDE) * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0); if (dot(q, q) > 1.6) { return vec4f(0); }
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, 1.0); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f((spot.at.x + SIDE) * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let steps = 100 + none; let fine = clamp(px * .2, .0004, .002);
  for (var i = 0; i < steps; i++) {
    if (t > 2.8) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * .96;
    if (beam) {
      if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; }
      continue;
    }
    near = h; if (h < fine) { break; }
    t += h;
  }
  if (near > max(fine, .01)) { return vec4f(0); }
  let p = o + d * t;
  // The slope from four looks around the point, the open air above it from five, and
  // one more at the point itself.
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let known = abs(t - air.y) < .015;
  for (var i = 0; i < 10 + none; i++) {
    if (known && i > 3 && i < 9) { continue; }
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = select(.0096 * f32((i - 3) * (i - 3)) + .01, 0., i == 9);
    let h = map(p + select(n * far, c * .0008, i < 4));
    if (i < 4) { g += c * h; } else if (i < 9) { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  let nl = normalize(g);
  return vec4f(pow(clamp(shade(p, nl, to_world(nl), air.x), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
