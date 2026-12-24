//! name: Joystick
//! char: 🕹️
//! kind: free
//! zoom: 1.08
//! turn: 0.40
//! poke: squash=-.5 flip=1.5

const STEP = .90;
const TOP = -.330;                       // the plate of the box
const FOOT = -.745;
const SIZE = vec2f(.755, .675);
const PRESS = vec2f(-.455, .375);        // the button
const LONG = .960;                       // from the pivot to the middle of the ball
const BALL = .305;
fn pose() -> mat3x3f { return rx(.50) * ry(-.24); }
// How far the stick leans, to the right and towards us.
fn lean() -> vec2f {
  let f = m.flip; let a = TAU * sm(.02, .82, f) + 2.4; let k = .36 * sm(.0, .16, f) * sm(1., .72, f);
  return vec2f(.85, .75) * m.look + .10 * m.warm * vec2f(sin(m.time * 1.7), sin(m.time * 1.2)) + k * vec2f(cos(a), sin(a));
}
fn dip() -> f32 { let f = m.flip; return .042 * (sm(.10, .17, f) * sm(.33, .24, f) + sm(.44, .51, f) * sm(.67, .58, f)); }
// Worked out once for a pixel.
var<private> LEAN: vec2f;
var<private> BALL_AT: vec3f;
var<private> DIP: f32;
fn foot_at() -> vec3f { return vec3f(0, TOP - .03, 0); }
fn ball_at(a: vec2f) -> vec3f { return foot_at() + normalize(vec3f(a.x, 1., a.y)) * LONG; }

