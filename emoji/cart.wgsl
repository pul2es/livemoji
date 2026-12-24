//! name: Shopping cart
//! char: 🛒
//! kind: free
//! zoom: 1.04
//! turn: 0.26
//! idle: 2.6
//! poke: squash=-.5 flip=1.9

// Every wire is a bar in space, thrown flat onto the picture: so the lattice stays
// even and crisp at any size. Drawn from the far side to the near one.
const KEY = vec3f(-.40, .76, .51);
const REAR = -.47;       // the wheels
const FRONT = .60;
const AXLE = -.790;
const WHEEL = .116;

fn pose() -> mat3x3f { return rx(.20 - .35 * max(m.look.y, 0.)) * ry(-.50); }

// The dash: how far it has driven, how high the front stands, how far it draws back.
fn away() -> f32 { let f = m.flip; return sm(.0, .10, f) * sm(1., .80, f); }
fn drive() -> f32 { let f = m.flip; return -.05 * sm(.0, .12, f) * sm(.34, .14, f) + .22 * sm(.13, .42, f) * sm(.98, .62, f); }
fn rear_up() -> f32 { let f = m.flip; return .44 * sm(.14, .32, f) * sm(.66, .42, f) - .022 * bump(f - .69, .03) + .02 * bump(f - .10, .04); }

// Places of the picture: p.x forward, p.y up, p.z towards the near side.
var<private> O: vec2f; var<private> X: vec2f; var<private> Y: vec2f; var<private> Z: vec2f;
fn on(p: vec3f) -> vec2f { return O + X * p.x + Y * p.y + Z * p.z; }
fn set_up() {
  let k = 1. - .20 * away(); let a = rear_up(); let c = cos(a); let s = sin(a); let e = vec2f(REAR, AXLE - WHEEL);
  let x = to_world(vec3f(c, s, 0)) * k; let y = to_world(vec3f(-s, c, 0)) * k; let z = to_world(vec3f(0, 0, 1)) * k;
  X = x.xy; Y = y.xy; Z = z.xy;
  let foot = to_world(vec3f(e * mix(k, 1., .55) + vec2f(drive() + .085 * away(), -.02 * away()), 0)).xy;
  O = foot - X * e.x - Y * e.y + vec2f(.015 * m.warm * sin(m.time * 1.7), .004 * m.warm * sin(m.time * 19.));
}

var<private> at_: vec2f; var<private> px_: f32; var<private> acc: vec4f;
fn lay(c: vec3f, a: f32) { acc = mix(acc, vec4f(c, 1.), vec4f(a)); }
// Light on a round bar: s runs across it from -1 to 1, along n on the picture.
fn round_(s: f32, n: vec2f) -> f32 { let t = clamp(s, -1., 1.); return dot(vec3f(n * t, sqrt(1. - t * t)), normalize(KEY)); }
// Across a bar from a to b: signed distance from its middle line, and its normal.
fn across(a: vec2f, b: vec2f) -> vec4f {
  let d = b - a; let h = at_ - a; let q = h - d * sat(dot(h, d) / dot(d, d)); let n = normalize(vec2f(-d.y, d.x)); let l = length(q);
  return vec4f(select(-l, l, dot(q, n) > 0.), n, dot(h, d) / dot(d, d));
}
// Chrome: a dark foot, a grey middle, one thin light near the top.
fn wire(u: f32, dim: f32) -> vec3f {
  var c = mix(lin(0x24262Bu), lin(0x5B606Au), sm(-.80, -.05, u)); c = mix(c, lin(0x9BA2ADu), sm(-.10, .48, u));
  c = mix(c, lin(0xD3D9E1u), sm(.40, .70, u)); c = mix(c, lin(0xFFFFFFu), bump(u - .82, .11));
  return mix(c, mix(lin(0x33373Eu), lin(0x7F8691u), sm(-.6, .9, u)), dim);
}
fn wheel(c: vec3f, dim: f32) {
  let fat = .034; let inv = 1. / (X.x * Y.y - X.y * Y.x); let big = WHEEL * (1. + .16 * m.small);
  let h = at_ - on(c + vec3f(0, 0, fat)); let q = vec2f(h.x * Y.y - h.y * Y.x, X.x * h.y - X.y * h.x) * inv;
  let g = -2. * fat * Z; let v = vec2f(g.x * Y.y - g.y * Y.x, X.x * g.y - X.y * g.x) * inv;
  let e = px_ * 1.1; let r = length(q); let k = sat(.5 - (seg(q, vec2f(0), v) - big) / e); if (length(at_ - on(c)) > .4) { return; }
  // The tread, then the near flank of the tyre with its sheen, then the hub.
  let up = dot(q / max(r, 1e-3), vec2f(-.45, .89)); let hub = big * .57;
  var f = mix(lin(0x17171Au), lin(0x36383Cu), sm(-.6, 1., up));
  f = mix(f, lin(0x8A8E94u), sm(.20, 1., up) * bump(r - big * .91, big * .055) * .75);
  f = mix(f, lin(0x08080Au), bump(r - big * .66, big * .06));
  var t = mix(mix(lin(0x0E0E10u), lin(0x4A4D53u), sm(.1, 1., up) * .8), f, sat(.5 - (r - big) / e));
  // Five holes show how it rolls.
  var s = mix(lin(0x74787Fu), lin(0xDFE3E8u), sm(-.9, .8, dot(q / hub, vec2f(-.45, .89))));
  let a = atan2(q.y, q.x) + m.phase + drive() / WHEEL; let w = TAU / 5.; let b = (fract(a / w) - .5) * w;
  s = mix(s, lin(0x33353Bu), sat(.5 - (length(r * vec2f(cos(b), sin(b)) - vec2f(hub * .62, 0)) - hub * .17) / e) * (1. - m.small));
  s = mix(s, lin(0x4A4D54u), sm(.78, 1., r / hub) * .7);
  t = mix(t, s, sat(.5 - (r - hub) / e));
  lay(mix(t, t * .5, dim), k);
  // The plate of the fork, with the bolt of the axle.
  let A = on(c + vec3f(0, .190, .012)); let B = on(c + vec3f(0, 0, .046)); let d = B - A; let o = at_ - A; let l = sat(dot(o, d) / dot(d, d));
  let wide = mix(.036, .023, l); let u = length(o - d * l); let kk = sat(.5 + (wide - u) / px_);
  if (kk > 0.) {
    var p = mix(lin(0xDDE2E8u), lin(0x7E848Eu), sm(-.6, .9, dot(o - d * l, vec2f(.9, -.4)) / wide)); p = mix(p, lin(0x3A3E45u), sm(.62, 1., u / wide) * .75);
    p = mix(p, mix(lin(0x4A4E56u), lin(0xF2F4F6u), sm(.003, -.006, length(at_ - B + vec2f(.003, -.003)) - .006)), sat(.5 - (length(at_ - B) - .0125) / px_));
    p *= mix(.38, 1., sm(.12, .42, l));
    lay(mix(p, p * .5, dim), kk);
  }
}

