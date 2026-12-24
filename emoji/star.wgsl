//! name: Star
//! char: ⭐
//! kind: march
//! zoom: 1.03
//! turn: 0.55
//! poke: squash=-1.6 hop=6 flip=0.75

const STEP = .62;
const W = .23;      // how far in the round edge reaches
const MID = .075;
fn pose() -> mat3x3f {
  let f = m.flip; let s = f * f * (3. - 2. * f);
  return rz(.05 * m.warm * sin(m.time * 1.3)) * ry(s * TAU + .10 * m.warm * sin(m.time * .9));
}
// One arm and its neighbour, melted only in the notch between them.
fn arm(u: f32, v: f32) -> f32 { return u * .4226 + sqrt(v * v + .0022) * .9063 - .478; }
fn outline(p: vec2f) -> f32 {
  let q = p + vec2f(0, MID); let r = length(q);
  let a = atan2(abs(q.x), q.y); let b = abs(a - round(a / (TAU * .2)) * TAU * .2); let n = TAU * .2 - b;
  return smin(arm(r * cos(b), r * sin(b)), arm(r * cos(n), r * sin(n)), .06);
}
fn map(p: vec3f) -> f32 {
  let d = smax(outline(p.xy) + W, 0., .10);
  let high = .165 + .125 * exp(-1.5 * dot(p.xy, p.xy));
  return length(vec2f(d, p.z * W / high)) - W;
}
fn shade(h: Hit) -> vec3f {
  let d = outline(h.p.xy); let y = h.p.y + MID;
  let w = sm(-.80, .95, h.key) * .72 + .28 * sm(-.9, .7, y);
  // Gold, deep at the foot.
  var c = mix(lin(0xE87800u), lin(0xFFB40Eu), sm(0., .55, w));
  c = mix(c, lin(0xFFCE34u), sm(.45, .95, w));
  c = mix(c, lin(0xD96C00u), sm(.45, 1., h.edge) * mix(.75, .35, w));
  // Light gathers inside the glass.
  c = mix(c, lin(0xFFE65Au), sm(-.10, -.34, d) * sm(-.75, .1, y) * .85);
  // The window of light keeps an even way from the outline and melts away downwards.
  let win = sm(-.045, -.120, d) * sm(-.36, .42, y + h.p.x * -.18) * sm(.90, .45, h.edge) * sm(.30, .75, abs(h.nl.z));
  c = mix(c, lin(0xFFE455u), sat(win * 2.2));
  return mix(c, lin(0xFFFDE4u), win * sqrt(win) * .96);
}
