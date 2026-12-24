//! name: Scissors
//! char: ✂️
//! kind: free
//! zoom: .985
//! turn: 0.42
//! poke: flip=1.05

const STEP = .86;
const OPEN = .530;               // half the angle between the blades
const EDGE = .035;               // the cutting edge lies this far past the screw
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.7)) * rx(.17) * ry(-.24); }
var<private> cs: vec2f;          // cosine and sine of the half angle
var<private> away: f32;
fn set_up() {
  let f = m.flip; let live = step(f, .9999);
  let shut = max(sm(.0, .17, f) * sm(.40, .20, f), sm(.40, .57, f) * sm(.84, .62, f)) * live;
  let a = OPEN * (1. - .93 * shut) + .075 * m.warm * sin(m.time * 3.2) * (1. - shut) + .10 * live * sin(sat((f - .78) / .22) * TAU * .5) * sm(1., .9, f);
  cs = vec2f(cos(a), sin(a)); away = 1. + .19 * shut + .06 * m.warm + .04 * sm(.0, .1, f) * sm(1., .9, f);
}
// One half with its blade downwards, the edge to the right. x: steel, y: plastic.
fn blade(q: vec2f) -> f32 {
  // A straight edge, and a back that bows to the point.
  let back = length(q - vec2f(1.700, -.140)) - 1.915;
  return max(max(q.x - EDGE, back), q.y - .06);
}
fn grip(q: vec3f, long: f32) -> f32 {
  let mid = mix(vec2f(.292, .660), vec2f(.292, .690), long);
  let o = turn2(q.xy - mid, mix(.30, .26, long));
  let loop_ = abs(ellipse(o, mix(vec2f(.212, .234), vec2f(.204, .312), long)));
  let w = .066 + .012 * m.small;
  let ring = length(vec2f(loop_, q.z * 1.15)) - w;
  // The neck that takes the tang.
  let a = vec2f(.030, .150); let b = vec2f(.130, .420); let d = b - a; let h = sat(dot(q.xy - a, d) / dot(d, d));
  let neck = length(vec2f(length(q.xy - a - d * h), q.z * 1.15)) - mix(.092, .070, h);
  return max(smin(ring, neck, .13), .8 * (.170 - dot(q.xy, vec2f(.18, .98)))) * .92;
}
fn half_(q: vec3f, long: f32) -> vec2f {
  let z = abs(q.z); let into = EDGE - q.x;
  let a = vec2f(.0, .0); let b = vec2f(.066, .30); let d = b - a; let h = sat(dot(q.xy - a, d) / dot(d, d));
  let tang = length(q.xy - a - d * h) - mix(.140, .060, sm(.0, .5, h));
  let e = smin(blade(q.xy), tang, .10);
  // Ground thin towards the edge, a small chamfer along the back.
  let ground = max(.092 - into, 0.) * sm(-.10, -.16, q.y);
  let thick = z - .026 + .24 * ground;
  let steel_ = max(max(e, thick), (e + thick + .012) * .7071);
  return vec2f(steel_, grip(q, long));
}
fn place(p: vec3f, i: i32) -> vec3f {
  let s = f32(1 - 2 * i); let q = vec2f(p.x * s, p.y);
  return vec3f(cs.x * q.x - cs.y * q.y, cs.y * q.x + cs.x * q.y, p.z - .027 * s);
}
fn screw(p: vec3f) -> f32 {
  let r = length(p.xy); let z = abs(p.z) - .052;
  let head = max(r - .082, z - .030 + 2.2 * r * r) * .9;
  let o = dot(p.xy, vec2f(.6, .8));
  return max(head, -max(abs(o) - .0125, .012 - z));
}
fn parts(p: vec3f) -> vec2f {
  var d = vec2f(9.); let n = 2 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) { d = min(d, half_(place(p, i), f32(i))); }
  return d;
}
fn map(p0: vec3f) -> f32 {
  let p = p0 * away + vec3f(-.03, -.09, 0); let d = parts(p);
  return min(min(d.x, d.y), screw(p)) / away;
}
fn chrome(u: f32) -> vec3f {
  var c = mix(lin(0x8A7A74u), lin(0x37383Fu), sm(-1., -.50, u));
  c = mix(c, lin(0x7C8593u), sm(-.46, -.12, u)); c = mix(c, lin(0xB9C3CFu), sm(-.14, .12, u));
  c = mix(c, lin(0xF6F9FCu), sm(.10, .34, u)); c = mix(c, lin(0xA9C2DFu), sm(.40, .70, u));
  return mix(c, lin(0x6E8DB2u), sm(.70, 1., u));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p * away + vec3f(-.03, -.09, 0); let d = parts(p); let pin = screw(p);
  let run = m.warm * sin(m.time * 1.9) * .3;
  if (d.y < d.x && d.y < pin) {
    // Enamelled plastic: deep red below, one soft narrow lamp.
    let w = dot(h.n, normalize(vec3f(-.34, .78, .52))) + .12 * p.y;
    var c = mix(lin(0x68040Eu), lin(0xB80E1Au), sm(-.62, .02, w)); c = mix(c, lin(0xE02B34u), sm(-.05, .55, w));
    c = mix(c, lin(0xF4646Au), sm(.50, 1.05, w));
    c = mix(c, lin(0xFFB4B2u), lamp(h.r, normalize(vec3f(-.45, .75, .50)), vec2f(.42, .10), .13) * .85);
    c = mix(c, lin(0x7A0712u), pow(h.edge, 2.6) * .65);
    return c * mix(vec3f(.42, .22, .24), vec3f(1), h.ao);
  }
  let u = .62 * h.r.y - .52 * h.r.x + .20 * p.y + run;
  var c = chrome(u);
  if (d.x < pin) {
    let front = place(p, 0); let is_front = half_(front, 0.).x < .003;
    let q = select(place(p, 1), front, is_front); let into = EDGE - q.x;
    let s = h.p.xy;
    let w = 1.1 * (q.y + .62) - .9 * (into - .12) - 1.4 * (h.n.x + .24) + 1.3 * (h.n.y + .17) + run + select(-.12, .08, is_front);
    var f = mix(lin(0x68727Fu), lin(0xA4B1C1u), sm(-.75, .0, w)); f = mix(f, lin(0xF3F7FBu), bump(w - .20, .26));
    f = mix(f, lin(0x7D90A8u), sm(.35, .75, w));
    f *= 1. + .09 * (noise(vec2f(q.y * 170., q.x * 5.)) - .5) * (1. - m.small);
    // The ground edge takes another light than the face.
    let edge_ = sm(.094, .088, into) * sm(-.10, -.16, q.y);
    let g = mix(lin(0x545A66u), lin(0xD5DDE6u), sm(-.9, .7, 1.6 * (q.y + .55) + run * 2.));
    f = mix(f, g, edge_);
    f = mix(f, lin(0x8391A3u), .45 * m.small);
    c = mix(c, f, sm(.80, .95, abs(h.nl.z)));
    // The front half shades the other one, the screw and the plastic what lies around them.
    let cover = half_(front, 0.);
    if (!is_front) { c *= mix(vec3f(1), vec3f(.46, .47, .53), exp(-max(min(cover.x, cover.y), 0.) / .040)); }
    c *= mix(vec3f(1), vec3f(.52, .53, .58), exp(-max(length(p.xy + vec2f(-.012, .016)) - .080, 0.) / .018) * .8);
    c *= mix(vec3f(1), vec3f(.55, .47, .50), exp(-max(d.y, 0.) / .022));
  }
  return c * mix(vec3f(.26, .25, .28), vec3f(1), h.ao);
}

// ---- A solid like those of `march`, with a marcher of its own that compiles faster.
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, ao: f32, edge: f32 }
// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.); set_up();
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false;
  let steps = 120 + none; let fine = clamp(px * .15, .0004, .0015);
  for (var i = 0; i < steps; i++) {
    if (t > 4.) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * STEP;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    if (h < fine) { hit = true; t += min(h, 0.); break; }
    t += h;
  }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.;
  // The slope from four looks around the point, then the open air above it from five.
  let known = abs(t - air.y) < .015; let looks = select(9, 4, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0007, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  n = normalize(g); let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, n, w, reflect(vec3f(0, 0, -1), w), air.x, 1. - sat(w.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
