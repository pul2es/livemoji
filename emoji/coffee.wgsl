//! name: Hot coffee
//! char: ☕
//! kind: free
//! zoom: 1.08
//! turn: 0.32
//! idle: 1.8
//! poke: hop=1.6 squash=-1.2 act=8

// Marched as in shaders/march.wgsl, with steam laid over it.
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
const RIM = .20;
const FOOT = -.60;

fn pose() -> mat3x3f { return rx(.56) * ry(-.42); }
// The cup rocks on its foot after a click.
fn rock() -> f32 { return .42 * m.act * sin(m.time * 10. + .7); }
fn cup_space(p: vec3f) -> vec3f { let q = turn2(p.xy - vec2f(-.06, FOOT + .28 * abs(rock())), rock()); return vec3f(q.x, q.y + FOOT, p.z); }
fn bowl(p: vec3f, r: vec2f) -> f32 { return ellipse(vec2f(length(p.xz), min(p.y - RIM - .04, 0.)), r); }
fn inner(p: vec3f) -> f32 { return bowl(p, vec2f(.590, .72)); }
fn cup(p: vec3f) -> f32 {
  let outer = bowl(p, vec2f(.650, .785));
  let q = p - vec3f(.66 + .09 * m.small, -.09, 0); let t = 1. + .30 * m.small;
  let ring = length(vec2f(length(q.xy * vec2f(1., .92)) - (.205 + .03 * m.small), q.z * .82)) - .058 * t;
  var d = smin(outer, ring, .09);
  d = smin(d, cyl(p - vec3f(0, FOOT + .045, 0), .30, .05, .03), .07);
  return smax(smax(d, p.y - RIM, .045), -inner(p), .045);
}
fn level(p: vec3f) -> f32 {
  let s = m.act * .45 * cos(m.time * 10.);
  return RIM - .115 + s * p.x + .012 * m.act * sin(length(p.xz) * 22. - m.time * 20.) + .004 * m.warm * sin(length(p.xz) * 16. - m.time * 5.);
}
fn coffee(p: vec3f) -> f32 { return max(inner(p) - .01, (p.y - level(p)) * .9); }
fn saucer(p: vec3f) -> f32 {
  let r = length(p.xz);
  let y = p.y + .655 - .17 * sm(.34, .98, r) + .02 * sm(.36, .30, r);
  return smax(abs(y) - .030, r - .94 + .10 * m.small, .05) * .9;
}
fn map(p: vec3f) -> f32 { let c = cup_space(p); return min(saucer(p), min(cup(c), coffee(c))); }

