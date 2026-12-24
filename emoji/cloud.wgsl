//! name: Cloud
//! char: ☁️
//! kind: march
//! zoom: 1.08
//! turn: 0.42
//! idle: 1.6
//! poke: squash=-2.2 flip=1.5

const STEP = .95;
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * .9)) * rx(.10) * ry(-.10 + .05 * m.warm * sin(m.time * .7)); }
fn drift(p: vec3f) -> vec3f { return p + vec3f(-.035 * m.warm * sin(m.time * 1.1), .09, 0.); }

// Eight billows, four at a time. Each breathes in its own time, and puffs up in turn.
fn four(p: vec3f, x: vec4f, y: vec4f, z: vec4f, r: vec4f, k: vec4f) -> vec4f {
  let t = clamp(m.flip * 2.4 - .20 - k * .15, vec4f(0.), vec4f(1.)); let s = t * (1. - t);
  let big = r * (1. + .035 * m.warm * sin(m.phase + k * 2.4) + 1.15 * s * (1. - t));
  let a = p.x - x; let b = p.y - y; let c = p.z - z;
  return sqrt(a * a + b * b + c * c) - big;
}
// The nearest billow, and how many share this place: 1 on a billow, 2 in a fold.
fn billows(p: vec3f, k: f32) -> vec2f {
  let a = four(p, vec4f(.13, -.35, -.59, .60), vec4f(.27, .21, -.13, -.11), vec4f(-.10, -.02, .02, .04), vec4f(.50, .31, .38, .39), vec4f(4., 2., 0., 7.));
  let b = four(p, vec4f(.0, .55, -.26, .30), vec4f(-.13, .22, -.28, -.26), vec4f(.25, -.06, .16, .18), vec4f(.32, .27, .25, .27), vec4f(3., 6., 1., 5.));
  let e = min(a, b); let near = min(min(e.x, e.y), min(e.z, e.w));
  return vec2f(near, dot(exp((near - a) / k) + exp((near - b) / k), vec4f(1.)));
}
fn map(at: vec3f) -> f32 {
  let p = drift(at);
  // Sharp folds above, that melt into one body below.
  let k = mix(.012, .085, sm(.16, -.36, p.y)); let b = billows(p, k);
  // It rests on a level foot, as clouds do.
  return smax(b.x - k * log(b.y), -.405 - p.y + .10 * p.z, .20);
}
fn shade(h: Hit) -> vec3f {
  let p = drift(h.p); let up = h.n.y; let k = h.key;
  var c = mix(lin(0x92A5BBu), lin(0xC6D2DFu), sm(-.75, -.05, k));
  c = mix(c, lin(0xE9EFF6u), sm(-.15, .40, k)); c = mix(c, lin(0xFCFDFFu), sm(.32, .88, k));
  // The foot lies in the shade of all that is above it.
  c = mix(c, c * lin(0xD2DCE7u), sm(-.05, -.50, p.y));
  c = mix(c, lin(0xA3B5C9u), pow(h.edge, 2.5 - 1.6 * m.small) * mix(.80, .62 + .23 * m.small, sm(-.3, .7, up)));
  // In a fold the billow behind is in the shade of the one before it.
  let fold = sat(billows(p, .045).y - 1.) * sm(-.30, .10, p.y) * sm(.75, .20, k);
  let seam = sat(billows(p, .014).y - 1.) * sm(.02, .20, p.y);
  c = mix(c, lin(0x9DB0C6u), max(fold * .55, seam * .16));
  return c * mix(lin(0x7F96B2u), vec3f(1), mix(pow(h.ao, 1.4), 1., .5 * m.small));
}
