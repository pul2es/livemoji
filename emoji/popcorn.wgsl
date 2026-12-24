//! name: Popcorn
//! char: 🍿
//! kind: free
//! zoom: 1.075
//! turn: 0.36
//! poke: squash=-.8 hop=.5 flip=1.7

const KEY = vec3f(-.40, .76, .51);
const TOP = .060;       // the paper up to the foot of its scallops
const FOOT = -.905;
const WIDE = .775;      // radius up there
const THIN = .545;      // and at the foot
const BOWS = 16.;       // stripes, each with its scallop
// The heap: places of the kernels and a number of chance for each, from the top down.
const CORN = array<vec4f, 62>(
  vec4f(-0.030,0.571,-0.137,0.147), vec4f(-0.077,0.525,0.123,0.112), vec4f(0.146,0.519,0.023,0.393), vec4f(0.175,0.487,0.267,0.137), vec4f(-0.284,0.485,-0.057,0.413), vec4f(-0.292,0.481,0.194,0.839),
  vec4f(0.275,0.440,-0.192,0.020), vec4f(-0.066,0.438,0.363,0.198), vec4f(-0.193,0.434,-0.287,0.955), vec4f(0.071,0.425,-0.335,0.836), vec4f(0.344,0.414,0.067,0.585), vec4f(0.094,0.381,0.000,0.735),
  vec4f(-0.498,0.363,0.016,0.790), vec4f(-0.121,0.357,0.111,0.827), vec4f(0.377,0.344,0.307,0.961), vec4f(-0.445,0.336,-0.212,0.218), vec4f(0.472,0.334,-0.152,0.194), vec4f(0.018,0.331,-0.210,0.033),
  vec4f(-0.301,0.319,-0.380,0.601), vec4f(-0.048,0.307,0.498,0.094), vec4f(-0.462,0.305,0.244,0.992), vec4f(0.152,0.303,0.198,0.615), vec4f(-0.089,0.298,-0.467,0.396), vec4f(0.322,0.293,-0.339,0.624),
  vec4f(0.141,0.292,-0.458,0.801), vec4f(-0.274,0.290,0.409,0.041), vec4f(0.185,0.285,0.469,0.735), vec4f(-0.279,0.273,-0.049,0.895), vec4f(0.507,0.257,0.089,0.399), vec4f(0.264,0.243,-0.168,0.259),
  vec4f(-0.088,0.212,0.329,0.202), vec4f(-0.169,0.180,-0.325,0.814), vec4f(0.445,0.164,-0.414,0.401), vec4f(-0.291,0.164,0.549,0.476), vec4f(0.159,0.164,-0.560,0.119), vec4f(0.407,0.162,0.418,0.299),
  vec4f(0.310,0.159,0.516,0.562), vec4f(-0.160,0.159,-0.584,0.278), vec4f(0.552,0.159,0.173,0.745), vec4f(-0.146,0.154,0.590,0.462), vec4f(0.330,0.152,-0.528,0.973), vec4f(-0.540,0.152,0.339,0.580),
  vec4f(0.366,0.148,0.134,0.364), vec4f(0.002,0.146,-0.574,0.207), vec4f(0.510,0.146,0.310,0.636), vec4f(-0.312,0.135,-0.538,0.134), vec4f(-0.583,0.134,0.011,0.695), vec4f(-0.522,0.132,-0.279,0.711),
  vec4f(-0.471,0.126,-0.434,0.011), vec4f(0.597,0.121,0.005,0.176), vec4f(0.027,0.119,0.625,0.765), vec4f(0.592,0.118,-0.144,0.779), vec4f(-0.381,0.115,0.157,0.401), vec4f(0.507,0.115,-0.278,0.335),
  vec4f(0.170,0.111,0.576,0.381), vec4f(-0.391,0.109,0.419,0.865), vec4f(-0.552,0.108,0.154,0.138), vec4f(-0.563,0.107,-0.134,0.983), vec4f(0.184,0.081,-0.392,0.818), vec4f(0.136,0.047,0.432,0.384),
  vec4f(-0.409,0.013,-0.237,0.198), vec4f(0.480,-0.022,-0.105,0.214));
