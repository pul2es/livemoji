//! name: Package
//! char: 📦
//! kind: free
//! zoom: 0.97
//! turn: 0.26
//! poke: hop=.45 squash=-1.4 flip=2.1

// A box of corrugated card. Solid like those of `march`, with a short marcher of its own.
const KEY = vec3f(-.40, .76, .51);
const B = vec3f(.660, .490, .580);   // halves of the box
const MID = -.105;                   // height of its middle
const TOP = .385;
const T = .038;                      // thickness of the card
const TAPE = .122;                   // half width of the tape
const HANG = .21;                    // how far it hangs over the edge
const FOOT = vec3f(0, .60, 0);

fn lift() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  let u = max(f - .04, 0.);
  return (1. - exp(-u * 17.) * cos(u * 34.)) * sm(.90, .66, f) + .05 * bump(f - .93, .025);
}
// Open flaps need room, so the box draws back a little.
fn back() -> f32 { return 1. - .36 * sm(.0, .11, m.flip) * sm(.98, .74, m.flip); }
fn pose() -> mat3x3f {
  let t = m.time; let w = m.warm;
  return rz(.022 * w * sin(t * 23.) * (.55 + .45 * sin(t * 3.1))) * rx(.50 - .85 * max(m.look.y, 0.)) * ry(-.66 + .012 * w * sin(t * 17.));
}
// Two flaps at a time, in their own space: x from the fold to the free end, y through the card.
fn wide_flap(p: vec3f) -> vec3f {
  return vec3f(turn2(vec2f(B.x - abs(p.x), p.y - TOP), -lift() * select(1.92, 2.10, p.x > 0.)), p.z);
}
fn short_flap(p: vec3f) -> vec3f {
  return vec3f(turn2(vec2f(B.z - abs(p.z), p.y - TOP), -lift() * select(1.80, 2.02, p.z > 0.)), p.x);
}
// Scraps of packing paper that jump out.
fn chip(p: vec3f, k: f32) -> vec3f {
  let a = k * 2.4 + .5; let t = max(m.flip - .06 - .012 * k, 0.) * 2.1;
  let q = p - vec3f(.46 * cos(a), 3.95 + .45 * sin(k * 5.1), .40 * sin(a)) * t + vec3f(0, .20 + 3.20 * t * t, 0);
  let s = turn2(q.xy, a + t * (2. + k * .4)); return vec3f(s.x, turn2(vec2f(s.y, q.z), k + t * 4.));
}
var<private> which: f32;
// The body, the wide flaps, the short ones, the scraps.
fn parts(p: vec3f) -> vec4f {
  let q = abs(p.xz) - B.xz + T; let a = wide_flap(p); let b = short_flap(p); let shut = m.flip >= 1.;
  let hole = max(max(q.x, q.y), -.50 - p.y);
  var o = vec4f(max(box3(p - vec3f(0, MID, 0), B, .010), select(-hole, -9., shut)),
    box3(a - vec3f(B.x * .5 + .004, T * .5, 0), vec3f(B.x * .5 + .004, T * .5, B.z), .007),
    select(box3(b - vec3f(.27, -T * .5, 0), vec3f(.27, T * .5, B.x - .02), .007), 9., shut), 9.);
  let n = select(0, 7, m.flip < .66 && m.flip > .06);
  for (var i = 0; i < n; i++) {
    let d = box3(chip(p, f32(i)), vec3f(.080, .052, .006), .004);
    if (d < o.w) { o.w = d; which = f32(i % 3); }
  }
  return o;
}

