//! name: Wastebasket
//! char: 🗑️
//! kind: free
//! zoom: 1.055
//! turn: 0.40
//! poke: flip=1.9

// A basket of two layers of slanting wires, one laid over the other, welded to a
// rolled rim and to a ring on a steel floor. One ball of paper lies in it.
const TOP = .850;                  // heights of the middle of rim and foot
const LOW = -.910;
const WIDE = .860;                 // radii there
const SLIM = .640;
const TWIST = 2.15;                // how far a wire runs around on its way up
fn wire() -> f32 { return .0165 + .026 * m.small; }
fn many() -> f32 { return mix(17., 9., m.small); }
fn pose() -> mat3x3f { return rx(.13 - .55 * m.look.y); }

// The toss: the picture draws back, the ball jumps out, turns over in the air and
// falls in again; then the basket rocks.
const UP = .13; const DOWN = .62;
fn away() -> f32 { return (1. - .37 * sm(.0, .18, m.flip) * sm(1., .74, m.flip)) * (1. - .46 * abs(m.look.y)); }
fn fly() -> f32 { return sat((m.flip - UP) / (DOWN - UP)); }
fn rock() -> f32 {
  let f = m.flip; let hit = max(f - DOWN, 0.);
  return .030 * m.warm * sin(m.time * 5.2) * sm(.8, 1., f) + select(0., .060 * exp(-hit * 9.) * sin(hit * 48.), f < 1.)
    + .030 * sm(.03, .10, f) * sm(.24, .12, f);
}
const BALL = .32;
fn home() -> vec3f {
  let u = fly(); let hit = max(m.flip - DOWN, 0.);
  let hop = 8.2 * u * (1. - u) + .11 * abs(sin(hit * 24.)) * exp(-hit * 11.) * f32(m.flip < 1.);
  return vec3f(.08 - .36 * sin(u * TAU), LOW + BALL + .02 + hop, .02);
}

fn tri(x: f32) -> f32 { return abs(fract(x) - .5); }
// Folds that run straight and end sharp, as in crumpled paper.
fn folds(h: vec3f) -> f32 {
  let q = h + .12 * sin(h.yzx * 2.6 + 1.3);
  let a = vec3f(tri(dot(q, vec3f(.62, .41, .28)) + .13), tri(dot(q, vec3f(-.45, .60, .40)) + .41), tri(dot(q, vec3f(.22, -.48, .65)) + .77));
  let b = vec3f(tri(dot(q, vec3f(.95, -.55, .45)) + .2), tri(dot(q, vec3f(.3, .95, -.65)) + .6), tri(dot(q, vec3f(-.6, .4, .9)) + .35));
  let deep = min(b.x, min(b.y, b.z));
  return max(a.x, max(a.y, a.z)) * .42 + deep * .50 + abs(a.x - a.y) * .20;
}
fn turned(p: vec3f) -> vec3f { return rx(fly() * TAU) * rz(fly() * -TAU) * (p - home()) * (1. / BALL); }
fn paper(p: vec3f) -> f32 {
  let l = length(p - home()); if (l > BALL + .12) { return l - BALL - .04; }
  return (l - BALL * (.72 + folds(turned(p)))) * .62;
}
fn radius(y: f32) -> f32 { return mix(SLIM, WIDE, (y - LOW) / (TOP - LOW)); }
// Both layers at once.
fn mesh(p: vec3f) -> vec2f {
  let rho = length(p.xz); let r = radius(p.y); let w = wire();
  let a = vec2f(atan2(p.x, p.z)) + vec2f(1., -1.) * TWIST * (p.y - LOW) / (TOP - LOW);
  let k = many() / TAU; let off = (a * k - round(a * k)) / k * r * .80;
  let out = vec2f(rho - r) + vec2f(-.8, .8) * w;
  return max(sqrt(off * off + out * out) - w, vec2f(max(p.y - TOP, LOW - p.y)));
}
fn hoops(p: vec3f) -> f32 {
  let rho = length(p.xz); let e = .010 * m.small;
  let rim = length(vec2f(rho - WIDE - .012, p.y - TOP)) - .056 - e;
  let foot = length(vec2f(rho - SLIM - .010, p.y - LOW)) - .050 - e;
  return min(min(rim, foot), max(rho - SLIM, abs(p.y - LOW + .01) - .012));
}
fn map(p: vec3f) -> f32 { let w = mesh(p); return min(min(min(w.x, w.y), hoops(p)), paper(p)); }

