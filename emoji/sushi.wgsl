//! name: Sushi
//! char: 🍣
//! kind: free
//! zoom: 1.065
//! turn: 0.36
//! poke: squash=-.6 flip=1.7

const KEY = vec3f(-.40, .76, .51);
fn pose() -> mat3x3f { return rx(.50) * ry(-.38); }

// Two pieces: tuna behind, salmon in front. In the picture they stand one above the other.
fn place(i: i32) -> vec3f { return select(vec3f(-.03, -.225, .455), vec3f(.03, .175, -.455), i == 0); }
// How far a click has thrown piece i: height, tilt, and how far its fish has come off.
fn throw_(i: i32) -> vec3f {
  let t = sat((m.flip - .02 - select(0., .30, i == 0)) / .46); let h = 4. * t * (1. - t);
  let l = sat((m.flip - .10 - select(0., .30, i == 0)) / .48); let g = 4. * l * (1. - l);
  return select(vec3f(0), vec3f(.10 * h, .08 * sin(t * TAU) * select(-1., 1., i == 0), .11 * g * g), m.flip < 1.);
}
var<private> T0: vec3f;
var<private> T1: vec3f;
fn into(p: vec3f, i: i32) -> vec3f {
  let t = select(T1, T0, i == 0); var q = p - place(i) - vec3f(0, t.x, 0);
  return vec3f(turn2(q.xy, -t.y), q.z);
}
const COUNT = 203;
const GRAINS = array<vec4f, 203>(
  vec4f(-0.734,0.026,-0.021,0.95), vec4f(-0.722,-0.015,0.106,0.69), vec4f(-0.717,-0.111,0.023,0.91), vec4f(-0.714,-0.068,-0.116,0.16), vec4f(-0.700,0.067,-0.145,0.02), vec4f(-0.699,0.143,0.030,0.32),
  vec4f(-0.687,0.097,0.153,0.47), vec4f(-0.663,-0.179,-0.072,0.53), vec4f(-0.663,-0.131,0.163,0.62), vec4f(-0.661,0.174,-0.099,0.04), vec4f(-0.646,-0.014,0.214,0.94), vec4f(-0.640,-0.016,-0.219,0.15),
  vec4f(-0.630,-0.204,0.077,0.19), vec4f(-0.616,0.196,0.134,0.13), vec4f(-0.603,0.224,0.001,0.38), vec4f(-0.590,0.111,0.235,0.16), vec4f(-0.586,-0.232,-0.021,0.71), vec4f(-0.561,0.223,-0.140,0.35),
  vec4f(-0.561,-0.115,0.248,0.13), vec4f(-0.547,0.003,0.269,0.37), vec4f(-0.541,-0.205,0.192,0.82), vec4f(-0.528,0.248,0.100,0.55), vec4f(-0.518,-0.251,0.097,0.07), vec4f(-0.510,0.258,-0.065,0.59),
  vec4f(-0.506,0.202,0.214,0.49), vec4f(-0.505,-0.261,-0.013,0.52), vec4f(-0.477,0.268,0.033,0.75), vec4f(-0.477,0.121,0.276,0.14), vec4f(-0.460,-0.075,0.291,0.70), vec4f(-0.451,0.039,0.296,0.77),
  vec4f(-0.440,-0.167,0.265,0.92), vec4f(-0.437,-0.257,0.152,0.39), vec4f(-0.436,0.248,0.177,0.22), vec4f(-0.426,0.260,-0.152,0.71), vec4f(-0.402,0.282,-0.009,1.00), vec4f(-0.400,-0.226,0.223,0.97),
  vec4f(-0.397,0.275,0.112,0.59), vec4f(-0.397,0.164,0.276,0.32), vec4f(-0.388,0.280,-0.086,0.92), vec4f(-0.379,0.024,0.309,0.15), vec4f(-0.378,-0.279,0.106,0.64), vec4f(-0.359,0.230,0.229,0.86),
  vec4f(-0.355,-0.061,0.310,0.56), vec4f(-0.345,-0.137,0.296,0.74), vec4f(-0.337,0.290,0.031,0.43), vec4f(-0.333,0.134,0.298,0.70), vec4f(-0.322,-0.246,0.213,0.21), vec4f(-0.318,0.282,0.124,0.68),
  vec4f(-0.305,0.061,0.315,0.14), vec4f(-0.303,0.288,-0.097,0.17), vec4f(-0.294,-0.185,0.277,0.12), vec4f(-0.286,0.238,0.229,0.32), vec4f(-0.282,0.272,-0.167,0.01), vec4f(-0.270,0.295,0.033,0.70),
  vec4f(-0.267,-0.053,0.319,0.91), vec4f(-0.262,-0.266,0.186,0.84), vec4f(-0.259,0.277,0.158,0.04), vec4f(-0.258,0.146,0.300,0.49), vec4f(-0.252,0.295,-0.050,0.13), vec4f(-0.248,-0.287,0.120,0.57),
  vec4f(-0.244,0.023,0.321,0.01), vec4f(-0.223,-0.117,0.311,0.95), vec4f(-0.220,0.211,0.263,0.45), vec4f(-0.213,-0.189,0.280,0.17), vec4f(-0.196,0.292,0.106,0.41), vec4f(-0.195,0.298,0.035,0.31),
  vec4f(-0.189,-0.239,0.236,0.48), vec4f(-0.186,0.296,-0.076,0.41), vec4f(-0.186,0.144,0.304,0.97), vec4f(-0.174,0.273,0.177,0.31), vec4f(-0.173,0.282,-0.151,0.07), vec4f(-0.171,0.054,0.322,0.55),
  vec4f(-0.169,-0.077,0.320,0.48), vec4f(-0.162,-0.288,0.131,0.36), vec4f(-0.159,0.236,0.240,0.96), vec4f(-0.141,-0.002,0.324,0.84), vec4f(-0.136,-0.265,0.197,0.41), vec4f(-0.131,0.300,0.007,0.14),
  vec4f(-0.125,0.120,0.313,0.88), vec4f(-0.120,0.289,0.128,0.80), vec4f(-0.114,-0.144,0.305,0.93), vec4f(-0.112,-0.200,0.275,0.40), vec4f(-0.111,0.292,-0.116,0.23), vec4f(-0.089,0.233,0.245,0.52),
  vec4f(-0.088,0.299,-0.048,0.53), vec4f(-0.087,-0.073,0.322,0.73), vec4f(-0.079,-0.282,0.154,0.14), vec4f(-0.075,0.182,0.288,0.96), vec4f(-0.071,0.299,0.053,0.54), vec4f(-0.069,0.265,-0.198,0.29),
  vec4f(-0.062,0.002,0.325,0.60), vec4f(-0.054,-0.250,0.224,0.07), vec4f(-0.052,0.112,0.315,0.83), vec4f(-0.052,0.267,0.194,0.54), vec4f(-0.051,0.290,0.123,0.20), vec4f(-0.036,-0.203,0.274,0.05),
  vec4f(-0.029,0.284,-0.148,0.53), vec4f(-0.023,0.054,0.324,0.80), vec4f(-0.022,-0.089,0.320,0.24), vec4f(-0.015,0.298,-0.073,0.96), vec4f(-0.004,0.300,-0.009,0.61), vec4f(-0.001,0.193,0.280,0.51),
  vec4f(0.005,0.298,0.063,0.97), vec4f(0.006,-0.279,0.166,0.35), vec4f(0.009,-0.149,0.304,0.70), vec4f(0.015,0.275,0.176,0.38), vec4f(0.034,-0.005,0.325,0.35), vec4f(0.040,0.235,0.243,0.53),
  vec4f(0.040,-0.255,0.216,0.95), vec4f(0.041,0.103,0.317,0.10), vec4f(0.048,0.290,-0.125,0.40), vec4f(0.050,-0.202,0.274,0.05), vec4f(0.055,-0.068,0.322,0.41), vec4f(0.060,0.270,-0.188,0.07),
  vec4f(0.063,0.170,0.294,0.80), vec4f(0.065,0.292,0.113,0.68), vec4f(0.074,0.299,-0.043,0.96), vec4f(0.082,0.299,0.045,0.73), vec4f(0.089,0.268,0.191,0.35), vec4f(0.093,0.039,0.324,0.62),
  vec4f(0.103,-0.153,0.302,0.16), vec4f(0.104,-0.288,0.134,0.43), vec4f(0.119,0.295,-0.097,0.11), vec4f(0.122,-0.262,0.203,0.97), vec4f(0.126,-0.083,0.320,0.67), vec4f(0.131,-0.219,0.259,0.25),
  vec4f(0.132,0.138,0.307,0.54), vec4f(0.137,0.299,-0.001,0.39), vec4f(0.141,0.290,0.121,0.89), vec4f(0.142,0.199,0.276,0.68), vec4f(0.150,0.250,0.222,0.71), vec4f(0.161,0.068,0.321,0.62),
  vec4f(0.162,0.266,-0.194,0.15), vec4f(0.163,-0.013,0.324,0.57), vec4f(0.176,-0.286,0.137,0.85), vec4f(0.182,0.288,-0.127,0.37), vec4f(0.192,-0.174,0.290,0.00), vec4f(0.200,0.293,0.100,0.31),
  vec4f(0.205,-0.102,0.315,0.02), vec4f(0.208,0.298,0.014,0.57), vec4f(0.216,0.296,-0.059,0.48), vec4f(0.218,0.271,0.179,0.11), vec4f(0.223,-0.227,0.248,0.86), vec4f(0.226,0.217,0.257,0.25),
  vec4f(0.229,-0.269,0.183,0.44), vec4f(0.231,0.095,0.315,0.15), vec4f(0.240,-0.004,0.321,0.52), vec4f(0.247,0.265,-0.188,0.57), vec4f(0.251,0.158,0.295,0.71), vec4f(0.270,-0.102,0.312,0.01),
  vec4f(0.275,0.294,0.054,0.16), vec4f(0.293,0.282,-0.132,0.15), vec4f(0.294,0.282,0.133,0.31), vec4f(0.294,0.247,0.216,0.81), vec4f(0.294,-0.209,0.259,0.85), vec4f(0.300,-0.279,0.143,0.74),
  vec4f(0.300,0.292,-0.058,0.56), vec4f(0.304,0.025,0.317,0.02), vec4f(0.334,-0.150,0.292,0.29), vec4f(0.337,0.149,0.292,0.51), vec4f(0.346,0.289,0.002,0.74), vec4f(0.349,-0.057,0.311,0.38),
  vec4f(0.352,-0.250,0.200,0.45), vec4f(0.362,0.073,0.308,0.31), vec4f(0.364,0.215,0.244,0.53), vec4f(0.369,0.276,0.126,0.43), vec4f(0.378,0.265,-0.158,0.37), vec4f(0.410,0.278,-0.078,0.92),
  vec4f(0.410,0.281,0.041,0.61), vec4f(0.414,-0.191,0.255,0.66), vec4f(0.422,-0.051,0.301,0.86), vec4f(0.427,-0.260,0.150,0.74), vec4f(0.429,0.253,0.167,0.26), vec4f(0.447,0.051,0.296,0.75),
  vec4f(0.452,0.150,0.271,0.62), vec4f(0.467,-0.123,0.278,0.52), vec4f(0.485,0.263,-0.082,0.70), vec4f(0.485,0.266,0.040,0.83), vec4f(0.494,0.210,0.210,0.29), vec4f(0.499,0.231,-0.177,0.29),
  vec4f(0.504,-0.220,0.192,0.53), vec4f(0.525,-0.255,-0.036,0.10), vec4f(0.525,-0.010,0.277,0.79), vec4f(0.538,-0.246,0.087,0.20), vec4f(0.540,0.243,0.100,0.31), vec4f(0.562,0.242,-0.045,0.78),
  vec4f(0.563,0.104,0.251,0.89), vec4f(0.569,-0.133,0.237,0.26), vec4f(0.608,0.184,0.167,0.12), vec4f(0.616,-0.023,0.235,0.67), vec4f(0.629,-0.184,0.140,0.61), vec4f(0.632,-0.207,0.013,0.40),
  vec4f(0.634,0.206,0.022,0.18), vec4f(0.662,-0.062,-0.196,0.97), vec4f(0.675,0.065,0.181,0.10), vec4f(0.679,0.076,-0.173,0.86), vec4f(0.682,-0.150,-0.100,0.24), vec4f(0.693,-0.074,0.155,0.25),
  vec4f(0.696,0.137,0.085,0.42), vec4f(0.714,0.114,-0.048,0.13), vec4f(0.715,-0.114,0.030,0.76), vec4f(0.729,-0.020,-0.080,0.19), vec4f(0.732,0.016,0.056,0.27));
