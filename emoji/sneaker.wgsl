//! name: Sneaker
//! char: 👟
//! kind: free
//! zoom: 1.02
//! turn: 0.38
//! poke: squash=-1.0 hop=2.4 flip=1.5

// A solid like those of `march`, with a marcher of its own that compiles faster.
// The toe points to -x, the outer side to +z, the ground is y = 0.
const MID = vec3f(.06, .43, .0);
fn air_() -> f32 { return sm(.0, .10, m.flip) * sm(.46, .34, m.flip); }
fn landing() -> f32 { return exp(-sq((m.flip - .46) / .06)); }
// The toe goes up: a little when touched, in the air, and for two taps after landing.
fn toe_up() -> f32 {
  let f = m.flip; let taps = sm(.56, .60, f) * sm(.98, .92, f) * (.5 - .5 * cos((f - .56) * TAU * 4.76));
  return m.warm * (.085 - .055 * cos(m.time * 4.)) * sm(.55, 1., f) + .20 * air_() + .17 * taps;
}
fn pose() -> mat3x3f { return rz(.30 - toe_up()) * rx(.36) * ry(.46); }

fn plan(p: vec2f) -> f32 {
  let t = sat((p.x + .60) / 1.24); let c = vec2f(-.60 + 1.24 * t, -.030 * cos(p.x * 2.6));
  return length(p - c) - mix(.345, .270, t) + .045 * bump(p.x - .08, .28);
}
fn lift(x: f32) -> f32 { return .58 * sq(max(-x - .42, 0.)) + .25 * sq(max(x - .55, 0.)); }
fn rim(x: f32) -> f32 { return .165 + .085 * sm(-.5, .55, x) + .045 * sm(.55, .92, x) + .035 * sm(-.70, -.95, x); }
fn hole(p: vec3f) -> f32 {
  let x = p.x - clamp(p.x, .24, .62); return max(length(vec2f(x, p.z)) - .128 - .10 * (p.y - .6), .34 - p.y);
}
// The instep: along it, away from it, across.
fn instep(p: vec3f) -> vec3f {
  let q = p.xy - vec2f(-.50, .452); return vec3f(dot(q, vec2f(.888, .460)), dot(q, vec2f(-.460, .888)) + 1.05 * p.z * p.z, p.z);
}
const WIDE = .128;
const CELL = .116;
const KNOT = vec3f(.625, .085, 0.);
fn laces(i: vec3f) -> f32 {
  let n = clamp(floor(i.x / CELL), 0., 4.); let c = i.x - (n + .5) * CELL; let z = i.z / WIDE; let z2 = z * z;
  let len = length(vec2f(CELL, 2. * WIDE)); let a = vec2f(c * 2. * WIDE - i.z * CELL, c * 2. * WIDE + i.z * CELL) / len;
  let up = vec2f(.036, .019) - (.046 - .022 * sm(4.25 * CELL, 4.9 * CELL, i.x)) * z2 * z2; let odd = fract(n * .5) > .25;
  let w = abs(a) - .0205 - .010 * m.small + .005; let h = abs(i.y - select(up, up.yx, odd)) - .009 + .005; let e = abs(i.z) - WIDE - .012;
  let q0 = max(vec3f(w.x, h.x, e), vec3f(0.)); let q1 = max(vec3f(w.y, h.y, e), vec3f(0.));
  var d = min(length(q0), length(q1)) - .005;
  // The bow: a knot, two loops that hang to the sides, two ends.
  let b = vec3f(i.x, i.y, abs(i.z)) - KNOT; let fly = air_() * 1.0 + .25 * m.warm * sin(m.time * 5.);
  d = min(d, ellipsoid(b, vec3f(.040, .030, .036)));
  let g = -.42 + fly; let out = b.z * cos(g) + b.y * sin(g); let off = b.y * cos(g) - b.z * sin(g) + .9 * out * out;
  let o = vec2f(out - .125, b.x + .42 * out); let ring = ellipse(o, vec2f(.120, .034 + .16 * clamp(out, 0., .24)));
  d = min(d, length(max(vec2f(abs(ring) - .006, abs(off) - .019), vec2f(0.))) - .006);
  let end = vec2f(b.x + .55 * out + .010, off - .015); let l = max(abs(out - .10) - .10, 0.);
  return min(d, length(vec3f(max(abs(end.x) - .014, 0.), max(abs(end.y) - .004, 0.), l)) - .006);
}
// Sole, upper, laces, tongue.
fn parts(at: vec3f) -> vec4f {
  var p = at + MID; let x = p.x;
  p.y -= lift(x) * sm(.6, .2, p.y); p.y += .055 * landing() * sm(.02, .24, p.y);
  let y = p.y; let pl = plan(p.xz); let r = rim(x);
  // Foam: widest at the ground, with two carved lines.
  let line1 = y - r * mix(.40, .78, sm(-.6, .8, x)); let line2 = y - r * mix(.62, .36, sm(-.2, .9, x));
  let wall = pl - .012 - .016 * sm(-.9, -.6, x) - .11 * (r - y) - .020 * landing() + .012 * exp(-sq(line1 / .012)) * sm(-.95, -.6, x) + .012 * exp(-sq(line2 / .012)) * sm(-.3, .2, x);
  let w = vec2f(wall, abs(y - r * .5) - r * .5) + .036;
  var sole = length(max(w, vec2f(0.))) + min(max(w.x, w.y), 0.) - .036;
  // Tread.
  let c = (fract(x / .118 + .5) - .5) * .118; sole = smax(sole, -max(abs(c) - .013 - .1 * (.03 - y), y - .034), .008);
  // Upper: walls that lean in, and a roof that follows the instep and the collar.
  let lean = .014 + .09 * max(y - .2, 0.) + .10 * sq(max(y - .2, 0.)) - .045 * sm(.60, .84, y) * sm(.5, .85, x);
  let i = instep(p); let collar = (y - .665 - .80 * sq(x - .44)) * .85;
  let k = mix(.20, .07, sm(-.15, .30, x));
  var up = smax(pl + lean, max(smin(i.y, (y - .405 - .10 * (x + .75)) * .95 + .5 * p.z * p.z, .10), collar), k);
  let throat = max(abs(i.z) - .088 - .02 * i.x, max(-i.x - .02, i.x - .80));
  up += .018 * sm(.008, -.008, throat) * sm(-.10, -.03, i.y);
  up -= .022 * bump(collar + .065, .050) * sm(.20, .46, x);
  up = max(smax(up, -hole(p), .075), .08 - y);
  // Tongue.
  let q = p - vec3f(.105, .770, 0.); let a = dot(q.xy, vec2f(.57, .82)); let o = dot(q.xy, vec2f(-.82, .57)) + 1.6 * p.z * p.z;
  let tq = max(vec3f(abs(a) - .124 + 3.6 * p.z * p.z, abs(o) - .008, abs(p.z) - .098), vec3f(0.));
  return vec4f(sole, up, laces(i), length(tq) - .018);
}
// Kept from the last look, for the colours.
var<private> got: vec4f;
fn map(p: vec3f) -> f32 { let v = parts(p); got = v; return min(min(v.x, v.y), min(v.z, v.w)); }