// Polished steel: blue sky, white window, dark horizon, a warm floor.
fn room(y: f32) -> vec3f {
  var c = mix(lin(0x9C9EA6u), lin(0x8F8B8Fu), sm(-1.02, -.70, y));
  c = mix(c, lin(0x5A5357u), sm(-.74, -.46, y)); c = mix(c, lin(0x2B2E37u), sm(-.46, -.28, y));
  c = mix(c, lin(0x8E98A5u), sm(-.28, -.08, y)); c = mix(c, vec3f(1), sm(-.10, .14, y));
  c = mix(c, lin(0xBFD6F2u), sm(.42, .62, y)); return mix(c, lin(0x84A2C8u), sm(.62, 1., y));
}
fn shade(p: vec3f, nl: vec3f) -> vec3f {
  let n = to_world(nl); let r = reflect(vec3f(0, 0, -1), n); let w = mesh(p); let h = hoops(p); let b = paper(p);
  let lo = min(min(w.x, w.y), min(h, b)); let deep = to_world(p).z;
  if (lo == b) {
    let q = (p - home()) / BALL; let v = dot(n, normalize(vec3f(-.50, .72, .48)));
    var c = mix(lin(0x858994u), lin(0xC9CBD0u), sm(-.50, .15, v)); c = mix(c, lin(0xF6F5F1u), sm(.05, .62, v));
    return c * mix(.62, 1., sm(-1., .1, q.y));
  }
  let y = dot(r, normalize(vec3f(-.34, .84, .30)));
  var c = room(y); let edge = 1. - sat(n.z);
  c = mix(c, lin(0x4A5566u), sm(.35, 1., edge) * .75);
  if (lo == h) {
    // The long round of the rim darkens towards both ends.
    c *= mix(1., .62, sm(.45, 1., abs(to_world(p).x) / WIDE)) * mix(.55, 1., sm(-.5, .1, deep));
    if (nl.y > .9 && p.y < 0. && length(p.xz) < SLIM - .04) { c = mix(lin(0x5B626Eu), lin(0xA9B2BFu), sm(.4, -.6, p.z)); let e = home(); c *= mix(1., mix(.40, 1., sm(.10, .42, length(p.xz - e.xz))), sm(.5, .0, e.y - LOW - BALL)); }
    return c;
  }
  // Wires in the back are dimmer and bluer; under the other layer lies a short shade.
  c *= mix(vec3f(.36, .43, .54), vec3f(1), sm(-.45, .30, deep));
  c *= mix(.45, 1., sm(.0, .030, max(w.x, w.y)));
  c *= mix(.45, 1., sm(.05, .14, TOP - p.y)) * mix(.6, 1., sm(.05, .12, p.y - LOW));
  return c;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let s = away(); var q = (at + vec2f(0, 1. - .22 * abs(m.look.y))) / s - vec2f(0, 1);
  // It rocks on the edge it leans to.
  let a = rock(); let pivot = vec2f(-sign(a) * SLIM, LOW - .05); q = turn2(q - pivot, -a) + pivot;
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  if (abs(q.x) > 1.0 || q.y > 1.9) { return vec4f(0); }
  let fine = clamp(px * .15, .0004, .0025);
  var t = .8; var near = 1.;
  for (var i = 0; i < 100 + none; i++) {
    near = map(o + d * t); if (near < fine || t > 3.2) { break; }
    t += max(near, .003);
  }
  if (near > fine * 2.) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0);
  for (var i = 0; i < 4 + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; g += c * map(p + c * .0008);
  }
  return vec4f(pow(clamp(shade(p, normalize(g)), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
