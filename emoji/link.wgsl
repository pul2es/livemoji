//! name: Link
//! char: 🔗
//! kind: march
//! zoom: 1.03
//! turn: 0.36
//! idle: 2.4
//! poke: spin=5 flip=1.5

const STEP = 1.;
const BAR = .115;      // half the thickness of the bar
const BOW = .468;      // from the middle line of a link to its long side
const SIDE = .120;     // half the straight part
const OFF = .398;      // from the middle of the picture to the middle of a link
const LEAN = .42;      // how far each link leans out of the picture plane
// The chain runs along x here; the pose lays it on the diagonal.
fn pose() -> mat3x3f {
  let f = m.flip; let jerk = sm(.22, .28, f) * exp(-5. * max(f - .25, 0.)) * sm(1., .8, f);
  return rz(.77 + .03 * m.warm * sin(m.time * 1.9) + .05 * jerk * sin((f - .25) * 46.));
}
// How far each link has moved outwards. They come together, then snap tight and
// bounce off each other; .063 is where their bars meet.
fn pull() -> f32 {
  let f = m.flip; let out = max(f - .20, 0.);
  let click = select(-.080 * sm(.0, .18, f), .062 - .142 * exp(-out * 8.) * abs(cos(out * 30.)), f > .20);
  return click * sm(1., .74, f) + .014 * m.warm * sin(m.time * 2.6) * sm(.7, 1., f);
}
fn lean() -> f32 { return .07 * m.warm * sin(m.time * 1.7); }
// The point in the plane of one link: s is -1 for the lower left one.
fn place(p: vec3f, s: f32) -> vec3f {
  let a = LEAN * -s + lean(); let c = cos(a); let k = sin(a);
  let q = vec3f(p.x - s * (OFF + pull()), p.y, p.z);
  return vec3f(q.x, c * q.y + k * q.z, c * q.z - k * q.y);
}
fn ring(q: vec3f) -> f32 {
  let r = length(vec2f(max(abs(q.x) - SIDE, 0.), q.y)) - BOW;
  return length(vec2f(r, q.z)) - BAR - .022 * m.small;
}
fn map(p: vec3f) -> f32 { return min(ring(place(p, -1.)), ring(place(p, 1.))); }
// What polished steel mirrors, by height: a blue sky, a long white window, a dark
// horizon, and a floor that is warm near by and pale right below.
fn room(y: f32) -> vec3f {
  var c = mix(lin(0xA9ABB2u), lin(0x7A7377u), sm(-1.02, -.70, y));
  c = mix(c, lin(0x50484Bu), sm(-.74, -.46, y));
  c = mix(c, lin(0x272931u), sm(-.46, -.30, y));
  c = mix(c, lin(0x8E98A5u), sm(-.30, -.10, y));
  c = mix(c, vec3f(1), sm(-.12, .10, y));
  c = mix(c, lin(0xC6DAF2u), sm(.46, .66, y));
  c = mix(c, lin(0x93B3DAu), sm(.64, .88, y));
  return mix(c, lin(0x6D8CB4u), sm(.86, 1.02, y));
}
fn shade(h: Hit) -> vec3f {
  // The window slides along the bends, and runs when it is touched.
  let run = .30 * (sin(m.phase + h.p.x * 2.) - sin(h.p.x * 2.));
  let y = dot(h.r, normalize(vec3f(-.40, .82, .30)));
  var c = room(clamp(y + run * h.n.z, -1., 1.));
  // Steel has a dark outline, for there it mirrors the room behind.
  c = mix(c, mix(lin(0x3B3A40u), lin(0x4A678Cu), sm(-.3, .5, y)), sm(.35, 1., h.edge) * .80);
  // The other link keeps the light away, softly.
  let l = to_local(normalize(vec3f(-.36, .72, .60))); var t = .05; var free = 1.;
  for (var i = 0; i < 12; i++) { let k = map(h.p + h.nl * .02 + l * t); free = min(free, k / t * 3.); t += clamp(k, .03, .16); }
  c *= mix(vec3f(.42, .40, .44), vec3f(1), sat(free));
  return c * mix(vec3f(.26, .23, .26), vec3f(1), h.ao);
}
