//! name: Couch and lamp
//! char: 🛋️
//! kind: free
//! zoom: 1.05
//! turn: 0.34
//! poke: squash=-.9 act=14 flip=1.9

const KEY = vec3f(-.40, .76, .51);
const MID = -.145;     // the middle of the sofa
const POLE = vec3f(.835, -.915, -.10);
const BOW = vec2f(.70, .80);        // half axes of the arc
const TOP = vec2f(.135, .130);      // its middle
const SHADE = vec3f(.135, .660, -.10);
fn pose() -> mat3x3f { return rx(.20) * ry(.17); }

fn light() -> f32 {
  let f = m.flip; let on = sm(.10, .06, f) + sm(.52, .58, f) * (1. - .55 * bump(f - .64, .02));
  return on * (.80 + .20 * m.warm);
}
fn sink() -> f32 { return clamp(m.act, -.30, .8); }

fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }

// The front of an arm: a slim side that rolls over into a round top.
fn arm2(q: vec2f) -> f32 {
  return smin(box2(q - vec2f(.655, -.520), vec2f(.080, .250), .012), length(q - vec2f(.668, -.255)) - .120, .07);
}
fn seat_at(q: vec3f) -> vec3f {
  let k = sink(); let h = 1. - .50 * k;
  return vec3f((q.x - .2855) / (1. + .02 * k), (q.y + .595) / h - .088, q.z - .045);
}
fn back_at(q: vec3f) -> vec3f {
  let k = sink(); let a = turn2(vec2f(q.y + .10, q.z + .215), -.13);
  return vec3f(q.x - .2855, (a.x + .30) / (1. - .24 * k) - .30, a.y);
}
// Buttons sit where the folds cross.
const STEP2 = vec2f(.102, .148);
fn lattice(b: vec2f) -> vec2f { let q = b / STEP2; return vec2f(q.x + q.y, q.x - q.y) * .5; }
fn cushions(q: vec3f) -> vec2f {
  let s = seat_at(q);
  // Stuffed: fuller in the middle than along the seams.
  let full = (1. - sq(s.x / .27)) * (1. - sq(s.z / .36));
  let seat = box3(s - vec3f(0, .010 * full, 0), vec3f(.2795, .088 + .014 * full, .345 + .016 * (1. - sq(s.y / .09))), .045);
  let b = back_at(q); let l = lattice(b.xy);
  let f = abs(sin(l * 3.14159)); let e = sm(.30, .17, abs(b.y)) ;
  let puff = mix(.026, .034 * sqrt(f.x * f.y) - .004, e) * (1. - .7 * m.small);
  let back = box3(b + vec3f(0, .050, 0), vec3f(.2795, .350, .085 + puff), .045);
  return vec2f(seat, back) * .85;
}
fn button(q: vec3f) -> f32 {
  let b = back_at(q); let i = round(lattice(b.xy)); let c = vec2f(i.x + i.y, i.x - i.y) * STEP2;
  let far = max(abs(c.x) - .21, abs(c.y) - .15);
  return select(ellipsoid(b - vec3f(c, .084), vec3f(.0215, .0215, .014)), length(b) + .1, far > 0.);
}
fn frame(q: vec3f) -> vec2f {
  let a = arm2(q.xy); let z = abs(q.z - .010) - .365;
  let arm = slab(a, z, .022);
  let rail = box3(q - vec3f(0, -.685, .010), vec3f(.62, .082, .345), .018);
  let back = box3(q - vec3f(0, -.37, -.300), vec3f(.592, .43, .055), .03);
  // Piping: a cord along the seams of the arm and of the seat.
  let s = seat_at(q); let e = box2(s.xz, vec2f(.2795, .358), .045);
  let cord = min(length(vec2f(a + .004, q.z - .372)) - .0105, length(vec2f(e - .002, abs(s.y) - .070)) - .0095);
  return vec2f(min(arm, min(rail, back)), cord);
}
fn foot(q: vec3f) -> f32 {
  let y = q.y + .85; let o = vec2f(q.x - .610 + .16 * y, abs(q.z - .010) - .280 + .10 * y);
  return max(length(o) - .029 - .16 * y, abs(y) - .080) * .95;
}
// Brass: a foot on the floor, a bent tube, a short stem down to the shade.
fn metal(p: vec3f) -> f32 {
  let w = .0125 + .013 * m.small;
  let b = p - POLE; let r = length(b.xz);
  var d = slab(r - .115, abs(b.y) - .012, .008);
  d = smin(d, slab(r - .026, abs(b.y - .03) - .03, .01), .02);
  let q = p.xy - TOP; let z = p.z - POLE.z;
  let k = length(q / BOW); let g = length(q / (BOW * BOW));
  let arc_ = select(1., k * (k - 1.) / max(g, 1e-3), q.x > 0. && q.y > 0.);
  let ends = min(length(vec2f(q.x - BOW.x, max(max(q.y, -.13 - p.y - .77), 0.))), length(vec2f(q.x, q.y - clamp(q.y, .60, BOW.y))));
  d = min(d, length(vec2f(min(abs(arc_), ends), z)) - w);
  // A knob where the shade hangs.
  return min(d, length(p - vec3f(TOP.x, TOP.y + BOW.y, POLE.z)) - w - .012);
}
fn shade_d(p: vec3f) -> f32 {
  let q = p - SHADE; let r = length(q.xz) - .185 - .035 * m.small + .115 * q.y;
  return slab(abs(r) - .005, abs(q.y) - .155 - .03 * m.small, .004) * .98;
}
struct Parts { a: vec4f, b: vec4f }
fn parts(p: vec3f) -> Parts {
  let q = vec3f(abs(p.x - MID), p.yz); let c = cushions(q); let f = frame(q);
  return Parts(vec4f(f, c), vec4f(button(q), foot(q), metal(p), shade_d(p)));
}
fn near(t: Parts) -> f32 { let c = min(t.a, t.b); return min(min(c.x, c.y), min(c.z, c.w)); }

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32, t: Parts }

