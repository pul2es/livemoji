//! name: Money mouth
//! char: 🤑
//! kind: free
//! turn: 0.38
//! zoom: 1.04
//! poke: squash=-1.0 act=5 flip=2.3

// The head is a ball of radius BALL around MID; all on it is measured in its radius.
const BALL = .930;
const MID = vec2f(.0, .070);
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.1) + .035 * m.act); }

// ---- The click, told in the time of `flip`.
// The reels turn whole rounds; the right one lands later. Both ease in with a small bounce.
const ROUND = .530;
fn reel(right: bool) -> f32 {
  let stop = select(.42, .58, right); let t = sat(m.flip / stop); let k = select(3., 4., right);
  let go = 1. - (1. - t) * (1. - t) * (1. - t);
  return k * go * ROUND - .055 * sin(sat((m.flip - stop) / .13) * 9.4) * sm(stop + .13, stop, m.flip) * step(stop, m.flip);
}
fn whirl(right: bool) -> f32 { let stop = select(.42, .58, right); return sm(0., .04, m.flip) * sm(stop * .72, stop * .40, m.flip); }
fn joy() -> f32 { return sm(.55, .68, m.flip) * sm(1., .82, m.flip) + .25 * m.warm; }
// How far the note is out: drawn in, then shot out past its rest.
fn shot() -> f32 {
  let f = m.flip; if (f >= 1.) { return 1.; }
  let u = f - .60;
  return select(1. - .55 * sm(.0, .16, f), 1. - .55 * exp(-u * 22.) * cos(u * 42.), u > 0.);
}

// ---- The sign: two round bowls joined by a slanting spine, and a thin bar.
fn dollar(p0: vec2f, half: f32, thin: f32) -> f32 {
  let e = vec2f(p0.x / 1.22, p0.y); let p = select(e, -e, p0.y < 0.);
  let q = p - vec2f(0, .092); let foot = vec2f(-.0414, .0259); let a = atan2(q.y, q.x);
  var d = abs(length(q) - .078);
  if (a > -2.13 && a < .36) { d = length(q - .078 * vec2f(cos(.36), sin(.36))); }
  return min(min(d, seg(p, -foot, foot)) - half, box2(p0, vec2f(thin, .214), thin * .7));
}

const EYE = vec2f(.335, .115);
const TALL = 1.10;
const WINDOW = .285;
fn drum(right: bool) -> f32 { let stop = select(.42, .58, right); return sm(0., .05, m.flip) * sm(stop + .15, stop - .02, m.flip); }
fn sign_(p: vec2f) -> f32 {
  let right = p.x > 0.; let o = (p.y - EYE.y) / WINDOW;
  // While it runs the sign lies round a drum, so it narrows away above and below.
  let bent = asin(clamp(o, -.98, .98)) * WINDOW;
  var y = mix(p.y - EYE.y, bent, drum(right)) + reel(right); y -= ROUND * floor(y / ROUND + .5);
  let k = TALL * (1. + .10 * joy() + .10 * m.small);
  return dollar(vec2f(p.x - select(-EYE.x, EYE.x, right), y) / k, .0185 + .010 * m.small, .0110 + .008 * m.small) * k * .9 + max(abs(o) - .97, 0.) * 2.;
}
fn mouth(p: vec2f) -> f32 {
  let j = joy(); let q = p - vec2f(0, -.150);
  let o = ellipse(q, vec2f(.545, .470 + .03 * j) + .01 * m.small);
  // The upper lip hangs a little; the corners turn up.
  return smax(o, (q.y - (-.130 + .30 * q.x * q.x)) * .96, .030);
}
fn feat(p: vec2f) -> f32 {
  if (p.y < -.13) { return mouth(p); }
  let j = joy();
  let brow = arc(vec2f(abs(p.x), p.y), vec2f(.400, .275 + .05 * j), .300, .62, .10, .040, .013) - .010 * m.small;
  return min(min(brow, sign_(p)), mouth(p));
}
var<private> teeth: vec4f;
fn dents(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let low = sm(-.12, -.18, f.y); let deep_at = par * mix(.012, .050, low);
  var g = vec2f(0); var d = 0.; var roof = 0.; var fd = 0.; let looks = 6 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + deep_at * f32(i > 3) + up * .036 * f32(i == 4));
    g += o * x; d += x * f32(i == 3); roof -= x * f32(i == 4); fd += x * f32(i == 5);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let e = max(d, 0.);
  let c = col + vec3f(.0, .09, .07) * exp(-e * e / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + fd / px * .7)) * (1. - .24 * m.small);
  // While the reels run the sign blurs.
  let in_eye = 1. - low; let blur = in_eye * step(abs(f.y - EYE.y), WINDOW + .02) * max(whirl(f.x > 0.) * .45, drum(f.x > 0.) * sm(.55, .95, abs(f.y - EYE.y) / WINDOW));
  if (low > .5) {
    let at = f + par * .050; var t = mix(hex(0x451005u), hex(0x8A3412u), sm(-.30, -.64, at.y));
    t *= mix(.75, 1., sm(.0, .06, roof));
    let lip = mouth(f + par * .022); let te = smax(lip + .016, -(f.y + par.y * .022 + .374 - .28 * f.x * f.x), .022);
    t = mix(t, t * .50, sm(.060, 0., te));
    var w = mix(hex(0xC6C9CEu), hex(0xFBFBFAu), sm(.0, .055, roof + .012));
    w = mix(w, hex(0xC9CDD4u), max(sm(.28, .50, abs(f.x)) * .8, sm(-.030, .0, te) * .30) * (1. - .5 * m.small));
    t = mix(t, w, sat(.5 - te / px)); teeth = vec4f(w, sat(.5 - te / px) * sat(.5 - (d + .010) / px));
    fl = mix(fl, t, sat(.5 - (d + .010) / px));
  }
  return mix(c, fl, sat(.5 - d / px) * (1. - blur));
}

