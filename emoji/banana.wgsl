//! name: Banana
//! char: 🍌
//! kind: free
//! zoom: 1.17
//! turn: 0.34
//! poke: act=4 hop=.5 flip=2.1

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
const STEP = .82;
const MID = vec2f(-.01, .035);
// The fruit bends around O; it is peeled from the point SPLIT on.
const O = vec2f(.80, .72);
const BEND = 1.25;
const OUT = vec2f(-.766, -.643);     // from O to the split
const UP = vec2f(-.643, .766);       // along the fruit there
const LONG = 1.10;                   // the bare fruit
const REST = 1.32;                   // the part still in its peel
const ROOT = .218;

fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.7)) * rx(.22); }

// ---- Three flaps at once. How far each is open: 1 hangs, 0 lies on the fruit.
fn opened() -> vec3f {
  let f = m.flip; let k = vec3f(0, 2, 1);
  let shut = sm(.02, .22, f); let t = max(vec3f(f) - .30 - .15 * k, vec3f(0));
  let back = 1. - exp(-t * 16.) * cos(t * 24.);
  let o = select(vec3f(1), mix(vec3f(1. - shut), back, step(vec3f(.0001), t)), f < 1.);
  return max(o + m.warm * .045 * sin(m.time * vec3f(2.3, 2.9, 1.9) + k) + .10 * m.act * cos(m.time * 13. + k), vec3f(.03));
}
const L1 = vec3f(.40, .66, .44);      // length and turn of the first bow
const A1 = vec3f(2.0, 2.25, 2.1);
const L2 = vec3f(.80, .62, .56);      // and of the rest
const A2 = vec3f(.30, .85, .35);
const DRIFT = vec3f(-.30, .0, .10);   // how far they hang to the side
// What all points of the picture share.
var<private> SHUT: vec3f; var<private> TA: vec3f; var<private> TB: vec3f; var<private> RA: vec3f; var<private> RB: vec3f; var<private> CE: vec3f; var<private> SE: vec3f;
fn ready() {
  let o = opened(); SHUT = 1. - smoothstep(vec3f(0), vec3f(.55), o); TA = A1 * o; TB = A2 * o; RA = L1 / TA; RB = L2 / TB; CE = cos(TA); SE = sin(TA);
}
// Where they lean, around the fruit: .95 (to us and outwards), 2.80 and 5.45 radians.
const CA = vec3f(0.5817, -0.9422, 0.6725); const SA = vec3f(0.8134, 0.3350, -0.7401);
struct Flap { d: vec3f, face: vec3f, along: vec3f, side: vec3f, rim: vec3f }
fn flaps(p: vec3f, bent: vec3f) -> Flap {
  let c = SHUT;
  // Shut they follow the fruit, and so do their roots at any time.
  let g = max(c, vec3f(sm(.20, -.02, p.y) * sm(.55, .30, length(p.xz)))); let x = mix(vec3f(p.x), vec3f(bent.x), g); let v = mix(vec3f(p.y), vec3f(bent.y), g);
  let tip = max(v - .45, vec3f(0));
  let u = x * CA + p.z * SA - ROOT + c * .30 * tip * tip; let w0 = p.z * CA - x * SA;
  // Each strip is a tight bow and then a wide one: which of them is nearer?
  let b = step(vec3f(0), v * CE - (RA - u) * SE); let r = mix(RA, RB, b);
  let du = RA - (RA - RB) * CE * b - u; let dv = v - (RA - RB) * SE * b;
  let mid = mix(TA * .5, TA + TB * .5, b); let cm = cos(mid); let sn = sin(mid);
  let s = L1 * b + (atan2(dv * cm - du * sn, du * cm + dv * sn) + mix(TA, TB, b) * .5) * r;
  let t = saturate(s / (L1 + L2)); let t2 = t * t; let w = w0 - DRIFT * t2 * (1. - c);
  let wide = .035 * m.small + (.206 + .31 * t - .43 * t2);
  // Round like the fruit at the root, flatter where it hangs.
  let n = r - sqrt(du * du + dv * dv); let nr = n + ROOT; let round_ = sqrt(nr * nr * step(vec3f(0), nr) + w * w) + min(nr, vec3f(0)) - ROOT;
  // Shut they lap over each other.
  let hang = smoothstep(vec3f(.0), vec3f(.22), s); let k = mix(vec3f(2.1), vec3f(.8), t * (1. - c)); let low = min(s, vec3f(0));
  let face = mix(round_, n + k * w * w, hang) + (2.5 + .6 / RA) * low * low - vec3f(.036, .0, .018) * c * hang;
    // Its end is round.
  let e = (abs(w) - wide) * .78; let ea = max(e + .085, vec3f(0)); let eb = max(s - L1 - L2 + .085, vec3f(0));
  let far = max(max(e, sqrt(ea * ea + eb * eb) - .085), -.12 - s); let h = abs(face) / sqrt(1. + 4. * hang * k * k * w * w) - .013;
  let ox = max(far + .008, vec3f(0)); let oy = max(h, vec3f(0));
  return Flap(sqrt(ox * ox + oy * oy) + min(max(far + .008, h), vec3f(0)) - .013, face, s, w / wide, far);
}
// Place along the fruit: outwards from its middle line, up from the split, towards us.
fn flat_(p: vec3f) -> vec3f { let q = p.xy - O - BEND * OUT; return vec3f(dot(q, OUT), dot(q, UP), p.z); }
fn bent(p: vec3f) -> vec3f { let q = p.xy - O; let a = dot(q, OUT); let b = dot(q, UP); return vec3f(length(q) - BEND, BEND * atan2(b, a), p.z); }
// Five soft edges run along it.
fn five(q: vec3f) -> f32 { let c = (.97 * q.x + .24 * q.z) / length(q.xz + .0001); let d = c * c; return c * (5. + d * (16. * d - 20.)); }
fn bare(q: vec3f, f: f32) -> f32 {
  let t = sat(q.y / LONG); let r = .200 - .042 * t * t; let e = max(q.y - (LONG - .24), 0.) / .24 * r;
  return (length(vec3f(length(q.xz), e, min(q.y + .1, 0.))) - r - .0030 * f * sm(1., .6, t)) * .95;
}
fn peel(q: vec3f, f: f32) -> f32 {
  let t = sat(-q.y / REST); let r = (ROOT + .0262) * (1. - .73 * t * t * t * t) + .014 - .014 * cos(TAU * t);
  return smax(length(q.xz) - r * (1. + .050 * f * sm(.03, .30, t)), max(q.y - .05, -REST - q.y), .025) * .88;
}
// What `map` found at the last point, for `shade`.
var<private> F: Flap; var<private> B: vec3f; var<private> PE: f32; var<private> BA: f32; var<private> FV: f32;
fn map(p: vec3f) -> f32 {
  B = bent(p); F = flaps(flat_(p), B); FV = five(B); PE = peel(B, FV); BA = bare(B, FV);
  return min(min(PE, min(F.d.x, min(F.d.y, F.d.z))), BA);
}
fn yellow(v: f32) -> vec3f {
  var c = mix(lin(0x9A5A02u), lin(0xD9960Au), sm(.0, .30, v)); c = mix(c, lin(0xF8C31Cu), sm(.24, .56, v));
  c = mix(c, lin(0xFFDB3Eu), sm(.50, .78, v)); return mix(c, lin(0xFFEE86u), sm(.80, 1.02, v));
}
fn cream(v: f32) -> vec3f {
  var c = mix(lin(0x9A6C3Cu), lin(0xCFA870u), sm(.0, .32, v)); c = mix(c, lin(0xE8CC98u), sm(.26, .62, v));
  return mix(c, lin(0xFFF3D8u), sm(.58, 1., v)) * (1. - .20 * m.small * vec3f(.6, 1., 1.6));
}
fn shade(h: Hit) -> vec3f {
  let b = B; let f = F; let fine = 1. - m.small;
  let k = select(select(vec3f(0, 0, 1), vec3f(0, 1, 0), f.d.y <= f.d.z), vec3f(1, 0, 0), f.d.x <= min(f.d.y, f.d.z));
  let fd = dot(f.d, k); let face = dot(f.face, k); let along = dot(f.along, k); let side = dot(f.side, k); let rim = dot(f.rim, k);
  let pe = PE; let ba = BA; let v = sm(-.80, 1., h.key);
  var c = vec3f(0); let on = ba < min(pe, fd);
  // Soft strings along the fruit and along the inside of the peel.
  let at = select(vec2f(side * 5., along * 1.4), vec2f(b.z / .2 * 4., b.y * 2.), on); var g = 0.;
  for (var i = 0; i < 2 + min(i32(m.res), 0); i++) { g += .5 * noise(at * (1. + 1.7 * f32(i)) + 9. * f32(i)); }
  if (ba < min(pe, fd)) {
    c = cream(v * 1.02 + .035 * FV + .10 * (g - .5) * fine);
    c = mix(c, lin(0xB98A50u), pow(h.edge, 2.5) * .45);
    c = mix(c, c * lin(0xE0B070u), sm(.22, .0, b.y) * .6);
    return c * mix(vec3f(.52, .36, .20), vec3f(1), h.ao);
  }
  var s = yellow(v + .03 * FV);
  s += lin(0xFFF4B0u) * bump(h.n.y - .60 + .15 * h.n.x, .13) * sm(.2, .6, h.n.z) * sm(-.02, -.55, b.y) * .15;
  s = mix(s, lin(0xB06A04u), pow(h.edge, 2.6) * .45);
  // The neck turns green-brown, its cut end is dark.
  let t = -b.y / REST;
  s = mix(s, s * lin(0xD8C060u), sm(.72, .92, t) * .5); s = mix(s, mix(lin(0x2E1A08u), lin(0x7A5024u), v), sm(.945, .985, t));
  var i = cream(v * .92 + .16 * (g - .5) * fine - .02);
  i = mix(i, lin(0xB8824Au), pow(h.edge, 2.) * .40);
  i = mix(i, lin(0xEFC04Eu), sm(-.030, .0, rim) * .8);
  c = mix(s, i, sm(.004, -.006, face) * step(fd, pe));
  return c * mix(vec3f(.52, .32, .12), vec3f(1), h.ao);
}

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
// One loop marches the beam of the pixel and its samples, one looks around the point;
// so it compiles faster than kind `march`.
fn render(on: vec2f, px: f32) -> vec4f {
  ready(); let s = m.squash; let none = min(i32(m.res), 0); let d = to_local(vec3f(0, 0, -1)); 
  // It stands back a little while the flaps swing past the border.
  let far = 1. + .10 * select(0., sm(0., .07, m.flip) * sm(.98, .75, m.flip), m.flip < 1.);
  let at = on * far - MID - vec2f(1.5 * (far - 1.), 0.); let mid = at + (spot.at - on) * far;
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.)); let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  let wide = spot.r * max(sqrt(s), 1. / s) * far; var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .70); var h = 1.;
  for (var i = 0; i < 120 + none; i++) {
    if (t > 3.1) { break; }
    h = map(select(o, o0, beam) + d * t) * STEP;
    if (beam) { if (h - wide < .002) { beam = false; spot.start = t; h = 1.; } else { t += h - wide; } continue; }
    if (h < .0006) { break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (h > .006) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; let known = abs(t - air.y) < .015;
  for (var i = 0; i < 10 + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    if (known && i > 3 && i < 9) { continue; }
    let v = map(p + select(select(nl * far, c * .0007, i < 4), vec3f(0), i == 9));
    if (i < 4) { g += c * v; if (i == 3) { nl = normalize(g); } } else if (i < 9) { shut += max(far - v, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * shut), t); }
  let n = to_world(nl);
  let c = shade(Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), air.x, 1. - sat(n.z)));
  return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
