//! name: House
//! char: 🏠
//! kind: free
//! zoom: 1.09
//! turn: 0.32
//! poke: squash=-1.0 hop=1.2 flip=1.9

const KEY = vec3f(-.40, .76, .51);
const W = .54;       // half width of the front
const D = .44;       // half depth
const FLOOR = -.80;
const RIDGE = .60;
const N = vec2f(.6428, .7660);      // across the slope of the roof
const DOOR = vec2f(-.235, -.43);    // middles, and halves below
const PANE = vec2f(.225, -.29);
const DOOR_B = vec2f(.120, .305);
const PANE_B = vec2f(.150, .150);
const STACK = vec3f(.29, .50, -.14);
fn pose() -> mat3x3f { return rz(.015 * m.warm * sin(m.time * 2.)) * rx(.17) * ry(-.50); }

// The door springs open and falls shut; the light goes with it.
fn ajar() -> f32 {
  let f = m.flip; return 1.05 * sm(0., .14, f) * sm(.85, .55, f) + .22 * sm(.04, .14, f) * sm(.28, .14, f) + .10 * m.warm;
}
fn glow() -> f32 { let f = m.flip; return sm(0., .10, f) * sm(1., .60, f); }

fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn boxd(p: vec3f, b: vec3f) -> f32 { let q = abs(p) - b; return length(max(q, vec3f(0))) + min(max(q.x, max(q.y, q.z)), 0.); }
fn slope_(p: vec3f) -> vec2f { let q = vec2f(abs(p.x), p.y - RIDGE); return vec2f(dot(q, N), dot(q, vec2f(N.y, -N.x))); }

fn body(p: vec3f) -> f32 {
  let gable = max(slope_(p).x, FLOOR - .02 - p.y);
  let q = abs(p.xz) - vec2f(W, D);
  let w = max(max(q.x, q.y), gable);
  // The doorway.
  let hole = max(max(abs(p.x - DOOR.x) - DOOR_B.x, p.y - DOOR.y - DOOR_B.y), D - .10 - p.z);
  return max(w, -hole) - .006;
}
// Courses of shingles over a board that closes the gable.
fn roof(p: vec3f) -> f32 {
  let s = slope_(p); let f = fract(s.y / .118);
  let t = slab(abs(s.x - .062 - select(.010 * f, .014, s.y < .05) * (1. - m.small)) - .024 - .010 * m.small, max(s.y - .86, abs(p.z) - .565), .006);
  let b = slab(abs(s.x - .012) - .040 - .010 * m.small, max(s.y - .835, abs(p.z) - .535), .008);
  return min(t, b) * .92;
}
fn stack(p: vec3f) -> f32 {
  let q = p - STACK; let cap = boxd(q - vec3f(0, .335, 0), vec3f(.118, .030, .118));
  return min(boxd(q, vec3f(.095, .33, .095)), cap) - .010;
}
fn frame(p: vec2f, b: vec2f, t: f32) -> f32 { let q = abs(p) - b - t * .5; return abs(max(q.x, q.y)) - t * .5; }
// Frames lie on whichever wall is the nearer one.
fn trim(p: vec3f) -> f32 {
  let side = p.x - W > p.z - D;
  let a = select(vec3f(p.xy, p.z - D), vec3f(p.z, p.y, p.x - W), side);
  let w = frame(a.xy - select(PANE, vec2f(0., PANE.y), side), PANE_B, .040 + .01 * m.small);
  let d = max(frame(p.xy - DOOR, DOOR_B, .038), FLOOR - p.y);
  let sill = boxd(a - vec3f(select(PANE.x, 0., side), PANE.y - PANE_B.y - .045, .02), vec3f(PANE_B.x + .065, .010, .040));
  return min(slab(select(min(w, d), w, side), abs(a.z) - .024, .004), sill - .006);
}
fn leaf_at(p: vec3f) -> vec3f {
  let h = p - vec3f(DOOR.x - DOOR_B.x, DOOR.y, D - .030); let a = ajar(); let c = cos(a); let s = sin(a);
  return vec3f(h.x * c + h.z * s - DOOR_B.x, h.y, h.z * c - h.x * s);
}
fn leaf(q: vec3f) -> f32 { return min(boxd(q, vec3f(DOOR_B - .001, .014)), length(vec3f(q.x - .078, q.y + .035, abs(q.z) - .034)) - .021); }
fn ground(p: vec3f) -> f32 {
  let s = boxd(p - vec3f(DOOR.x, FLOOR - .005, D + .075), vec3f(.185, .022, .075));
  return min(s, boxd(p - vec3f(0, FLOOR - .015, 0), vec3f(W + .022, .035, D + .022))) - .008;
}
// Small leaves, as waves that wind through each other.
fn leafy(p: vec3f) -> f32 { return dot(sin(p * 57.), cos(p.yzx * 46.)) * (1. - m.small); }
fn bush(p: vec3f) -> f32 {
  let a = length((p - vec3f(.42, FLOOR + .070, D + .10)) * vec3f(1, 1.1, 1)) - .125;
  let b = length(p - vec3f(.60, FLOOR + .050, D + .02)) - .105;
  let c = length((p - vec3f(-.57, FLOOR + .080, D + .04)) * vec3f(1, 1., 1)) - .125;
  return max(smin(smin(a, b, .03), c, .03) - .0065 * leafy(p), FLOOR - .05 - p.y) * .8;
}
fn smoke(p: vec3f) -> f32 {
  let t = saturate((m.flip - vec2f(.06, .24)) / .55); let k = 4. * t * (1. - t); let q = p - STACK - vec3f(0, .30, 0);
  let x = q.x - .30 * t * t; let y = q.y - .26 * t; let d = sqrt(x * x + y * y + q.z * q.z) + .10 - .22 * k * (2. - k);
  return smin(d.x, d.y, .09);
}
struct Parts { a: vec4f, b: vec4f }
fn parts(p: vec3f) -> Parts {
  return Parts(vec4f(body(p), roof(p), stack(p), trim(p)), vec4f(leaf(leaf_at(p)), bush(p), ground(p), smoke(p)));
}
fn near(t: Parts) -> f32 { let c = min(t.a, t.b); return min(min(c.x, c.y), min(c.z, c.w)); }

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, t: Parts }