// ---- The note: a slip of paper that slides out under the teeth, bends over the lower lip and
// hangs down whichever way the head turns.
var<private> root: vec2f;    // where it comes out, on the screen
var<private> lip: vec2f;     // where it bends
var<private> tip: f32;       // how low it reaches
var<private> wide: f32;
fn on_head(p: vec2f) -> vec2f { return to_world(vec3f(p, sqrt(max(1. - dot(p, p), 0.)))).xy; }
fn hang() {
  root = on_head(vec2f(0, -.345)); lip = on_head(vec2f(0, -.635));
  let full = max(lip.y - .425, -1.110);
  tip = mix(root.y, full, shot()); wide = .212 + .015 * m.small;
}
fn blow(y: f32) -> f32 {
  let k = sat((lip.y + .04 - y) / .40);
  return k * (.040 * m.warm * sin(m.time * 6.5 - k * 3.2) + .075 * m.act * sin(1.2 + k * 3.));
}
// x: across, y: up from its end, z: distance.
fn note(q: vec2f) -> vec3f {
  let k = sat((q.y - lip.y) / (root.y - lip.y)); let x = q.x - mix(lip.x, root.x, k * k) - blow(q.y);
  let y = q.y - tip; let w = wide * (1. + .10 * sat((lip.y - q.y) / .42)); let high = root.y + .02 - tip;
  return vec3f(x, y, box2(vec2f(x, y - high * .5), vec2f(w, high * .5), min(select(.120, .010, y > high * .5), high * .5)));
}
fn paper(under: vec4f, q: vec2f, px: f32) -> vec4f {
  let n = note(q); if (n.z > px) { return under; }
  let u = n.x / wide; let hang_ = (lip.y - q.y) / .36;
  // Lit on the bend and where the end lifts, darker where it turns under.
  let e = .02; let turn = (blow(q.y + e) - blow(q.y - e)) / (2. * e);
  var v = .47 + .40 * bump(hang_ - .10, .30) + .16 * bump(hang_ - 1.12, .22) - .75 * turn;
  v -= .10 * u + .20 * u * u - .10 * m.small;
  v += .65 * bump(hang_ + .35 * u - mix(-1., 2.2, sm(.72, .97, m.flip)), .20) * step(m.flip, .999);
  var c = mix(hex(0x1C8A22u), hex(0x3DB52Cu), sm(.05, .42, v)); c = mix(c, hex(0x7BDB48u), sm(.34, .72, v)); c = mix(c, hex(0xBDF37Cu), sm(.68, 1.10, v));
  // Print: the sign, and a fine frame that follows the edge.
  let ink = mix(hex(0x083512u), hex(0x12541Au), sm(.2, .9, v));
  let d = dollar(vec2f(n.x, n.y - .285) / 1.06, .0195 + .010 * m.small, .0115 + .008 * m.small) * 1.06;
  c = mix(c, ink, sat(.5 - (abs(n.z + .034) - .0045) / px) * .62 * (1. - m.small));
  c = mix(c, ink, sat(.5 - d / px));
  // The edge, and the dark of the mouth.
  c = mix(c, hex(0x11701Cu), sm(-.022, .002, n.z) * .75);
  c = mix(c, c * vec3f(.24, .22, .16), sm(lip.y + .06, root.y - .03, q.y) * .95);
  return mix(under, vec4f(c, 1), sat(.5 - n.z / px));
}

fn render(at: vec2f, px0: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let px = px0 / BALL; var q = q0; var out = vec4f(0);
  hang();
  let r = length(q); let a = sat((1. - r) / px + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q); var seen = 0.;
    if (p.z > 0.) {
      let f = p.xy; let c = (vec2f(abs(f.x), f.y) - vec2f(.655, -.13)) / vec2f(.32, .26);
      let s = mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * (.40 + .15 * joy()));
      seen = sm(0., .12, p.z); col = mix(col, dents(s, f, f * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), seen);
    }
    let sh = note(q0 + vec2f(-.006, .036)).z;
    col = mix(col, col * vec3f(.72, .50, .30), sm(.050, -.02, sh) * .75);
    out = vec4f(col, 1) * a; teeth.a *= seen;
  }
  out = paper(out, q0, px);
  return mix(out, vec4f(teeth.rgb, 1), teeth.a);
}
