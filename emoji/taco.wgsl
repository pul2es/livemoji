//! name: Taco
//! char: 🌮
//! kind: free
//! zoom: 1.075
//! turn: 0.30
//! poke: squash=-.5 flip=1.6

const KEY = vec3f(-.40, .76, .51);
const MID = vec3f(.03, .36, 0);     // the middle of the picture, above the fold
fn pose() -> mat3x3f { return rz(.24 + .10 * m.warm * sin(m.time * 2.3)) * rx(.48) * ry(.52); }

// A click bites it together for a moment.
var<private> bite: f32 = 0.;
fn crunch() -> f32 { return select(0., sm(.0, .08, m.flip) * sm(.34, .14, m.flip) + .35 * sm(.36, .42, m.flip) * sm(.60, .46, m.flip), m.flip < 1.); }

// ---- The shell: a round tortilla of radius 1 folded over a rod. Its middle lies on the fold.
const FOLD = .15;
const THIN = .021;
fn gape(y: f32) -> f32 { let u = max(y, 0.); return FOLD + (.34 - .20 * bite) * u * u / (u + .25); }
fn reach(p: vec3f) -> f32 { return length(vec2f(p.x, p.y + FOLD)); }
fn rim(a: f32, z: f32) -> f32 { return 1. + cos(a) * .009 * sin(a * 6. + 1. + sign(z) * 2.) + .005 * sin(a * 17.); }
fn wall(p: vec3f, wide: f32) -> f32 {
  return select(length(p.yz) - FOLD, (abs(p.z) - wide - .010 * sin(p.x * 5. + 1.) * sin(p.y * 6.)) * mix(1., .93, sm(.0, .3, p.y)), p.y > 0.);
}
// ---- Lettuce: two sheets along the mouth, ruffled more and more towards their edge.
fn ruffle(p: vec3f, a: f32, r: f32, wide: f32) -> vec2f {
  let i = vec2f(0., 1.); let rise = sm(.80, 1.12, r); let u = a + i * .37;
  let wave = sin(u * 15. + 1.5 * sin(u * 4.)) + .45 * sin(u * 34. + 2. * i);
  let z = abs(p.z - (.50 - .55 * i) * wide - .075 * rise * wave) - .006;
  let top = r - 1.085 - .05 * i - .028 * sin(u * 23. + 2.) - .016 * sin(u * 47.) + .16 * sm(.75, 1.3, abs(a)) + .5 * sm(1.18, 1.32, abs(a));
  let x = max(z, vec2f(-.008)) + .008; let y = max(top, vec2f(-.008)) + .008;
  return max((sqrt(x * x + y * y) - .008) * .50, vec2f(.02 - p.y));
}
// distance and what: 0 shell, 1 and 2 lettuce, 3 what lies below
fn map(p: vec3f) -> vec2f {
  let r = reach(p); let a = atan2(p.x, p.y + FOLD); let wide = gape(p.y);
  let b = ruffle(p, a, r, wide); let heap = max(select(length(p.yz) - FOLD, abs(p.z) - wide, p.y > 0.) + .01, r - .945 + .09 * sm(1.1, 1.4, abs(a)) - .02 * sin(a * 40.) * sin(p.z * 40.));
  let d = vec2f(abs(wall(p, wide)) - THIN, r - rim(a, p.z)) + .014;
  var m0 = vec2f(length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - .014, 0.);
  if (b.x < m0.x) { m0 = vec2f(b.x, 1.); } if (b.y < m0.x) { m0 = vec2f(b.y, 2.); } if (heap < m0.x) { m0 = vec2f(heap, 3.); }
  return m0;
}
const COUNT = 75;
const BITS = array<vec4f, 75>(
  vec4f(-1.440,0.890,0.020,0.72), vec4f(-1.360,0.900,-0.070,0.66), vec4f(-1.310,0.920,0.050,0.30), vec4f(-1.175,0.936,0.128,0.20), vec4f(-1.145,0.911,-0.081,0.67), vec4f(-1.059,0.930,0.134,0.52),
  vec4f(-1.031,0.914,-0.121,0.54), vec4f(-1.001,0.942,-0.019,0.75), vec4f(-0.948,0.926,0.079,0.50), vec4f(-0.895,0.966,-0.025,0.88), vec4f(-0.832,0.979,0.109,2.59), vec4f(-0.823,0.947,-0.135,0.25),
  vec4f(-0.768,0.982,0.208,0.65), vec4f(-0.731,0.941,-0.030,1.79), vec4f(-0.728,1.026,0.032,2.83), vec4f(-0.720,0.956,0.100,0.93), vec4f(-0.711,0.966,-0.197,0.12), vec4f(-0.623,0.992,0.179,1.24),
  vec4f(-0.601,1.015,0.027,2.01), vec4f(-0.599,0.974,-0.144,0.43), vec4f(-0.584,0.950,-0.046,0.19), vec4f(-0.490,0.965,-0.245,0.04), vec4f(-0.469,0.974,-0.093,0.92), vec4f(-0.462,1.023,0.016,2.17),
  vec4f(-0.398,1.034,0.120,2.17), vec4f(-0.396,0.985,0.203,1.02), vec4f(-0.359,1.063,0.232,2.34), vec4f(-0.333,0.993,-0.069,1.07), vec4f(-0.298,0.973,-0.219,0.89), vec4f(-0.262,1.039,0.077,2.35),
  vec4f(-0.188,0.970,0.162,0.39), vec4f(-0.182,1.004,-0.140,0.36), vec4f(-0.138,1.075,0.196,2.86), vec4f(-0.092,1.006,0.273,0.64), vec4f(-0.086,1.035,0.071,1.46), vec4f(-0.038,1.068,-0.087,2.49),
  vec4f(-0.030,1.005,-0.277,0.06), vec4f(0.036,0.972,0.039,0.18), vec4f(0.041,1.070,0.102,2.39), vec4f(0.051,0.999,-0.146,1.24), vec4f(0.117,1.010,0.144,0.42), vec4f(0.120,1.013,0.005,0.56),
  vec4f(0.169,1.039,-0.127,2.02), vec4f(0.223,0.974,-0.228,0.15), vec4f(0.229,1.046,0.242,2.01), vec4f(0.235,0.977,-0.075,0.64), vec4f(0.272,1.063,0.035,2.31), vec4f(0.277,0.990,0.088,1.01),
  vec4f(0.283,0.967,0.232,0.76), vec4f(0.310,1.070,0.189,2.67), vec4f(0.348,1.027,-0.149,1.95), vec4f(0.422,1.035,0.238,2.17), vec4f(0.458,0.981,-0.225,0.41), vec4f(0.470,1.038,0.075,2.82),
  vec4f(0.473,1.000,-0.089,0.35), vec4f(0.482,0.962,0.173,0.44), vec4f(0.587,1.023,0.203,2.67), vec4f(0.616,0.984,0.042,1.49), vec4f(0.659,1.007,-0.064,2.05), vec4f(0.691,0.949,-0.158,0.51),
  vec4f(0.746,1.018,-0.130,2.56), vec4f(0.782,1.011,0.196,2.68), vec4f(0.783,1.011,-0.028,2.19), vec4f(0.820,1.018,0.098,2.02), vec4f(0.825,0.947,0.024,0.37), vec4f(0.896,0.952,0.161,1.69),
  vec4f(0.909,0.927,-0.164,0.27), vec4f(0.987,0.982,0.128,2.38), vec4f(0.999,0.972,-0.088,2.72), vec4f(1.070,0.955,-0.002,0.08), vec4f(1.096,0.918,0.121,0.46), vec4f(1.152,0.929,-0.127,0.72),
  vec4f(1.188,0.935,0.035,0.07), vec4f(1.330,0.910,0.000,0.37), vec4f(1.420,0.900,0.050,0.58));
