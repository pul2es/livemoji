//! name: Gear
//! char: ⚙️
//! kind: march
//! zoom: 1.06
//! turn: 0.38
//! idle: .7
//! poke: squash=-.7 hop=.8 flip=1.8

const STEP = .85;
const DEEP = .165;    // half the thickness of the wheel
fn pose() -> mat3x3f { return rx(mix(.20, .10, m.small)) * ry(mix(-.44, -.22, m.small)); }
fn teeth() -> f32 { return mix(12., 8., m.small); }
// A click gives it one full turn; at the end the teeth knock back a little.
fn angle() -> f32 {
  let f = m.flip; let t = sat(f / .80); let u = sat((f - .80) / .20);
  let run = 1. - pow(1. - t, 2.6);
  return .13 - m.phase - TAU * run * step(f, .9999) + .055 * sin(u * TAU) * (1. - u);
}
// The outline: distance in the plane.
fn wheel(p: vec2f, r: f32) -> f32 {
  let s = TAU / teeth(); let a = atan2(p.y, p.x) - angle(); let k = (a - s * round(a / s));
  let q = r * vec2f(cos(k), abs(sin(k)));
  let side = dot(q - vec2f(.86, .108 + .075 * m.small), vec2f(.258, .966));
  let tooth = smax(smax(side, q.x - .985, .035), .5 - q.x, .02);
  return smin(r - mix(.765, .690, m.small), tooth, .050);
}
// A slab with a chamfered edge.
fn cham(d: f32, z: f32, b: f32) -> f32 { return smax(max(d, z), (d + z + b) * .7071, .008); }
fn map(p: vec3f) -> f32 {
  let r = length(p.xy); let z = abs(p.z);
  let w = cham(wheel(p.xy, r), z - DEEP, .030);
  // A trough in two steps, and the hub standing in it.
  let g1 = cham(abs(r - .460) - .195, DEEP - .040 - z, 0.);
  let g2 = cham(abs(r - .445) - .145, .055 - z, 0.);
  let hub = cham(r - .315, z - DEEP - .035, .030);
  let d = min(smax(w, -min(g1, g2), .030), hub);
  return smax(d, -(r - mix(.135, .200, m.small)), .02);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let r = length(p.xy); let flat_ = sm(.93, .99, h.nl.z);
  let a = atan2(p.y, p.x);
  // Turned on a lathe: the light lies in two opposite fans around the middle.
  let fan = cos(2. * (a - 2.25));
  let groove = (noise(vec2f(r * 150., 3.)) + noise(vec2f(r * 70., 9.)) - 1.) * (1. - m.small);
  var u = .20 + .30 * fan + .10 * p.y + .075 * groove;
  var c = mix(lin(0x6F7884u), lin(0xA9B3BFu), sm(-.25, .20, u)); c = mix(c, lin(0xDDE4EBu), sm(.12, .62, u));
  // Down in the trough less of the sky is seen.
  let sunk = sm(DEEP - .02, .05, p.z) * step(r, .7); c = mix(c, c * vec3f(.62, .64, .70), sunk);
  let e = dot(h.n.xy, vec2f(-.55, .83));
  c = mix(mix(steel(e * 1.05), lin(0x9AA3AEu), .25), c, flat_);
  return c * mix(vec3f(.24, .23, .27), vec3f(1), h.ao);
}
