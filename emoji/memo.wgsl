//! name: Memo
//! char: 📝
//! kind: free
//! zoom: 1.065
//! turn: 0.30
//! poke: flip=2.0

const STEP = .85;
const MID = vec2f(-.185, -.005);   // the sheet: its middle and half size
const HALF = vec2f(.715, .945);
const LETTER = .088;               // how far the pencil goes on in one letter
const LEFT = -.735;
const LAST = 7.0;                  // letters in the last line
const LEAN = .44;                  // how steeply the pencil stands
const K = .58;                     // size of the pencil
const TIP = -1.30;

fn pose() -> mat3x3f { return rz(.012 * m.warm * sin(m.time * 1.9)) * rx(.10) * ry(-.10); }

// ---- Handwriting: one running curve of loops, humps and long strokes.
fn pen(row: f32, t: f32) -> vec2f {
  let l = floor(t); let u = t - l; let a = u * TAU;
  let h = hash(vec2f(l * 3.7 + 1.3, row * 7.1 + 2.)); let g = fract(h * 17.3);
  var high = .044 + .016 * g; var loop_ = mix(-.010, .034, g); var y = 0.;
  if (h > .70) { high = .098 + .020 * g; loop_ = .036; }
  if (h < .13) { high = -.078; loop_ = .040; }
  if (h > .40 && h < .60) { y = high * (.5 - .5 * cos(2. * a)) * .82; loop_ *= .45; } else { y = high * (.5 - .5 * cos(a)); }
  return vec2f(LEFT + LETTER * t + loop_ * sin(a) + .34 * y, .700 - .2170 * row + y);
}
// Which letters are there: a gap is a space between two words.
fn written(row: f32, l: f32) -> bool {
  let mask = array<u32, 7>(0x1EF7u, 0x1BDFu, 0x1DEFu, 0x0F7Bu, 0x1FBFu, 0x1BEFu, 0x007Fu)[u32(clamp(row, 0., 6.))];
  return l >= 0. && l < 13. && ((mask >> u32(l)) & 1u) == 1u;
}
fn done() -> f32 { let f = m.flip; return select(LAST * sat((f - .18) / .60), LAST, f >= 1.); }
fn ink(q: vec2f) -> f32 {
  let row = clamp(round((.7155 - q.y) / .2170), 0., 6.); let foot = .700 - .2170 * row;
  let t0 = (q.x - LEFT - .34 * (q.y - foot)) / LETTER;
  if (m.small > .5) {
    // In text: a few firm lines.
    let r = clamp(round((.56 - q.y) / .37), 0., 3.); let o = vec2f(q.x, q.y - .56 + r * .37);
    let half = vec4f(.50, .44, .50, .20)[i32(r)];
    return box2(o - vec2f(-.70 + half, 0.), vec2f(half, .050), .03);
  }
  let until = select(99., done(), row > 5.5 && m.flip >= .17);
  var d = 1.; let n = min(i32(m.res), 28); let dt = .0625; let t1 = round(t0 / dt) * dt;
  var a = vec2f(0); var had = false;
  for (var i = 0; i <= n; i++) {
    let t = t1 + (f32(i) - 14.) * dt; let there = written(row, floor(t)) && t < until;
    let b = pen(row, t);
    if (had && there) {
      // Heavier on the way down.
      d = min(d, seg(q, a, b) - .0045 - .0034 * sm(.002, -.010, b.y - a.y));
    }
    a = b; had = there;
  }
  return d;
}