// The joints of the cart; numbers above 9 are their twins on the far side.
//   0 1 rim, rear and front   2 3 foot of the basket, rear and front   4 5 chassis, rear and front
//   6 push bar   7 8 the strut
fn place(i: u32) -> vec2f {
  let k = i % 10u;
  let p = array<vec3f, 9>(vec3f(-.560, .455, .345), vec3f(.880, .330, .250), vec3f(-.400, -.215, .290), vec3f(.745, -.120, .205),
    vec3f(REAR, AXLE + .185, .295), vec3f(FRONT, AXLE + .185, .215), vec3f(-.80, .70, .345), vec3f(.060, AXLE + .185, .255), vec3f(.235, -.164, .244))[k];
  return on(p * vec3f(1., 1., select(1., -1., i > 9u)));
}
// Worked out once for all samples of a pixel, with the rows that come near it.
var<private> joints: array<vec2f, 19>;
var<private> close: vec2u;
// Rows of bars from a-b to d-c, in the order they are drawn: a, b, c, d; how many
// (1: a single bar from a to d); how thick (0 wire, 1 rim, 2 tube); how far away.
struct Row { q: vec4u, n: u32, r: u32, dim: f32 }
const ROWS = array<Row, 33>(
  Row(vec4u(14, 14, 15, 15), 1, 2, 1.), Row(vec4u(12, 12, 14, 14), 1, 2, 1.), Row(vec4u(10, 10, 16, 16), 1, 2, .8), Row(vec4u(18, 18, 17, 17), 1, 2, 1.),
  Row(vec4u(10, 12, 13, 11), 5, 0, 1.), Row(vec4u(10, 11, 13, 12), 10, 0, 1.),
  Row(vec4u(12, 2, 3, 13), 5, 0, 1.), Row(vec4u(12, 13, 3, 2), 10, 0, 1.),
  Row(vec4u(10, 12, 2, 0), 5, 0, .9), Row(vec4u(10, 0, 2, 12), 5, 0, .9),
  Row(vec4u(12, 12, 13, 13), 1, 1, 1.), Row(vec4u(2, 2, 12, 12), 1, 1, .9), Row(vec4u(10, 10, 12, 12), 1, 1, .9),
  Row(vec4u(10, 10, 0, 0), 1, 1, .6), Row(vec4u(11, 11, 10, 10), 1, 1, .6), Row(vec4u(3, 3, 13, 13), 1, 1, .5), Row(vec4u(11, 11, 13, 13), 1, 1, .5),
  Row(vec4u(11, 13, 3, 1), 5, 0, .35), Row(vec4u(11, 1, 3, 13), 5, 0, .35),
  Row(vec4u(14, 14, 4, 4), 1, 2, .7), Row(vec4u(15, 15, 5, 5), 1, 2, .5), Row(vec4u(8, 8, 7, 7), 1, 2, .1), Row(vec4u(2, 2, 4, 4), 1, 2, 0.), Row(vec4u(4, 4, 5, 5), 1, 2, 0.),
  Row(vec4u(0, 2, 3, 1), 5, 0, 0.), Row(vec4u(0, 1, 3, 2), 10, 0, 0.),
  Row(vec4u(2, 2, 3, 3), 1, 1, 0.), Row(vec4u(1, 1, 3, 3), 1, 1, 0.), Row(vec4u(11, 11, 1, 1), 1, 1, 0.), Row(vec4u(0, 0, 1, 1), 1, 1, 0.), 
  Row(vec4u(0, 0, 2, 2), 1, 2, 0.), Row(vec4u(6, 6, 0, 0), 1, 2, 0.), Row(vec4u(16, 16, 6, 6), 1, 2, 0.));

