//! name: Shield
//! char: 🛡️
//! kind: march
//! zoom: 1.06
//! turn: 0.36
//! poke: flip=1.5

const STEP = .85;
const WIDE = .860;       // half the width, where the flanks are fullest
const FULL = .60;        // the height of that place
const FLANK = 1.98;      // radius of a flank
const TOP = 3.4;         // radius of the upper edge
const CREST = .955;
const RIM = .142;
const MID = vec2f(0, .18);
const BOSS = .185;
fn blow() -> f32 { return select(0., exp(-m.flip * 6.5) * sm(0., .03, m.flip), m.flip < 1.); }
fn pose() -> mat3x3f {
  let b = blow(); let t = m.flip * 60.;
  return rz(.05 * b * sin(t * .8) + .015 * m.warm * sin(m.time * 1.7)) * rx(.07 - .42 * b * cos(t * .55)) * ry(-.15 + .22 * b * sin(t * .7));
}
// The outline: two flanks and the upper edge, arcs that meet in sharp corners.
fn sides(p: vec2f) -> vec2f {
  return vec2f(length(vec2f(abs(p.x) + FLANK - WIDE, p.y - FULL)) - FLANK, length(vec2f(p.x, p.y - CREST + TOP)) - TOP);
}
// How far the plate has fallen back from its middle.
fn dome(p: vec2f) -> f32 {
  let x = sqrt(p.x * p.x + .0006);
  return .20 * x + .17 * p.x * p.x + .09 * sq(p.y - .1);
}
// What stands on the plate: the rim with its rolled edge, a ridge with a sharp back,
// and a round boss on a collar.
fn relief(p: vec2f, d: f32) -> vec3f {
  let rim = .050 * sm(-RIM - .010, -RIM + .010, d) + .012 * sm(-RIM + .01, -RIM * .5, d);
  let bar = max(.046 - .75 * abs(p.x), 0.);
  let r = length(p - MID); let k = r / BOSS;
  let boss = select(.055 * sm(BOSS + .058, BOSS + .040, r), .053 + .15 * sqrt(max(1. - k * k, 0.)), k < 1.);
  return vec3f(rim, bar, boss);
}
fn map(p: vec3f) -> f32 {
  let s = sides(p.xy); let d = smax(s.x, s.y, .03);
  let z = p.z - .16 + dome(p.xy); let e = relief(p.xy, d); let up = max(e.x, max(e.y, e.z));
  let w = vec2f(d, abs(z + .045 - up * .5) - .045 - up * .5) + .020;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .020;
}
// Forged steel by brightness.
fn forged(v: f32) -> vec3f {
  var c = mix(lin(0x24272Du), lin(0x5C626Bu), sm(.0, .30, v)); c = mix(c, lin(0x8F969Fu), sm(.24, .52, v));
  c = mix(c, lin(0xC6CCD3u), sm(.48, .76, v)); return mix(c, lin(0xFBFCFDu), sm(.74, 1.02, v));
}
// The nearest rivet of the rim: from its middle, in its own radii.
fn rivet(p: vec2f, s: vec2f) -> vec2f {
  let half = RIM * .5; let side = sign(p.x + 1e-6); let a = vec2f(abs(p.x), p.y);
  let c = vec2f(WIDE - FLANK, FULL); let q = a - c; let r = FLANK - half;
  let w = .0905; let i = clamp(round((atan2(q.y, q.x) + .050) / w), -8., 1.) * w - .050;
  let one = a - c - r * vec2f(cos(i), sin(i));
  let t = clamp(round(a.x / .245), 0., 2.) * .245; let two = a - vec2f(t, CREST - half - t * t / (2. * TOP));
  let o = select(two, one, dot(one, one) < dot(two, two));
  return vec2f(o.x * side, o.y) / .026;
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let s = sides(p.xy); let d = max(s.x, s.y); let fine = 1. - m.small;
  let e = relief(p.xy, smax(s.x, s.y, .03)); let r = length(p.xy - MID); let front = h.nl.z > .3;
  let flat_ = to_world(vec3f(0, 0, 1));
  // A light that runs across while it is touched.
  let run = bump(p.x + .35 * p.y - 1.9 * sin(m.time * 1.6), .20) * m.warm;
  // The blow lands on the boss, and its ring runs out over the plate.
  let t = select(9., m.flip * 1.5, m.flip < 1.);
  let hit = (1.1 * bump(r, .30) * exp(-t * 11.) + .75 * bump(r - .25 - 3.4 * t, .07) * exp(-t * 3.)) * sm(0., .03, t);
  let tilt = h.key - dot(flat_, normalize(KEY));
  if (d > -RIM - .003 || max(e.y, e.z) > .001) {
    let on_rim = d > -RIM - .003;
    let a = atan2(p.x, p.y + .2);
    // Brushed along the bar; the light lies in broad bands across it.
    let grain = (noise(vec2f(d * 150., a * 5.)) + noise(vec2f(d * 70., a * 9. + 7.)) - 1.) * fine;
    var v = .43 + .36 * bump(a + .80, .26) + .30 * bump(a - 1.02, .17) - .20 * bump(a - .30, .26) + .34 * bump(a - 2.42, .20) + .26 * bump(a + 2.15, .24) + .12 * p.y - .17 * m.small;
    v += grain * .11 + .95 * tilt * sm(-.10, .15, abs(tilt)) + .18 * bump(d + RIM * .93, .012) * sm(.25, -.3, p.x - p.y);
    v = mix(min(v, .84 + .2 * (v - .84)), .34, sm(-.020, -.002, d) * .75);
    if (!front) { v = .30 + .45 * sm(-.3, .8, h.key); }
    if (!on_rim) {
      v = .50 + .85 * tilt + .20 * p.y + .10 * bump(p.y - .62, .16) + .16 * bump(p.y + .22, .12) + .35 * bump(p.x, .006) + (noise(vec2f(p.x * 160., p.y * 5.)) - .5) * .10 * fine;
      if (r < BOSS + .058) { let t = atan2(p.x, p.y - MID.y); v = .50 + .9 * tilt + .30 * bump(abs(t + .75), .35) + .26 * bump(t - 2.4, .35) - .16 * bump(t - .8, .4); }
      if (r < BOSS) { v = .5 + .5 * h.key - .25 * bump(h.n.y + .15, .16) + .35 * bump(h.n.y + .65, .2); }
    }
    var ao = h.ao;
    if (on_rim && front) {
      let o = rivet(p.xy, s); let l = length(o);
      ao *= mix(1., .30, sm(1.75, .85, length(o + vec2f(-.22, .42))) * fine * sm(.85, 1.05, l));
      if (l < 1.) { v = mix(v, .58 + .62 * dot(o, vec2f(-.45, .85)), sat((1. - l) * 6.) * fine); }
    }
    return forged(sat(v + .25 * run + hit) * mix(.30, 1., ao));
  }
  // Enamel, laid in quarters.
  let y = p.y + .25 * p.x; let gloss = bump(abs(p.x) - .42 + .06 * p.y, .16);
  let blue = sat(.5 + min(abs(p.x), abs(p.y - MID.y)) * sign(-p.x * (p.y - MID.y)) / .004);
  var b = mix(lin(0x03103Au), lin(0x072672u), sm(-.9, -.1, y)); b = mix(b, lin(0x1246B4u), sm(-.2, .8, y));
  b = mix(b, lin(0x5C92EEu), gloss * .60);
  var w = mix(lin(0x8C97A8u), lin(0xC3CBD6u), sm(-.9, -.1, y)); w = mix(w, lin(0xE9EDF2u), sm(-.2, .8, y));
  w = mix(w, vec3f(1), gloss * .55);
  let c = mix(w, b, blue);
  return mix(c * mix(vec3f(.34, .36, .46), vec3f(1), h.ao), vec3f(.92, .97, 1.), sat(hit * .8 + run * .22));
}
