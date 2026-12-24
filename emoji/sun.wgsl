//! name: Sun
//! char: ☀️
//! kind: march
//! zoom: 1.13
//! turn: 0.40
//! idle: 0.5
//! poke: squash=-.6 act=10 spin=5

const STEP = .85;
const CORE = .620;     // radius of the ball
const FAN = .3926991;  // half the angle between two rays
fn pose() -> mat3x3f { return rx(0.); }
// Rays breathe in turns; a click shoots them out.
fn out(odd: f32) -> f32 { return .08 * max(m.act, -.05) + .022 * m.warm * sin(m.time * 3.2 + odd * TAU * .5); }
// A pointed ray that looks away from the middle, with a ridge along it.
fn ray(p: vec3f) -> f32 {
  let a = atan2(p.x, p.y) - m.phase; let k = round(a / (2. * FAN)); let b = a - k * 2. * FAN;
  let r = length(p.xy); let o = out(k - 2. * floor(k * .5));
  let q = vec2f(sqrt(sq(r * sin(b)) + .0002), r * cos(b) - o);
  let side = q.x * .9397 + (q.y - 1.065) * .3420 - .034 * m.small;
  let d = smax(side, .716 + .03 * m.small - r + o, .03);
  return (d + sqrt(p.z * p.z + .003) * 1.15 - .063) * .7;
}
fn core() -> f32 { return CORE - .05 * max(m.act, 0.) - .02 * m.small; }
fn map(p: vec3f) -> f32 { return min(length(p) - core(), ray(p)); }
fn shade(h: Hit) -> vec3f {
  let w = sm(-.75, .95, h.key); let r = length(h.p);
  if (r - core() < ray(h.p)) {
    let q = h.n.xy; let e = length(q);
    // Glass full of light: amber below, clear yellow above, a bright pool low inside.
    var c = mix(lin(0xF08A00u), lin(0xFFC414u), sm(-.95, .05, q.y));
    c = mix(c, lin(0xFFE23Cu), sm(-.15, .75, q.y));
    c = mix(c, lin(0xDE6E00u), sm(.78, 1., e) * mix(.80, .45, sm(-.6, .9, q.y)));
    let g = length(q - vec2f(0, .02)) - .87;
    c = mix(c, lin(0xFFD52Eu), exp(-dot(q - vec2f(.05, -.60), q - vec2f(.05, -.60)) * 4.5) * .8);
    let win = sm(.012, -.012, g) * sm(.10, .95, q.y);
    c = mix(c, lin(0xFFEB62u), sat(win * 2.));
    return mix(c, lin(0xFFFEE6u), win * .93);
  }
  // Little pieces of the same enamel: light above, deep below, facets only hinted at.
  let v = to_world(h.p);
  let s = -.18 * m.small + .42 * sm(-.6, .95, h.key) + .30 * sm(-1., 1., v.y - .3 * v.x) + .28 * sm(.0, .35, h.n.z);
  var c = mix(lin(0xE87C00u), lin(0xFFB810u), sm(.15, .60, s));
  c = mix(c, lin(0xFFE448u), sm(.55, .95, s));
  return mix(c, lin(0xD96C00u), sm(.30, .95, h.edge) * .55);
}