struct Bit { at: vec3f, half: vec3f, m: mat3x3f, kind: i32, luck: f32 }
fn bit(i: i32) -> Bit {
  let b = BITS[i]; let kind = i32(b.w); let luck = fract(b.w); let h = fract(luck * 17.3); let g = fract(luck * 7.7);
  var r = b.y; var spin = 0.; var z = b.z * (1. - .4 * bite); var a = b.x;
  let jumps = abs(a) < .95 && ((kind == 1 && h > .25) || i % 7 == 0);
  if (m.flip < 1.) {
    // Some jump out and fall back in, the rest are only squeezed up.
    let t = sat((m.flip - .06 - .14 * h) / .52); let up = 4. * t * (1. - t);
    r += .03 * bite + select(0., .20 + .16 * g, jumps) * up; spin = select(0., t * TAU, jumps);
  }
  var half = vec3f(.062, .056, .060);
  if (kind == 0) { half = vec3f(.070 + .035 * g, .044 + .018 * h, .054); }
  if (kind == 2) { half = vec3f(.095 + .05 * g, .0135, .0135); }
  let tilt = select(vec3f(luck * 9. + spin, (h - .5) * 1.4, (g - .5) * 1.2 + spin), vec3f(h, (g - .5) * 2.4 + spin, (h - .5) * .9), kind == 2);
  return Bit(vec3f(r * sin(a), r * cos(a) - FOLD, z), half * (1. + .18 * m.small), rz(-a + tilt.z) * ry(tilt.y) * rx(tilt.x), kind, luck);
}

