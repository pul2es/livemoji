//! name: Soft Ice Cream
//! char: 🍦
//! kind: free
//! zoom: 1.06
//! turn: 0.42
//! poke: squash=-.5 hop=1.0 act=7 flip=1.3

const KEY = vec3f(-.40, .76, .51);
const RIM = -.115;    // the upper edge of the cone
const TIP = -1.045;
const WIDE = .455;
const LONG = 1.235;   // length of the ice along its bent middle
fn pose() -> mat3x3f { return rz(.020 * m.warm * sin(m.time * 1.7)) * rx(.13); }

// What the last look at the solid found: distance of ice and of wafer, depth in a
// furrow, and how high on a rib of the lattice.
var<private> found: vec4f;

// Undoes a bend to the left: from height y round a circle of radius r, by at most a.
fn unbend(p: vec3f, y: f32, r: f32, a: f32) -> vec3f {
  let c = vec2f(p.x + r, p.y - y); let t = clamp(atan2(c.y, c.x), 0., a); let q = turn2(c, -t);
  return vec3f(q.x - r, y + t * r + q.y, p.z);
}
// ---- The ice, straightened out: x, height, z.
fn straight(at: vec3f) -> vec3f {
  let tall = 1. + .20 * clamp(m.act, -.9, .45); let y = (at.y - RIM) / tall;
  var p = vec3f(at.x * sqrt(tall), y + RIM, at.z * sqrt(tall));
  let up = max(y, 0.);
  p.x -= (m.warm * .06 * sin(m.time * 2.3) + .09 * clamp(m.act, -.8, .8) * sin(m.time * 11.)) * up * up;
  // The tip whips round once, the foot follows it.
  let a = -TAU * sm(.0, .85, m.flip + .12 * min(up, 1.) * sm(.0, .3, m.flip) * sm(1., .6, m.flip));
  let t = turn2(p.xz, a); p = vec3f(t.x, p.y, t.y);
  p.x -= .120 * sm(.05, .70, up);
  // Further up it curls, ever tighter.
  return unbend(unbend(p, .48, .75, .36), .75, .235, 2.6);
}
fn ice(at: vec3f) -> vec2f {
  let p = straight(at); let r = length(p.xz);
  let s = p.y - RIM; let k = sat((s + .08) / (LONG + .08));
  // Two strands wind upwards; v runs across one of them.
  let v = fract(s * 2.75 + .75 * s * s + atan2(p.x, p.z) / TAU * 2. + .30);
  let lo = max(.36 - v, 0.) / .36; let hi = max(v - .36, 0.) / .64;
  var deep = lo * lo + hi * hi * (1. - .25 * hi) * 1.33;
  // The foot swells out of the rim and lies on it.
  let foot = sat((s + .07) / .20); deep = mix(.10, deep, sm(-.03, .20, s));
  let wide = (.700 * pow(1. - k, 1.38) + .010) * (1. - sq(1. - foot) * .34);
  // A shallow fold runs along each strand.
  let fold = (exp(-sq((v - .58) / .055)) + .7 * exp(-sq((v - .78) / .045))) * sm(1., .7, k) * sm(.0, .16, s) * (1. - m.small);
  let d = (r - wide * (1. - .205 * deep - .034 * fold)) * .80;
  return vec2f(smax(smax(d, RIM - .07 - p.y, .02), p.y - RIM - LONG, .02), deep + .30 * fold);
}
// A drop creeps from the ice while it is touched.
fn drip(p: vec3f) -> f32 {
  let l = m.warm * (.5 - .5 * cos(m.time * .9)) * .22; let a = vec3f(-.250, RIM + .03, .400);
  let b = a + vec3f(.10, -1., -.17) * l;
  return capsule(p, a, b, .034 * m.warm + .014 * sat((a.y - p.y) / .2)) + .06 * (1. - m.warm);
}
// ---- The cone, rolled from a flat wafer: its lattice is square on the wafer.
const HALF = .4393;   // sine of half the angle at the tip
fn cone(p: vec3f) -> vec2f {
  let r = length(p.xz); let y = p.y - TIP; let s = WIDE / (RIM - TIP); let c = 1. / sqrt(1. + s * s);
  let l = length(vec2f(r, y)); let a = atan2(p.x, p.z) * HALF + .7854;
  let g = abs(fract(vec2f(cos(a), sin(a)) * l / .168 + .5) - .5);
  let rib = sm(.21, .11, min(g.x, g.y)) * sm(.08, .20, y);
  let wall = smax(smax((r - y * s) * c - .024 * rib, p.y - RIM, .02), .045 - y, .05);
  // The rim: a band with a lip above and a thinner one below.
  let q = vec2f(r - y * s, p.y - RIM);
  let band = length(max(abs(q - vec2f(.010, -.070)) - vec2f(.010, .060), vec2f(0))) - .018;
  let lips = min(length(q - vec2f(.030, -.018)) - .027, length(q - vec2f(.024, -.145)) - .019);
  return vec2f(min(wall, smin(band, lips, .025)), select(rib, 1., p.y > RIM - .163));
}
fn map(p: vec3f) -> f32 {
  let i = ice(p); let c = cone(p); let d = smin(i.x, drip(p), .045);
  found = vec4f(d, c.x, i.y, c.y);
  return min(d, c.x);
}