// Where each tenth of the length begins.
const BINS = array<i32, 17>(0, 5, 15, 26, 36, 50, 64, 83, 102, 120, 137, 156, 167, 180, 188, 199, 203);
const RICE = vec3f(.735, .30, .325);
fn loaf(p: vec3f) -> f32 { let q = p + vec3f(0, .13 * p.x * p.x, 0); return box3(q, RICE - .055, .20); }
const THICK = .070;
// The slice: a slab cut at a slant, bent over the rice. x along, y through it, z across.
fn slice_at(p: vec3f, i: i32) -> vec3f {
  let l = select(T1, T0, i == 0).z; let b = .035 * m.warm * sin(m.time * 2.4 + f32(i) * 2.) + l * 1.1;
  let x2 = p.x * p.x; let y = p.y - .345 - l * 1.5 - .3 * max(b, 0.) * .3 + (.30 + b) * x2 + .16 * x2 * x2 + (1.10 - 1.45 * x2) * p.z * p.z;
  return vec3f(p.x + .05 * p.z, y - .012 * sin(p.x * 5. + 1.), p.z);
}
fn plan(q: vec3f) -> f32 { return box2(q.xz, vec2f(.815, .425 - .08 * q.x * q.x), .34); }
fn fish(p: vec3f, i: i32) -> f32 {
  let q = slice_at(p, i); let r = .040;
  let d = vec2f(plan(q), abs(q.y) - THICK * (1. - .30 * q.x * q.x)) + r;
    // The bend steepens the field, so its distance is shortened by as much.
  let sx = p.x * (.60 + .64 * p.x * p.x); let sz = p.z * 2.2;
  return (length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - r) / sqrt(1. + sx * sx + sz * sz);
}
// x: distance, y: 0 and 1 fish, 2 and 3 rice
fn map(p: vec3f) -> vec2f {
  let a = into(p, 0); let b = into(p, 1);
  var r = vec2f(fish(a, 0), 0.); let f = fish(b, 1); if (f < r.x) { r = vec2f(f, 1.); }
  let c = loaf(a); if (c < r.x) { r = vec2f(c, 2.); } let d = loaf(b); if (d < r.x) { r = vec2f(d, 3.); }
  return r;
}

