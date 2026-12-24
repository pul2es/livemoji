//! name: Hundred points
//! char: 💯
//! kind: free
//! zoom: 1.05
//! turn: 0.42
//! poke: squash=-.6 act=4 flip=1.7

fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.7)); }

// Where a point lies in a stroke of the brush: distance to its edge, how far along
// (0..1), how far across (-1..1), the way out of its middle, and its length.
struct Ink { d: f32, s: f32, v: f32, away: vec2f, len: f32 }

// From a to b in one sweep that bows to the left of its way.
// w: how long the tip is that sets down, how thick it runs, how thick it lifts off.
fn sweep(p: vec2f, a: vec2f, b: vec2f, bow: f32, w: vec3f) -> Ink {
  let l = length(b - a); let e = (b - a) / l; let side = vec2f(-e.y, e.x); let q = p - a;
  let u = dot(q, e) / l; let k = sat(u);
  let slope = bow * 4. * (1. - 2. * k) / l; let f = 1. / sqrt(1. + slope * slope);
  let o = vec2f((u - k) * l, (dot(q, side) - bow * 4. * k * (1. - k)) * f);
  let r = mix(w.y, w.z, sm(.34, 1.03, k)); let far = length(o);
  let v = dot(q, side) - bow * 4. * u * (1. - u); let start = u * l;
  if (start < w.x) { return Ink(nose(start / w.x, v / r, w.x, r), u, v / r, side, l); }
  return Ink(far - r, u, far / max(r, .004) * sign(o.y), (side * o.y + e * o.x) / max(far, 1e-4) * sign(o.y), l);
}
// The brush sets down with its tip: half an oval, n long, that runs into a stroke of half width w.
fn nose(t: f32, v: f32, n: f32, w: f32) -> f32 {
  let r = length(vec2f(1. - t, v));
  return (r - 1.) * r / max(length(vec2f((1. - t) / n, v / w)), 1e-3);
}

// A nought: a leaning loop from the top round by the left, a little open like a spiral.
const LEAN = .27;
const LOOP = vec2f(.232, .490);
const FROM = 1.10;
const ROUND = 6.08;
fn nought(p: vec2f) -> Ink {
  let q = vec2f(p.x - LEAN * p.y, p.y) / LOOP; let r = length(q);
  var a = atan2(q.y, q.x) - FROM; a -= TAU * floor(a / TAU);
  // In the gap the nearer end counts.
  a = select(a, a - TAU, a > .5 * (ROUND + TAU));
  let t = a / ROUND; let k = sat(t);
  let g = vec2f(q.x / LOOP.x, q.y / LOOP.y - LEAN * q.x / LOOP.x) / max(r, 1e-3); let gl = length(g);
  let across = (r - (.95 + .13 * k)) / gl; let along = max(a - ROUND, 0.) * .30;
  // Thick down the left side, light on the way up.
  let w = mix(mix(.092, .106, sm(.05, .28, k)), mix(.078, .022, sm(.66, 1., k)), sm(.36, .72, k));
  let start = a * .24;
  if (start < TIP) { return Ink(nose(start / TIP, across / w, TIP, w), t, across / w, g / gl, 2.35); }
  return Ink(length(vec2f(across, along)) - w, t, across / w, g / gl, 2.35);
}
const TIP = .21;

// Ink on the paper: its edge, which way it swells, and its hairs.
struct Wet { d: f32, swell: vec2f, hair: f32 }
fn write(i: Ink, g: f32, seed: f32, thirst: f32) -> Wet {
  if (g <= 0.) { return Wet(9., vec2f(0), .5); }
  // Hairs of the brush lift off one after another, and leave slits near the end.
  let dry = 1. - m.small; let hair = noise(vec2f(i.v * 4.4 + seed, seed)); let fine = noise(vec2f(i.v * 7.5 + seed * 3., i.s * 3.));
  let last = min(1.02, g * 1.05) + step(1., g) * (1. - thirst) - dry * .125 * hair * thirst * sm(.0, .25, g);
  let slit = (sm(.66, 1.02, i.s) * .92 - .32 - fine) * .07 * dry * thirst - .1 * (1. - dry * thirst);
  let v = min(abs(i.v), 1.);
  return Wet(max(i.d, max((i.s - last) * i.len * .8, slit)), i.away * sign(i.v) * v * v * v, hair);
}
fn both(a: Wet, b: Wet) -> Wet {
  let k = sat(.5 + (b.d - a.d) / .09); let t = k * k * (3. - 2. * k);
  return Wet(min(a.d, b.d), mix(b.swell, a.swell, t), mix(b.hair, a.hair, t));
}
fn lay(under: vec4f, w: Wet, y: f32, px: f32) -> vec4f {
  let a = sat(.5 - w.d / px);
  // Matt red lacquer, laid on thickly: the light of the whole, then its own soft swell.
  var c = mix(hex(0xB90A0Cu), hex(0xDC1410u), sm(-1., .0, y)); c = mix(c, hex(0xF0271Bu), sm(-.1, .95, y));
  let up = dot(w.swell, normalize(vec2f(-.30, 1.)));
  c = mix(c, hex(0xFF6A55u), sm(.05, .85, up) * .80);
  c = mix(c, hex(0x86040Au), sm(.03, .95, -up) * .66);
  c *= 1. + .13 * (w.hair - .5) * (1. - m.small);
  return mix(under, vec4f(c, 1.), a);
}
// When a stroke is being written.
fn at_time(a: f32, b: f32) -> f32 { return select(sm(a - .02, b, m.flip), 1., m.flip < .08 || m.flip >= 1.); }

fn render(at: vec2f, px: f32) -> vec4f {
  // A stamp once it is finished.
  let f = m.flip; let stamp = 1. - .10 * bump(f - .885, .030) + .025 * bump(f - .945, .022);
  let fade = select(1., sm(.08, .0, f), f < .08);
  let flat_ = mat2x2f(R[0].xy, R[1].xy); let det = flat_[0].x * flat_[1].y - flat_[1].x * flat_[0].y;
  let s = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.) / stamp;
  let p = vec2f(flat_[1].y * s.x - flat_[1].x * s.y, flat_[0].x * s.y - flat_[0].y * s.x) / det;
  let b = .016 * m.small;
  var o = vec4f(0);
  let flag = write(sweep(p, vec2f(-.905, .480), vec2f(-.452, .828), -.030, vec3f(.20, .086, .050) + vec3f(0, b, b)), at_time(.08, .15), 1.3, 0.);
  let stem = write(sweep(p, vec2f(-.408, .914), vec2f(-.945, -.640), .034, vec3f(.28, .110, .030) + vec3f(0, b, b)), at_time(.15, .28), 4.1, 1.);
  o = lay(o, both(flag, stem), p.y, px);
  o = lay(o, write(nought(p - vec2f(-.090, .345)), at_time(.30, .46), 7.7, 1.), p.y, px);
  o = lay(o, write(nought(p - vec2f(.600, .375)), at_time(.47, .62), 2.9, 1.), p.y, px);
  o = lay(o, write(sweep(p, vec2f(-.500, -.560), vec2f(.760, -.400), .050, vec3f(.22, .074, .026) + vec3f(0, b, b)), at_time(.64, .73), 6.7, 1.), p.y, px);
  o = lay(o, write(sweep(p, vec2f(-.850, -.930), vec2f(.880, -.735), .060, vec3f(.24, .082, .026) + vec3f(0, b, b)), at_time(.74, .84), 9.4, 1.), p.y, px);
  return o * fade;
}