// Two shells: slightly drawn in upwards, bevelled above and below, with a seam between.
fn box_(p: vec3f) -> f32 {
  let d = box2(p.xz, SIZE, .17);
  let side = d + .07 * (p.y - FOOT) + .013 * bump(p.y + .575, .016);
  let e = smax(side, max(p.y - TOP, FOOT - p.y), .022);
  return smax(e, max(d + p.y - TOP + .115, d + FOOT - p.y + .050) * .7071, .014);
}
fn ring(p: vec3f) -> f32 { let r = length(p.xz); return box2(vec2f(r - .405, p.y - TOP - .010), vec2f(.034, .026), .014); }
// Rubber folds that follow the stick.
fn bellows(p: vec3f) -> f32 {
  let y = p.y - TOP; let t = clamp(y / .30, 0., 1.);
  let a = LEAN * (.03 + y) * sm(.0, .8, t); let r = length(p.xz - a);
  let w = .345 - .258 * pow(t, .62);
  let k = cos(sqrt(t + .030) * TAU * 5.6);
  return smax((r - w - .006 - .021 * k * sm(1.05, .7, t) * sm(.05, .20, t)) * .62, max(-y, y - .305), .02);
}
fn button(p: vec3f) -> f32 {
  let q = p - vec3f(PRESS.x, TOP + .035 - DIP, PRESS.y); let r = length(q.xz);
  return cyl(q + vec3f(0, 1.1 * r * r, 0), .112 + .03 * m.small, .055, .022);
}
fn collar(p: vec3f) -> f32 { let r = length(p.xz - PRESS); return box2(vec2f(r - .133 - .03 * m.small, p.y - TOP - .004), vec2f(.017, .026), .012); }
fn shaft(p: vec3f) -> f32 {
  let a = foot_at(); let u = normalize(BALL_AT - a); let q = p - a; let y = dot(q, u); let r = length(q - u * y);
  let rod = max(r - .062 - .02 * m.small, max(-y, y - LONG));
  // The threaded nut that holds the ball.
  return min(rod, box2(vec2f(r, y - LONG + BALL + .010), vec2f(.092, .034), .012));
}
fn ball(p: vec3f) -> f32 { return length(p - BALL_AT) - BALL - .02 * m.small; }
fn map(p: vec3f) -> f32 {
  return min(min(min(box_(p), ring(p)), min(bellows(p), ball(p))), min(shaft(p), min(button(p), collar(p))));
}
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
// The same as kind `march`, but with the field written out only three times, for the compiler.
fn render(at: vec2f, px: f32) -> vec4f {
  LEAN = lean(); BALL_AT = ball_at(LEAN); DIP = dip();
  let s = m.squash; let d = to_local(vec3f(0, 0, -1));
  var o = vec3f(0); var t = 0.; var h0 = 0.;
  // First a beam as wide as the pixel, once for all its rays, then the ray.
  for (var j = select(1, 0, spot.start < 0.); j < 2; j++) {
    let c = select(at, spot.at, j == 0); let r = select(0., spot.r * max(sqrt(s), 1. / s), j == 0);
    o = to_local(vec3f(c.x * sqrt(s), (c.y + 1.) / s - 1., 2.)); t = max(spot.start, 0.);
    for (var i = 0; i < 100; i++) {
      h0 = map(o + d * t); if (h0 * STEP - r < .0005 + r * .5) { break; }
      t += h0 * STEP - r; if (t > 4.) { break; }
    }
    if (j == 0) { spot.start = t; }
    if (t > 4.) { return vec4f(0); }
  }
  if (h0 > .01) { return vec4f(0); }
  let p = o + d * t; var nl = vec3f(0); var shut = 0.; var k = 1.;
  for (var i = 0; i < 9 + min(i32(m.res), 0); i++) {
    if (i == 4) { nl = normalize(nl); }
    let e = vec3f(select(-1., 1., i == 0 || i == 3), select(-1., 1., i == 2 || i == 3), select(-1., 1., i == 1 || i == 3));
    let l = .0096 * sq(f32(i - 3)) + .01; let g = map(p + select(nl * l, e * .0007, i < 4));
    if (i < 4) { nl += e * g; } else { shut += max(l - g, 0.) * k; k *= .65; }
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}

fn dark(v: f32) -> vec3f {
  var c = mix(lin(0x0B0C0Fu), lin(0x24272Cu), sm(.0, .30, v)); c = mix(c, lin(0x464B53u), sm(.22, .56, v));
  c = mix(c, lin(0x757C87u), sm(.50, .80, v)); return mix(c, lin(0xBCC3CDu), sm(.78, 1.05, v));
}
fn red(v: f32) -> vec3f {
  var c = mix(lin(0x5E0410u), lin(0xA80A18u), sm(.0, .30, v)); c = mix(c, lin(0xE01C22u), sm(.22, .55, v));
  c = mix(c, lin(0xF6332Du), sm(.50, .82, v)); return mix(c, lin(0xFF8A7Au), sm(.80, 1.05, v));
}
// What the ball and the rod keep away from the lamp.
fn thrown(p: vec3f, k: vec3f) -> f32 {
  let q = p - BALL_AT; let b = max(dot(-q, k), 0.); let d = length(q + k * b);
  return 1. - .50 * sm(BALL + .10, BALL - .20, d) * step(.01, b);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let near = 1. - m.small; let w = sat(.5 + .5 * h.key); let px = .005;
  let bx = box_(p); let rg = ring(p); let bl = bellows(p); let ba = ball(p); let sh = shaft(p); let bt = button(p); let co = collar(p);
  let lo = min(min(min(bx, rg), min(bl, ba)), min(sh, min(bt, co)));
  let soft = lamp(h.r, normalize(vec3f(-.45, .70, .56)), vec2f(.42, .20), .22);
  let ao = mix(vec3f(.16, .16, .19), vec3f(1), h.ao);
  if (lo == ba) {
    // Lacquer: one round window that melts downwards, the dark box mirrored below.
    let c0 = normalize(vec3f(-.36, .50, .79)); let g = length(h.n - c0);
    var c = red(.02 + .84 * sm(-.60, 1.05, h.key));
    c = mix(c, lin(0xFF7A6Cu), sm(.62, .0, g) * .75);
    c = mix(c, lin(0xFFCFC6u), sm(.27, .06, g) * .85);
    c = mix(c, lin(0x8E0716u), pow(h.edge, 2.5) * .60);
    c = mix(c, lin(0x3A040Cu), sm(-.35, -.95, h.r.y) * .45);
    return c * mix(vec3f(.45, .22, .22), vec3f(1), h.ao);
  }
  if (lo == bt) {
    var c = red(.08 + .78 * sm(-.3, 1.05, h.key)); c = mix(c, lin(0xFFB4AAu), soft * .45);
    return c * mix(vec3f(.40, .20, .20), vec3f(1), h.ao);
  }
  let shad = thrown(p, to_local(normalize(KEY)));
  if (lo == sh || lo == rg) {
    let n = h.n; let u = dot(n.xy, normalize(vec2f(-.9, .35)));
    var c = steel(u * .95 - .05);
    if (lo == rg) {
      // Turned steel: the light stands in two fans across the ring.
      let a = atan2(p.z, p.x); let fan = .5 + .5 * cos((a - 1.05) * 2.);
      c = mix(lin(0x5A606Au), lin(0xC3C9D1u), sm(.1, .8, fan)); c = mix(c, lin(0xFAFBFCu), sm(.80, 1., fan));
      c *= mix(.42, 1., sm(.45, .98, h.nl.y)) * shad;
    }
    else { c *= mix(.42, 1., sm(.0, .11, ba)) * mix(.45, 1., sm(.0, .055, bl)); }
    return c * ao;
  }
  if (lo == co) { return dark(.10 + .55 * w) * ao; }
  if (lo == bl) {
    // Rubber: a wide grey sheen, deep folds.
    var c = dark(.02 + .66 * sm(.30, 1., w) + .10 * sm(-.2, -.8, h.n.x)); c += lin(0xAEB6C2u) * soft * .22;
    return c * mix(vec3f(.12), vec3f(1), h.ao) * mix(1., shad, .6);
  }
  // The box: one tone for each face, fine grain, a light line on the edges that look up.
  let y = (p.y - FOOT) / (TOP - FOOT); let up = h.nl.y;
  var v = mix(mix(.50, .27, sm(.15, .75, h.n.x)), .62, sm(.25, .60, up)); v = mix(v, .47, sm(.80, .97, up));
  v -= .15 * sm(.85, .0, y) * sm(.5, .2, up);
  v += .06 * (p.z * -.6 - p.x * .5) * sm(.8, .97, up);
  let flat_ = max(up, max(abs(h.nl.x), abs(h.nl.z)));
  v += .17 * sm(.45, .85, w) * (1. - sm(.95, .995, max(flat_, (up + sqrt(1. - up * up)) * .7071)));
  v += .10 * m.small * sm(.8, .97, up); v += .022 * (noise(select(select(p.xy, p.zy, abs(h.nl.x) > .6), p.xz, up > .5) * 150.) - .5) * near;
  var c = dark(v) * mix(1., .12, bump(p.y + .572, max(.008, .8 * m.zoom / m.res)) * near * min(1., .008 * m.res) * sm(.5, .3, up));
  if (up > .95) {
    // Screws with a cross slot, sunk into three corners.
    let s0 = p.xz - vec2f(select(-.570, .570, p.x > 0.), select(-.490, .490, p.z > 0.)); let r = length(s0); let lit = dot(s0, vec2f(-.6, -.8)) / .034;
    let on = select(0., near, p.x > 0. || p.z < 0.);
    c = mix(c, lin(0x0A0B0Du), sat(.5 - (r - .044) / px) * on);
    let e = abs(turn2(s0, .5)); let slot = max(min(e.x, e.y) - .007, max(e.x, e.y) - .023);
    let metal = mix(lin(0x5E646Du), lin(0xD4D9DFu), sm(-1., 1., lit)) * mix(.12, 1., sat(.5 + slot / px));
    c = mix(c, metal, sat(.5 - (r - .034) / px) * on);
  }
  return c * ao * shad;
}
