//! name: Key
//! char: 🔑
//! kind: march
//! zoom: 1.075
//! turn: 0.42
//! poke: flip=1.35 squash=-.5

const STEP = .85;
const MID = vec2f(0, .640);     // middle of the bow
const EYE = vec2f(0, .862);     // the hole in it
const WIDE = .190;              // half width of the blade
const TIP = -1.265;
const THICK = .066;
fn ease() -> f32 { let f = m.flip; return f * f * f * (f * (f * 6. - 15.) + 10.); }
fn pose() -> mat3x3f {
  return rz(-.785 + .035 * m.warm * sin(m.time * 2.4)) * rx(.16) * ry(-.36 + .10 * m.warm * sin(m.time * 1.7) + ease() * TAU);
}
fn eye(p: vec2f) -> f32 { return length(p - EYE) - .148 - .037 * m.small; }
fn bow(p: vec2f) -> f32 {
  let ring = ellipse(p - MID, vec2f(.565, .545));
  // The stop: two crisp shoulders above the blade.
  let neck = box2(p - vec2f(0, .115), vec2f(.232, .115), .022);
  return smax(smin(ring, neck, .10), -eye(p), .004);
}
// The teeth: cuts with a flat floor and straight flanks. Middle, depth, half floor.
const CUTS = array<vec3f, 5>(vec3f(-.215, .110, .035), vec3f(-.435, .160, .032), vec3f(-.650, .085, .030), vec3f(-.845, .166, .034), vec3f(-1.050, .125, .030));
fn blade(p: vec2f) -> f32 {
  var cut = 0.; let n = 5 + min(i32(m.res), 0);
  // Text gets the two deep ones only, wider.
  let few = i32(m.small);
  for (var i = few; i < n; i += 1 + few) { let c = CUTS[i] + vec3f(0., .10, .035) * m.small; cut = max(cut, c.y - max(abs(p.y - c.x) - c.z, 0.) * 1.15); }
  let edge = (p.x - WIDE - .055 * m.small + cut) * mix(1., .656, step(.0001, cut));
  let nose = (abs(p.x + .05) * .75 + TIP - p.y) * .8;
  return max(max(edge, -WIDE - .045 * m.small - p.x), max(nose, p.y - .1));
}
// A sheet with bevelled edges.
fn sheet(d: f32, z: f32, h: f32, b: f32) -> f32 { let e = abs(z) - h; return max(max(d, e), (d + e + b) * .7071); }
fn head(p: vec3f) -> f32 {
  let d = bow(p.xy);
  // A raised rim runs around the field and the hole.
  let field = max(length((p.xy - MID) * vec2f(1., 1.03)) - .470, .050 - eye(p.xy));
  return sheet(d, p.z, THICK + .018 - .026 * sm(.008, -.012, field) * (1. - m.small), .028);
}
fn milled(p: vec3f) -> f32 {
  let d = blade(p.xy);
  // One broad groove and a narrow one beside it, milled out through the tip.
  let z = THICK - .008 - abs(p.z);
  let fine = max(abs(p.x + .012) - .008 + .05 * m.small, z - .016);
  return max(sheet(d, p.z, THICK - .008, .020), -min(max(broad(p), z - .036), fine));
}
fn broad(p: vec3f) -> f32 { return abs(p.x + .078) - .036 - .010 * m.small; }
fn map(p: vec3f) -> f32 { return min(head(p), milled(p)); }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let s = to_world(p).xy; let flat_ = abs(h.nl.z);
  // Sheets of brass: one wide soft sheen, that slides as they turn, and a long fall
  // to the foot. All of it is ground along its length.
  let u = dot(s, vec2f(.55, -.60)) + 1.1 * (h.n.x + .1);
  var v = .43 + .32 * bump(u + .42, .36) - .22 * sm(-.1, .75, u) + .09 * s.y;
  let grain = noise(vec2f(p.x * 160. + 40., p.y * 2.5)) * .6 + noise(vec2f(p.x * 70., p.y * 1.5)) * .4;
  v += (grain - .5) * .09 * (1. - m.small);
  if (p.y < 0.) {
    // Dim in the grooves, and close under the stop.
    let sunk = THICK - .008 - abs(p.z);
    v = v * mix(1., .80, sm(.006, .014, sunk)) * mix(1., .66, exp(p.y / .035));
  }
  // Bevels and walls by the light they face.
  let e = .16 + .86 * sm(-.35, .92, h.key);
  v = mix(e, v, sm(.80, .97, flat_));
  let glint = bump(dot(s, vec2f(.7071)) - mix(1.7, -1.7, sat(m.flip * 1.2 - .1)), .14) * step(m.flip, .9999);
  v += glint * (.55 - .3 * v);
  return gold(v * mix(.42, 1., h.ao));
}
