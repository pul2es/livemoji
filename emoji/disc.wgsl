//! name: Flying disc
//! char: 🥏
//! kind: march
//! zoom: 1.12
//! turn: 0.35
//! idle: 1.2
//! poke: hop=4 spin=20

const STEP = .9;
fn pose() -> mat3x3f { return rz(.62 + .03 * m.warm * sin(m.time * 1.2)) * rx(.93 + .05 * m.warm * sin(m.time * .9)); }
fn map(p: vec3f) -> f32 {
  // Flat dome, a soft shoulder and a full round lip, turned on a lathe.
  let c = vec2f(length(p.xz), p.y);
  let d = smax(c.y - (.135 - .055 * c.x * c.x), -(c.y + .105), .10);
  return smax(d, c.x - 1.02, .20);
}
fn dash(r: f32, a: f32, r0: f32, r1: f32, n: f32, w: f32, px: f32) -> f32 {
  let k = a * n / TAU + .9 * (r - r0) / (r1 - r0);
  let b = vec2f((abs(fract(k) - .5) - w * .5) * TAU * r / n, abs(r - .5 * (r0 + r1)) - .5 * (r1 - r0));
  let d = length(max(b + .008, vec2f(0))) + min(max(b.x, b.y) + .008, 0.) - .008;
  return sat(.5 - d / px);
}
fn shade(h: Hit) -> vec3f {
  let r = length(h.p.xz); let a = atan2(h.p.z, h.p.x) + m.phase;
  // The dome bulges for the light, so that one wide soft fall runs over it.
  let k = dot(to_world(normalize(h.nl + vec3f(h.p.x, 0., h.p.z) * .62 * step(0., h.p.y) * sm(1.02, .85, r))), normalize(KEY));
  var c = mix(lin(0x0A2F70u), lin(0x1260C0u), sm(-.6, .30, k));
  c = mix(c, lin(0x2084E8u), sm(.12, .66, k)); c = mix(c, lin(0x62B8FFu), sm(.66, 1.02, k));
  if (h.p.y > 0.) {
    let px = .006; let ink = mix(lin(0x74D4FCu), lin(0xCFF6FFu), sm(.35, .95, k));
    var k = 0.;
    if (m.small > .5) {
      k = sat(.5 - (abs(r - .60) - .065) / px);
    } else {
      k = max(dash(r, a, .60, .715, 34., .60, px), dash(r, -a, .445, .540, 26., .60, px));
      k = max(k, sat(.5 - (abs(r - .355) - .012) / px));
    }
    c = mix(c, ink, k);
    // Two fine turned grooves on the shoulder.
    for (var i = 0; i < 2; i++) {
      let at = .80 + .045 * f32(i);
      c *= 1. - .30 * exp(-sq((r - at) / .008));
      c += vec3f(.05, .12, .2) * exp(-sq((r - at - .012) / .007));
    }
  }
  // Matt plastic: one narrow streak lies on the turned shoulder.
  let to = normalize(to_world(vec3f(h.p.x, 0., h.p.z)).xy + 1e-5);
  c = mix(c, lin(0xD2EDFFu), bump(r - .925, .026) * sm(.45, 1., dot(to, vec2f(.12, .99))) * step(0., h.p.y) * .95);
  c = mix(c, lin(0x0A2C70u), pow(h.edge, 3.) * sm(.45, -.6, h.key) * .7);
  return c * mix(.55, 1., h.ao);
}
