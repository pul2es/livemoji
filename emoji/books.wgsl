//! name: Stack of books
//! char: 📚
//! kind: free
//! zoom: 1.065
//! turn: 0.36
//! poke: squash=-.6 flip=1.5

// The stack draws back a little while it is in the air, to have room.
fn size() -> f32 { let f = m.flip; return 1. - .17 * sm(.0, .22, f) * sm(1., .55, f); }
const STEP = .85;
const MID = vec3f(.022, 0., 0.);
const B = .017;      // half thickness of a board
const ROUND = .085;  // how far a spine bulges
// Three books from the ground up: half width, half length, from the middle to the
// middle of a board, height of the middle.
const SIZE = array<vec4f, 3>(vec4f(.560, .690, .165, -.374), vec4f(.510, .640, .160, -.015), vec4f(.530, .665, .168, .347));
fn pose() -> mat3x3f { return rx(.60); }

// One arc in the air; the upper book leaves first and lands last, so they never meet.
fn air_time(i: f32) -> f32 {
  if (m.flip >= 1.) { return 0.; }
  return sat((m.flip - .16 + .07 * i) / (.52 + .16 * i));
}
// Where each book lies now: turn (cosine, sine), height, shift to the right.
var<private> laid: array<vec4f, 3>;
fn lay() {
  let n = min(i32(m.res), 3);
  for (var i = 0; i < n; i++) {
    let k = f32(i); let t = air_time(k); let sway = m.warm * sin(m.time * 2.2 - k * .7);
    let a = vec3f(.62, .36, .80)[i] + .030 * sway * k + vec3f(-.10, .30, -.42)[i] * sin(t * TAU * .5) * (1. - .3 * t);
    laid[i] = vec4f(cos(a), sin(a), SIZE[i].w + 4. * t * (1. - t) * (.05 + .17 * k), .020 * k * sway + vec3f(0., .035, -.035)[i]);
  }
}
fn place(p: vec3f, i: i32) -> vec3f {
  let l = laid[i]; let x = p.x - l.w; let z = p.z - vec3f(0., .075, -.045)[i];
  return vec3f(l.x * x - l.y * z, p.y - l.z, l.y * x + l.x * z);
}
// Boards and spine are one profile, drawn out to the length of the book.
fn cover(p: vec3f, s: vec4f) -> f32 {
  let c = vec2f(p.x + s.x, abs(p.y));
  let flat_ = abs(c.y - s.z) - B + .012 * exp(-sq((c.x - .075) / .022));
  let d = select(flat_, abs(ellipse(c, vec2f(ROUND, s.z))) - B, c.x < 0.);
  let w = vec2f(d, box2(vec2f(p.x + 2., p.z), vec2f(s.x + 2., s.y), .014)) + .008;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .008;
}
fn pages(p: vec3f, s: vec4f) -> f32 {
  let t = s.z - B + .004; let c = vec2f(p.x + s.x, abs(p.y));
  let block = select(c.y - t, ellipse(c, vec2f(ROUND - B, t)), c.x < 0.);
  let fore = p.x + .022 * (1. - sq(p.y / s.z)) - s.x + .040;
  let w = vec2f(max(block, fore), abs(p.z) - s.y + .036);
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.);
}
var<private> which: i32;
fn map(at: vec3f) -> f32 {
  let p = at / size() - MID;
  var d = 9.; let n = min(i32(m.res), 3);
  for (var i = 0; i < n; i++) {
    let s = SIZE[i]; if (abs(p.y - laid[i].z) - s.z - B > d) { continue; }
    let q = place(p, i);
    let e = min(cover(q, s), pages(q, s));
    if (e < d) { d = e; which = i; }
  }
  return d * size();
}