// Threads crossing, each a little lighter or darker than the next.
fn weave(u: vec2f) -> f32 {
  let q = u * 95.; let i = floor(q); let over_ = fract((i.x + i.y) * .5) > .25;
  return mix(noise(vec2f(q.x * .25, i.y * 3.1)), noise(vec2f(i.x * 3.7, q.y * .25)), select(0., 1., over_)) - .5 + select(-.12, .12, over_);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = vec3f(abs(p.x - MID), p.yz); let t = h.t; let lit = light();
  let far = near(t) + .0004;
  if (t.b.w < far) {
    let s = p - SHADE; let v = s.y / .155;
    // Linen with a bulb behind it: palest at the height of the bulb, amber at the edge.
    let glow = exp(-sq(v + .05) * .9) * (1. - .75 * pow(h.edge, 1.6));
    var on = mix(lin(0xE2963Eu), lin(0xFAD283u), sm(.05, .45, glow)); on = mix(on, lin(0xFFF0C4u), sm(.40, .82, glow)); on = mix(on, lin(0xFFFCEFu), sm(.75, 1., glow));
    on = mix(on, lin(0xFFC04Au), .55 * m.small);
    var off = mix(lin(0x9C8C78u), lin(0xE9DECBu), sm(-.5, .7, h.key));
    let inside = dot(s.xz, h.nl.xz) < 0.;
    if (inside) { on = mix(lin(0xFFD98Au), lin(0xFFFBE6u), sm(.9, -.4, v)); off *= .55; }
    let slub = (noise(vec2f(atan2(s.x, s.z) * 60., s.y * 9.)) + noise(vec2f(atan2(s.x, s.z) * 9., s.y * 190.)) - 1.) * (1. - m.small);
    let hem = sm(.012, .008, abs(abs(s.y) - .143));
    return mix(off, on, min(lit * 1.15, 1.)) * (1. + .09 * slub) * mix(vec3f(1), vec3f(.86, .72, .52), hem * .8);
  }
  if (t.b.z < far) {
    let y = h.r.y - .3 * h.r.x;
    var v = mix(.14, .50, sm(-.9, -.1, y)); v = mix(v, .20, bump(y, .14) * .7); v = mix(v, .82, sm(.10, .5, y));
    v += .35 * lamp(h.r, normalize(vec3f(-.75, .25, .60)), vec2f(.15, 1.6), .22);
    return gold(clamp(v, .05, .97)) * mix(vec3f(.42, .32, .20), vec3f(1), h.ao);
  }
  if (t.b.y < far) {
    let g = noise(vec2f(q.x * 70., p.y * 9.)) - .5;
    var c = mix(lin(0x3C2014u), lin(0x835034u), sm(-.5, .5, h.key)); c = mix(c, lin(0xB98460u), sm(.4, .95, h.key));
    return c * (1. + .25 * g) * mix(.38, 1., sm(-.765, -.84, p.y));
  }
  // Blue cloth: matt, three blues, a soft nap where it turns away.
  let w = h.key + .10 * p.y;
  var c = mix(lin(0x25447Cu), lin(0x4276BAu), sm(-.45, .22, w)); c = mix(c, lin(0x699FDCu), sm(.12, .62, w)); c = mix(c, lin(0x9DC6F0u), sm(.55, 1.05, w));
  let n = abs(h.nl); var u = p.xy; if (n.y > max(n.x, n.z)) { u = p.xz; } else if (n.x > n.z) { u = p.zy; }
  // The yarn is a mix of blues, spun unevenly.
  let mix_ = noise(vec2f(u.x * 14., u.y * 90.)) + noise(vec2f(u.x * 90. + 7., u.y * 14.)) - 1.;
  c *= vec3f(1) + (vec3f(.24, .19, .13) * weave(u) + vec3f(.16, .12, .06) * mix_) * (1. - m.small);
  c *= mix(.74, 1., sm(-.80, -.45, p.y));
  c += lin(0x5B8FD0u) * pow(h.edge, 3.) * .22 * h.ao;
  if (t.a.y < far) { c = mix(c, lin(0x2C5A9Eu), .25); }
  if (t.b.x < far) { c = mix(c, lin(0x2A5596u), .45); }
  // The lamp warms what lies below it.
  let l = SHADE - vec3f(0, .1, 0) - p; let d = length(l);
  c += lin(0xFFC670u) * c * 2.2 * max(dot(h.nl, l / d), 0.) * exp(-d * d / .40) * lit;
  return c * mix(vec3f(.24, .25, .36), vec3f(1), h.ao);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let none = min(i32(m.res) - 1, 0);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false; var last = 1.;
  for (var i = 0; i < 130 + none; i++) {
    if (t > 3.4) { break; }
    let h = near(parts(select(o, o0, beam) + d * t)) * .95 - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0006) { hit = true; break; }
    t += h; last = h;
  }
  // Out of steps in a narrow groove is a hit all the same.
  hit = hit || (!beam && last < .003);
  if (beam) { spot.start = 9.; }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = Parts();
  for (var i = 0; i < 10 + none; i++) {
    let j = f32(i - 3); let far = .0096 * j * j + .01;
    let c = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0010;
    own = parts(p + select(select(nl * far, c, i < 4), vec3f(0), i == 9)); let v = near(own);
    if (i < 4) { g += c * v; if (i == 3) { nl = normalize(g); } }
    else if (i < 9) { shut += max(far - v, 0.) * k; k *= .65; }
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z), own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