// ---- Prints. Everything flat is painted with an edge of one pixel.
fn ink(d: f32) -> f32 { return sat(.5 - d * m.res / (2. * m.zoom)); }
fn rect(p: vec2f, c: vec2f, b: vec2f) -> f32 { let q = abs(p - c) - b; return max(q.x, q.y); }
// Two arrows up, and a glass.
fn signs(p: vec2f) -> f32 {
  let a = vec2f(abs(abs(p.x - .235) - .064), p.y);
  let arrow = min(rect(a, vec2f(0, -.035), vec2f(.018, .085)), max(dot(a - vec2f(0, .135), vec2f(.79, .613)), .035 - a.y));
  let g = p + vec2f(.055, 0); let bowl = max(ellipse(g - vec2f(0, .130), vec2f(.078, .150)), g.y - .135);
  let foot = min(rect(p, vec2f(.235, -.158), vec2f(.115, .010)), rect(g, vec2f(0, -.158), vec2f(.058, .010)));
  return min(min(arrow, bowl), min(foot, rect(g, vec2f(0, -.085), vec2f(.010, .075))));
}
fn label(p: vec2f, c0: vec3f) -> vec3f {
  let b = vec2f(.200, .145); let d = box2(p, b, .010);
  let c = c0 * mix(vec3f(1), vec3f(.58, .47, .40), sm(.022, .0, box2(p + vec2f(-.002, .009), b, .010)));
  let q = p + vec2f(.165, 0);
  // Lines of an address, a stamp, and a code of uneven bars.
  let row = clamp(round((.096 - p.y) / .032), 0., 2.); let y = p.y - .096 + .032 * row;
  var s = max(abs(y) - .0070, max(-q.x, q.x - .115 - .055 * fract(row * .62 + .7)));
  s = min(s, abs(rect(p, vec2f(.125, .068), vec2f(.034, .034))) - .0045);
  s = min(s, rect(p, vec2f(0, .000), vec2f(.165, .0025)));
  let bar = step(.46, hash(vec2f(floor(q.x / .0088), 3.)));
  let code = ink(rect(p, vec2f(0, -.074), vec2f(.165, .046))) * bar;
  let w = mix(vec3f(.82, .81, .78), lin(0x3F3B3Bu), max(ink(s) * .8, code) * (1. - m.small));
  return mix(c, w * mix(.93, 1., sm(-.14, .14, p.y)), ink(d));
}
fn shade(p: vec3f, nl: vec3f, n: vec3f, o: vec4f, ao: f32) -> vec3f {
  let g = lift(); let glow = sat(g * 1.5); let key = dot(n, normalize(KEY)); let fine = 1. - m.small;
  if (o.w < min(o.x, min(o.y, o.z))) {
    let t = select(select(lin(0xF7BE45u), lin(0xF2795Cu), which > .5), lin(0xF6F1E6u), which > 1.5);
    return t * mix(vec3f(.60, .50, .46), vec3f(1), sm(-.6, .6, key));
  }
  // One tone for each face, told apart by a step.
  let left = lin(0xC58D57u); let right = lin(0x8E5B2Cu); let roof = lin(0xD2A06Eu); let line = lin(0xE6BC8Eu);
  var c = left; var u = p.xy; var dark = mix(vec3f(.36, .23, .15), vec3f(1), ao);
  var tape = -1.; var along = 0.; var front = 1.;
  if (min(o.y, o.z) < o.x) {
    let wide = o.y < o.z; let a = wide_flap(p); let q = select(short_flap(p), a, wide); let end = B.x * select(.79, 1., wide);
    let w = sm(-.35, .95, key); u = q.zx;
    c = mix(lin(0x86552Au), lin(0xBC854Fu), sm(.0, .55, w)); c = mix(c, roof, sm(.55, .85, w));
    let v = select(q.y + T, q.y, wide) / T;
    // The inner side sees the light of the box.
    if (v < .16) { c = mix(c, lin(0xFFD07Cu), glow * .62 * sm(.75, .0, q.x)); }
    let rim = select(vec2f(abs(nl.x), B.x - .02 - abs(q.z)), vec2f(abs(nl.z), B.z - abs(q.z)), wide);
    if (rim.x > .7) {
      // The cut edge: two liners and the wave between them.
      let wave = .5 + .30 * sin(q.x * TAU / .056);
      let k = max(max(sm(.22, .10, v), sm(.78, .90, v)), sm(.19, .06, abs(v - wave)));
      c = mix(lin(0x5E3617u), mix(right, line, sm(.3, -.5, n.x)), mix(k, .62, m.small));
    } else if (v > .8) {
      // The upper liner catches the light along its cut, and turns down softly at the fold.
      c = mix(c, line, sm(.020, .004, rim.y) * .8 * fine);
      c = mix(c, line, sm(.034, .012, q.x) * .75 * fine * step(.0, n.y));
    }
    if (wide && p.y > TOP - .3) { tape = TAPE - (B.x - q.x); along = q.z; front = sm(B.z - .012, B.z - .004, q.z); }
    if (wide && g < .001 && abs(nl.x) > .6) { c = right * 1.10; dark = vec3f(1); tape = -1.; }
  } else {
    let q = abs(p.xz) - B.xz + T * .96;
    if (max(q.x, q.y) < 0. && p.y > -.51 && m.flip < 1.) {
      let wall = mix(lin(0xFFF2BEu), lin(0xF0A63Cu), sm(-.45, TOP + .05, p.y));
      return mix(right * .5, wall * select(.80, 1., abs(nl.x) > .5), glow);
    }
    let side = sm(.3, .7, nl.x); c = mix(left, right, side); u = select(p.xy, p.zy, side > .5);
    // Deeper towards the foot, and one light line where the card is folded.
    c *= mix(vec3f(.80, .73, .66), vec3f(1.03), sm(-.63, .20, p.y));
    c = mix(c, line, bump(nl.x - .45, .30) * step(.05, nl.x) * step(.0, nl.z) * .65 * fine);
    if (side > .5) {
      c = mix(c, lin(0x44250Fu), ink(signs(vec2f(-p.z, p.y + .35))) * .80 * fine);
      if (g < .001) { dark = mix(dark, vec3f(1), sm(TOP - .06, TOP - .02, p.y)); }
    } else { c = label(p.xy - vec2f(-.385, -.375), c); }
    if (nl.z > .5) {
      let tooth = .012 * abs(fract(p.x / .034) * 2. - 1.) * fine;
      tape = min(TAPE - abs(p.x), p.y - TOP + HANG - tooth); along = B.z + TOP - p.y;
      if (tape < 0.) { c *= mix(vec3f(1), vec3f(.66, .55, .46), sm(.022, .0, -min(TAPE - abs(p.x), p.y - TOP + HANG - .030) - .0)); }
    }
  }
  c *= 1. + fine * (.045 * (noise(turn2(u, .5) * vec2f(16., 60.)) - .5) + .045 * (noise(turn2(u, -.7) * vec2f(170., 60.)) - .5) + .007 * sin(u.x * 112.));
  // Brown tape: a thin film, a broad sheen across it, bright where its edge is cut.
  let k = ink(-tape);
  if (k > 0.) {
    var t = mix(lin(0xA4672Eu), lin(0x7C4719u), front);
    let s = along + .35 * p.x;
    t = mix(t, lin(0xE0AE74u), (sm(.34, .10, abs(s - .16)) * .62 + .16 * bump(s + .36, .07)) * (1. - front));
    t = mix(t, lin(0xB98048u), sm(TOP - HANG, TOP, p.y) * front * .55);
    if (nl.y > .5 && g < .001) { t = mix(t, lin(0xE8BC84u), bump(along - B.z + .012, .012) * .7 * fine); }
    t = mix(t, lin(0xF0CB9Au), sm(.012, .002, tape) * .40 * fine);
    t = mix(t, lin(0x8A5222u), m.small * .8);
    // The seam shows through.
    t *= 1. - .50 * bump(abs(p.x), .008) * (1. - front);
    c = mix(c, t, k * mix(.94, 1., front)); dark = mix(dark, vec3f(1), front);
  }
  return c * dark;
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let z = back(); let d = to_local(vec3f(0, 0, -1)); let wide = spot.r * max(sqrt(s), 1. / s);
  let o1 = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false;
  for (var i = 0; i < 130; i++) {
    if (t > 4.) { break; }
    let v = parts((select(o1, o0, beam) + d * t + FOOT) / z - FOOT);
    let h = min(min(v.x, v.y), min(v.z, v.w)) * z * .94 - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0005) { hit = true; break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (!hit) { return vec4f(0); }
  let p = (o1 + d * t + FOOT) / z - FOOT; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = vec4f(0);
  // Four for the slope, five for the shade, the last for the point itself.
  for (var i = 0; i < 10 + min(i32(m.res) - 1, 0); i++) {
    let j = f32(i - 3); let far = .0096 * j * j + .01;
    let e = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0007;
    own = parts(p + select(select(nl * far, e, i < 4), vec3f(0), i == 9)); let v = min(min(own.x, own.y), min(own.z, own.w));
    if (i < 4) { g += e * v; if (i == 3) { nl = normalize(g); } }
    else if (i < 9) { shut += max(far - v, 0.) * k; k *= .65; }
  }
  return vec4f(pow(clamp(shade(p, nl, to_world(nl), own, sat(1. - 3.2 * shut)), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
