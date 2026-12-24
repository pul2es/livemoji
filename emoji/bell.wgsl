//! name: Bell
//! char: 🔔
//! kind: march
//! zoom: 1.06
//! turn: 0.36
//! poke: hop=.6 flip=1.9

const STEP = .8;
const HANG = vec3f(0, .60, 0);      // it swings about here
const RIM = -.62;
const TOP = .27;                    // where the wall runs into the dome
// A click rings it: swings that die away, the clapper a quarter behind.
// x: the bell, y: the clapper inside it.
fn sway() -> vec2f {
  let f = max(m.flip - vec2f(0., .055), vec2f(0)); let w = m.time * 3.1 - vec2f(0., .9);
  let s = vec2f(.28, .38) * sin(f * TAU * 3.) * exp(-f * 2.6) * min(f * 20., vec2f(1)) * sm(1., .72, m.flip) + vec2f(.10, .10) * m.warm * sin(w);
  return vec2f(s.x, s.y - .1 * s.x);
}
// Seen a little from below, so that the mouth shows.
fn pose() -> mat3x3f { return rx(-.25) * rz(.13) * ry(-.2); }
fn swung(p: vec3f, s: f32) -> vec3f { let q = p - HANG; return vec3f(turn2(q.xy, s), q.z) + HANG; }

// The wall on the lathe, by height: its radius and its slope.
fn wide(y: f32) -> vec2f {
  let t = sat((TOP - y) / (TOP - RIM)); let t3 = t * t * t;
  return vec2f(.455 + .100 * t * t + .250 * t3 * t, (.200 * t + t3) / (TOP - RIM));
}
fn bell(c: vec2f) -> f32 {
  let w = wide(c.y);
  let side = select((c.x - w.x) / sqrt(1. + w.y * w.y), ellipse(vec2f(c.x, c.y - TOP), vec2f(.455, .366)), c.y > TOP);
  var d = smax(side, RIM - c.y, .035);
  // Fine turned lines above the flare and the thin bead of the lip.
  let a = c - vec2f(wide(-.27).x, -.27);
  d = smin(d, min(length(a), length(a - vec2f(.010, -.050))) - .013 - .006 * m.small, .012);
  d = smin(d, length(c - vec2f(.795, RIM + .030)) - .034 - .012 * m.small, .035);
  // Hollow below.
  return smax(d, -(side + .062), .02);
}
fn loop_(p: vec3f) -> f32 {
  let q = p - vec3f(0, .755, 0); let c = vec2f(length(p.xz), p.y);
  let ring = length(vec2f(length(q.xy) - .090, q.z)) - .031 - .010 * m.small;
  return min(ring, length(vec2f(max(c.x - .100, 0.), c.y - .640)) - .020);
}
fn clapper(p: vec3f, k: f32) -> f32 {
  let q = vec3f(turn2(p.xy - vec2f(0, .1), k), p.z); let y = q.y + .800;
  return min(length(vec3f(q.x, y, q.z)) - .185, length(vec3f(q.x, y - clamp(y, 0., .6), q.z)) - .035);
}
fn map(at: vec3f) -> f32 {
  let s = sway(); let p = swung(at, s.x);
  return min(min(bell(vec2f(length(p.xz), p.y)), loop_(p)), clapper(p, s.y));
}
// Brass by brightness: olive brown, ochre, gold, pale light.
fn brass(v: f32) -> vec3f {
  var c = mix(lin(0x3A2304u), lin(0x86590Du), sm(.0, .28, v));
  c = mix(c, lin(0xD0961Au), sm(.20, .50, v)); c = mix(c, lin(0xF6C436u), sm(.42, .70, v));
  c = mix(c, lin(0xFFE68Cu), sm(.66, .88, v)); return mix(c, lin(0xFFFCEAu), sm(.86, 1.06, v));
}
// The room in a turned wall: tall lamps with dark between, by the direction around the axis.
fn turned(h: Hit, s: f32) -> f32 {
  let a = to_world(vec3f(sin(s), cos(s), 0));
  let up = dot(h.n, a); let t = h.n - a * up; let u = t.x / max(length(t), .05);
  let on = sm(1., .45, abs(up)); let v = u + .10 * sq(max(up, 0.)) - .08 * sq(min(up, 0.));
  var c = .52 + on * (.44 * bump(v + .46, .17) + .12 * bump(v + .60, .40) - .32 * bump(v - .28, .26) + .26 * bump(v - .73, .13));
  c -= .34 * sm(.84, 1., abs(u)) * on;
  c += .24 * sm(.15, .75, up) * sm(-.9, .5, h.key);
  return c - .30 * sm(-.05, -.8, up);
}
// Small polished parts: a bright sky, a dark horizon, light from the floor.
fn round_(h: Hit) -> f32 {
  let y = h.r.y - .45 * h.r.x + .1;
  return .50 + .28 * sm(.0, .7, y) - .36 * bump(y + .16, .24) - .16 * sm(-.5, -1.1, y)
    + .50 * lamp(h.r, normalize(vec3f(-.50, .54, .64)), vec2f(.15, .10), .22);
}
fn shade(h: Hit) -> vec3f {
  let s = sway(); let p = swung(h.p, s.x); let c2 = vec2f(length(p.xz), p.y);
  let b = bell(c2); let l = loop_(p); let k = clapper(p, s.y);
  let dark = mix(vec3f(.30, .20, .10), vec3f(1), h.ao);
  if (k < min(b, l)) {
    // It hangs in the shade of the mouth.
    let v = .08 + .14 * m.small + .66 * sm(-.30, .95, h.key) + .36 * bump(h.edge - .70, .20) * sm(.15, -.35, h.key)
      + .45 * lamp(h.r, normalize(vec3f(-.50, .50, .66)), vec2f(.16, .11), .20);
    return brass(v * mix(.3, 1., sm(-.52, -.74, p.y))) * vec3f(1., .88, .74) * dark;
  }
  if (l < b) { return brass(round_(h)) * dark; }
  // Deep and warm inside, light gathers by the lip.
  let x = to_world(vec3f(p.x, 0, p.z)).x / .75; let in_ = sm(.02, .06, wide(p.y).x - c2.x) * sm(.1, -.1, dot(h.nl.xz, h.p.xz)) * sm(TOP, TOP - .1, p.y);
  let v = .04 + .52 * sm(.30, .80, c2.x) * (.12 + .88 * bump(x - .50, .38)) + .30 * sm(.5, .8, c2.x) * bump(x + .72, .16);
  return mix(brass(turned(h, s.x)) * dark, brass(v) * vec3f(1., .86, .66), in_);
}