fn shade(h: Hit) -> vec3f {
  let far = map(h.p); let i = which; let p = h.p / size() - MID; let s = SIZE[i]; let q = place(p, i); let nl = h.nl;
  // Shade of the book above.
  var dark = 0.;
  if (i < 2) {
    let u = place(p, i + 1); let v = SIZE[i + 1];
    let e = box2(u.xz - vec2f(-.03, -.02), vec2f(v.x + .05, v.y), .03);
    dark = exp(-max(e, 0.) / .060) * sm(.55, .0, -u.y - v.z);
  }
  let fine = 1. - m.small;
  if (cover(q, s) <= pages(q, s)) {
    let deep = array<vec3f, 3>(lin(0x14265Eu), lin(0x66090Fu), lin(0x0C3A1Cu))[i];
    let mid = array<vec3f, 3>(lin(0x2B52A8u), lin(0xBC1F27u), lin(0x277A38u))[i];
    let light = array<vec3f, 3>(lin(0x6189D6u), lin(0xE75450u), lin(0x5CB05Au))[i];
    // Linen: threads of uneven thickness, both ways.
    var g = q.xz; if (abs(nl.y) < .5) { g = q.yz; }
    let linen = noise(g * vec2f(210., 34.)) + noise(g * vec2f(34., 210.)) - 1.;
    let w = h.key;
    var c = mix(deep, mid, sm(-.35, .45, w)); c = mix(c, light, sm(.50, 1.10, w));
    // A flat board still falls off away from the lamp.
    c *= mix(1.12, .74, sm(-.75, .8, dot(q.xz, vec2f(.45, .75))));
    c *= 1. + .13 * linen * fine;
    // Two pairs of gold bands around the spine.
    let z = abs(abs(q.z) - s.y * .62); let band = min(abs(z - .040) - .010, 1.) - .012 * m.small;
    let on = sat(.5 - band / .004) * sat(.5 - (q.x + s.x - .012) / .004) * sm(.0, .01, s.y - abs(q.z));
    c = mix(c, gold(.30 + .62 * sm(-.5, .8, w)), on);
    // Turned edges catch the light.
    let rim = max(abs(q.z) - s.y, q.x - s.x) + .010;
    c = mix(c, light, sm(.0, .010, rim) * sm(.2, .8, h.n.y) * .7);
    c *= mix(vec3f(1), vec3f(.36, .33, .38), dark * step(.5, nl.y));
    return c * mix(vec3f(.30, .28, .34), vec3f(1), h.ao);
  }
  var c = mix(lin(0xBDB09Au), lin(0xFDF8EBu), sm(-.80, .22, h.key));
  let k = .5 + .5 * cos(q.y * TAU / .021); let u = noise(vec2f(q.y * 120., 3.)) + .35 * noise(vec2f(q.y * 90., (q.x + q.z) * 5.));
  c *= mix(vec3f(1), vec3f(.76, .70, .60), (sm(.40, 1., k) * .40 + u * .38) * fine);
  // The boards stand out over the paper.
  c *= mix(vec3f(.50, .44, .38), vec3f(1), sm(.0, .075, s.z - B - q.y));
  return c * mix(vec3f(.45, .38, .32), vec3f(1), h.ao);
}

// A marcher like that of `march`, which asks `map` in fewer places and compiles faster.
var<private> air: vec2f = vec2f(0, -9);   // open air found by the first sample, and its depth
struct Hit { p: vec3f, nl: vec3f, n: vec3f, key: f32, ao: f32, edge: f32 }
fn render(at: vec2f, px: f32) -> vec4f {
  if (spot.start < 0.) { lay(); }
  let s = m.squash; let k0 = vec2f(sqrt(s), 1. / s); let none = min(i32(m.res), 0);
  let o = to_local(vec3f(at.x * k0.x, (at.y + 1.) * k0.y - 1., 2.)); let mid = to_local(vec3f(spot.at.x * k0.x, (spot.at.y + 1.) * k0.y - 1., 2.));
  let d = to_local(vec3f(0, 0, -1)); let r = spot.r * max(k0.x, k0.y);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, .4); var beam = spot.start < 0. && m.grid > 1.;
  if (t > 4.) { return vec4f(0); }
  var h = 1.; let steps = 150 + none;
  for (var i = 0; i < steps; i++) {
    if (t > 3.7) { if (beam) { spot.start = 9.; } return vec4f(0); }
    h = map(select(o, mid, beam) + d * t);
    if (beam) {
      let free = h * STEP - r;
      if (free < .002) { beam = false; spot.start = t; } else { t += free; }
      continue;
    }
    if (h < .0005) { break; }
    t += h * STEP;
  }
  if (h > .01) { return vec4f(0); }
  let p = o + d * t;
  var g = vec3f(0); var nl = vec3f(0); var ao = 0.; var k = 1.;
  let known = abs(t - air.y) < .008; let looks = select(9, 4, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { nl = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let v = map(p + select(nl * far, c * .0007, i < 4));
    if (i < 4) { g += c * v; } else { ao += max(far - v, 0.) * k; k *= .65; }
  }
  nl = normalize(g);
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  let n = to_world(nl);
  return vec4f(pow(clamp(shade(Hit(p, nl, n, dot(n, normalize(vec3f(-.40, .76, .51))), air.x, 1. - sat(n.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
