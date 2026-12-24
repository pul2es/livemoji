//! name: Backpack
//! char: 🎒
//! kind: free
//! zoom: 1.02
//! turn: 0.36
//! poke: hop=2.2 flip=2.1

const R0 = .62;                     // half the width, and the radius of the arch
const FOOT = -.86;
const DEEP = .285;                  // half the depth of the bag
const ZIP = .075;                   // the long zip runs around the side here
const START = -.40;                 // and begins here, low on the right
const POCKET = vec2f(0., -.255);    // middle of the front pocket
const POCKET_ZIP = -.105;
fn pose() -> mat3x3f { return rz(.012 * m.warm * sin(m.time * 2.3) - .05 * leap()) * rx(.21) * ry(-.60); }
fn leap() -> f32 { let f = m.flip; return sm(0., .05, f) * sm(.16, .08, f); }
// Worked out once for a pixel: the slider along the zip, how wide it gapes, the book,
// how the pulls and the strap swing, how low it lands.
var<private> AT: f32; var<private> GAPE: f32; var<private> BOOK: f32; var<private> SWING: f32; var<private> LAND: f32; var<private> SPIN: vec2f;
fn stand() {
  let f = m.flip; let on = step(f, .9999);
  let go = sm(.18, .42, f) * sm(.96, .72, f); AT = START + go * 2.42; GAPE = go * on;
  BOOK = on * (sm(.36, .50, f) * sm(.76, .66, f) + .05 * bump(f - .53, .03));
  LAND = on * (.085 * bump(f - .155, .022) - .03 * bump(f - .215, .022));
  SWING = m.warm * .30 * sin(m.time * 4.3) + on * .5 * exp(-max(f - .15, 0.) * 14.) * sin((f - .15) * 75.) * step(.15, f);
  let a = -max(AT, 0.) / R0; SPIN = vec2f(cos(a), sin(a));
}
// The front view: an arch on a box.
fn arch(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y);
  if (q.y > 0.) { return length(q) - R0; }
  let c = vec2f(q.x - R0, FOOT - q.y) + .13; return length(max(c, vec2f(0))) + min(max(c.x, c.y), 0.) - .13;
}
fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn pocket2(p: vec2f) -> f32 {
  let q = p - POCKET; return box2(q, vec2f(.468, .335), select(.10, .20, q.y > 0.));
}
// Along the zip, up the right side, over the arch and down the left.
fn along(p: vec2f) -> f32 { return select(select(3.14159 * R0 - p.y, p.y, p.x > 0.), atan2(p.y, p.x) * R0, p.y > 0.); }