fn salmon(v: f32) -> vec3f {
  var c = mix(lin(0xB02C06u), lin(0xE8530Fu), sm(.0, .36, v)); c = mix(c, lin(0xF9792Cu), sm(.30, .62, v)); return mix(c, lin(0xFFA766u), sm(.60, 1., v));
}
fn tuna(v: f32) -> vec3f {
  var c = mix(lin(0x740818u), lin(0xB4142Au), sm(.0, .36, v)); c = mix(c, lin(0xD92E40u), sm(.30, .66, v)); return mix(c, lin(0xF4767Cu), sm(.64, 1.05, v));
}
fn rice(v: f32) -> vec3f {
  var c = mix(lin(0x76715Fu), lin(0xBDB9AAu), sm(.0, .35, v)); c = mix(c, lin(0xEAE7DFu), sm(.24, .56, v)); return mix(c, lin(0xFAF9F4u), sm(.52, .88, v));
}
fn flesh(p: vec3f, i: i32, n: vec3f, ao: f32) -> vec3f {
  let q = slice_at(p, i); let k = dot(n, normalize(KEY)); let red = i == 0; let edge = 1. - sat(n.z);
  // The cut side is one step deeper than the top.
  let top = sm(-.052, -.012, plan(q));
  var v = .17 + .56 * sm(-.35, 1., k) + .22 * (p.y - .1) - .06 * q.x - .20 * top + .05 * sin(q.x * 3. + 1.);
  var c = select(salmon(v), tuna(v), red);
  // Fat: fine lines that bow across the slice, each with a soft pale bed.
  let bow = q.x * select(5.6, 3.7, red) + select(2.6, 2.2, red) * q.z - 5. * q.z * q.z + .5 * sin(q.x * 2.6 + q.z * 4.) + .15 * sin(q.z * 9. + q.x * 5.) + .15 * sin(q.x * 9.) + q.y * 1.5 + .35;
  let id = floor(bow); let u = abs(fract(bow) - .5); let w = .5 + .5 * sin(q.z * 7. + id * 2.4 + q.x * 2.);
  let strong = select(.80, .55, red) * mix(.45, 1., w);
  c = mix(c, select(lin(0xFFC79Au), lin(0xF7A2A6u), red), (sm(.26, .0, u) * .30 + sm(.075 + .03 * w + .05 * m.small, .015, u) * .75) * strong * (1. - .35 * top));
  c = mix(c, select(lin(0xB43206u), lin(0x7E0C20u), red), pow(edge, 3.) * .5);
  // Moist: one long soft window along the back of the slice.
  let r = reflect(vec3f(0, 0, -1), n);
  c = mix(c, select(lin(0xFFDDBCu), lin(0xFFC4C6u), red), lamp(r, normalize(vec3f(-.30, .85, .42)), vec2f(.55, .10), .22) * .62);
  return c * mix(select(vec3f(.55, .22, .10), vec3f(.42, .14, .16), red), vec3f(1), ao);
}