// Glass: the sky in it, a paler slanting band, and at a click the lamp behind.
fn glass(q: vec2f, b: vec2f, g: f32) -> vec3f {
  let v = q / b; let s = v.x * .45 + v.y;
  var c = mix(lin(0x2F6FA8u), lin(0x9BD2F2u), sm(-1.2, 1.1, s));
  c = mix(c, lin(0xE2F5FFu), sm(.03, -.03, abs(s - .35) - .20) * .45);
  let warm = mix(lin(0xFFB52Eu), lin(0xFFF0B0u), sm(1.4, .0, length(v)));
  let on = sm(0., .5, g * 1.7 - length(v) * .6);
  c = mix(c, warm, on);
  return c * mix(1., .55, sm(.16, .0, min(1. - abs(v.x), 1. - v.y)) * (1. - on * .6));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let g = glow(); let fine = 1. - m.small; 
  let t = h.t; let lo = min(t.a, t.b); let far = min(min(lo.x, lo.y), min(lo.z, lo.w)) + .0008;
  let q = leaf_at(p); let side = p.x - W > p.z - D;
  // Each stuff: its dark, middle and light tone, the colour of its corners, how bright it
  // is here, a second colour over it, and the light from the lamp inside.
  var w = sm(-.6, 1., h.key); var tones = vec3u(0xA9B2C6u, 0xEDF0F6u, 0xFFFFFFu); var dark = vec3f(.8);
  var k = 1.; var over = vec4f(0); var lit = 0.;
  var pane = vec4f(0, 0, 1, 1); var is_glass = false;
  let is_body = t.a.x < far; let is_roof = t.a.y < far; let is_stack = t.a.z < far;
  // One pattern of courses for the walls, the tiles and the bricks.
  let s = slope_(p); let r = p - STACK;
  let size = select(select(vec2f(.110, .052), vec2f(.135, .118), is_roof), vec2f(9., .088), is_body);
  var at = select(select(vec2f(select(r.x, r.z, abs(h.nl.x) > .7), r.y), vec2f(p.z, s.y), is_roof), vec2f(0., p.y - FLOOR), is_body) / size;
  let row = floor(at.y); at.x += .5 * row; let f = at.y - row; let u = abs(fract(at.x) - .5);
  let one = hash(vec2f(floor(at.x), row + 40. * step(0., p.x)));
  if (is_body) {
    // Clapboards: a shadow under each, light on its lower edge.
    tones = vec3u(0xB08F6Bu, 0xF3DEB4u, 0xFFF3D6u); dark = vec3f(.55, .40, .34);
    k = 1. - (.30 * sm(.80, 1., f) - .06 * sm(.25, .0, f)) * fine;
    let a = select(p.xy - PANE, vec2f(p.z, p.y - PANE.y), side); let e = abs(a) - PANE_B; let n = max(e.x, e.y);
    let dd = abs(p.xy - DOOR) - DOOR_B; let nd = select(max(dd.x, dd.y), 1., side);
    if (n < 0.) { pane = vec4f(a, PANE_B); is_glass = true; }
    else if (nd < .002 && p.z < D - .004 && p.z > 0.) { tones = vec3u(0x7A3E10u); k = 1.; lit = g; }
    else { lit = exp(-max(min(n, nd), 0.) / .07) * g * .45; }
  } else if (is_roof) {
    if (s.x < .040) {
      // The board along the gable.
      tones = select(vec3u(0x9A8880u, 0xF0E8DCu, 0xFFFFFFu), vec3u(0x5C100Eu, 0xB8362Au, 0xE8705Au), m.small > .5); dark = vec3f(.48, .38, .38);
    } else {
      tones = vec3u(0x5C100Eu, 0xB8362Au, 0xE8705Au); dark = vec3f(.34, .22, .26);
      k = mix(1., .82 + .36 * one, fine) * (1. - .5 * max(sm(.46, .485, u), sm(.12, .0, f) * step(.05, s.y)) * fine);
      if (dot(vec2f(abs(h.nl.x), h.nl.y), N) < .5) { k *= .55; }
    }
  } else if (is_stack) {
    dark = vec3f(.42, .34, .38);
    if (max(abs(r.x), abs(r.z)) < .070 && h.nl.y > .7) { tones = vec3u(0x2A1C1Au); }
    else if (r.y > .29) { tones = vec3u(0x5A5458u, 0xB8B0ACu, 0xE6E0DAu); }
    else {
      tones = vec3u(0x541B14u, 0xA3432Eu, 0xCC7054u); k = mix(1., .85 + .3 * one, fine);
      over = vec4f(vec3f(.62, .47, .37) * mix(.35, 1.2, w), .75 * fine * max(sm(.38, .46, abs(f - .5)), sm(.42, .47, u)));
    }
  } else if (t.a.w < far) {
    tones = vec3u(0xA79C96u, 0xF6F1E8u, 0xFFFFFFu); dark = vec3f(.55, .47, .46); lit = g * .12;
  } else if (t.b.x < far) {
    tones = vec3u(0x3E1409u, 0x8E3B20u, 0xC0623Cu); dark = vec3f(.42, .34, .38);
    let b = vec2f(.070, .090); let a = q.xy - vec2f(0, .135);
    let e = abs(q.xy - vec2f(0, -.155)) - vec2f(.066, .080);
    k = 1. - .45 * sm(.008, .0, abs(max(e.x, e.y))) * fine;
    if (max(abs(a.x) - b.x, abs(a.y) - b.y) < 0.) { pane = vec4f(a, b); is_glass = true; }
    if (abs(q.z) > .018) { tones = vec3u(0x7A4A08u, 0xE8B23Cu, 0xFFF0B8u); k = 1.; is_glass = false; }
  } else if (t.b.y < far) {
    tones = vec3u(0x123C14u, 0x3C8428u, 0x92CC4Cu); w += leafy(p) * .13 - .06; dark = vec3f(.25, .36, .25);
  } else if (t.b.z < far) { tones = vec3u(0x5E5A60u, 0xA9A4A2u, 0xDAD6D0u); dark = vec3f(.42, .34, .38); }
  var c = mix(mix(lin(tones.x), lin(tones.y), sm(0., .62, w)), lin(tones.z), sm(.62, 1., w)) * k;
  c = mix(mix(c, over.rgb, over.a), vec3f(1., .60, .13), lit);
  if (is_glass) { c = glass(pane.xy, pane.zw, g); dark = vec3f(.7); }
  return c * mix(dark, vec3f(1), h.ao);
}

// Like kind `march`, but the beam of the pixel and its samples share one loop, and the
// slope and the shade another, for the house is long to compile.
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false;
  for (var i = 0; i < 160; i++) {
    if (t > 4.) { break; }
    let h = near(parts(select(o, o0, beam) + d * t)) * .95 - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0005) { hit = true; break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = Parts();
  // Four for the slope, five for the shade, the last for the point itself.
  // A count the compiler does not know keeps it from unrolling.
  for (var i = 0; i < 10 + min(i32(m.res) - 1, 0); i++) {
    let j = f32(i - 3); let far = .0096 * j * j + .01;
    let e = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0007;
    own = parts(p + select(select(nl * far, e, i < 4), vec3f(0), i == 9)); let v = near(own);
    if (i < 4) { g += e * v; if (i == 3) { nl = normalize(g); } }
    else if (i < 9) { shut += max(far - v, 0.) * k; k *= .65; }
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