fn render(at: vec2f, px: f32) -> vec4f {
  let first = spot.start < 0.; let none = min(i32(m.res), 0);
  if (first) { spot.start = 1.; close = vec2u(0u); set_up(); for (var i = 0; i < 19 + none; i++) { joints[i] = place(u32(i)); } }
  let reach = spot.r * 2.5 * max(sqrt(m.squash), 1. / m.squash);
  at_ = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.); px_ = px; acc = vec4f(0);
  let tiny = m.small > .5;
  let thick = select(vec3f(.0115, .0195, .0245), vec3f(.028, .050, .050), tiny);
  if (tiny) {
    // In text the wires alone are too faint: a grey veil holds the basket together.
    let a = vec4f(joints[0], joints[1]); let b = vec4f(joints[3], joints[2]); var d = -9.;
    let xs = array<vec4f, 4>(a, vec4f(a.zw, b.xy), b, vec4f(b.zw, a.xy));
    for (var i = 0; i < 4 + none; i++) { let e = xs[i].zw - xs[i].xy; d = max(d, dot(at_ - xs[i].xy, vec2f(-e.y, e.x)) / length(e)); }
    lay(lin(0x6A717Cu), sat(.5 - d / px) * .42);
  }
  var w = 0;
  for (var i = 0; i < 33 + none; i++) {
    // Wheels: the far pair first of all, the near pair before the chassis on its side.
    for (; w < select(2, 4, i > 22) + none; w++) {
      let z = select(-1., 1., w > 1); wheel(select(vec3f(REAR, AXLE, .295 * z), vec3f(FRONT, AXLE, .215 * z), (w & 1) == 1), .5 - .5 * z);
    }
    let bit = 1u << (u32(i) & 31u);
    if (!first && (select(close.x, close.y, i > 31) & bit) == 0u) { continue; }
    let o = ROWS[i]; let A = joints[o.q.x]; let B = joints[o.q.y]; let C = joints[o.q.z]; let D = joints[o.q.w];
    var n = i32(o.n); if (tiny && n > 1) { n = select(select(2, 4, n > 5), 0, i < 17); }
    let r = thick[o.r]; var best = vec4f(9.);
    for (var j = min(1, n - 1); j < n; j++) { let k = f32(j) / f32(n); let v = across(mix(A, B, k), mix(D, C, k)); if (abs(v.x) < abs(best.x)) { best = v; } }
    if (first && abs(best.x) < r + px + reach) { if (i > 31) { close.y |= bit; } else { close.x |= bit; } }
    let k = sat(.5 + (r - abs(best.x)) / px);
    if (k > 0.) {
      // A short shade where a wire comes out from under the rim, and a tube from the basket.
      let e = select(.05, .09, o.r == 2u); let s = select(mix(.42, 1., sm(e * .2, e * 1.6, best.w)), 1., o.r == 1u || i > 30 || i == 23);
      lay(wire(round_(best.x / r, best.yz), o.dim) * s * select(1., .86, tiny), k);
    }
  }
  // The grip, with a black cap at each end.
  let a = joints[16]; let d = joints[6] - a; let g = across(a + d * .01, a + d * .99); let f = .041 + .024 * m.small; let k = sat(.5 + (f - abs(g.x)) / px);
  if (k > 0.) {
    let u = round_(g.x / f, g.yz);
    var c = mix(lin(0x6E0C1Cu), lin(0xCF2436u), sm(-.6, .40, u)); c = mix(c, lin(0xEE4A48u), sm(.35, .80, u)); c = mix(c, lin(0xFFA99Fu), bump(u - .86, .08) * .8);
    c = mix(c, mix(lin(0x101012u), lin(0x5C5F66u), sm(.0, .9, u)), sat(.5 - (.5 - abs(g.w - .5) - .055) * length(d) / px) * (1. - m.small));
    lay(c, k);
  }
  return vec4f(pow(max(acc.rgb, vec3f(0)) / max(acc.a, 1e-4), vec3f(1. / 2.2)) * acc.a, acc.a);
}
