//! name: Fountain pen
//! char: 🖋️
//! kind: free
//! zoom: 1.05
//! turn: 0.40
//! idle: 1
//! poke: flip=2.3

const KEY = vec3f(-.40, .76, .51);
const TIP = vec3f(0, -1.36, .030);
const TURNS = 21.5;                // of the pen while it writes, in radians
const EYE = -.905;                  // breather hole
// How far it is in the pose for writing, and how much of the line is written.
fn busy() -> f32 { let f = m.flip; return sm(.0, .13, f) * sm(.86, .66, f); }
fn done() -> f32 { let f = m.flip; let t = sat((f - .13) / .50); return mix(t, sm(0., 1., t), .5); }
fn pose() -> mat3x3f {
  let b = busy(); let w = b * sin(done() * TURNS);
  return rz(-.785 + .42 * b + .05 * w + .03 * m.warm * (1. - b) * sin(m.time * 2.2)) * rx(-.12) * ry(-.10);
}
// The line: loops that swing out and get smaller.
fn line(u: f32) -> vec2f {
  let a = u * TURNS - .5; let k = 1. - .38 * u; let y = -.150 * k * cos(a);
  return vec2f(-.77 + .92 * u - .128 * k * sin(a) + .30 * y, -.80 + y);
}
fn radius(y: f32) -> f32 {
  // Grip, waisted and with a small lip in front, then the barrel.
  let g = .172 + .055 * sm(-.52, -.06, y) + .007 * bump(y + .57, .05);
  return mix(g, .262 - .022 * sq((y - .30) / .8), step(-.045, y)) + .022 * m.small;
}
fn body(p: vec3f) -> f32 {
  let r = length(p.xz);
  let side = (r - radius(p.y)) * .97;
  let end = ellipsoid(vec3f(p.x, max(p.y - .52, 0.), p.z), vec3f(.272 + .022 * m.small, .84, .272 + .022 * m.small));
  return max(smax(side, end, .05), -.60 - p.y);
}
fn rings(y: f32) -> f32 {
  let w = vec3f(.020, .044, .018) + vec3f(.022, .030, -.09) * m.small;
  let q = abs(vec3f(y) - vec3f(-.600, -.060, .905)) - w;
  return min(q.x, min(q.y, q.z));
}
// Half the width of the nib.
fn wide(y: f32) -> f32 {
  let t = sat((y - TIP.y) / .50);
  let blade = .62 * t * t * (3. - 2. * t) + .38 * t * (2. - t);
  return (.016 + .212 * blade - .102 * sm(-.87, -.63, y)) * (1. + .32 * m.small);
}
fn crest(p: vec2f) -> f32 { return TIP.z + .115 * sm(-1.36, -.75, p.y) - 1.35 * p.x * p.x; }
fn nib(p: vec3f) -> f32 {
  let e = (abs(p.x) - wide(p.y)) * .84;
  let sheet = abs(p.z - crest(p.xy)) * .82 - .012;
  let d = max(max(e, sheet), max(TIP.y - p.y, p.y + .612));
  let hole = .036 + .020 * m.small - length(p.xy - vec2f(0, EYE));
  // The hard bead at its point.
  return min(max(d, hole), length((p - TIP - vec3f(0, .012, 0)) * vec3f(1, .7, 1)) - .021);
}
fn feed(p: vec3f) -> f32 {
  let y = p.y + 1.15; let r = .105 * sm(.0, .5, y) + .012;
  return max(length(vec2f(p.x, (p.z - crest(vec2f(0, p.y)) + .035 + r) * 1.1)) - r, max(-y, p.y + .58)) * .85;
}
struct Near { d: f32, id: f32 }
fn parts(p: vec3f) -> Near {
  let b = body(p); let g = max(b - .012, rings(p.y));
  var n = Near(b, 0.);
  if (g < n.d) { n = Near(g, 1.); }
  let a = nib(p); if (a < n.d) { n = Near(a, 2.); }
  let f = feed(p); if (f < n.d) { n = Near(f, 3.); }
  return n;
}
fn map(p: vec3f) -> f32 { return min(min(body(p), max(body(p) - .012, rings(p.y))), min(nib(p), feed(p))); }
fn normal(p: vec3f) -> vec3f {
  let e = vec2f(1, -1) * .0008; var n = vec3f(0);
  let k = 4 + min(i32(m.res), 0);
  for (var i = 0; i < k; i++) {
    let v = select(select(e.xyy, e.yyx, i == 1), select(e.yxy, e.xxx, i == 3), i > 1);
    n += v * map(p + v);
  }
  return normalize(n);
}
fn shade(p: vec3f, nl: vec3f, id: f32) -> vec3f {
  let n = to_world(nl); let axis = to_world(vec3f(0, 1, 0)); let key = dot(n, normalize(KEY));
  // The normal across the pen, towards the light.
  let across = normalize(vec2f(-axis.y, axis.x)); let u = dot(n.xy, across);
  let edge = 1. - sat(n.z);
  let glide = m.warm * bump(fract(m.phase * .42) * 4.6 - 2.1 - p.y, .24);
  if (id == 1.) {
    var v = .30 + .52 * sm(-.15, .55, u) - .16 * sm(.70, 1., u);
    v += .34 * bump(u - .52, .15) - .22 * bump(u + .18, .17) + .24 * bump(u + .66, .14) + .5 * glide * sm(-.3, .5, u);
    // The wide ring is turned out of two.
    v -= .30 * bump(p.y + .060, .007) * (1. - m.small);
    return gold(v) * mix(.62, 1., sm(1., .75, abs(dot(n, axis))));
  }
  if (id == 2.) {
    let w = wide(p.y); let x = p.x; let inlay = abs(x) - w + .058 * sm(-1.33, -1.0, p.y) + .016;
    let v0 = .50 + .95 * u + .12 * p.y + .12;
    var v = v0 - .20 * bump(p.y - x * .7 + .84, .10) + .5 * glide;
    var c = gold(clamp(v, .12, .96));
    // White gold in the middle, bordered by a cut line.
    let s = .50 + 1.25 * u - .28 * bump(p.y - x * .7 + .80, .10) + .5 * glide;
    var white = mix(lin(0x6E6A6Au), lin(0xB9BCC2u), sm(.05, .45, s)); white = mix(white, lin(0xF4F6F9u), sm(.42, .85, s));
    let top = p.y + .70 + x * x * 5.;
    let area = max(inlay, top) ;
    if (m.small < .5) {
      c = mix(c, white, sat(.5 - area / .005));
      c = mix(c, lin(0x6B4310u), bump(area, .006) * .75);
    }
    let slit = max(abs(x) - .0052 - .010 * m.small, p.y - EYE);
    let ring = length(p.xy - vec2f(0, EYE)) - .036 - .020 * m.small;
    c = mix(c, vec3f(1.) * dot(c, vec3f(.4)) + .3, bump(ring - .010, .007) * .5 * (1. - m.small));
    c = mix(c, lin(0x1C130Cu), sat(.5 - slit / .005));
    c *= mix(.50, 1., sm(-.622, -.70, p.y));
    if (abs(nl.z) < .4) { c = gold(.30 + .5 * sm(-.4, .8, key)); }
    return c;
  }
  if (id == 3.) { return lin(0x15161Au) + lin(0x6A7078u) * .35 * sm(.1, .9, key); }
  // Black lacquer: deep, one long crisp window, a dim room beyond, a weak return.
  let long = sm(.78, .35, abs(dot(n, axis)));
  var c = mix(lin(0x07080Bu), lin(0x23262Fu), sm(-.35, .85, u));
  let win = sm(.40, .435, u) * sm(.80, .66, u);
  c = mix(c, mix(lin(0x7D8796u), lin(0xE3EAF3u), sat(.62 + .36 * p.y + .9 * glide)), win * long * (.80 + .2 * glide));
  c += lin(0x8B97AAu) * .22 * sm(.18, .395, u) * sm(.42, .40, u) * long;
  c += lin(0x707C90u) * bump(u + .80, .10) * .55 * long;
  c += lin(0x9AA3B2u) * pow(edge, 4.) * .30 * sm(-.3, .6, n.y);
  c += lin(0xAFC0DAu) * glide * .10;
  c += lin(0x9AA3B2u) * edge * edge * .30 * m.small;
  // Gold and lacquer meet in a dark joint.
  return c * mix(.25, 1., sm(.0, .035, rings(p.y)));
}
fn ink(at: vec2f, px: f32) -> f32 {
  let u = done(); if (u <= 0.) { return 0.; }
  var d = 9.; var a = line(0.); var wa = .012; let n = 54 + min(i32(m.res), 0);
  for (var i = 1; i <= n; i++) {
    let t = min(f32(i) / 54., u); let b = line(t);
    // A broad nib: thick on the way down.
    let wb = mix(.012, .0135 + .0115 * sm(.2, -1., sin(t * TURNS - .5)), sm(.0, .06, t));
    let v = b - a + vec2f(1e-4, 0.); let k = sat(dot(at - a, v) / dot(v, v));
    d = min(d, length(at - a - v * k) - mix(wa, wb, k) - .012 * m.small);
    a = b; wa = wb; if (t >= u) { break; }
  }
  return sat(.5 - d / px);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let b = busy(); let size = mix(.965, .635, b) - .32 * b * (1. - b);
  let u = done(); let rest = to_world(TIP).xy * size + vec2f(.012, .012);
  // While it returns the point lifts off the paper.
  let spotted = mix(rest, line(u) + vec2f(0, .010), b);
  let o = to_local(vec3f((at - spotted) / size, 2.)) + TIP; let d = to_local(vec3f(0, 0, -1));
  var under = vec4f(0);
  if (m.flip < 1. && at.y < -.55) {
    let f = m.flip; let a = ink(at, px) * sm(.97, .72, f);
    under = vec4f(mix(hex(0x1B3FC4u), hex(0x16307Eu), sm(.45, .72, f)), 1) * a;
  }
  // Rays that pass far beside the pen need no marching.
  let side = cross(d, vec3f(0, 1, 0)); if (abs(dot(o, side) / length(side)) > .36) { return under; }
  var t = .9; var hit = false;
  let steps = 70 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    let h = map(o + d * t);
    if (h < .0006) { hit = true; break; }
    t += h * .92; if (t > 3.6) { break; }
  }
  if (!hit) { return under; }
  let p = o + d * t;
  return vec4f(pow(clamp(shade(p, normal(p), parts(p).id), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