// ---- Where the pencil is: its point, and the turns of its shaft.
var<private> at_tip: vec3f;
var<private> turns: vec4f;
fn lay() {
  let f = m.flip; let foot = .700 - .2170 * 6.;
  var tip = vec2f(LEFT + LETTER * LAST, foot); var up = 0.; var steep = 0.;
  if (f < 1.) {
    tip.x = mix(tip.x, LEFT, sm(.02, .18, f));
    if (f > .18) { let w = pen(6., done()); tip = vec2f(w.x, mix(foot, w.y, .85)); }
    up = .16 * sin(3.14159 * sat((f - .02) / .16)) ;
    steep = sm(.02, .18, f) * sm(1., .80, f);
  }
  at_tip = vec3f(tip + vec2f(.018, .012), .030 + up);
  let a = .835 - .10 * steep + .03 * steep * sin(f * 60.); let e = LEAN + .22 * steep;
  turns = vec4f(cos(a), sin(a), cos(e), sin(e));
}
fn held(p: vec3f) -> vec3f {
  let o = p - at_tip; let q = vec2f(turns.x * o.x - turns.y * o.y, turns.y * o.x + turns.x * o.y);
  let l = vec3f(q.x, turns.z * q.y + turns.w * o.z, turns.z * o.z - turns.w * q.y) / K;
  // Rolled so that one edge faces up.
  return vec3f(.9211 * l.x + .3894 * l.z, l.y + TIP + .030, .9211 * l.z - .3894 * l.x);
}
fn hex6(q: vec2f, r: f32) -> f32 {
  let k = vec3f(-.8660254, .5, .5773503); var p = abs(q);
  p -= 2. * min(dot(k.xy, p), 0.) * k.xy; p -= vec2f(clamp(p.x, -k.z * r, k.z * r), r);
  return length(p) * sign(p.y);
}
const WIDE = .255;
fn wood(p: vec3f) -> f32 { return (length(p.xz) - (p.y - TIP) * .46) * .908; }
fn paint(p: vec3f) -> f32 { return mix(hex6(p.xz, WIDE - .05) - .05, length(p.xz) - WIDE - .012, .18); }
fn rod(p: vec3f) -> f32 { return smax(smax(paint(p), smax(wood(p), .030 - p.y + TIP, .045), .006), p.y - .64, .02); }
fn tin(p: vec3f) -> f32 {
  let y = p.y - .75; let g = .011 * (1. - m.small) * cos(y * TAU / .088) * sm(.150, .10, abs(y));
  return cyl(p - vec3f(0, .75, 0), WIDE + .036 + g, .150, .028) * .85;
}
fn rubber(p: vec3f) -> f32 { return cyl(p - vec3f(0, 1.00, 0), WIDE + .008, .20, .115); }
fn pencil(p: vec3f) -> f32 { let q = held(p); return min(rod(q), min(tin(q), rubber(q))) * K; }

// The lower right corner stands up a little, and more when touched.
fn curl(q: vec2f) -> f32 {
  let s = max(dot(q - MID, vec2f(.62, -.78)) - .56, 0.);
  return s * s * (.22 + m.warm * (.46 - .22 * cos(m.time * 2.5)));
}
fn sheet(p: vec3f) -> f32 {
  let w = vec2f(box2(p.xy - MID, HALF, .012), (abs(p.z + .010 - curl(p.xy)) - .010) * .85);
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.);
}
fn map(p: vec3f) -> f32 { return min(sheet(p), pencil(p)); }

