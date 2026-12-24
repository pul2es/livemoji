//! name: Speech bubble
//! char: 💬
//! kind: march
//! zoom: 1.07
//! turn: 0.40
//! poke: squash=-1.7 hop=1.6 act=8 flip=1.1

const STEP = .85;
const MID = vec2f(.010, .150);
const HALF = vec2f(.985, .805);
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 1.7)) * rx(.0); }
// Between an ellipse and a box, full like a pillow.
fn body(p: vec3f) -> f32 {
  let q = abs(vec3f(p.xy - MID, p.z)) / vec3f(HALF, .46);
  let e = max(q, vec3f(.0005)); let s = pow(e, vec3f(2.16));
  let k = pow(s.x + s.y + s.z, 1. / 2.16);
  let g = pow(e, vec3f(1.16)) / vec3f(HALF, .46) * pow(k, -1.16);
  return (k - 1.) / max(length(g), 1e-3);
}
// The tail bends to the left on a circle and runs out to a point.
const TURN = vec2f(-1.075, -.520);
fn tail(p: vec3f) -> f32 {
  let q = turn2(p.xy - TURN, -.12 * m.act); let r = length(q);
  let a = clamp(atan2(-q.y, q.x), -.4, 1.16); let t = (a + .4) / 1.56;
  let w = .225 * pow(max(1. - t * t, 0.), 1.25) + .006;
  let c = .545 * vec2f(cos(a), -sin(a));
  return (length(vec3f(q - c, p.z * .95)) - w) * .9;
}
// It swells when it pops.
fn map(o: vec3f) -> f32 { let k = 1. + .05 * m.act; let p = vec3f(MID, 0.) + (o - vec3f(MID, 0.)) / k; return smin(body(p), tail(p), .22) * k; }
fn dots(p: vec2f) -> vec3f {   // nearest dot: distance, and where in it
  let i = clamp(round(p.x / .335), -1., 1.);
  let f = m.flip * 1.35 - .10 * (i + 1.);
  let j = .20 * sin(sat(f / .55) * 3.14159) + .045 * sin(sat((f - .55) / .35) * 3.14159);
  let wave = m.warm * pow(.5 + .5 * sin(m.time * 5. - i * 1.05), 2.);
  let q = p - vec2f(i * .335, j * step(m.flip, .9999) + .055 * wave);
  let r = .098 + .022 * m.small + .016 * wave;
  return vec3f(length(q) - r, q / r);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let y = (p.y - MID.y) / HALF.y; let up = h.n.y;
  // Porcelain: white where it faces us, cool grey where it turns away.
  let u = h.n.z + .22 * up - .10 * h.n.x;
  var c = mix(lin(0x7C8595u), lin(0xBCC2CCu), sm(.05, .45, u));
  c = mix(c, lin(0xE9ECF0u), sm(.35, .80, u)); c = mix(c, lin(0xF9FAFBu), sm(.72, 1.05, u));
  c = mix(c, lin(0x8E96A6u), m.small * .75 * sm(.25, .95, h.edge));
  c *= mix(vec3f(.70, .73, .80), vec3f(1), sm(-1.35, -.25, y));
  let win = lamp(h.r, normalize(vec3f(-.10, .80, .60)), vec2f(.62, .10), .16);
  c = mix(c, vec3f(1), win * .9);
  if (p.z > 0.) {
    let q = p.xy - vec2f(.0, MID.y); let d = dots(q);
    var k = mix(lin(0x23262Cu), lin(0x4C525Cu), sm(-.9, .9, d.z));
    c = mix(c, vec3f(1), sm(.026, .0, d.x) * sm(-.1, -.9, d.z) * .9);
    c = mix(c, k, sat(.5 - d.x / .006));
  }
  return c * mix(vec3f(.62, .65, .73), vec3f(1), h.ao);
}
