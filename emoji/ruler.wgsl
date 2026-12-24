//! name: Ruler
//! char: 📏
//! kind: march
//! zoom: 1.045
//! turn: 0.42
//! idle: 1
//! poke: flip=1.9

const STEP = .85;
const HALF = vec3f(1.075, .345, .052);
const FOLD = -.045;          // where the bevel begins
const UNIT = .325;           // one centimetre
const HOLE = vec2f(-.915, -.205);
// Bent on the edge of a table, let go, and swinging to rest.
fn pluck() -> f32 {
  let f = m.flip; let g = max(f - .20, 0.);
  return select(cos(g * 66.) * exp(-g * 5.2) * sm(1., .82, f), sm(.02, .19, f), f < .20);
}
fn aside() -> f32 { let f = m.flip; return sm(.0, .17, f) * sm(.98, .66, f); }
fn pose() -> mat3x3f {
  let side = aside();
  return rz(-.825 + .02 * m.warm * sin(m.time * 2.3) + .045 * side) * rx(-.40 - .62 * side) * ry(-.10);
}
fn map(o: vec3f) -> f32 {
  let size = 1.02 + .165 * aside() + .02 * m.warm; let at = o * size;
  let l = max(at.x + .45, 0.);
  let p = vec3f(at.xy, at.z - .235 * l * l * pluck());
  let q = abs(p) - HALF + .010;
  let w = length(max(q, vec3f(0))) + min(max(q.x, max(q.y, q.z)), 0.) - .010;
  // The bevel falls to a thin edge.
  let slant = (p.z - HALF.z + (p.y - FOLD) * .20) * .9806;
  return max(smax(w, slant, .0015), .050 + .012 * m.small - length(p.xy - HOLE)) / size;
}
// Part of a circle around c, from angle a on for w either way.
fn bow(p: vec2f, c: vec2f, r: f32, a: f32, w: f32) -> f32 {
  let q = turn2(p - c, -a); let t = clamp(atan2(q.y, q.x), -w, w);
  return length(q - r * vec2f(cos(t), sin(t)));
}
// The digits 1 to 5, 2 high, distance to the middle of the stroke.
fn digit(p: vec2f, n: i32) -> f32 {
  switch n {
    case 1: { return min(seg(p, vec2f(.12, -1.), vec2f(.12, 1.)), seg(p, vec2f(.12, 1.), vec2f(-.36, .58))); }
    case 2: { return min(min(bow(p, vec2f(0., .44), .56, 1.125, 1.775), seg(p, vec2f(.44, .10), vec2f(-.56, -1.))), seg(p, vec2f(-.56, -1.), vec2f(.60, -1.))); }
    case 3: { return min(bow(p, vec2f(-.02, .525), .475, .45, 2.10), bow(p, vec2f(-.02, -.475), .525, -.45, 2.10)); }
    case 4: { return min(min(seg(p, vec2f(.24, -1.), vec2f(.24, 1.)), seg(p, vec2f(.24, 1.), vec2f(-.62, -.45))), seg(p, vec2f(-.62, -.45), vec2f(.62, -.45))); }
    default: { return min(min(seg(p, vec2f(.48, 1.), vec2f(-.38, 1.)), seg(p, vec2f(-.38, 1.), vec2f(-.46, .10))), bow(p, vec2f(-.02, -.36), .64, -.10, 2.40)); }
  }
}
fn ink(p: vec2f) -> f32 {
  let x = p.x / UNIT; let top = HALF.y - p.y;
  if (m.small > .5) {
    let k = abs(x - round(x)) * UNIT;
    return sat(.5 - max(k - .034, top - .30) / .02) * step(abs(x), 3.2);
  }
  let i = round(x * 10.); let a = abs(i);
  var long = .085; if (a % 5. < .5) { long = .125; } if (a % 10. < .5) { long = .165; }
  let d = max(abs(x * 10. - i) * UNIT * .1 - .0054, top - long);
  var c = sat(.5 - d / .004) * step(a, 30.5);
  let n = round(x);
  if (abs(n) < 2.5) {
    let q = (vec2f((x - n) * UNIT, .250 - top) ) / .052;
    c = max(c, sat(.5 - (digit(q, i32(n) + 3) - .150) * .052 / .004));
  }
  return c;
}
// Boxwood from dark (0) to light (1).
fn wood(v: f32) -> vec3f {
  var c = mix(lin(0x5E3208u), lin(0xA0641Cu), sm(.0, .30, v)); c = mix(c, lin(0xD29A48u), sm(.24, .54, v));
  c = mix(c, lin(0xEBC078u), sm(.48, .78, v)); return mix(c, lin(0xFBE2ACu), sm(.74, 1.02, v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p * (1.02 + .165 * aside() + .02 * m.warm); let s = to_world(p).xy;
  let nz = h.nl.z;
  // Fibres run along it; at the ends they are cut.
  let end = sm(.6, .8, abs(h.nl.x)) * step(nz, .5);
  let warp = p.y + .025 * noise(vec2f(p.x * 1.1 + 3., 1.)) ;
  var g = noise(vec2f(p.x * 2.2 + 7., warp * 46. + p.z * 30.)) * .55 + noise(vec2f(p.x * 5. + 1., warp * 120. + p.z * 80.)) * .45;
  g = mix(g, noise(p.yz * vec2f(60., 90.)), end) - .5;
  let slide = dot(s, vec2f(.62, -.62)) + 1.3 * h.n.x - .9 * m.warm * sin(m.phase * 1.7);
  let sheen = bump(slide + .30, .34);
  let slope_ = sm(-.004, .004, p.y - FOLD) * step(.5, nz);
  var v = mix(.56, .80, slope_) + .14 * s.y + .16 * sheen;
  // Side and end faces by the light they get.
  v = mix(v, .30 + .34 * sm(-.5, .6, h.key), sm(.7, .5, nz));
  v += g * .20 * (1. - m.small);
  // Upper edges and the fold carry a thin light line.
  v += .20 * bump(p.y - FOLD + .002, .006) * step(.5, nz) * (1. - m.small);
  var c = wood(v);
  if (nz > .5) {
    let a = ink(p.xy);
    c = mix(c, lin(0x2C1808u) + .05 * sheen, a * .92);
  }
  return c * mix(vec3f(.42, .30, .20), vec3f(1), h.ao);
}
