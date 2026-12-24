//! name: Gift
//! char: 🎁
//! kind: march
//! zoom: 1.10
//! turn: 0.35
//! poke: hop=1.8 squash=-1.6 act=9

const STEP = .75;
const A = .56;       // half width of the box
const FLOOR = -.80;
const TOP = .12;     // where the lid sits
const BAND = .135;   // half width of the ribbon
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 2.2)) * rx(.46) * ry(-.62); }
fn up() -> f32 { return max(m.act, 0.) + .05 * m.warm * (.5 - .5 * cos(m.time * 3.)); }
// The lid jumps, tilted about its back corner.
fn lid_space(p: vec3f) -> vec3f {
  let k = up(); if (k < .001) { return p; }
  let q = p - vec3f(0, TOP + .50 * k, 0);
  let a = turn2(q.xy, -.42 * k); let c = turn2(vec2f(a.y, q.z), .42 * k);
  return vec3f(a.x, c.x + TOP, c.y);
}
fn band(p: vec3f) -> f32 { return BAND + .03 * m.small - min(abs(p.x), abs(p.z)); }
fn body(p: vec3f) -> f32 {
  let d = box3(p - vec3f(0, (FLOOR + TOP) * .5, 0), vec3f(A, (TOP - FLOOR) * .5, A), .055);
  // Hollow, but only while the lid is up.
  let hole = max(max(abs(p.x), abs(p.z)) - A + .06, TOP - .40 - p.y);
  return smax(d, select(-hole, -1., up() < .001), .03);
}
fn lid(p: vec3f) -> f32 { return box3(p - vec3f(0, TOP + .10, 0), vec3f(A + .065, .135, A + .065), .050); }
// The ribbon lies on the box as a thin raised strip.
fn strip(d: f32, p: vec3f) -> f32 { return smax(d - .016, -band(p), .012); }
const TAILS = .07;
var<private> egg: f32;   // how deep inside a loop the last point of `bow` was
// One loop: a fat ring seen from the front, pinched towards the knot.
fn bow(p0: vec3f) -> f32 {
  let p = (p0 - vec3f(0, TOP + .235, 0)) * ry(.62) / (1. + .12 * m.small);
  let q = vec3f(abs(p.x), p.y - .10, p.z);
  let c = turn2(q.xy, -.50) - vec2f(.34, 0);
  // An egg, thin at the knot.
  let fat = mix(.10, .265, sm(-.34, .10, c.x));
  let e = ellipse(c, vec2f(.34, fat));
  egg = e;
  let wide = mix(.080, .20, sm(-.32, .06, c.x)) - .085 * sm(.0, .36, c.x);
  let w = vec2f(abs(e + .035) - .030 - .012 * m.small, abs(q.z) - wide);
  var d = length(max(w + .02, vec2f(0))) + min(max(w.x, w.y) + .02, 0.) - .02;
  // Two tails that run down over the lid towards the viewer, with a soft wave.
  // They lie between the two arms of the ribbon, on the colour of the box.
  let s = turn2(p.xz, TAILS); let t = turn2(vec2f(abs(s.x) - .03, s.y), .19);
  let l = t.y - .06; let y = p.y - .044 - .10 * sq(1. - sat(l / .42)) - .75 * sq(max(l - .36, 0.));
  let notch = l - .64 - .75 * (abs(t.x) - .086);
  d = min(d, smax(max(abs(t.x) - .086, max(-l, notch * .85)), abs(y) - .017 + m.small, .026) * .8);
  return min(d, ellipsoid(p - vec3f(0, .09, .02), vec3f(.135, .120, .15)));
}
fn map(p: vec3f) -> f32 {
  let b = body(p); let q = lid_space(p); let l = lid(q);
  return min(min(min(b, strip(b, p)), min(l, strip(l, q))), bow(q));
}
fn satin(h: Hit, at: vec3f, deep: f32, dark: vec3f) -> vec3f {
  let n = normalize(h.n + to_world(at) * .22); let w = sm(-.55, 1., dot(n, normalize(KEY)));
  var c = mix(lin(0xC07202u), lin(0xF2A408u), sm(.02, .42, w)); c = mix(c, lin(0xFFC71Eu), sm(.34, .68, w)); c = mix(c, lin(0xFFDC48u), sm(.70, 1., w));
  c += vec3f(1., .86, .42) * lamp(h.r, normalize(vec3f(-.45, .70, .55)), vec2f(.40, .05), .20) * .34;
  c = mix(c, c * vec3f(.72, .40, .06), deep * .85);
  return c * mix(dark, vec3f(1.), h.ao);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = lid_space(p); let b = body(p); let l = lid(q); let k = sat(up() * 5.);
  let rb = min(strip(b, p), strip(l, q)); let bw = bow(q); let deep = sm(-.045, -.060, egg);
  // Faces swell a little, so that the light runs over them.
  let at = select(p - vec3f(0, -.34, 0), q - vec3f(0, TOP, 0), l < b);
  // The bow throws a soft shadow on what lies close under it.
  let near = sm(.10, .0, bw);
  if (min(bw, rb) < min(b, l)) {
    let tied = bw < rb;
    let c = satin(h, select(at, vec3f(0), tied), select(0., deep, tied), select(vec3f(.36, .17, .05), vec3f(.80, .54, .18), tied));
    return c * mix(vec3f(1.), vec3f(.86, .42, .10), select(near, 0., tied))
      // The folds gather and darken towards the knot.
      * mix(vec3f(1.), vec3f(.80, .56, .20), select(0., bump(length(q - vec3f(0, TOP + .32, 0)) - .23, .075), tied));
  }
  let n = normalize(h.n + to_world(at) * .12);
  let w = sm(-.55, 1., dot(n, normalize(KEY)));
  var c = mix(lin(0x9A0E68u), lin(0xEC2890u), sm(.0, .66, w)); c = mix(c, lin(0xF6469Fu), sm(.66, .95, w));
  // The turned edges of the lid catch the light, the box falls into shade at the foot.
  if (l < b) { c = mix(c, lin(0xFF8CC6u), sm(.35, .62, h.nl.y) * sm(.985, .86, h.nl.y) * mix(.35, .85, sm(-.2, .6, h.key))); }
  else { c *= mix(vec3f(.78, .62, .76), vec3f(1.), sm(FLOOR, -.25, p.y)); }
  c *= mix(vec3f(.40, .20, .36), vec3f(1.), h.ao) * mix(vec3f(1.), vec3f(.58, .30, .46), near);
  // Warm light from inside.
  if (b < l) {
    let into = sat(.5 + (A - .045 - max(abs(p.x), abs(p.z))) / .02);
    c = mix(c, mix(vec3f(1., .90, .42), lin(0xFFB81Cu), sm(-.28, TOP, p.y)), into * k);
  } else if (h.nl.y < -.2) { c = mix(c, lin(0xFFC83Au), k * .9); }
  return c;
}