fn wafer(v: f32) -> vec3f {
  var c = mix(lin(0x8E4E14u), lin(0xC4822Eu), sm(.0, .28, v)); c = mix(c, lin(0xE4AC52u), sm(.20, .50, v));
  c = mix(c, lin(0xF5CD80u), sm(.44, .78, v)); return mix(c, lin(0xFFE6B0u), sm(.76, 1.02, v));
}
fn shade(p: vec3f, n: vec3f, ao: f32) -> vec3f {
  let edge = 1. - sat(n.z); let key = dot(n, normalize(KEY));
  if (found.x < found.y) {
    let deep = min(found.z, 1.);
    let v = .47 + .47 * key + .08 * p.y - .20 * deep * deep;
    var c = mix(lin(0x9A6E2Cu), lin(0xD6B474u), sm(.0, .28, v)); c = mix(c, lin(0xEFDDB2u), sm(.18, .50, v));
    c = mix(c, lin(0xFAF1DAu), sm(.44, .74, v)); c = mix(c, lin(0xFFFCF3u), sm(.72, .98, v));
    c = mix(c, lin(0xB08A4Cu), pow(edge, 3. - 1.2 * m.small) * (.50 + .15 * m.small));
    return c * mix(vec3f(.52, .37, .18), vec3f(1), ao);
  }
  var c = wafer(.53 + .46 * key + .10 * p.y - .10 * p.x);
  c = mix(c * vec3f(.84, .72, .54), c, found.w);
  c = mix(c, lin(0x8A4A10u), pow(edge, 3.) * .50);
  c = mix(c, lin(0x7A4010u), .45 * sm(.07, .0, found.x));
  return c * mix(vec3f(.46, .31, .16), vec3f(1), ao);
}

var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.); if (abs(q.x) > min(.22 + .56 * (q.y + 1.06), min(.72, .72 - .55 * (q.y - .35)))) { return vec4f(0); }
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, 1.2); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let steps = 100 + none; let fine = clamp(px * .2, .0004, .002);
  for (var i = 0; i < steps; i++) {
    if (t > 2.8) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * .74;
    if (beam) {
      if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; }
      continue;
    }
    near = h; if (h < fine) { break; }
    t += h;
  }
  if (near > max(fine, .01)) { return vec4f(0); }
  let p = o + d * t;
  // The slope from four looks around the point, the open air above it from five, and
  // one more at the point itself.
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let known = abs(t - air.y) < .015;
  for (var i = 0; i < 10 + none; i++) {
    if (known && i > 3 && i < 9) { continue; }
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = select(.0096 * f32((i - 3) * (i - 3)) + .01, 0., i == 9);
    let h = map(p + select(n * far, c * .0008, i < 4));
    if (i < 4) { g += c * h; } else if (i < 9) { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  return vec4f(pow(clamp(shade(p, to_world(normalize(g)), air.x), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