// Four kernels of eight round lobes: middle and radius.
const LOBES = array<vec4f, 32>(
  vec4f(0.000,0.000,0.100,0.620), vec4f(0.299,0.503,-0.047,0.393), vec4f(-0.383,0.343,0.309,0.341), vec4f(-0.123,0.181,-0.595,0.374), vec4f(0.479,0.000,0.453,0.410), vec4f(-0.513,-0.165,-0.203,0.439),
  vec4f(0.352,-0.344,-0.346,0.478), vec4f(-0.087,-0.530,0.307,0.444), vec4f(0.000,0.000,0.100,0.620), vec4f(0.304,0.505,-0.009,0.487), vec4f(-0.345,0.332,0.329,0.430), vec4f(-0.057,0.166,-0.555,0.437),
  vec4f(0.237,0.000,0.457,0.382), vec4f(-0.602,-0.180,0.043,0.448), vec4f(0.359,-0.376,-0.402,0.494), vec4f(-0.107,-0.513,0.289,0.357), vec4f(0.000,0.000,0.100,0.620), vec4f(0.320,0.536,0.034,0.418),
  vec4f(-0.343,0.322,0.310,0.499), vec4f(-0.019,0.150,-0.502,0.374), vec4f(0.395,0.000,0.386,0.376), vec4f(-0.528,-0.158,0.032,0.383), vec4f(0.378,-0.304,-0.219,0.342), vec4f(-0.025,-0.503,0.301,0.396),
  vec4f(0.000,0.000,0.100,0.620), vec4f(0.314,0.525,0.028,0.493), vec4f(-0.253,0.292,0.334,0.470), vec4f(-0.007,0.160,-0.536,0.469), vec4f(0.482,0.000,0.429,0.413), vec4f(-0.618,-0.185,0.051,0.427),
  vec4f(0.355,-0.362,-0.380,0.462), vec4f(-0.123,-0.519,0.286,0.499));
fn pose() -> mat3x3f { return rz(.025 * m.warm * sin(m.time * 2.1)) * rx(.27); }

struct Seen { z: f32, col: vec3f }

// Popped corn: cream on the heads of its lobes, butter in the folds, deep gold below.
fn corn(v: f32) -> vec3f {
  var c = mix(hex(0xA9641Au), hex(0xE2A233u), sm(.0, .24, v)); c = mix(c, hex(0xF8D26Cu), sm(.16, .40, v));
  c = mix(c, hex(0xFFEFBEu), sm(.34, .60, v)); return mix(c, hex(0xFFFBEFu), sm(.58, 1.0, v));
}
fn kernel(q: vec2f, i: i32, seen: Seen) -> Seen {
  let k = CORN[i]; var at = k.xyz; let a = k.w * 40.; let size = .172 * (.90 + .24 * fract(k.w * 7.7)) * (1. + .12 * m.small);
  // Touched, they jostle.
  at += .016 * m.warm * vec3f(sin(m.time * 5. + a), abs(sin(m.time * 4. + a * 1.7)) * 1.6, 0.);
  var w = to_world(at); var spin = 0.; var fly = 0.;
  // Some pop out one after the other, turn over in the air and fall back.
  if (m.flip < 1. && i % 4 == 1) {
    let t = sat((m.flip - .03 - .30 * fract(k.w * 5.3)) / .56); let h = 4. * t * (1. - t);
    fly = h; w += vec3f((-w.x * .15 + .13 * sin(a)) * h, (.75 + .09 * sin(a * 3.) - w.y) * h, 1.6 * sm(.0, .4, h)); spin = t * TAU;
  }
  let o = q - w.xy; if (dot(o, o) > size * size * 1.25) { return seen; }
  let turn = rz(a + spin) * rx(a * 1.3 + spin + .3 * m.warm * sin(m.time * 4. + a)); var p = o / size;
  // No lobe is a ball.
  p += .30 * (vec2f(noise(p * 2.3 + a), noise(p * 2.3 - a - 9.)) - .5);
  var sum = 0.; var n = vec3f(0); var top = -9.; var most = 0.; var deep = 0.; let first = (i % 4) * 8;
  for (var j = first; j < first + 8 + min(i32(m.res), 0); j++) {
    let l = LOBES[j]; let c = turn * l.xyz; let d = p - c.xy; let s2 = l.w * l.w - dot(d, d);
    if (s2 <= 0.) { continue; }
    let s = sqrt(s2); let z = c.z + s; let e = exp(z * 7.5) * s2;
    sum += e; n += vec3f(d, s) / l.w * e; most = max(most, e); top = max(top, z); deep = max(deep, s2);
  }
  if (sum <= 0. || w.z + top * size < seen.z) { return seen; }
  n = normalize(n);
  let fold = 1. - most / sum;
  let grain = (noise(p * 7. + a) - .5) * (1. - m.small);
  var v = .04 + .56 * sm(-.45, 1., dot(n, normalize(KEY))) + .48 * top - .40 * fold + .12 * grain - .12 * fract(k.w * 3.1) - .10 * sm(.30, .0, k.y) + .12 * fly;
  // It turns dark towards its outline, and the heap towards the side away from the lamp.
  v -= .24 * sm(.11, .0, deep) * mix(.25, 1., sm(.45, -.35, n.y - .3 * n.x)) * (1. - .5 * fly) + .10 * sm(-.3, .7, w.x) * (1. - fly) - .04;
  var c = corn(v);
  // The split hull shows as an amber speck in a fold of some.
  let hull = length(p - (turn * vec3f(.18, .22, .62)).xy) - .13 - .10 * grain;
  c = mix(c, hex(0xB2590Fu), sm(.06, -.06, hull) * .8 * step(.45, fract(k.w * 9.1)) * step(0., (turn * vec3f(.18, .22, .62)).z) * (1. - m.small));
  return Seen(w.z + top * size, c);
}