fn corn(v: f32) -> vec3f {
  var c = mix(lin(0x7E430Au), lin(0xCC8A1Cu), sm(.0, .32, v)); c = mix(c, lin(0xF0BC38u), sm(.24, .56, v)); c = mix(c, lin(0xFCD95Eu), sm(.50, .80, v)); return mix(c, lin(0xFFE596u), sm(.78, 1.04, v));
}
// Soft round spots of two sizes, scattered: 1 in the middle of one.
fn spots(p: vec2f) -> vec2f {
  var best = vec2f(0);
  for (var k = 0; k < 18 + min(i32(m.res), 0); k++) {
    let big = k < 9; let q = p * select(17., 6.5, big); let j = k % 9;
    let c = floor(q) + vec2f(f32(j % 3), f32(j / 3)) - 1.; let a = hash(c); let b = hash(c + 31.7);
    let v = q - c - .2 - .6 * vec2f(a, b); let d = (1. - length(v * vec2f(1., 1.3)) / (.18 + .42 * a * a)) * step(.47, b);
    best = max(best, select(vec2f(0., d), vec2f(d, 0.), big));
  }
  return best;
}

fn render(on: vec2f, px: f32) -> vec4f {
  bite = crunch();
  let s = m.squash; let q = vec2f(on.x * sqrt(s), (on.y + 1.) / s - 1.); let none = min(i32(m.res), 0);
  let o = to_local(vec3f(q, 2.)) + MID; let d = to_local(vec3f(0, 0, -1)); let key = to_local(normalize(KEY));
  let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.)) + MID; let wide = spot.r * max(sqrt(s), 1. / s);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .4); if (beam) { t = .4; } var hit = false; var what = 0.;
  for (var i = 0; i < 120 + none; i++) {
    if (t > 3.8) { break; }
    let g = map(select(o, mid, beam) + d * t); let h = g.x * .85;
    if (beam) { if (h - wide < .002) { beam = false; spot.start = t; } else { t += h - wide; } continue; }
    if (h < .0006) { hit = true; what = g.y; break; }
    t += h;
  }
  if (beam) { spot.start = 3.7; }
  if (!hit) { t = 9.; }
  // The toppings: cubes, shreds, and crumbs of meat.
  var top = -1; var own = vec3f(0); var slope = vec3f(0); var held = R; var kind = 0; var luck = 0.;
  for (var i = 0; i < COUNT + none; i++) {
    let r0 = BITS[i]; let near = vec3f(r0.y * sin(r0.x), r0.y * cos(r0.x) - FOLD, r0.z) - o; let off = near - d * dot(near, d);
    if (dot(off, off) > .05 && m.flip >= 1.) { continue; }
    let b = bit(i); let a = (o - b.at) * b.m; let e = d * b.m;
    let inv = 1. / e; let c = -a * inv; let r = abs(inv) * b.half; let n = c - r; let f = c + r;
    let z = max(n.x, max(n.y, n.z)); if (z > min(f.x, min(f.y, f.z)) || z > t) { continue; }
    // Nothing pierces the shell.
    let p = o + d * z; if (reach(p) < 1.035 && abs(p.z) > gape(p.y) - .025) { continue; }
    t = z; top = i; own = a + e * z;
    // Edges are a little soft, those of the meat more so.
    let k = select(select(.026, .010, b.kind == 2), .045, b.kind == 0);
    slope = normalize(max(abs(own) - b.half + k, vec3f(0)) * sign(own)); held = b.m; kind = b.kind; luck = b.luck;
  }
  if (t > 8.) { return vec4f(0); }
  // The slope of the meat is full of crumbs.
  let l = luck * 50.; let crumbs = vec3f(noise(own.yz * 42. + l), noise(own.zx * 42. + l), noise(own.xy * 42. + l)) - .5;
  let p = o + d * t; var g = vec3f(0); var n = normalize(held * (slope + select(0., 1., kind == 0) * crumbs)); var shut = 0.; var k = 1.;
  for (var i = select(0, 4, top >= 0); i < 9 + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4 && top < 0) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0008, i < 4)).x;
    if (i < 4) { g += c * h; } else { shut += max(far - h, 0.) * k; k *= .65; }
  }
  let ao = sat(1. - 2.6 * shut); let w = to_world(n); let lit = dot(w, normalize(KEY)); let edge = 1. - sat(w.z); let fine = 1. - m.small;
  let r = reach(p); let a = atan2(p.x, p.y + FOLD); let refl = reflect(vec3f(0, 0, -1), w); let shine = lamp(refl, normalize(vec3f(-.35, .72, .60)), vec2f(.25, .12), .35);
  // How deep the point lies in the mouth.
  let deep = sm(1.08, .92, r);
  var c = vec3f(0);
  if (top >= 0) {
    let id = luck * 30.;
    var v = .30 + .60 * sm(-.5, 1., lit) - .22 * deep + .10 * (luck - .5);
    let grain = noise(own.xy * 60. + id + own.z * 40.);
    if (kind == 0) {
      v += .34 * (grain - .5) * fine + .16 * (noise(own.xz * 25. + id) - .5) - .05;
      c = mix(lin(0x2A0F05u), lin(0x6B3315u), sm(.05, .45, v)); c = mix(c, lin(0x9C5526u), sm(.38, .72, v)); c = mix(c, lin(0xC98450u), sm(.68, 1., v)); c += lin(0xFFC890u) * shine * .07;
    } else if (kind == 1) {
      c = mix(lin(0x7E0B08u), lin(0xC61E14u), sm(.05, .42, v)); c = mix(c, lin(0xE8402Au), sm(.36, .70, v)); c = mix(c, lin(0xFA7B5Au), sm(.68, 1., v));
      c = mix(c, lin(0xF58A5Cu), sm(.45, .9, noise(own.xy * 26. + id)) * .22 * fine); c += lin(0xFFC0A0u) * shine * .35;
    } else {
      c = mix(lin(0xB06A0Au), lin(0xF0A81Eu), sm(.05, .42, v)); c = mix(c, lin(0xFFCB45u), sm(.36, .70, v)); c = mix(c, lin(0xFFE690u), sm(.68, 1., v));
    }
    c *= mix(vec3f(.40, .24, .16), vec3f(1), ao);
  } else if (what < .5) {
    let inner = sm(.004, -.004, wall(p, gape(p.y))); let at = vec2f(a * r * sign(p.z), r) * 1.; let u = vec2f(p.x, p.y + .4 * p.z);
    let blot = noise(u * 5. + 3.); let grain = noise(u * 46.); let b = spots(u + 1.4);
    var v = .30 + .52 * sm(-.45, 1., lit) + .16 * sm(.9, .0, length(p.xy - vec2f(-.25, .55))) + .07 * sm(-.1, .8, p.y) + .06 * (blot - .5);
    v = mix(v, v * .62 + .06, inner);
    v += .055 * (grain - .5) * fine;
    c = corn(v);
    // Blisters: toasted, with a pale upper lip.
    c = mix(c, lin(0xB8661Au), sm(.0, .6, b.x + .25 * (grain - .5)) * .36);
    c = mix(c, lin(0x8E4A12u), sm(.10, .8, b.y) * .30 * fine);
    // The rim is cut and baked darker behind a light line.
    let cut = sm(.010, .0, rim(a, p.z) - r); c = mix(c, lin(0xFFE9A6u), cut * .55 * (1. - inner));
    c = mix(c, lin(0xB06A18u), sm(.16, .02, rim(a, p.z) - r) * .22 * (1. - cut));
    c = mix(c, lin(0x9A5410u), pow(edge, 3.) * .45);
    c += lin(0xFFE0A0u) * shine * .10;
    c *= mix(vec3f(.46, .26, .12), vec3f(1), ao);
  } else if (what < 2.5) {
    let up = sm(.84, 1.10, r);
    var v = .22 + .54 * sm(-.6, 1., lit) + .24 * (up - .5) + .22 * (noise(vec2f(a * 45., r * 7.)) - .5) * fine - .10 * deep;
    c = mix(lin(0x1F5A08u), lin(0x4C9A16u), sm(.05, .42, v)); c = mix(c, lin(0x7FC832u), sm(.36, .70, v)); c = mix(c, lin(0xC0EC74u), sm(.66, 1., v));
    c *= mix(vec3f(.36, .46, .20), vec3f(1), ao);
  } else {
    c = lin(0x4A200Cu) * (.5 + .9 * noise(vec2f(a, p.z) * 30.));
  }
  return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
