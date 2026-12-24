//! name: Umbrella
//! char: ☂️
//! kind: free
//! zoom: 1.06
//! turn: 0.40
//! poke: flip=1.9

// Marched like a `march` emoji, by a marcher of its own that compiles faster.
const TOP = .845;                   // where the ribs meet
const TAN = .41421;                 // half the angle between two ribs
const HOOK = vec2f(-.150, -.755);   // middle of the bend of the grip
fn pose() -> mat3x3f {
  let w = m.warm; let t = m.time;
  return rz(-.17 + w * (.050 * sin(t * 2.1) + .022 * sin(t * 3.7)) + .05 * snap()) * rx(-.125 + .03 * w * sin(t * 1.6)) * ry(.17 + .10 * w * sin(t * 1.1));
}
// A click: it closes, waits, springs open and trembles.
fn snap() -> f32 { let f = m.flip; return select(0., exp(-(f - .47) * 9.) * sin((f - .47) * 52.) * sm(1., .85, f), f > .47); }
fn shut() -> f32 { let f = m.flip; return sm(.0, .27, f) * sm(.50, .42, f) - .05 * snap(); }

// Eight ribs folded onto one: x along the rib, y up, z away from it.
fn fold(p: vec3f) -> vec3f {
  var q = abs(p.xz); q = vec2f(max(q.x, q.y), min(q.x, q.y));
  return vec3f(q.x * .92388 + q.y * .38268, p.y, abs(q.y * .92388 - q.x * .38268));
}
// How it stands now, worked out once for a pixel: closed, half axes of the dome, height of
// the hem, and where on the rib that is.
var<private> E: f32; var<private> AXES: vec2f; var<private> HEM: f32; var<private> END: vec2f;
fn stand() {
  let c = shut(); E = max(c, 0.);
  AXES = vec2f(mix(.995, .150, c) * (1. - .24 * E * (1. - E)), mix(.82, 1.28, c));
  HEM = TOP - mix(.625, .98, c); let h = (HEM - TOP) / AXES.y + 1.; END = vec2f(AXES.x * sqrt(1. - h * h) - .008, HEM - .004);
}
// The open cloth: its distance, and how far it is to the hem (positive above).
fn cloth(q: vec3f) -> vec2f {
  // Straight from rib to rib, and hanging inwards once it is slack.
  let s = q.x + q.z * TAN * (1.03 + 1.87 * E);
  let v = vec2f(s, q.y - TOP + AXES.y) / AXES; let a = length(v);
  let w = sat(q.z / max(q.x * TAN, .02));
  return vec2f(a * (a - 1.) / max(length(v / AXES), 1e-3) * (.96 - .24 * E), q.y - HEM - .070 * w * (2. - w) - .012 * m.warm * sin(m.time * 5. + 9. * q.y));
}
fn grip(p: vec3f) -> f32 {
  let q = p.xy - HOOK; let r = .150; let ring = length(vec2f(length(q) - r, p.z));
  let up = length(vec3f(q.x - r, max(q.y - .240, 0.), p.z)); let lip = length(vec3f(q.x + r, max(q.y - .040, 0.), p.z));
  return select(min(up, lip), ring, q.y < 0.) - .047 - .030 * m.small;
}
fn metal(p: vec3f, q: vec3f, c: vec2f) -> f32 {
  let r = length(p.xz);
  let pole = max(r - .0255 - .024 * m.small, abs(p.y - .12) - .70);
  let tip = max(r - .012 - .13 * max(TOP + .125 - p.y, 0.) * .5, abs(p.y - TOP - .03) - .095) * .95;
  // Ribs under the cloth, and the stays that hold them.
  let rib = max(length(vec2f(q.z, c.x + .013)) - .0085, -c.y); let end = length(q - vec3f(END, 0.)) - .0155 - .006 * m.small;
  let a = vec2f(.035, .34 - .36 * E); let b = vec2f(.50 - .40 * E, TOP - .145 - .235 * E); let l = b - a;
  let k = sat(dot(q.xy - a, l) / dot(l, l)); let stay = length(vec3f(q.xy - a - l * k, q.z)) - .0085;
  let cap = max(r - .054, abs(p.y + .500) - .013); let runner = max(r - .042, abs(p.y - a.y) - .040);
  return min(min(pole, tip), min(min(min(rib, end), stay), min(runner, cap)));
}
fn map(p: vec3f) -> f32 {
  let q = fold(p); let c = cloth(q);
  let sheet = smax(abs(c.x) - .0065, -c.y, .006);
  return min(min(sheet, metal(p, q, c)), grip(p));
}
struct Hit { p: vec3f, n: vec3f, r: vec3f, ao: f32 }
fn satin(v: f32) -> vec3f {
  var c = mix(lin(0x1D0A5Cu), lin(0x4517A8u), sm(-.10, .28, v)); c = mix(c, lin(0x6E2EDCu), sm(.22, .55, v));
  c = mix(c, lin(0x9152F5u), sm(.48, .80, v)); return mix(c, lin(0xD3A4FFu), sm(.76, 1.10, v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = fold(p); let c = cloth(q); let g = grip(p); let mt = metal(p, q, c);
  let sheet = max(abs(c.x) - .0065, -c.y);
  if (g < min(sheet, mt)) {
    let u = dot(h.n, normalize(vec3f(-.55, .60, .58)));
    let along = select(p.y, atan2(p.y - HOOK.y, p.x - HOOK.x) * .15, p.y < HOOK.y);
    let grain = (noise(vec2f(along * 9., p.z * 70. + 20. + (select(p.x - HOOK.x, length(p.xy - HOOK), p.y < HOOK.y) - .15) * 70.)) - .5) * (1. - m.small);
    var w = mix(lin(0x2E1006u), lin(0x7E3812u), sm(-.55, .30, u + grain * .35)); w = mix(w, lin(0xBF6A28u), sm(.15, .85, u + grain * .25));
    w = mix(w, lin(0xFFD2A0u), lamp(h.r, normalize(vec3f(-.62, .35, .70)), vec2f(.02, 1.), .34) * .60);
    return w * mix(vec3f(.4, .3, .3), vec3f(1), h.ao);
  }
  if (mt < sheet) {
    // Steel seen against white: grey sides, one narrow light.
    let u = dot(h.n, normalize(vec3f(-.80, .20, .56)));
    var s = mix(lin(0x33363Eu), lin(0x7D8590u), sm(-.60, .35, u)); s = mix(s, lin(0xF1F4F8u), sm(.42, .78, u)); s = mix(s, lin(0x8E9BAEu), sm(.84, 1., u));
    let under = step(c.x, 0.) * step(p.y, TOP - .02);
    s = mix(s, s * lin(0xA58CDCu), under * sm(.10, .35, p.y));
    // Brass where the grip takes the shaft.
    if (p.y < -.48) { s = gold(.12 + .74 * sm(-.5, .9, u)); }
    return s * mix(vec3f(.4, .4, .46), vec3f(1), h.ao);
  }
  let ang = atan2(p.z, p.x) / (TAU / 8.); let a = (ang - round(ang)) * 2.; let ta = round(ang) * TAU / 8.;
  let side = vec3f(-sin(ta), 0., cos(ta)); let far = length(p.xz);
  // The cloth hangs in a little between two ribs.
  let n = normalize(h.n - to_world(side) * a * .30 * sm(.0, .5, far));
  let l = dot(n, normalize(vec3f(-.50, .66, .56)));
  if (c.x < 0.) {
    // Inside: daylight comes through the cloth, most near the hem.
    let v = .02 + .40 * sm(.25, 1.05, far) * (.55 - .45 * n.x) - .10 * abs(a) + .10 * sm(.1, -.05, c.y - .02);
    return satin(v) * mix(vec3f(.36, .30, .5), vec3f(1), h.ao) * vec3f(1., .85, .90);
  }
  let hh = normalize(vec3f(-.42, .50, 1.35));
  var v = .02 + .10 * sm(.45, .85, p.y) + .60 * sm(-.35, .95, l) + .56 * pow(sat(dot(n, hh)), 14.);
  // A seam runs over each rib; a stitched hem.
  v += .16 * bump(q.z - .013, .008) * sm(.02, .3, far) - .20 * bump(q.z, .006);
  v -= .10 * bump(c.y - .032, .005) * (1. - m.small);
  return satin(v) * mix(vec3f(.5, .42, .6), vec3f(1), h.ao);
}

// Drops shaken off as it springs open: they fly outwards and fall.
fn drops(at: vec2f, px: f32) -> vec4f {
  let t = (m.flip - .47) * 2.4; var o = vec4f(0);
  if (t <= 0. || t >= 1.1) { return o; }
  for (var i = 0; i < 12 + min(i32(m.res), 0); i++) {
    let k = f32(i); let a = hash(vec2f(k, 3.)); let b = hash(vec2f(k, 8.)); let s = (k + .5) / 6. - 1.;
    let u = t * 1.25 - .30 * a; if (u <= 0.) { continue; }
    let v = vec2f(s * (.10 + .16 * a), .30 + .75 * b - 3.4 * u);
    let c = vec2f((s + .12 * (b - .5)) * .82 + v.x * u, .24 - .22 * s + (.30 + .75 * b) * u - 1.7 * u * u); let g = normalize(v);
    let q = at - c; let l = vec2f(dot(q, g), q.x * g.y - q.y * g.x);
    let size = (.018 + .026 * a) * sm(0., .05, u) * sm(1., .75, u) + 1e-4;
    let d = length(vec2f(l.x * .72, l.y * (1. + .35 * clamp(-l.x / size, -.5, 1.)))) - size; let e = sat(.5 - d / px) * step(.004, size);
    let w = hex(0x23A5F0u); let y = q.y / size;
    let col = mix(mix(hex(0x1593E0u), hex(0x7FE2FFu), sm(.9, -.8, y)), hex(0xE2FBFFu), sm(.55, .1, length(q / size - vec2f(-.3, .4))));
    o = o * (1. - e) + vec4f(mix(col, w, sm(-.25, 0., d / size) * .6), 1.) * e;
  }
  return o;
}
fn render(at: vec2f, px: f32) -> vec4f { stand(); let w = drops(at, px); if (w.a > .99) { return w; } return w + solid(at, px) * (1. - w.a); }
fn solid(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let k = vec2f(sqrt(s), 1. / s); let none = min(i32(m.res), 0);
  let o = to_local(vec3f(at.x * k.x, (at.y + 1.) * k.y - 1., 2.)); let d = to_local(vec3f(0, 0, -1));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  let mid = to_local(vec3f(spot.at.x * k.x, (spot.at.y + 1.) * k.y - 1., 2.)); let r = spot.r * max(k.x, k.y);
  var beam = spot.start < 0. && m.grid > 1.; var t = select(max(spot.start, .7), .7, beam); var near = 1.;
  let fine = clamp(px * .15, .0004, .002);
  for (var i = 0; i < 120 + none; i++) {
    if (t > 3.3) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * .88;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    near = h; if (h < fine) { break; }
    t += h;
  }
  if (near > .012) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var n = vec3f(0); var ao = 0.; var f = 1.;
  for (var i = 0; i < 9 + none; i++) {
    if (i == 4) { n = normalize(g); }
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0007, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * f; f *= .65; }
  }
  let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, w, reflect(vec3f(0, 0, -1), w), sat(1. - 3.2 * ao))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