fn red(v: f32) -> vec3f {
  var c = mix(hex(0x7E0A18u), hex(0xC4131Fu), sm(.0, .35, v)); c = mix(c, hex(0xE92A2Cu), sm(.28, .66, v)); return mix(c, hex(0xFF6354u), sm(.62, 1.02, v));
}
fn white(v: f32) -> vec3f {
  var c = mix(hex(0x968A86u), hex(0xCFC7C2u), sm(.0, .35, v)); c = mix(c, hex(0xF1EDE8u), sm(.26, .56, v)); return mix(c, hex(0xFDFBF8u), sm(.54, .92, v));
}
// The paper where the ray meets it: height of its edge above the point, colour.
fn paper(p: vec3f, inside: bool, px: f32) -> vec4f {
  let a = atan2(p.x, p.z) / TAU * BOWS + .5; let u = fract(a) * 2. - 1.;
  let edge = TOP + .085 * sqrt(max(1. - u * u, 0.)) - p.y;
  let n = to_world(normalize(vec3f(p.x, -(WIDE - THIN) / (TOP - FOOT) * length(p.xz), p.z)) * select(1., -1., inside));
  var v = .16 + .72 * sm(-.55, .95, dot(n, normalize(KEY))) + .12 * sm(FOOT, TOP, p.y);
  v -= .22 * sm(.09, .0, p.y - FOOT);
  let which = floor(a) - 2. * floor(floor(a) / 2.); let r = length(p.xz) * TAU / BOWS * .5;
  let w = sat(.5 + (1. - abs(u)) * r / px * .5);
  // Neighbours meet within a pixel.
  let odd = mix(.5, which, w);
  // The cut edge of the paper catches the light.
  let cut = sm(.018, .006, edge) * (1. - m.small);
  if (inside) { v = .10 + .30 * v; }
  return vec4f(mix(red(v + .16 * cut), white(v + .10 * cut), odd), edge);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  var o = to_local(vec3f(q, 0.)); let d = to_local(vec3f(0, 0, -1));
  var seen = Seen(-9., vec3f(0)); var cover = 0.;
  // The paper is a cone that would end in a point below.
  let s = (WIDE - THIN) / (TOP - FOOT); let tip = TOP - WIDE / s; let y = o.y - tip;
  let a = dot(d.xz, d.xz) - s * s * d.y * d.y; let b = dot(o.xz, d.xz) - s * s * y * d.y; let c = dot(o.xz, o.xz) - s * s * y * y;
  let disc = b * b - a * c;
  if (disc > 0.) {
    for (var i = 1; i >= 0; i--) {
      let t = (-b + select(-1., 1., i == 1) * sqrt(disc)) / a; let p = o + d * t;
      if (p.y < FOOT || p.y > TOP + .10) { continue; }
      let f = paper(p, i == 1, px); let k = sat(.5 + f.w / px);
      if (k <= 0.) { continue; }
      // What lies in the tub stays behind its near wall.
      seen = Seen(select(1., -t, i == 1), mix(seen.col, f.rgb, max(k, 1. - cover))); cover = max(cover, k);
    }
  }
  // What lies under the kernels one can see.
  let e = vec3f(.62, .26, .62); let m0 = vec3f(0, .05, 0); let oe = (o - m0) / e; let de = d / e;
  let bb = dot(oe, de); let aa = dot(de, de); let di = bb * bb - aa * (dot(oe, oe) - 1.);
  if (di > 0.) { let t = (-bb - sqrt(di)) / aa; if (-t > seen.z) { seen = Seen(-t, hex(0x9A5A12u)); cover = 1.; } }
  if (q.y > -.30) {
    for (var i = 0; i < 62 + min(i32(m.res), 0); i++) { let z = seen.z; seen = kernel(q, i, seen); if (seen.z > z) { cover = 1.; } }
  }
  return vec4f(seen.col * cover, cover);
}