fn render(at: vec2f, px: f32) -> vec4f {
  T0 = throw_(0); T1 = throw_(1);
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.)); let wide = spot.r * max(sqrt(s), 1. / s);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .5); if (beam) { t = .5; } var hit = false; var what = 0.;
  for (var i = 0; i < 110 + none; i++) {
    if (t > 3.6) { break; }
    let g = map(select(o, mid, beam) + d * t); let h = g.x * .92;
    if (beam) { if (h - wide < .002) { beam = false; spot.start = t; } else { t += h - wide; } continue; }
    if (h < .0006) { hit = true; what = g.y; break; }
    t += h;
  }
  if (beam) { spot.start = 3.5; }
  if (!hit) { t = 9.; }
  // Grains: long balls that lie on the loaf, sorted from left to right.
  var grain = -1; var gn = vec3f(0); var luck = 0.;
  for (var i = 0; i < 2 + none; i++) {
    let tilt = select(T1, T0, i == 0).y; let a = into(o, i); let e = vec3f(turn2(d.xy, -tilt), d.z); let mid_ = dot(-a, e);
    let near = a + e * mid_; if (abs(near.x) > .87 || dot(near, near) > .74 || t < mid_ - .8) { continue; }
    if (hit && i32(what) == i && slice_at(a + e * t, i).y > -.01) { continue; }
    // Where the ray enters the loaf and where it is half through.
    let x0 = a.x - e.x * (a.z - .37) / e.z; let x1 = a.x - e.x * (a.z + .10) / e.z;
    let b0 = i32(clamp((min(x0, x1) - .09 + .8) * 10., 0., 15.)); let b1 = i32(clamp((max(x0, x1) + .09 + .8) * 10., 0., 15.));
    let stop = BINS[b1 + 1];
    for (var j = BINS[b0]; j < stop; j++) {
      let g = GRAINS[j]; let w = a - vec3f(g.x, g.y - .13 * g.x * g.x, g.z) * .985; let way = dot(w, e);
      if (dot(w, w) - way * way > .0081) { continue; }
      let n = normalize(g.xyz / (RICE * RICE) * vec3f(.6, 1., 1.)); let side = normalize(cross(n, vec3f(.3, .2, 1.))); let up = cross(n, side);
      let turn = g.w * 9.42; let axis = normalize(side * cos(turn) + up * sin(turn) + n * .12 * sin(g.w * 40.));
      let size = .036 + .005 * fract(g.w * 13.); let thin = .45;
      let w2 = w + axis * dot(w, axis) * (thin - 1.); let e2 = e + axis * dot(e, axis) * (thin - 1.);
      let aa = dot(e2, e2); let bb = dot(w2, e2); let disc = bb * bb - aa * (dot(w2, w2) - size * size);
      if (disc <= 0.) { continue; }
      let z = (-bb - sqrt(disc)) / aa;
      if (z < t) { t = z; grain = i; luck = fract(g.w * 7.3); var f = w2 + e2 * z; f += axis * dot(f, axis) * (thin - 1.); gn = normalize(vec3f(turn2(f.xy, tilt), f.z)); }
    }
  }
  if (t > 8.) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var n = gn; var shut = 0.; var k = 1.;
  for (var i = select(0, 4, grain >= 0); i < 9 + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4 && grain < 0) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0008, i < 4)).x;
    if (i < 4) { g += c * h; } else { shut += max(far - h, 0.) * k; k *= .65; }
  }
  let ao = sat(1. - 3. * shut); let w = to_world(n); var c = vec3f(0);
  if (grain < 0 && what < 1.5) { c = flesh(into(p, i32(what)), i32(what), w, ao); }
  else {
    let i = select(i32(what) - 2, grain, grain >= 0); let l = into(p, i);
    // How far the point stands out of the loaf: between the grains it is dark.
    let out_ = sm(-.030, .045, loaf(l)); let gap = -(slice_at(l, i).y + THICK);
    var v = .02 + .50 * sm(-.7, .9, dot(w, normalize(KEY))) + .42 * out_ + .06 * luck - .16 * sm(.05, -.28, l.y) - .08 * (1. - sat(w.z)) - .10 * m.small;
    c = rice(v) * mix(vec3f(.52, .44, .36), vec3f(1), mix(1., ao, .85));
    c *= mix(select(vec3f(.72, .46, .32), vec3f(.68, .40, .38), i == 0), vec3f(1), sm(-.01, .10, gap));
  }
  return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