fn coral(v: f32) -> vec3f {
  var c = mix(lin(0x4E0B14u), lin(0x9C1A22u), sm(.0, .30, v)); c = mix(c, lin(0xDC3530u), sm(.22, .54, v));
  c = mix(c, lin(0xF65A46u), sm(.48, .80, v)); return mix(c, lin(0xFF9A80u), sm(.76, 1.06, v));
}
fn wine(v: f32) -> vec3f {
  var c = mix(lin(0x2C0710u), lin(0x6A1220u), sm(.0, .34, v)); c = mix(c, lin(0x9E1D2Cu), sm(.28, .66, v)); return mix(c, lin(0xCC3C44u), sm(.70, 1.08, v));
}
fn foam(v: f32) -> vec3f {
  var c = mix(lin(0x5E6370u), lin(0xA3A7B1u), sm(.0, .34, v)); c = mix(c, lin(0xDADCE0u), sm(.26, .60, v)); return mix(c, lin(0xFBFAF7u), sm(.54, .92, v));
}
fn coal(v: f32) -> vec3f { return mix(mix(lin(0x101217u), lin(0x2B2E36u), sm(.0, .5, v)), lin(0x6C717Cu), sm(.45, 1.05, v)); }

struct Hit { p: vec3f, n: vec3f, ao: f32, edge: f32 }
fn shade(h: Hit) -> vec3f {
  let v = got; let near = min(min(v.x, v.y), min(v.z, v.w)); var p = h.p + MID;
  p.y -= lift(p.x) * sm(.6, .2, p.y); let x = p.x; let y = p.y;
  let fine = (1. - m.small) * sm(.016, .008, m.zoom * 2. / m.res);
  let key = dot(h.n, normalize(vec3f(-.36, .76, .54)));
  var t = .42 + .46 * key; let dark = 1. - h.ao;
  if (near == v.z) {
    let c = foam(t + .07 - .12 * pow(h.edge, 2.)); return c * mix(vec3f(.42, .36, .42), vec3f(1), h.ao);
  }
  if (near == v.x) {
    var c = foam(t + .10 - .25 * pow(h.edge, 3.));
    c = mix(c, coal(t), sm(.052, .046, y + .010 * sin(x * 9.)));
    return c * mix(vec3f(.40, .38, .44), vec3f(1), h.ao);
  }
  if (near == v.w) { return mix(coral(t - .06), wine(t + .1), sm(.090, .096, abs(p.z) + .4 * max(p.y - .84, 0.)))  * mix(vec3f(.35, .2, .25), vec3f(1), h.ao); }
  let i = instep(p); let in_ = hole(p);
  t -= .20 * pow(h.edge, 3.);
  // Panels: the toe guard, the heel counter, the stay of the eyelets with its saddle.
  let side = y - .165 - .085 * sm(-.5, .55, x);
  let toe = side - .115 - .30 * max(-x - .62, 0.) + .9 * max(x + .66, 0.);
  let heel = .56 - x + .55 * sq(y - .30) + .35 * max(y - .50, 0.);
  let stay = max(smax(-i.y - .048 - .125 * sm(.06, .55, i.x), -i.x - .058, .12), max(.088 + .02 * i.x - abs(i.z), i.x - .78));
  let saddle = abs(x - .06 + .42 * (y - .45)) - .070 - .20 * max(.45 - y, 0.);
  let panel = min(min(toe, heel), smin(stay, max(saddle, y - .62), .16));
  // Knitted mesh: small open stitches in staggered rows.
  let uv = vec2f(x + .25 * y, y - abs(p.z) * .9) / vec2f(.030, .024); let row = floor(uv.y); let cell = vec2f(fract(uv.x + .5 * (row - 2. * floor(row * .5))), fract(uv.y)) - .5;
  let dot_ = sm(.34, .16, length(cell * vec2f(1., 1.15)));
  var c = coral(t - .26 * dot_ * fine + .03 * fine);
  let edge = panel; 
  c *= 1. - .38 * exp(-max(edge, 0.) / .010) * fine;
  var w = wine(t * 1.15 + .04 + .16 * exp(edge / .007) * fine);
  let way = select(select(select(y, i.x, stay < saddle + .02), i.z, i.x < -.03), select(y, x, toe < heel), min(toe, heel) < panel + .0001);
  let seam = abs(edge + .022); w = mix(w, wine(t + .42), sm(.0045, .002, seam) * sm(.30, .22, abs(fract(way / .030) - .5)) * fine);
  c = mix(c, w, sm(.003, -.003, edge));
  // Eyelets.
  let n = clamp(round(i.x / CELL), 0., 4.); let e = length(vec2f(i.x - n * CELL, abs(i.z) - WIDE + .008));
  c = mix(c, coal(.22), sm(.026, .022, e) * step(-.05, i.y)); 
  // Lining.
  c = mix(c, coal(t - .05), sm(.005, .0, in_ - mix(.028, .047, sm(.20, .42, x))));
  return c * mix(vec3f(.36, .22, .28), vec3f(1), h.ao);
}

var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, .8); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  if (beam) { t = .8; }
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let steps = 110 + none; var crawl = 0.; let fine = clamp(px * .2, .0004, .002);
  for (var i = 0; i < steps; i++) {
    if (t > 3.2) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * .80;
    if (beam) {
      if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; }
      continue;
    }
    near = h; if (h < fine) { t += min(h, 0.); break; }
    t += max(h, min(.0010 + .0002 * crawl, .004)); crawl += 1.;
  }
  if (near > fine) { return vec4f(0); }
  let p = o + d * t;
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let known = abs(t - air.y) < .015; let looks = select(10, 6, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = select(.0096 * f32((i - 3) * (i - 3)) + .01, 0., i == looks - 1);
    let h = map(p + select(n * far, c * .0008, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, w, air.x, 1. - sat(w.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