struct Parts { bag: f32, pocket: f32, base: f32, cord: f32, strap: f32, web: f32, loop_: f32, metal: f32, book: f32 }
fn strap_at(p: vec3f) -> vec3f {
  let q = p - vec3f(.275, -.02, -DEEP + .05); let u = vec2f(.42, -.9075);
  return vec3f(dot(q.xz, u) + .05 * SWING * bump(p.y + .1, .4), p.y, q.x * .9075 + q.z * .42);
}
// The strap as a line in its plane: a wide bow above, drawn in below.
fn bow(q: vec2f) -> f32 {
  let y = q.y + .06; let v = vec2f(q.x, y) / vec2f(.52 + .08 * sm(.1, -.45, y), .535); let a = length(v);
  return a * (a - 1.) / max(length(v / vec2f(.56, .535)), 1e-3);
}
fn parts(p: vec3f) -> Parts {
  var o: Parts; let d = arch(p.xy);
  // Stuffed: the front swells a little, less towards the edges.
  let full = .045 * sm(.0, -.5, d) * sm(1., .0, abs(p.y) * .9);
  o.bag = slab(d, abs(p.z) - DEEP - full, .105);
  // The tape of the zip lies in a shallow bed.
  o.bag += .012 * sm(.055, .040, abs(p.z - ZIP)) * sm(-.15, -.05, d) * sm(START - .06, START - .03, along(p.xy) + 9. * step(p.x, 0.) * step(p.y, 0.));
  o.base = max(slab(d - .012, abs(p.z) - DEEP - .012, .105), p.y - FOOT - .235);
  o.cord = length(vec2f(d + .030, abs(p.z) - DEEP + .030 - full * .2)) - .0165; o.cord = max(o.cord, FOOT + .225 - p.y);
  let e = pocket2(p.xy); let i = (p.xy - POCKET) / vec2f(.468, .335); let puff = .040 * max(1. - i.x * i.x, 0.) * max(1. - i.y * i.y, 0.);
  o.pocket = max(slab(e, p.z - .455 - puff, .075), .2 - p.z);
  o.cord = min(o.cord, length(vec2f(e + .022, p.z - .433)) - .0155);
  // Strap: padded above, a narrow web below, a steel buckle between them.
  let s = strap_at(p); let b = bow(s.xy); let low = p.y + .30; let out = -s.x;
  let wide = abs(s.z) - .095 * sm(-.70, -.2, p.y - .35 * step(9., s.z)) ;
  o.strap = max(slab(abs(b) - .030, abs(s.z) - .098, .022), max(-low, out));
  o.web = max(slab(abs(b) - .012, abs(s.z) - .052, .006), max(low - .02, out));
  // Grab loop.
  let g = p - vec3f(0., .575, -.13); let l = ellipse(vec2f(g.x, g.y), vec2f(.185, .215 + .012 * SWING * m.warm));
  o.loop_ = max(slab(abs(l) - .020, abs(g.z) - .062, .014), -g.y);
  // Metal: the buckle, and both sliders with their pulls.
  let k = vec3f(b, low, s.z); o.metal = max(max(slab(abs(k.x) - .024, abs(k.z) - .078, .008), abs(low) - .030), out);
  var z = vec3f(p.x * SPIN.x - p.y * SPIN.y - R0, p.x * SPIN.y + p.y * SPIN.x - min(AT, 0.), p.z - ZIP);
  let y = p - vec3f(.330, POCKET_ZIP, .455 + .035);
  // Outwards, up and across for both.
  if (dot(y, y) < dot(z, z)) { let t = vec2f(y.y, -y.x); z = vec3f(y.z + .012, t.x, t.y); }
  o.metal = min(o.metal, pull(z));
  // A book inside.
  let r = turn2(p.xy - vec2f(-.13, -.12 + .36 * BOOK), .20);
  o.book = box3(vec3f(r, p.z - ZIP), vec3f(.300, .460, .036), .008);
  return o;
}
fn pull(z: vec3f) -> f32 {
  let body = box3(z - vec3f(.012, 0., 0.), vec3f(.020, .036, .026), .012);
  let a = turn2(vec2f(z.z, z.y - .012), -SWING);
  let tab = box2(a + vec2f(0., .100), vec2f(.026 + .009 * sm(-.05, -.16, a.y), .078), .018);
  let hole = box2(a + vec2f(0., .045), vec2f(.012, .016), .010);
  return min(body, slab(max(tab, -hole), abs(z.x - .038 + .10 * a.y * step(a.y, 0.) * .5) - .009, .004));
}
// Stuffed cloth is no box: it is wider and deeper below, and one side gives a little.
fn soft(p: vec3f) -> vec3f { return vec3f(p.x * (1. + .075 * p.y) - .010 * sin(p.y * 4.6 + .6), p.y + .014 * p.x * p.x, p.z * (1. + .11 * p.y)); }
fn map(p: vec3f) -> f32 {
  let o = parts(soft(p));
  return min(min(min(o.bag, o.base), min(o.pocket, o.cord)), min(min(o.strap, o.web), min(o.loop_, min(o.metal, o.book + 9. * step(BOOK, .001)))));
}
struct Hit { p: vec3f, n: vec3f, ao: f32 }
fn cloth(v: f32) -> vec3f {
  var c = mix(lin(0x4A070Eu), lin(0x9A1019u), sm(-.05, .32, v)); c = mix(c, lin(0xCB1F22u), sm(.26, .55, v));
  c = mix(c, lin(0xE33C34u), sm(.50, .80, v)); return mix(c, lin(0xFF8875u), sm(.78, 1.08, v));
}
fn hide(v: f32) -> vec3f {
  let c = mix(mix(lin(0x2A1208u), lin(0x5F3119u), sm(.0, .40, v)), lin(0x8F5229u), sm(.35, .75, v)); return mix(c, lin(0xC98E5Cu), sm(.75, 1.05, v));
}
fn steel2(u: f32) -> vec3f { return mix(mix(lin(0x30333Au), lin(0x7F8691u), sm(-.5, .45, u)), lin(0xEDF1F6u), sm(.55, .95, u)); }
// A line of thread; s runs along it, d across.
fn thread(s: f32, d: f32) -> f32 { return sm(.0085, .0045, abs(d)) * sm(.30, .22, abs(fract(s / .042) - .5)) * (1. - m.small); }
fn shade(h: Hit) -> vec3f {
  let p = soft(h.p); let o = parts(p); let nl = to_local(h.n); let fine = 1. - m.small;
  let key = dot(h.n, normalize(vec3f(-.40, .76, .51))); let book = select(9., o.book, BOOK > .001);
  let lo = min(min(min(o.bag, o.base), min(o.pocket, o.cord)), min(min(o.strap, o.web), min(o.loop_, min(o.metal, book)))) + .0006;
  if (o.metal < lo) { return steel2(dot(h.n, normalize(vec3f(-.45, .80, .40))) + .12 * noise(vec2f(p.y * 14., 3.))) * mix(vec3f(.30, .24, .26), vec3f(1), h.ao); }
  if (book < lo) {
    let c = mix(lin(0x16407Au), lin(0x4384CCu), sm(-.4, .9, key));
    return select(c, lin(0xF1EADAu) * (.62 + .35 * key), abs(p.z - ZIP) < .024) * mix(vec3f(.3), vec3f(1), h.ao);
  }
  // The side away from the lamp is a step darker, and all of it darker below.
  var v = .055 + .70 * sm(-.75, .98, key) + .13 * p.y - .13 * sm(.2, .75, nl.x);
  let at = select(p.xy, p.zy, abs(nl.x) > .6);
  let bag = o.bag < lo; let pocket = o.pocket < lo; let base = o.base < lo;
  let weave = (noise(at * vec2f(170., 95.)) + noise(at * vec2f(95., 170.) + 31.) - 1.) * fine;
  v += weave * select(.045, .075, base);
  var leather = base; var seam = 0.; var glow = 0.; var deep = vec3f(.32, .20, .22);
  var y = 9.; var along_ = 0.; var wide = 0.;
  if (bag) {
    let s = along(p.xy);
    // Soft dents, and the shade above the leather.
    v += (noise(vec2f(p.x * 2.6 + p.z * 4., p.y * 2.9) + 7.4) - .5) * .20 * sm(.62, -.1, length(p.xy));
    v -= .22 * exp(-max(p.y - FOOT - .235, 0.) / .035);
    if (abs(p.z) < .22 && s > START - .02 && s < 2.05) {
      y = p.z - ZIP; along_ = s; wide = .075 * GAPE * sm(START, START + .5, s) * sm(AT + .01, AT - .35, s);
    }
  } else if (pocket) {
    let e = pocket2(p.xy); v += .02;
    if (nl.z > .3) {
      if (e < -.045) { y = p.y - POCKET_ZIP; along_ = p.x + 9.; }
      seam = thread(select(p.y, p.x, abs(p.y - POCKET.y) / .335 > abs(p.x) / .468), e + .062) * step(p.y, POCKET_ZIP - .06) * .8; glow = v + .30;
    }
  } else if (base) {
    let e = p.y - FOOT - .235; v += .02 - .08 * sm(-.70, -.86, p.y); v += .45 * bump(e + .006, .005); seam = thread(p.x * .8 + p.z, e + .034); glow = 1.1;
  } else if (o.web < lo) { v = v * .60 - .02 + .02 * sin(p.y * 190.) * fine; }
  else if (o.strap < lo) {
    let s = strap_at(p); let b = bow(s.xy); leather = b < -.02;
    if (leather) { v = v * .85 + .04 - .30 * sm(.32, .55, p.y) - .16 * sm(.07, .098, abs(s.z)); } else { seam = step(0., b) * thread(p.y, abs(s.z) - .076); glow = v + .3; }
  } else { v += .06; deep = vec3f(.5, .36, .38); }
  // A zip: two dark tapes and metal teeth; y lies across it. It gapes by `wide`.
  let a = max(abs(y) - wide, 0.);
  v += .15 * bump(a - .056, .006); v -= .24 * bump(a - .045, .006);
  var c = select(cloth(v), hide(v), leather);
  c = mix(c, select(cloth(glow), hide(glow), leather), seam);
  if (a < .05) {
    let tooth = sm(.36, .28, abs(fract(along_ / .030 + .5 * step(0., y)) - .5));
    c = mix(c, lin(0x2B080Cu) * (.7 + v), sm(.044, .040, a));
    c = mix(c, steel2(v * 1.2 - .12), sm(.016, .012, a) * mix(tooth, .75, m.small));
    c = mix(c, lin(0x120406u), step(1e-4, wide) * sm(.004, -.004, abs(y) - wide));
  }
  return c * mix(deep, vec3f(1), h.ao);
}
fn render(at: vec2f, px: f32) -> vec4f {
  stand(); let s = m.squash * (1. - LAND); let k = vec2f(sqrt(s), 1. / s); let off = vec2f(.075, -.01);
  let o = to_local(vec3f(vec2f(at.x * k.x, (at.y + 1.) * k.y - 1.) + off, 2.)); let d = to_local(vec3f(0, 0, -1));
  let mid = to_local(vec3f(vec2f(spot.at.x * k.x, (spot.at.y + 1.) * k.y - 1.) + off, 2.)); let r = spot.r * max(k.x, k.y);
  // One loop for all, for `map` is long to compile: first a beam as wide as the pixel, whose
  // samples start where it ends; then the ray; then four looks for the slope and five for the open air.
  var stage = select(1, 0, spot.start < 0. && m.grid > 1.); var t = select(max(spot.start, .7), .7, stage == 0);
  let fine = clamp(px * .15, .0004, .002); var look = 0;
  var p = vec3f(0); var g = vec3f(0); var n = vec3f(0); var ao = 0.; var f = 1.;
  for (var i = 0; i < 130 + min(i32(m.res), 0); i++) {
    let c = vec3f(f32(((look + 3) >> 1u) & 1), f32((look >> 1u) & 1), f32(look & 1)) * 2. - 1.; let far = .0096 * f32((look - 3) * (look - 3)) + .01;
    var q = select(o, mid, stage == 0) + d * t;
    if (stage == 2) { q = p + select(n * far, c * .0007, look < 4); }
    let h = map(q);
    if (stage == 2) {
      if (look < 4) { g += c * h; if (look == 3) { n = normalize(g); } } else { ao += max(far - h, 0.) * f; f *= .65; }
      look++; if (look == 9) { break; }
      continue;
    }
    if (stage == 0) { if (h * .9 - r < .002) { stage = 1; spot.start = t; } else { t += h * .9 - r; } }
    else if (h < fine) { stage = 2; p = q; }
    else { t += h * .9; }
    if (t > 3.3) { if (stage == 0) { spot.start = 9.; } return vec4f(0); }
  }
  if (look < 9) { return vec4f(0); }
  let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, w, sat(1. - 3.2 * ao))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
