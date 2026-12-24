//! name: Shirt
//! char: 👕
//! kind: free
//! zoom: 1.04
//! turn: 0.36
//! poke: squash=.35 act=13

// A flat drawing with a height: every fold is a ridge, and its slope takes the light.
const AXIS = vec2f(.755, -.656);         // of a sleeve, from the shoulder outwards
const SHOULDER = vec2f(.380, .575);
const LONG = .560;
const KEY = vec3f(-.34, .66, .67);
fn puff() -> f32 { return m.act; }
fn pose() -> mat3x3f { return rz(0.); }

// Folds: from, to. They begin where the cloth is held: at the armpits, the collar, the seams.
const FOLDS = 15;
const LINES = array<vec4f, FOLDS>(
  vec4f(.470, .300, .180, .130), vec4f(.475, .270, .250, -.120), vec4f(.490, .200, .390, -.340),
  vec4f(-.470, .310, -.140, .180), vec4f(-.480, .270, -.290, -.060), vec4f(-.492, .180, -.360, -.420),
  vec4f(.500, -.340, .120, -.560), vec4f(-.500, -.480, -.200, -.700), vec4f(.250, -.930, .200, -.420), vec4f(-.130, -.930, -.060, -.350),
  vec4f(.480, .330, .690, .420), vec4f(-.480, .330, -.700, .400), vec4f(-.430, .660, -.300, .420),
  vec4f(.300, .360, .330, -.500), vec4f(-.330, .200, -.300, -.800));
// Height, width at the start, width at the end.
const SHAPES = array<vec3f, FOLDS>(
  vec3f(.030, .022, .070), vec3f(.030, .022, .080), vec3f(.022, .020, .070),
  vec3f(.030, .022, .075), vec3f(.028, .022, .075), vec3f(.024, .020, .075),
  vec3f(.018, .030, .090), vec3f(.020, .030, .080), vec3f(.020, .060, .040), vec3f(.018, .070, .040),
  vec3f(.022, .020, .060), vec3f(.024, .020, .065), vec3f(.012, .040, .070),
  vec3f(.016, .060, .080), vec3f(.018, .060, .080));

struct Cut { body: f32, sleeve: f32, u: f32, v: f32 }
// The outline without the collar. x is folded to the right half.
fn cut(p: vec2f) -> Cut {
  let x = abs(p.x); let y = p.y; let b = puff(); let far = x - .52; let slant = -.17 - .385 * (1. + far / sqrt(far * far + .030));
  let top = (y - ridge(x) - .03 * b * sm(.5, .9, x)) / sqrt(1. + slant * slant);
  let wide = .492 + .020 * sm(-.2, -.95, y) - .012 * bump(y + .25, .35) + .110 * b * bump(y + .22, .50)
    + .006 * sin(y * 7. + 2. * sign(p.x)) * sm(.2, -.1, y);
  let low = -.940 + .030 * x * x + .045 * b * (1. - 3. * x * x) + .006 * sin(p.x * 11. + 1.);
  let body = smax(smax(x - wide, top, .02), low - y, .022);
  let s = turn2(vec2f(x, y) - SHOULDER, .10 * b * sat(x * 2.)); let u = dot(s, AXIS); let v = dot(s, vec2f(-AXIS.y, AXIS.x));
  let down = -v - .222 + .090 * u;
  let end = u - LONG + .10 * v * v;
  let sleeve = smax(max(max(top, down), .30 - x), end, .016);
  return Cut(body, sleeve, u, v);
}
// The arm hole: the seam between body and sleeve, positive on the sleeve.
// One line from the neck over the shoulder to the cuff.
fn ridge(x: f32) -> f32 { let t = x - .52; return .812 - .17 * (x - .2) - .385 * (t + sqrt(t * t + .030)); }
fn hole(x: f32, y: f32) -> f32 { return x - .478 + .16 * sq(y - .42) + .035 * bump(y - .46, .20) - .05 * sm(.3, .2, y); }

fn height(p: vec2f) -> f32 {
  var h = 0.; let calm = 1. - .75 * sat(puff());
  for (var i = 0; i < FOLDS; i++) {
    let l = LINES[i]; let s = SHAPES[i]; let d = l.zw - l.xy; let n2 = dot(d, d); let q = p - l.xy;
    let t = dot(q, d) / n2; let k = sat(t);
    // A fold hangs a little: it is bowed downwards.
    let o = (q.x * d.y - q.y * d.x) / sqrt(n2) * sign(d.x) - .18 * k * (1. - k) * abs(d.x);
    let w = mix(s.y, s.z, k); let e = o / w; let past = (t - k) * sqrt(n2) / max(w, .08);
    // A ridge with a hollow above it.
    h += s.x * (exp(-e * e) - .6 * exp(-sq(e + 1.5))) * exp(-past * past) * sq(1. - k * k) * sm(-.5, .12, t);
  }
  let x = abs(p.x); let arm = hole(x, p.y);
  h *= calm;
  // Round towards the sides, and seams that draw the cloth in.
  let c = cut(p); let in_ = -smin(c.body, c.sleeve, .06);
  h += (.050 + .05 * sat(puff())) * (1. - exp(-max(in_, 0.) / .075));
  h -= .010 * exp(-sq(arm / .012)) * sm(.24, .34, p.y);
  h += .16 * sat(puff()) * (1. - sq(p.x / .5)) * bump(p.y + .2, .6);
  // The wind runs through it.
  h += .018 * m.warm * sin(p.x * 7. + p.y * 4. - m.time * 6.) * sm(.5, -.7, p.y);
  return h;
}

