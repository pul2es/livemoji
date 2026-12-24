//! name: Bullseye
//! char: 🎯
//! kind: march
//! zoom: 1.135
//! turn: 0.32
//! idle: 1
//! poke: flip=0.9

const STEP = .9;
const FACE = .17;                       // height of the front of the board
const AXIS = vec3f(.4205, .5507, .7210);    // the way back along the dart
// The dart is pulled out, strikes, and stays.
fn pull() -> f32 {
  let f = m.flip; let back = sm(0., .22, f) * (1. - sq(sat((f - .26) / .10)));
  return .13 * back;
}
fn hit() -> f32 { let t = max(m.flip - .36, 0.); return step(.36, m.flip) * exp(-t * 7.) * (1. - sm(.85, 1., m.flip)); }
fn pose() -> mat3x3f {
  let s = hit() * sin((m.flip - .36) * 62.) + .25 * m.warm * sin(m.time * 2.) * .3;
  return ry(.40) * rx(-.15 + .17 * s) * rz(.07 * s);
}
const MID = vec3f(-.075, -.055, 0);
fn board(at: vec3f) -> f32 {
  let p = at - MID;
  let r = length(p.xy); let w = vec2f(r - .925, abs(p.z) - FACE) + .10;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .10;
}
// The dart along +y, its point at the origin; it bends when it quivers.
fn frame(v: vec3f) -> vec3f { let u = normalize(cross(AXIS, vec3f(-.5, .8, 0))); return vec3f(dot(v, u), dot(v, AXIS), dot(v, cross(u, AXIS))); }
fn straight(p: vec3f) -> vec3f { return frame(p - MID - vec3f(0, 0, FACE - .06) - AXIS * pull()); }
fn quiver() -> f32 { return hit() * sin((m.flip - .36) * 95.) * .13 + .012 * m.warm * sin(m.time * 9.); }
fn dart_at(p: vec3f) -> vec3f { var d = straight(p); d.x -= quiver() * d.y * d.y; return d; }
fn big() -> f32 { return 1. + .45 * m.small; }
fn needle(q: vec3f) -> f32 { return max(length(q.xz) - (.012 + .06 * sat(q.y)) * big(), abs(q.y - .15) - .15); }
fn barrel(q: vec3f) -> f32 {
  let r = length(q.xz); let y = q.y - .42;
  let b = vec2f(r - (.092 - .75 * y * y) * big(), abs(y) - .205) + .024;
  return (length(max(b, vec2f(0))) + min(max(b.x, b.y), 0.) - .024) * .85;
}
fn shaft(q: vec3f) -> f32 { return length(vec2f(length(q.xz), max(abs(q.y - .80) - .22, 0.))) - .036 * big(); }
fn blade(r: f32, y: f32) -> f32 { return smax(smax(r - .265 * (1. + .2 * m.small), (.72 + r * .95 - y) * .725, .10), (y - 1.08 - r * .28) * .963, .07); }
fn flights(q: vec3f) -> f32 {
  // Four crossed blades, swept back.
  let a = abs(q.xz); let r = max(a.x, a.y); let t = min(a.x, a.y);
  let s = blade(r, q.y);
  let w = vec2f(s, t - .020 * big()) + .016;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .016;
}
fn dart(q: vec3f) -> f32 { return min(min(needle(q), barrel(q)), min(shaft(q), flights(q))); }
fn map(p: vec3f) -> f32 { return min(board(p), dart(dart_at(p))); }
// The shadow: where the ray to the lamp passes closest to the dart, compared with
// the outline of the dart there. Softer the higher the part that casts it. This lamp
// stands more in front than the key light, so that the shadow stays on the board.
fn shadow(p: vec3f) -> f32 {
  let l = frame(to_local(vec3f(0, .589, .808))); let o = straight(p);
  let t = -dot(o.xz, l.xz) / max(dot(l.xz, l.xz), 1e-4); if (t < 0.) { return 1.; }
  var q = o + l * t; q.x -= quiver() * q.y * q.y;
  let r = length(q.xz); let y = q.y; let e = vec3f(r, y, 0);
  let d = smin(min(needle(e), barrel(e)), min(shaft(e), blade(r * 1.15, y)), .03); let soft = .012 + .055 * sat(y);
  return sm(-soft, soft, d);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = dart_at(p); let dd = dart(q); let w = sm(-.7, 1., h.key);
  let top = lamp(h.r, normalize(vec3f(-.45, .72, .52)), vec2f(.7, .07), .16);
  var c = vec3f(0);
  if (board(p) < dd) {
    let f = p.xy - MID.xy; let r = length(f); let l = sm(-.6, .40, h.key);
    let white = mix(lin(0x9C9A9Eu), lin(0xF7F6F6u), l);
    var red = mix(lin(0x70080Fu), lin(0xEA2229u), l); red = mix(red, lin(0xFF4A40u), sm(.50, 1., h.key) * .8);
    var k = 0.; let px = .006; var g = 1.;
    if (m.small > .5) { k = max(sat(.5 + (r - .62) / px), sat(.5 - (r - .30) / px)); }
    else {
      k = max(max(sat(.5 + (r - .72) / px), sat(.5 - (abs(r - .45) - .09) / px)), sat(.5 - (r - .18) / px));
      // The rings are laid into the board: a fine shaded seam where they meet.
      g = min(min(abs(r - .72), abs(abs(r - .45) - .09)), abs(r - .18));
    }
    if (p.z < 0.) { k = 1.; }
    c = mix(white, red, k);
    let front = sm(.1, .5, h.nl.z);
    c *= 1. - .30 * bump(g, .010) * front;
    // The light falls off gently across the face, with a satin sheen above.
    let fall = f.x * .5 - f.y * .8;
    c *= mix(vec3f(1.08), vec3f(.75, .735, .745), sm(-.75, .95, fall));
    c = mix(c, mix(lin(0xFFFFFFu), lin(0xFF6E60u), k), .34 * sm(-.30, -.85, fall + .25 * sq(f.x + f.y * .6)) * front);
    if (front > 0.) { c *= mix(vec3f(1), mix(vec3f(.43, .36, .39), vec3f(1), shadow(p)), front); }
    // The turned edge: light above, deep at the foot.
    let foot = sm(.84, .925, r) * sm(-.1, .8, fall);
    c = mix(c, lin(0x5A070Cu), foot * .55);
    c = mix(c, lin(0xFFB0A8u), top * .60);
  } else {
    let lo = dd; let u = dot(h.n.xy, vec2f(-.7071, .7071));
    if (lo == flights(q)) {
      let y = q.y; let a = max(abs(q.x), abs(q.z));
      c = mix(lin(0x072E86u), lin(0x2390FAu), sm(-.6, .6, h.key)); c = mix(c, lin(0x7CCBFFu), sm(.5, 1., h.key) * .6);
      c = mix(c, lin(0x05246Cu), exp(-max(a - .036, 0.) / .035) * .60);                   // darker where they meet
      c = mix(c, lin(0x9ADAFFu), sm(.10, .27, a) * sm(-.3, .5, h.key) * .30);        // the thin end lets light through
      c *= 1. - .16 * bump(fract((y - a * .6) / .055) - .5, .16) * sm(.05, .09, a) * sm(.262, .235, a) * (1. - m.small);
      c = mix(c, lin(0xC4E8FFu), top * .30);
    } else if (lo == shaft(q)) {
      c = mix(vec3f(.008), vec3f(.10), w); c = mix(c, vec3f(.50, .52, .56), bump(u - .55, .20) * .8);
    } else {
      // Steel, with fine turned grooves for the fingers.
      c = steel(u); c = mix(c, lin(0x6E747Eu), bump(u + .08, .22) * .55);
      c *= 1. - .45 * m.small;   // darker, to stand out from the white ring
      let y = abs(q.y - .42);
      if (y < .115) { let g = abs(fract(q.y / .046) - .5) * .046; c *= 1. - .68 * sm(.010, .003, g) * (1. - m.small); }
    }
  }
  return c * mix(vec3f(.42, .32, .34), vec3f(1), h.ao);
}