fn slope(p: vec3f) -> vec3f {
  let e = vec2f(1, -1) * .0007;
  return normalize(e.xyy * map(p + e.xyy) + e.yyx * map(p + e.yyx) + e.yxy * map(p + e.yxy) + e.xxx * map(p + e.xxx));
}
fn open(p: vec3f, n: vec3f) -> f32 {
  var o = 0.; var k = 1.;
  for (var i = 1; i <= 5; i++) { let d = .016 * f32(i * i) + .01; o += max(d - map(p + n * d), 0.) * k; k *= .62; }
  return sat(1. - 2.2 * o);
}
fn shade(h: Hit) -> vec3f {
  let c = cup_space(h.p); let cf = coffee(c); let cp = cup(c); let w = sm(-.65, 1., h.key);
  let glint = lamp(h.r, normalize(vec3f(-.55, .60, .58)), vec2f(.16, .42), .22);
  if (cf < min(cp, saucer(h.p))) {
    let r = length(c.xz); let e = -inner(c);
    var k = mix(lin(0x1E0A04u), lin(0x5A2A12u), sm(-.5, .5, h.p.x * -.6 + h.p.z * -.6));
    // Crema gathers at the wall.
    k = mix(k, lin(0xA8622Au), sm(.115, .02, e));
    k = mix(k, lin(0xD99A55u), sm(.045, .012, e) * .8);
    // The window, mirrored near the far wall on the left.
    let g = to_world(c - vec3f(0, RIM - .115, 0)).xy; let a = atan2(g.x + .02, g.y * 1.75 + .02);
    k += vec3f(1., .72, .5) * sm(.045, .0, abs(length(g * vec2f(1., 1.75)) - .39)) * sm(.75, .1, abs(a + .95)) * .13 * (1. - m.small);
    return k * mix(.5, 1., h.ao);
  }
  let r = length(h.p.xz); let plate = cp > .002;
  // Porcelain: ivory where the lamp falls, a cool grey in the shade.
  var k = mix(lin(0x8593B4u), lin(0xC6D1E4u), sm(.0, .36, w));
  k = mix(k, lin(0xE9EDF3u), sm(.28, .58, w)); k = mix(k, lin(0xFBFAF6u), sm(.55, .88, w));
  if (plate) {
    k *= lin(0xF5F7FBu);
    // The cup and its handle shade the plate, most right below them.
    let off = to_local(vec3f(.10, 0., 0.)).xz; let q = h.p.xz - vec2f(-.06, 0);
    let foot = length(q - off * .6) - .30; let over = length(q - off) - .36;
    k *= mix(vec3f(1.), lin(0xBAC2D6u), .8 * sm(.34, -.06, over));
    k *= mix(vec3f(1.), lin(0xACABB8u), sm(.14, .0, foot) * sm(FOOT + .10, FOOT - .02, h.p.y));
    // A turned edge: light on its crest, shade where it falls away.
    k *= mix(vec3f(1.), lin(0xBCC4D3u), sm(.855, .94, r) * .9);
    k *= mix(vec3f(1.), lin(0xCDD3DFu), bump(r - .80, .04) * .45);
  } else {
    // Inside it is dark right under the lip.
    let inside = sm(.030, .012, inner(c)) * sm(RIM - .012, RIM - .04, c.y);
    k = mix(k, mix(lin(0x98A0B4u), lin(0xD3D8E1u), sm(RIM - .02, RIM - .13, c.y)) * mix(.8, 1.1, w), inside * .85);
    k = mix(k, lin(0xFDFCF9u), sm(RIM - .030, RIM - .004, c.y) * sm(.35, .9, h.nl.y) * .8);
    k = mix(k, k * lin(0xAEB8CCu), pow(h.edge, 3.) * .8);
  }
  k = mix(k, k * lin(0xA6AAB4u), m.small * select(sm(.3, .9, h.edge) * .7, .42, plate));
  k += glint * .22 * sm(.0, .5, length(c.xz - vec2f(.66, 0)) - .2) * sm(.9, .6, r);
  return k * mix(lin(0x949BB2u), vec3f(1.), h.ao);
}
// The rays of a pixel share most of their way. This goes it once, as a beam as
// wide as the pixel, and tells how far it is free.
fn free_way() -> f32 {
  let s = m.squash; let r = spot.r * max(sqrt(s), 1. / s);
  let q = vec2f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  var t = .6;
  for (var i = 0; i < 60; i++) {
    let h = map(o + d * t) * .85 - r;
    if (h < .002) { break; }
    t += h;
    if (t > 3.6) { break; }
  }
  return t;
}
fn solid(at: vec2f) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  if (spot.start < 0.) { spot.start = .6; if (m.grid > 1.) { spot.start = free_way(); } }
  var t = spot.start; var near = false;
  if (t > 3.6) { return vec4f(0); }
  for (var i = 0; i < 90; i++) {
    let h = map(o + d * t);
    if (h < .0005) { near = true; break; }
    t += h * .85;
    if (t > 3.6) { break; }
  }
  if (!near && t > 3.6) { return vec4f(0); }
  let p = o + d * t; let nl = slope(p); let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), open(p, nl), 1. - sat(n.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
// One wisp: a ribbon that swells in the middle and thins out at both ends.
fn wisp(p: vec2f, x: f32, y0: f32, y1: f32, turn: f32, w: f32) -> vec2f {
  let k = sat((p.y - y0) / (y1 - y0));
  let bend = (.030 + .065 * k) * (1. + .5 * m.warm) * sin(k * 5.6 + turn - m.phase) ;
  let half = w * pow(max(sin(k * 3.14159), 0.), .6);
  let d = (abs(p.x - x - bend) - half) * .85;
  return vec2f(sm(.036, -.042, d) * sm(0., .28, k) * sm(1., .72, k), sm(.0, -.05, d));
}
fn render(at: vec2f, px: f32) -> vec4f {
  let base = solid(at);
  let c = to_world(vec3f(-.06, RIM - .1, 0)).xy; let p = at - c;
  if (p.y < -.05 || abs(p.x) > .6) { return base; }
  let b = 1. + .5 * m.small;
  var s = wisp(p, 0., .0, .95, 0., .060 * b);
  if (m.small < .5) {
    let l = wisp(p, -.27, .04, .70, .5, .050); let r = wisp(p, .27, .04, .76, -.5, .050);
    s = vec2f(max(s.x, .72 * max(l.x, r.x)), max(s.y, max(l.y, r.y)));
  }
  let col = mix(hex(0xA5AFBCu), hex(0xE2E8EEu), s.y); let a = s.x * .78;
  return vec4f(col, 1.) * a + base * (1. - a);
}