fn shade(h: Hit) -> vec3f {
  let p = h.p;
  if (sheet(p) < pencil(p)) {
    var c = mix(lin(0xAEB2BCu), lin(0xF8F8F7u), sm(-.35, .68, h.key));
    c *= mix(vec3f(.87, .875, .90), vec3f(1), sm(-1.15, .75, p.y - .25 * p.x));
    // The cut edge is hardly darker than the face, or it flickers as a thin dashed line.
    c = mix(lin(0xCDCFD5u), c, sm(.2, .6, h.nl.z));
    c *= mix(lin(0xE9EAEDu), vec3f(1), sm(.0, .013, -box2(p.xy - MID, HALF, .012)));
    if (h.nl.z > .4) {
      let gone = select(1., max(sm(.12, .02, m.flip), step(.17, m.flip)), p.y < -.478 && m.small < .5 && m.flip < 1.);
      var line = 1.; if (max(abs(p.x - MID.x) - .69, abs(p.y) - .86) < 0.) { line = ink(p.xy); }
      c = mix(c, mix(lin(0x33363Eu), lin(0x8A909Au), m.small * .7), sat(.5 - line / .0055) * .90 * gone);
      // Thrown by the pencil: narrow at its point, wider and softer away from it.
      let dir = vec2f(turns.y, turns.x) * turns.z; let long = 1.46;
      let o = p.xy - at_tip.xy; let far = normalize(dir + vec2f(.22, -.34) * turns.w);
      let s = clamp(dot(o, far), 0., long * .97); let r = min(.150, .44 * s);
      let e = length(o - far * s) - r; let soft = .012 + .070 * s + .3 * at_tip.z;
      c *= mix(vec3f(1), vec3f(.40, .35, .37), sm(soft, -soft, e) * mix(1., .62, s / long));
    }
    return c * mix(vec3f(.60, .55, .54), vec3f(1), h.ao);
  }
  let q = held(p); let a = rod(q); let b = tin(q); let e = rubber(q); let lo = min(a, min(b, e));
  var c = vec3f(0);
  if (lo == b) {
    // Across the pencil: a broad light, a dark band, a weak return.
    let u = dot(h.n.xy, vec2f(-turns.x, turns.y));
    c = mix(steel(u), vec3f(dot(steel(u), vec3f(.3, .6, .1))), .55);
    c = mix(c, vec3f(1), bump(u - .50, .17) * .9); c = mix(c, lin(0x555861u), bump(u - .04, .19) * .8);
    c = mix(c, lin(0xDADEE5u), bump(u + .50, .13) * .7);
    c = c * (1. + .75 * dot(h.n.xy, vec2f(turns.y, turns.x))) * mix(.70, 1., sm(-.150, -.115, q.y - .75));
  } else if (lo == e) {
    c = mix(lin(0xA8315Cu), lin(0xEE7096u), sm(-.75, .15, h.key)); c = mix(c, lin(0xFF9DB4u), sm(.0, .65, h.key));
    c = mix(c, lin(0xFFC4D0u), sm(.55, 1., h.key) * .8);
    c *= mix(lin(0xB87088u), vec3f(1.), sm(.0, .085, q.y - .90));
  } else {
    let y = q.y - TIP; let cut = wood(q) - paint(q);
    let k = h.key;
    var paintc = mix(lin(0xC86A06u), lin(0xF19A04u), sm(-.75, -.20, k)); paintc = mix(paintc, lin(0xFFC414u), sm(-.30, .30, k));
    paintc = mix(paintc, lin(0xFFDC3Eu), sm(.30, .80, k)); paintc = mix(paintc, lin(0xFFEB86u), sm(.80, 1., k) * .6);
    paintc *= mix(vec3f(.93, .84, .7), vec3f(1.), sm(.1, .9, y));
    paintc *= mix(lin(0xC88E50u), vec3f(1.), sm(.0, .055, .60 - q.y));
    var woodc = mix(lin(0xA5672Fu), lin(0xEFC48Cu), sm(-.7, .35, k)); woodc = mix(woodc, lin(0xFFE6BEu), sm(.2, .95, k));
    woodc *= 1. - .10 * (1. - m.small) * noise(vec2f(atan2(q.x, q.z) * 16., y * 9.));
    var lead = mix(lin(0x1C1D21u), lin(0x4C4E55u), sm(-.6, .7, k)); lead = mix(lead, lin(0x8A8D95u), bump(k - .85, .18) * .7);
    woodc = mix(woodc, lead, sat(.5 - (y - .235 - .08 * m.small) / .008));
    c = mix(paintc, woodc, sat(.5 + cut / .008));
  }
  return c * mix(vec3f(.5, .38, .34), vec3f(1), h.ao);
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
