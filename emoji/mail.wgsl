//! name: Envelope
//! char: ✉️
//! kind: free
//! zoom: 1.05
//! turn: 0.36
//! poke: squash=-.9 hop=.9 flip=1.7

// Marched as in shaders/march.wgsl, but how far it is open is worked out once for a
// pixel, and the thin sheets need no ambient shade: that compiles much faster.
struct Hit { p: vec3f, nl: vec3f, n: vec3f, key: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
struct Open { up: f32, far: f32, a: f32, turn: vec2f }   // letter, distance, angle of the flap, its cosine and sine
var<private> now: Open;
const W = .975;       // half width
const H = .655;       // half height
const TIP = .830;     // how far down the flap reaches
fn rise() -> f32 { let f = m.flip; return sm(.20, .42, f) * sm(.80, .60, f) + .06 * sin(sat((f - .36) / .26) * TAU) * step(f, .99); }
// The angle of the flap: 0 is closed.
fn swing() -> f32 {
  let f = m.flip; let shut = sat((f - .90) / .10);
  return 3.75 * sm(.0, .30, f) * sm(.93, .66, f) + .10 * sin(shut * 3.14159) * (1. - shut) + .13 * m.warm * (.5 - .5 * cos(m.time * 3.));
}
// While it is open it stands lower and a little further away, to leave room for the flap.
fn away() -> f32 { let f = m.flip; return sm(.0, .19, f) * sm(.99, .80, f); }
fn inside(p: vec3f) -> vec3f { return (p + vec3f(0, .25 * now.far, 0)) / (1. - .13 * now.far); }
fn pose() -> mat3x3f { return rz(.016 * m.warm * sin(m.time * 2.)) * rx(.05); }
fn sheet(p: vec2f) -> f32 { return box2(p, vec2f(W, H), .034); }
// The lower flap of the pocket is glued over the two at the sides.
fn low(p: vec2f) -> f32 { return dot(vec2f(sqrt(p.x * p.x + .004) - W, p.y + H), vec2f(.6122, .7907)); }
fn letter2(p: vec2f) -> f32 { return box2(vec2f(p.x, p.y + .035 - .60 * now.up), vec2f(.865, .575), .018); }
// In the space of the flap: across, along from its fold, off it.
fn on_flap(p: vec3f) -> vec3f { let y = p.y - H; let t = now.turn; return vec3f(p.x, p.z * t.y - y * t.x, y * t.y + p.z * t.x); }
fn flap2(q: vec2f) -> f32 {
  let x = sqrt(q.x * q.x + .0225) - .0825;
  return smax(sheet(vec2f(q.x, H - q.y)), dot(vec2f(x, q.y - TIP), vec2f(.6530, .7574)), .02);
}
fn flap(q: vec3f) -> f32 { let w = vec2f(flap2(q.xy), abs(q.z - .044) - .009) + .006; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .006; }
// Back, side flaps, lower flap, letter.
fn leaves(p: vec3f) -> vec4f {
  let s = sheet(p.xy);
  let d = vec4f(s, max(s, dot(vec2f(abs(p.x), p.y), vec2f(-.5576, .8301))), max(s, low(p.xy)), letter2(p.xy)) + .005;
  let z = abs(p.z + vec4f(.030, -.012, -.022, .006)) - vec4f(.009, .003, .003, .001);
  let i = max(d, vec4f(0)); let j = max(z, vec4f(0));
  return sqrt(i * i + j * j) + min(max(d, z), vec4f(0)) - .005;
}
fn map(o: vec3f) -> f32 {
  let p = inside(o); let a = leaves(p);
  return min(min(min(a.x, a.y), min(a.z, a.w)), flap(on_flap(p))) * (1. - .13 * now.far);
}
fn paper(v: f32) -> vec3f {
  var c = mix(lin(0x6C727Du), lin(0xB2B7BFu), sm(.0, .35, v));
  c = mix(c, lin(0xDEE0E4u), sm(.25, .65, v)); return mix(c, lin(0xF8F9FAu), sm(.60, 1., v));
}
// The lining: blue paper.
fn lining(v: f32) -> vec3f { return mix(lin(0x3D5FA6u), lin(0x8FB0E6u), v); }
fn shade(h: Hit) -> vec3f {
  let p = inside(h.p); let q = on_flap(p); let px = .006;
  let a = leaves(p); let a1 = now.a; let shut = sm(1.1, .0, a1); let key = .25 * (h.key - .55);
  let deep = 1. + 1.8 * m.small;
  let mouth = max(dot(vec2f(abs(p.x), p.y), vec2f(-.5576, .8301)), 0.);   // from the edge of the pocket upwards
  if (flap(q) < .002) {
    let d = flap2(q.xy); let y = q.y / TIP;
    if (h.nl.z * cos(a1) + h.nl.y * sin(a1) < -.5) {
      // Seen from within, with a margin of bare paper.
      let c = mix(paper(.78 + key), lining(sm(1.1, -.2, y)), sat(.5 - (d + .045) / px));
      return mix(c, paper(.30), sm(-.014, .0, d) * .6);
    }
    var c = paper(.90 - .20 * y + key);
    // The folded edge catches the light, and ends in a fine shade.
    let cut = sm(.02, .10, q.y);
    c = mix(c, vec3f(1), sm(-.024, -.011, d) * .9 * cut);
    c = mix(c, paper(.28), sm(-.010, .0, d) * .8 * cut);
    return mix(c, paper(.30), sm(-.016 - .05 * m.small, .0, d) * .6 * (1. - cut));
  }
  let rim = sheet(p.xy);
  if (a.w < .002) {
    let at = p.xy - vec2f(0, .60 * now.up - .035);
    var c = paper(.93 + key);
    let row = abs(fract(at.y / .110) - .5) * .110; let n = floor(at.y / .110);
    let end = mix(.55, -.10, step(3.5, n)) - .16 * hash(vec2f(n, 3.));
    c = mix(c, lin(0xA9B1BFu), sat(.5 - max(row - .010, max(-at.x - .70, at.x - end)) / px) * step(n, 3.5) * (1. - m.small));
    c = mix(c, paper(.35), sm(-.020, .0, letter2(p.xy)) * .6);
    return c * mix(vec3f(1), vec3f(.74, .76, .82), exp(-mouth / .035) * step(p.y, H));
  }
  if (min(a.y, a.z) > .002) {
    // The back, and in the mouth its lining.
    let c = mix(paper(.40 + key), lining(sm(.0, .7, p.y) * .8), step(.5, h.nl.z) * step(rim, -.012));
    return c * mix(vec3f(1), vec3f(.62, .64, .72), exp(-max(letter2(p.xy), 0.) / .05));
  }
  let under = a.z > .002; let seam = max(low(p.xy), 0.);
  var v = .71 + .10 * (p.y + H) + key;
  if (under) { v -= .07 + .05 * sm(-.3, .5, p.x); }
  var c = paper(v);
  if (under) { c *= mix(vec3f(1), vec3f(.70, .715, .76), exp(-seam / (.022 * deep)) * sm(-.02, -.06, rim)); }
  else { c = mix(c, vec3f(1), sm(-.020, -.009, low(p.xy)) * sm(-.001, -.007, low(p.xy)) * .8); }
  // The shade under the flap falls down and blurs as the flap lifts.
  let blur = .020 * deep + .10 * a1; let gap = max(flap2(vec2f(p.x, (H - p.y - .010) / (cos(a1) + .5 * sin(a1)))) + .25 * a1, 0.);
  c *= mix(vec3f(1), mix(vec3f(.50, .52, .58), vec3f(.30, .32, .38), m.small), (exp(-gap / blur) * .8 + .2 * exp(-gap / (.08 + blur))) * shut * step(.5, h.nl.z));
  // The mouth of the pocket ends in a cut edge.
  return mix(c, paper(.30), sm(-.016 - .085 * m.small, .0, rim) * .68);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let k = m.squash; let g = spot.r * max(sqrt(k), 1. / k);
  let o = to_local(vec3f(at.x * sqrt(k), (at.y + 1.) / k - 1., 1.4)); let d = to_local(vec3f(0, 0, -1));
  if (spot.start < 0.) {
    let a = swing(); now = Open(rise(), away(), a, vec2f(cos(a), sin(a)));
    // A beam as wide as the pixel goes the way that all its rays share.
    let b = to_local(vec3f(spot.at.x * sqrt(k), (spot.at.y + 1.) / k - 1., 1.4)); spot.start = .1;
    for (var i = 0; i < 60; i++) {
      let h = map(b + d * spot.start) * .85 - g;
      if (h < .002) { break; }
      spot.start += h;
      if (spot.start > 2.8) { break; }
    }
  }
  var t = spot.start; var near = false;
  if (t > 2.8) { return vec4f(0); }
  for (var i = 0; i < 90; i++) {
    let h = map(o + d * t);
    if (h < .0005) { near = true; break; }
    t += h * .85;
    if (t > 2.8) { break; }
  }
  if (!near) { return vec4f(0); }
  let p = o + d * t; var nl = vec3f(0); let four = 4 + i32(m.small * .1);
  for (var i = 0; i < four; i++) {
    let e = vec3f(vec3<i32>(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    nl += e * map(p + e * .0007);
  }
  nl = normalize(nl); let n = to_world(nl);
  return vec4f(pow(clamp(shade(Hit(p, nl, n, dot(n, normalize(KEY)), 1. - sat(n.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
