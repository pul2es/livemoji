//! name: Airplane
//! char: ✈️
//! kind: free
//! zoom: 1.11
//! turn: 0.32
//! poke: squash=-.4 hop=.7 flip=1.7

// A solid like those of `march`, with a marcher of its own: its trails lie behind it,
// half clear. Local space: x along the right wing, y to the nose, z upwards.
fn surge() -> f32 { let f = m.flip; return select(0., sm(.10, .42, f) * sm(1., .56, f), f < 1.); }
fn away() -> f32 { let f = m.flip; return select(0., .20 * sm(0., .16, f) * sm(1., .74, f), f < 1.); }
const LEAN = -.42;
const HEAD = -.785;
fn pose() -> mat3x3f {
  let f = select(0., sm(0., .22, m.flip) * sm(.80, .40, m.flip), m.flip < 1.);
  return rx(LEAN) * rz(HEAD) * rx(.26 * f) * ry(-.10 + .20 * m.warm * sin(m.time * 1.9));
}

const WIDE = .158;                // radius of the body
const REAR = -1.20;
fn body(p: vec3f) -> f32 {
  let nose = vec3f(p.x, p.y - .76, p.z);
  if (p.y > .76) { return ellipsoid(nose, vec3f(WIDE, .43, WIDE)) * .9; }
  // Aft it narrows, and its belly rises.
  let t = max(-.22 - p.y, 0.) / 1.; let w = WIDE - .128 * t * t * (1.35 - .35 * t);
  return max((length(vec2f(p.x, p.z - .090 * t * t)) - w) * .94, REAR - p.y);
}
// A thin sheet: outline, height, half thickness.
fn sheet(d: f32, z: f32, t: f32) -> f32 { return length(vec2f(max(d + t, 0.), z)) - t; }
fn wing(q: vec2f) -> f32 {
  let bold = .03 * m.small;
  let lead = (q.y - .42 + .580 * q.x) * .8650 - bold;
  return smax(smax(lead, wing_back(q) - bold, .03), q.x - 1.09 + .30 * (q.y + .26), .04);
}
// The trailing edge has a knee behind the engine.
fn wing_back(q: vec2f) -> f32 { return smin((-.012 - .335 * q.x - q.y) * .9482, (-.135 - .040 * q.x - q.y) * .9992, .04); }
fn wing_z(x: f32) -> f32 { return -.085 + .11 * x; }
fn tail(q: vec2f) -> f32 {
  let bold = .03 * m.small;
  return smax(smax((q.y + .80 + .66 * q.x) * .8346 - bold, (-1.075 - .30 * q.x - q.y) * .9578 - bold, .02), q.x - .410 + .2 * (q.y + 1.15), .026);
}
fn fin(q: vec2f) -> f32 {
  let bold = .02 * m.small;
  let d = smax(smax((q.x + .70 + .92 * (q.y - .10)) * .7359 - bold, (-1.095 - .30 * (q.y - .10) - q.x) * .9578 - bold, .02), q.y - .54, .028);
  return max(d, .055 - q.y);
}
const POD = vec3f(.405, .175, -.170);
fn pod(p: vec3f) -> f32 {
  let q = p - POD; let r = length(q.xz); let y = q.y;
  let w = .084 + .02 * m.small - .16 * y * y * sm(.0, -.2, y) * 2. - .10 * y * y;
  let d = vec2f(r - w, abs(y) - .165) + .016;
  let shell = length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - .016;
  return smax(shell, -max(r - .064, .10 - y), .010) * .9;
}
fn plug(p: vec3f) -> f32 { let q = p - POD; return max(length(q.xz) - .040 - .22 * (q.y + .165), abs(q.y + .16) - .10) * .9; }
fn map(at: vec3f) -> f32 {
  let p = vec3f(abs(at.x), at.yz);
  let chord = sat((.42 - .580 * p.x - p.y) / (.56 - .37 * p.x));
  let w = sheet(wing(p.xy), p.z - wing_z(p.x), mix(.034, .012, sat(p.x)) * (1. - .55 * chord * chord));
  let t = sheet(tail(p.xy), p.z - .075 - .10 * p.x, .014);
  let f = sheet(fin(p.yz), p.x, .014 + .008 * m.small);
  let sails = min(w, min(t, f)) * .92;
  return min(min(smin(body(p), sails, .035), pod(p)), plug(p));
}

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
fn shade(h: Hit) -> vec3f {
  let p = vec3f(abs(h.p.x), h.p.yz); let v = h.key;
  let bd = body(p); let pd = pod(p); let pl = plug(p);
  let wd = sheet(wing(p.xy), p.z - wing_z(p.x), .03); let td = sheet(tail(p.xy), p.z - .075 - .10 * p.x, .014); let fd = sheet(fin(p.yz), p.x, .014 + .008 * m.small);
  let sd = min(wd, min(td, fd));
  let top = lamp(h.r, normalize(vec3f(-.50, .55, .67)), vec2f(.9, .05), .24);
  // White lacquer over metal, deep and cool on the far side.
  var white = mix(lin(0x56627Eu), lin(0xAAB4C8u), sm(-.75, .02, v));
  white = mix(white, lin(0xE1E5ECu), sm(-.10, .50, v)); white = mix(white, lin(0xF7F9FBu), sm(.45, .92, v));
  white = mix(white, lin(0x8F9BB3u), pow(h.edge, 2.4) * .75) * (1. - .10 * m.small);
  if (min(pd, pl) < min(bd, sd)) {
    let q = p - POD; let r = length(q.xz);
    if (pl < pd) { return steel(h.key * .8 - .2) * .45; }
    if (q.y > -.1 && r < .068 && h.nl.y > -.5) { return mix(lin(0x101218u), lin(0x3C434Fu), sm(.08, .16, q.y)); }
    // A lip of bare metal in front, a dark one behind.
    var c = mix(white, vec3f(1), top * .8);
    c = mix(c, mix(steel(v), lin(0xB9C3D0u), .45), sm(.118, .124, q.y));
    c = mix(c, lin(0x5A6472u), sm(-.128, -.134, q.y));
    c *= 1. - .45 * bump(q.y - .118, .005) * (1. - m.small);
    // The wing above shades it.
    return c * mix(vec3f(.34, .37, .46), vec3f(1), h.ao) * mix(1., .55, sm(.04, -.05, wing(p.xy)));
  }
  if (sd < bd) {
    // Blue lacquer: sheets of one calm tone, clearer towards the tips.
    let out = select(p.x, (p.z - .1) * 2., fd < min(wd, td));
    var c = mix(lin(0x0A3F8Eu), lin(0x1878D2u), sm(-.55, .30, v)); c = mix(c, lin(0x2E9BEEu), sm(.20, .75, v)); c = mix(c, lin(0x6CC2FBu), sm(.80, 1., v) * .6);
    c *= mix(.80, 1.10, sm(.1, 1., out)); let on_fin = fd < min(wd, td);
    if (on_fin) { c = mix(c, lin(0x1C74CEu), .45); }
    let e = select(select(tail(p.xy), wing(p.xy), wd < td), fin(p.yz), fd < min(wd, td));
    // The leading edge is bare metal.
    if (wd < min(td, fd)) {
      let lead = (.42 - .580 * p.x - p.y) * .8650;
      c = mix(c, mix(steel(v), lin(0xD5DEE8u), .5), sm(.030, .024, lead) * (1. - .6 * m.small));
      // Flaps: a hinge along the trailing edge, and the gaps between them.
      let k = (1. - m.small) * sm(.3, .6, h.nl.z); let b = wing_back(p.xy) + .078 - .040 * p.x; let to = sm(.90, .89, p.x);
      c *= 1. - .42 * bump(b, .005) * k * to;
      c *= 1. - .42 * bump(min(abs(p.x - .895), min(abs(p.x - .455), abs(p.x - .690))), .005) * k * sm(0., .004, b);
      c = mix(c, lin(0x7CCBFDu), bump(b - .012, .006) * k * to * .30);
    }
    c = mix(c, lin(0x8FD2FFu), bump(e + .010, .006) * .35 * sm(.1, .6, h.n.y) * (1. - m.small));
    c *= mix(vec3f(.42, .46, .62), vec3f(1), 1. - exp(-max(bd, 0.) / .040));
    return c * mix(vec3f(.34, .40, .56), vec3f(1), h.ao);
  }
  var c = mix(white, vec3f(1), top * .85);
  let fine = 1. - m.small; let a = atan2(p.x, p.z);   // 0 on top, a quarter turn at the side
  // Cabin windows and doors.
  let cell = .062; let i = clamp(round((p.y - .16) / cell), -9., 9.); let g = vec2f(p.y - .16 - i * cell, (a - 1.18) * WIDE);
  let hole = box2(g, vec2f(.0125, .0185), .0115);
  c = mix(c, mix(lin(0x16233Du), lin(0x4C6E9Cu), sm(-.02, .02, g.y)), sm(.003, -.003, hole) * fine * sm(.12, .25, h.n.z));
  // The windscreen: panes in a bow around the nose.
  let s = p.y - 1.015 + .060 * a * a; let bow = box2(vec2f(a * .16, s), vec2f(.130, .031 + .02 * m.small), .016);
  let bars = min(abs(a), min(abs(a - .30), abs(a - .58)));
  let glass = max(bow, (.028 - bars) * .16 * mix(1., -1., m.small));
  c = mix(c, mix(lin(0x0B1426u), lin(0x4F7FB6u), sm(-.03, .04, s) * .8), sm(.005, -.005, glass));
  c *= mix(vec3f(.62, .66, .76), vec3f(1), 1. - exp(-max(sd, 0.) / .028));
  return c * mix(vec3f(.36, .39, .48), vec3f(1), h.ao);
}
// Two fine trails behind the engines, in the plane of the picture.
fn trails(at: vec2f, px: f32) -> vec4f {
  let k = surge(); if (k <= 0.) { return vec4f(0); }
  let q = vec2f(at.x, at.y / cos(LEAN) + .06); let w = turn2(q, -HEAD); let y = -w.y;
  let long = 1.25 * k; let t = (y + .02) / long; if (t <= 0. || t >= 1.) { return vec4f(0); }
  let wide = mix(.040, .014, t); let d = abs(abs(w.x) - POD.x) - wide;
  let al = sat(.5 - d / px) * sm(1., .45, t) * min(k * 1.6, 1.);
  return vec4f(mix(hex(0x9CBFE2u), hex(0xDCEAF8u), sm(-.002, -.026, d)), 1) * al;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let big = 1. - away(); let s = m.squash;
  let u = (at + vec2f(-.098, -.020) - vec2f(.13, .12) * surge() + vec2f(.035, .03) * sm(0., .1, m.flip) * sm(.3, .1, m.flip)) / big;
  let q = vec2f(u.x * sqrt(s), (u.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.6)); let d = to_local(vec3f(0, 0, -1)); let steps = 90 + min(i32(m.res), 0);
  let fine = clamp(px * .2, .0004, .002); var t = .4; var near = 1e3;
  for (var i = 0; i < steps; i++) {
    let h = map(o + d * t); near = h; if (h < fine || t > 3.) { break; }
    t += max(h * .92, .0015);
  }
  if (near > max(fine, .004) || t > 3.) { return trails(u, px / big); }
  let p = o + d * t;
  // Four looks around the point give the slope, five along it the open air above.
  var g = vec3f(0); var nl = vec3f(0); var ao = 0.; var k = 1.; let looks = 9 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { nl = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01; let h = map(p + select(nl * far, c * .0008, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * k; k *= .65; }
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(vec3f(-.40, .76, .51))), sat(1. - 3.2 * ao), 1. - sat(n.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