fn blue(v: f32) -> vec3f {
  var c = mix(hex(0x15407Eu), hex(0x2766B4u), sm(.0, .30, v)); c = mix(c, hex(0x3F8BDDu), sm(.22, .52, v));
  c = mix(c, hex(0x64AAF2u), sm(.46, .78, v)); return mix(c, hex(0xA2D3FFu), sm(.74, 1.08, v));
}
fn navy(v: f32) -> vec3f {
  var c = mix(hex(0x07122Fu), hex(0x10265Au), sm(.0, .38, v)); c = mix(c, hex(0x1C3E86u), sm(.32, .70, v)); return mix(mix(c, hex(0x4A74C4u), sm(.70, 1.1, v)), hex(0x2A55ABu), .6 * m.small);
}
const LEAF = array<vec2f, 4>(vec2f(.196, .922), vec2f(.350, .770), vec2f(.168, .515), vec2f(.010, .705));
// The collar, one half: distance to its edge, and to the two outer sides only.
fn leaf(p: vec2f) -> vec2f {
  var d = -9.; var o = -9.; 
  for (var i = 0u; i < 4u; i++) {
    let a = LEAF[i]; let b = LEAF[(i + 1u) & 3u]; let e = b - a; let l = length(e); let q = p - a; let t = dot(q, e) / (l * l);
    let bow = array<f32, 4>(.022, -.012, -.004, .020)[i];
    let k = (-q.x * e.y + q.y * e.x) / l - bow * 4. * t * (1. - t);
    d = smax(d, k, .012); if (i == 1u || i == 2u) { o = max(o, k); }
  }
  return vec2f(d, o);
}
fn over(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(mix(a.rgb, c * 1., k), a.a + k * (1. - a.a)); }

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; var q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  q = turn2(q, .035 * m.warm * sin(m.time * 2.1) - .03 * m.act);
  // It hangs from the shoulders and swings below; seen from the side it is a shallow barrel.
  let low = sm(.7, -.95, q.y); let wind = m.warm * sin(m.time * 3.2 - q.y * 2.6);
  q.x -= low * (.045 * wind + .05 * m.act); q.y -= .018 * low * m.warm * sin(m.time * 5. + q.x * 5.);
  let c = cos(m.look.x); let t = sin(m.look.x); var p = q / vec2f(c, cos(m.look.y));
  for (var i = 0; i < 3; i++) { let z = .20 * (1. - p.x * p.x); p = vec2f((q.x - z * t) / c, (q.y + z * sin(m.look.y)) / cos(m.look.y)); }
  let x = abs(p.x); let y = p.y; let fine = 1. - m.small;
  let u = cut(p); let shape = min(u.body, u.sleeve); let l = leaf(vec2f(x, y));
  // The back of the neck stands behind the opening.
  let nape = max(max(y - .932 + .35 * x * x, x - .20), .60 - y);
  let all = min(min(shape, l.x), nape); if (all > px) { return vec4f(0); }

  let e = max(px, .004); var hs = vec3f(0.); let three = 3 + min(i32(m.res), 0);
  for (var i = 0; i < three; i++) { let k = vec2f(f32(i == 1), f32(i == 2)); hs += height(p + k * e) * vec3f(1. - k.x - k.y, k); }
  let g = (hs.yz - hs.x) / e;
  let n = normalize(vec3f(-g + vec2f(sin(m.look.x), 0.) * .4, 1.)); let light = dot(n, KEY);
  let grain = (noise(p * vec2f(150., 120.)) - .5 + .8 * (noise(p * 55.) - .5)) * fine;
  var v = .50 + .95 * (light - .67) + .13 * y + .030 * grain;
  let arm = hole(x, y); let on_arm = u.body > 0. || (arm > 0. && y > .2);
  // Short shades: under the arm and beside the seam.
  v -= .10 * exp(-abs(arm) / .012) * step(.24, y) * step(y, .8) * fine;
  if (on_arm) { v -= .10 * exp(-max(arm, 0.) / .05) + .10 * sm(.02, -.22, u.v); }
  v -= .26 * exp(min(shape, 0.) / .016) * mix(1., .35, sm(.3, .8, y));
  var col = blue(v);
  // Seams: two rows of stitches along the hem, one beside the arm hole.
  let hem = y + .940 - .030 * x * x; let row = min(abs(hem - .075), abs(hem - .092));
  let dash = sm(.30, .22, abs(fract(p.x / .024) - .5));
  v -= .10 * exp(-sq((hem - .068) / .008)) * fine;
  col = blue(v); col = mix(col, blue(v + .20), sm(.0045, .0015, row) * dash * .8 * fine);
  let dash2 = sm(.30, .22, abs(fract(y / .022) - .5));
  col = mix(col, blue(v + .18), sm(.004, .0015, abs(arm + .022)) * dash2 * .7 * step(.33, y) * step(y, .76) * fine);
  // Cuffs of ribbed knit.
  let cuff = u.u - LONG + .10 * u.v * u.v + .085;
  if (on_arm) {
    let rib = cos(u.v * TAU / .0165) * fine;
    var w = navy(.42 + 1.1 * (light - .67) + .14 * sm(-.2, .2, u.v) + .05 * rib - .30 * exp(min(u.sleeve, 0.) / .010));
    w = mix(w, hex(0xDCE8F8u) * (.72 + .3 * light), sat(.5 + (.006 - abs(cuff - .024)) / px) * fine);
    col *= 1. - .22 * exp(min(cuff, 0.) / .012);
    col = mix(col, w, sat(.5 + cuff / px));
  }
  // Placket and buttons.
  let slit = box2(p - vec2f(0., .440), vec2f(.052, .250), .006);
  if (slit < .05) {
    col = mix(col, col * vec3f(.72, .76, .84), .8 * exp(-max(slit, 0.) / .010) * step(0., slit) * sm(-.08, .02, .28 - y + p.x));
    let on = sat(.5 - slit / px);
    var w = blue(.58 + .75 * (light - .67) + .10 * y + .03 * grain + .10 * exp(slit / .008) - .12 * sm(.6, 1., abs(p.x) / .05));
    w = mix(w, blue(.86), sm(.004, .0015, abs(slit + .010)) * dash2 * .7 * fine);
    col = mix(col, w, on);
    for (var i = 0; i < 3; i++) {
      let b = p - vec2f(0., .515 - .105 * f32(i)); let r = length(b);
      col = mix(col, blue(.12), .55 * exp(-max(length(b + vec2f(0., .008)) - .020, 0.) / .007));
      var k = mix(hex(0xB9C6D8u), hex(0xFAFCFFu), sm(-.022, .018, b.y - .3 * b.x)); k = mix(k, hex(0x93A4BCu), sm(.013, .016, r) * sm(.020, .017, r) * .5);
      let eyes = min(length(abs(b) - .0052), 1.) - .0026; k = mix(k, hex(0x3A5078u), sat(.5 - eyes / px) * fine);
      col = mix(col, k, sat(.5 - (r - .0215 - .006 * m.small) / px));
    }
  }
  var a = sat(.5 - shape / px);
  // The opening: the inside of the back, then the collar behind the neck.
  let v_line = (x - .56 * (y - .585)) * .87;
  let mouth = max(v_line, y - .94);
  if (nape < px) {
    let inside = mix(blue(.10), blue(.30), sm(.86, .62, y) * .8);
    let band = y - .800 + .55 * x * x;
    var w = mix(inside, navy(.30 + .05 * cos(x * 380.) * fine + .30 * sm(.86, .915, y)), sat(.5 + band / px));
    // A small label is sewn in under the band.
    let tag = box2(p - vec2f(0., .765), vec2f(.042, .026), .004);
    w = mix(w, hex(0xDCE4F0u) * (1. - .25 * sm(.76, .80, y)), sat(.5 - tag / px) * fine);
    w *= 1. - .35 * exp(min(band, 0.) / .02) * step(band, 0.);
    let k = sat(.5 - nape / px) * sat(.5 - mouth / px); col = mix(col, w, k); a = max(a, k);
  }
  // Shade of the collar on the cloth, then the collar.
  let under = leaf(vec2f(x, y + .020)).x;
  col = mix(col, blue(.02), .55 * exp(-max(under, 0.) / .018) * step(y, .84));
  if (l.x < px) {
    let ribs = cos((x * .73 + y * .52) * TAU / .0165) * fine;
    // It rolls over at the neck: light on the roll, darker towards the outer edge.
    let roll = (-.0 + (x - .098) * .81 - (y - .822) * .58);
    var w = .44 + .24 * bump(roll - .045, .075) - .10 * sm(.05, .22, roll) + .10 * (y - .7) + .045 * ribs - .10 * sign(p.x) * 1.;
    w -= .25 * exp(min(l.x, 0.) / .008);
    var k = navy(w + .10 * sin(m.look.x) * sign(p.x));
    k = mix(k, hex(0xDCE8F8u) * (.90 - .10 * sign(p.x)), sat(.5 + (.0055 - abs(l.y + .034)) / px) * step(l.x, -.030) * fine);
    let o = sat(.5 - l.x / px); col = mix(col, k, o); a = max(a, o);
  }
  return vec4f(col * a, a);
}
