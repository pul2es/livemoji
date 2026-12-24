//! name: Unicorn
//! char: 🦄
//! kind: free
//! zoom: 1.05
//! turn: 0.30
//! idle: 2.6
//! poke: squash=-.6 flip=1.7

// Outlines of arcs that run into each other: head with neck, then the ear.
// Middle, radius (below 0 where it is hollow), sine of half the opening; and the
// direction of its middle.
const FACE = 44;
const ALL = 60;
const ARC = array<vec4f, ALL>(
  vec4f(0.1235, 0.2108, 0.3892, 0.1341), vec4f(0.1423, 0.1451, 0.4575, 0.1144), vec4f(0.0829, 0.2520, 0.3352, 0.1787), vec4f(2.8395, -2.0890, 3.9517, 0.0154),
  vec4f(0.2937, -0.0586, 0.6954, 0.1197), vec4f(-1.9164, 0.9640, -1.7398, 0.0481), vec4f(5.8331, -3.5728, 7.2401, 0.0101), vec4f(-1.7152, 0.6442, -1.4063, 0.0518),
  vec4f(-1.1545, 0.2498, -0.7208, 0.0940), vec4f(-0.3353, -0.5962, 0.4568, 0.1474), vec4f(-2.1168, 0.3899, -1.5794, 0.0275), vec4f(-0.6627, -0.5229, 0.1375, 0.3014),
  vec4f(-0.5943, -0.5194, 0.2060, 0.1868), vec4f(-0.6312, -0.5362, 0.1655, 0.2304), vec4f(-0.6325, -0.5379, 0.1633, 0.2320), vec4f(-0.6215, -0.4862, 0.2161, 0.1773),
  vec4f(-0.6076, -0.5804, 0.1208, 0.3566), vec4f(-0.3242, -0.8169, -0.2482, 0.1827), vec4f(0.0529, -1.4939, -1.0232, 0.0466), vec4f(-0.0717, -1.2111, -0.7141, 0.0667),
  vec4f(-0.1221, -1.0367, -0.5326, 0.0902), vec4f(-0.4022, 1.7324, 2.2506, 0.0214), vec4f(-0.1306, -0.1455, 0.3531, 0.0916), vec4f(0.0171, -0.5807, -0.1064, 0.2920),
  vec4f(0.0132, -0.5951, -0.1213, 0.3059), vec4f(-1.1697, -1.5587, -1.6470, 0.0237), vec4f(-0.0338, -0.7195, -0.2347, 0.1804), vec4f(0.5352, -0.5598, 0.3562, 0.1200),
  vec4f(-37.6339, -22.1115, -43.4771, 0.0011), vec4f(0.4718, -0.7029, 0.2308, 0.1973), vec4f(0.5510, -0.6013, 0.3597, 0.1292), vec4f(0.4976, -0.7266, 0.2234, 0.2052),
  vec4f(0.4975, -0.7151, 0.2349, 0.1982), vec4f(0.4738, -0.6607, 0.2942, 0.1593), vec4f(0.5327, -0.7265, 0.2060, 0.3076), vec4f(-2.8246, 0.0092, 3.6429, 0.0183),
  vec4f(0.2559, -0.5487, 0.5123, 0.2152), vec4f(5.3888, 0.7872, -4.7916, 0.0236), vec4f(-11.9631, -2.8660, 12.9407, 0.0085), vec4f(-0.2611, -0.1942, 0.9376, 0.1163),
  vec4f(-3.0336, -1.5596, 4.0280, 0.0214), vec4f(0.1555, 0.1843, 0.3933, 0.2141), vec4f(0.0338, 0.0205, 0.5973, 0.1229), vec4f(0.1233, 0.2366, 0.3634, 0.1994),
  vec4f(0.1607, 0.9259, 0.0395, 0.3321), vec4f(0.1776, 0.9427, 0.0157, 0.6640), vec4f(1.0480, -0.1714, 1.4294, 0.0303), vec4f(0.3216, 0.6505, 0.3325, 0.1291),
  vec4f(0.4977, 0.5331, 0.5441, 0.0922), vec4f(0.2182, 0.6525, 0.2402, 0.2053), vec4f(0.9549, 0.6600, 0.9770, 0.0476), vec4f(0.0678, 0.5660, 0.0849, 0.4810),
  vec4f(0.0819, 0.5942, 0.1164, 0.2312), vec4f(0.0818, 0.5998, 0.1220, 0.2212), vec4f(0.0986, 0.5652, 0.0836, 0.4344), vec4f(1.5775, 0.2328, -1.4322, 0.0281),
  vec4f(-0.1328, 0.7197, 0.3460, 0.1338), vec4f(-1.9143, 0.7358, 2.1276, 0.0219), vec4f(-0.4249, 0.7878, 0.6373, 0.0473), vec4f(2.6206, 1.1844, -2.4339, 0.0124));
const MIDDLE = array<vec2f, ALL>(
  vec2f(-0.1431, 0.9897), vec2f(-0.3828, 0.9238), vec2f(-0.6343, 0.7731), vec2f(-0.7721, 0.6355), vec2f(-0.8508, 0.5255), vec2f(0.8863, -0.4631),
  vec2f(-0.8680, 0.4965), vec2f(0.8466, -0.5323), vec2f(0.7601, -0.6498), vec2f(-0.7939, 0.6080), vec2f(0.8612, -0.5082), vec2f(-0.9678, 0.2517),
  vec2f(-0.9714, -0.2373), vec2f(-0.7900, -0.6131), vec2f(-0.4298, -0.9029), vec2f(-0.0319, -0.9995), vec2f(0.4890, -0.8723), vec2f(-0.6380, 0.7700),
  vec2f(-0.4453, 0.8954), vec2f(-0.3412, 0.9400), vec2f(-0.1899, 0.9818), vec2f(0.1219, -0.9925), vec2f(0.2332, -0.9724), vec2f(-0.0308, 0.9995),
  vec2f(0.5449, 0.8385), vec2f(0.7900, 0.6131), vec2f(0.8983, 0.4394), vec2f(-0.9235, -0.3837), vec2f(0.8713, 0.4907), vec2f(-0.7581, -0.6522),
  vec2f(-0.5074, -0.8617), vec2f(-0.1947, -0.9809), vec2f(0.2087, -0.9780), vec2f(0.5394, -0.8421), vec2f(0.8636, -0.5041), vec2f(0.9806, -0.1962),
  vec2f(0.9993, 0.0377), vec2f(-0.9734, -0.2290), vec2f(0.9768, 0.2143), vec2f(0.9424, 0.3345), vec2f(0.8875, 0.4609), vec2f(0.7543, 0.6565),
  vec2f(0.4931, 0.8700), vec2f(0.1905, 0.9817), vec2f(0.9034, 0.4289), vec2f(0.0628, 0.9980), vec2f(-0.6392, 0.7690), vec2f(-0.7534, 0.6575),
  vec2f(-0.8796, 0.4757), vec2f(-0.9807, 0.1953), vec2f(-0.9983, -0.0578), vec2f(-0.8212, -0.5707), vec2f(-0.2265, -0.9740), vec2f(0.2259, -0.9741),
  vec2f(0.7835, -0.6214), vec2f(-0.9691, 0.2467), vec2f(0.9898, -0.1427), vec2f(0.9999, 0.0129), vec2f(0.9966, 0.0821), vec2f(-0.9931, -0.1168));
const LOCKS = 9;
// Two arcs for each lock: middle, radius (its sign is the turn), first angle.
const SPINE = array<vec4f, 18>(
  vec4f(-7.3644, -1.3579, -8.1075, 0.1745), vec4f(1.3022, -0.3922, 0.6126, -3.0306), vec4f(-0.5913, -0.3148, -1.3365, 0.4363), vec4f(1.1317, -0.1819, 0.3916, -3.0646),
  vec4f(0.3131, 0.0812, -0.4129, 1.3090), vec4f(1.3440, 0.3813, 0.6608, -2.8583), vec4f(0.2852, 0.0412, -0.6020, 1.7802), vec4f(0.0603, -0.0729, -0.8542, 0.4694),
  vec4f(0.1171, -0.0992, -0.7219, 1.4835), vec4f(0.2046, -0.0738, -0.6308, 0.2825), vec4f(0.0243, 0.1722, -0.4552, 1.2217), vec4f(-0.0238, 0.1659, -0.5038, 0.1307),
  vec4f(0.2626, 0.1148, -0.5333, 1.7453), vec4f(0.2434, 0.1014, -0.5567, 0.6090), vec4f(0.0398, 0.4051, 0.2328, 1.3090), vec4f(0.0688, 0.3774, 0.2730, 2.3796),
  vec4f(0.1581, 0.4502, 0.1700, 1.9199), vec4f(-1.2415, 0.7300, -1.2573, -0.1973));
// How far both arcs go, the share of the first, half the width.
const SWEEP = array<vec4f, LOCKS>(
  vec4f(-0.0636, 0.7966, 0.5136, 0.1650), vec4f(-0.3594, 1.1098, 0.5250, 0.1550), vec4f(-1.0257, 0.6767, 0.4864, 0.1500), vec4f(-1.3108, -0.9930, 0.4819, 0.1500),
  vec4f(-1.2010, -1.3297, 0.5083, 0.1350), vec4f(-1.0910, -1.0034, 0.4956, 0.1100), vec4f(-1.1363, -1.0977, 0.4979, 0.0620), vec4f(1.0706, 0.9365, 0.4936, 0.0720),
  vec4f(1.0244, -0.1518, 0.4772, 0.0680));

const BEHIND = 3;   // locks behind the neck

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// The click: the nose dips, then the head is thrown up.
fn toss() -> f32 { return .07 * hold(.0, .12, .14, .30) - .15 * hold(.16, .38, .46, .90); }
fn pose() -> mat3x3f { return rz(toss() + .012 * m.warm * sin(m.time * 1.5)); }

// Distance to an outline and the way out of it.
fn line(p: vec2f, first: i32, end: i32) -> vec3f {
  var b = vec3f(9., 0., 1.);
  for (var i = first; i < end; i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = length(v); let d = l - abs(a.z);
    if (abs(d) < abs(b.x) && dot(v, w) > 0. && abs(v.x * w.y - v.y * w.x) <= a.w * l + 3e-4) { b = vec3f(d, v / max(l, 1e-4)) * sign(a.z); }
  }
  return b;
}
// Where the ray of this pixel meets the height z over the plane of the head.
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
fn roll(b: vec3f, wide: f32) -> vec2f { let s = 1. - sat(-b.x / wide); return b.yz * s * sqrt(s) * .97; }
fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return dot(w, normalize(vec3f(-.38, .62, .70)));
}
fn coat(v: f32) -> vec3f {
  var c = mix(hex(0x8878B4u), hex(0xB9AEDAu), sm(-.35, .22, v)); c = mix(c, hex(0xE2DDF0u), sm(.10, .55, v));
  return mix(c, hex(0xFCFBFDu), sm(.42, .86, v));
}
// Over (premultiplied).
fn lay(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(c, 1.) * k + a * (1. - k); }

// The mane blows back, more towards its tips.
fn wave(p: vec2f) -> vec2f {
  let far = sm(.25, 1., p.x) + .25 * sm(.2, .9, -p.y);
  return p - vec2f(.012, .026) * far * m.warm * sin(m.phase - p.y * 3.5 - p.x * 2.) - vec2f(.0, .05) * far * hold(.10, .30, .40, .85);
}
struct Lock { d: f32, u: f32, t: f32 }
// Distance to a lock, place across it (-1..1) and along it.
fn lock(p: vec2f, i: i32) -> Lock {
  let s = SWEEP[i]; var best = Lock(9., 0., 0.);
  for (var j = 0; j < 2 + min(i32(m.res), 0); j++) {
    let a = SPINE[i * 2 + j]; let sweep = select(s.x, s.y, j == 1); let g = sign(a.z);
    let v = p - a.xy; var k = (atan2(v.y, v.x) - a.w) * g;
    // Counted from the middle of the arc, so that the jump lies opposite.
    let half = abs(sweep) * .5; k = k - half; k = k - TAU * round(k / TAU);
    k = clamp(k, -half, half); let ang = a.w + (k + half) * g;
    let foot = a.xy + abs(a.z) * vec2f(cos(ang), sin(ang)); let along = (k + half) / (2. * half);
    let t = select(along * s.z, s.z + along * (1. - s.z), j == 1);
    let w = s.w * sm(-.35, .30, t) * pow(max(1. - t, 0.), .62) * 1.25 + .004;
    let e = p - foot; let l = length(e); let d = l - w;
    if (d < best.d) { best = Lock(d, (length(v) - abs(a.z)) * -g / w, t); }
  }
  return best;
}
fn hair(v: f32, pink: f32) -> vec3f {
  var c = mix(hex(0x4E1690u), hex(0x8A2FC8u), sm(.0, .40, v)); c = mix(c, hex(0xB860EAu), sm(.30, .70, v)); c = mix(c, hex(0xE6B0FFu), sm(.68, 1., v));
  var k = mix(hex(0x8C1668u), hex(0xD63E9Eu), sm(.0, .40, v)); k = mix(k, hex(0xF277BEu), sm(.30, .70, v)); k = mix(k, hex(0xFFC2E2u), sm(.68, 1., v));
  return mix(c, k, pink);
}
fn strand(c0: vec4f, p: vec2f, i: i32, px: f32) -> vec4f {
  let l = lock(p, i);
  if (l.d > .10) { return c0; }
  // A narrow shade on what lies below.
  let c = vec4f(mix(c0.rgb, hex(0x3C1470u) * c0.a, .55 * exp(-max(l.d, 0.) / .024) * (1. - .5 * m.small)), c0.a);
  let u = l.u; let x = u + .25 * sin(l.t * 3.);
  var v = .40 + .40 * sqrt(max(1. - sq(min(abs(u - .35), 1.)), 0.)) - .42 * sm(.0, -1., u);
  v -= .16 * bump(x + .28, .10) + .12 * bump(x - .42, .08);
  v += .10 * bump(l.t - .40, .20) - .18 * sm(.25, .0, l.t) - .10 * sm(.6, 1., l.t);
  let pink = sat(.5 + .5 * sin(f32(i) * 2.4 + 1.)) * .6 + .5 * sm(.45, 1., l.t);
  return lay(c, hair(sat(v), sat(pink)), sat(.5 - l.d / px));
}

// The horn: from its root to its tip.
const ROOT = vec2f(-.160, .420); const TIP = vec2f(-.690, .915);
fn horn(base: vec4f, p: vec2f, px: f32) -> vec4f {
  let ax = TIP - ROOT; let len = length(ax); let u = ax / len; let q = p - ROOT;
  let t = dot(q, u) / len; let x = dot(q, vec2f(-u.y, u.x));
  let w = mix(.104, .009, t) + .026 * m.small;
  let d = max(abs(x) - w, max(-t * len - .035 + 3.4 * x * x, (t - 1.) * len));
  if (d > .08) { return base; }
  let under_it = vec4f(mix(base.rgb, hex(0x6A4AA8u) * base.a, .45 * exp(-max(d, 0.) / .022)), base.a);
  let s = clamp(x / w, -1., 1.);
  // Turns of the spiral bulge a little; bands get shorter towards the tip.
  let k = (1. - pow(max(1. - t, 0.), 1.25)) * 6.2 - s * .28 + .16 * (1. - s * s);
  let f = fract(k); let i = clamp(t * 1.02 + .02, 0., 1.);
  var c = mix(hex(0xB47CF0u), hex(0x62A8F8u), sm(.08, .28, i)); c = mix(c, hex(0x62DCC8u), sm(.28, .46, i));
  c = mix(c, hex(0xB4E86Au), sm(.44, .58, i)); c = mix(c, hex(0xFFE066u), sm(.56, .72, i)); c = mix(c, hex(0xFF9A78u), sm(.72, .95, i));
  // Seen across: lit on the upper side.
  let n = -s; 
  c = mix(c * vec3f(.62, .55, .74), c, sm(-1., .2, n));
  c = mix(c, vec3f(1., .99, .97), .72 * bump(n - .28, .32));
  c = mix(c * c * .80, c, sm(.0, .26, f) * sm(1.04, .90, f) * (1. - .5 * m.small) + .5 * m.small);
  let run = mix(-.2, 1.2, sat((m.flip - .34) / .30));
  c = mix(c, vec3f(1., 1., .94), bump(t - run, .13) * step(m.flip, .999) * .9);
  return lay(under_it, c, sat(.5 - d / px));
}
fn star4(p: vec2f, s: f32) -> f32 { let q = abs(p) / s; return (pow(pow(q.x + 1e-4, .55) + pow(q.y + 1e-4, .55), 1.818) - 1.) * s * .35; }

fn face(c0: vec3f, p: vec2f, px: f32) -> vec3f {
  var c = c0;
  // Lilac muzzle, along the line of the head.
  let a = dot(p - vec2f(-.74, -.55), normalize(vec2f(.62, .78))); let b = dot(p - vec2f(-.74, -.55), normalize(vec2f(.78, -.62)));
  let mz = sm(.36, .10, a + .5 * b * b);
  c = mix(c, c * mix(hex(0xB07BE0u), hex(0xD9B4F6u), sm(.0, .30, a)) * 1.12, mz * .92);
  // Nostril and mouth.
  let n = ellipse(turn2(p - vec2f(-.690, -.475), .55), vec2f(.026, .044) * (1. + .3 * m.small));
  c = mix(c, vec3f(.95, .86, 1.), bump(n - .014, .014) * sm(-.44, -.52, p.y) * .5);
  c = mix(c, hex(0x3A1458u), sat(.5 - n / px));
  let l = arc(vec2f(p.x, -p.y), vec2f(-.640, .420), .185, .42, -.10, .009, .003);
  c = mix(c, hex(0x5A2C86u), sat(.5 - l / px) * .8 * (1. - m.small));
  // The eye: dark, wet, with a heavy upper lid and lashes at its back.
  let e = turn2(p - vec2f(-.120, .085), .10); let d = ellipse(e, vec2f(.082, .096) * (1. + .15 * m.small));
  let shut = hold(.08, .16, .20, .32); let top = mix(.14, -.05, shut) - 6. * shut * e.x * e.x;
  c = mix(c, hex(0x8E7CBCu), exp(-max(d, 0.) / .035) * .45 * (1. - shut));
  var ec = mix(hex(0x140A22u), hex(0x6A4A8Au), sm(.0, -.085, e.y) * sm(.0, -.03, d));
  ec = mix(ec, vec3f(1.), sm(1.15, .85, length((e - vec2f(-.026, .040)) / vec2f(.021, .026))));
  c = mix(c, ec, sat(.5 - smax(d, e.y - top, .01) / px));
  let y = e.y + .150 * shut;
  let lid = arc(vec2f(e.x, y), vec2f(.004, -.012), .104, 1.12, .16, .017, .006);
  let a0 = atan2(e.x - .004, y + .012); let k = clamp(round((a0 - .62) / .30), 0., 2.);
  let z = turn2(vec2f(e.x - .004, y + .012), .62 + .30 * k); let h = (z.y - .100) / .062;
  let lash = max(abs(z.x - .014 * h * h) - .011 * sqrt(max(1. - h, 0.)), max(-h * .06, (h - 1.) * .06));
  c = mix(c, hex(0x1A0C2Cu), sat(.5 - min(lid, lash + .5 * m.small) / px));
  return c;
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let p = under(q, .10); let g = under(q, .04); let w = wave(p);
  // The head, the near ear, the far ear.
  var part = array<vec3f, 3>();
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let u = select(select(turn2(under(q, -.06) - vec2f(-.045, .470), -.13) + vec2f(.10, .50), p, i == 1), g, i == 0);
    part[i] = line(u, select(FACE, 0, i == 0), select(ALL, FACE, i == 0));
  }
  var o = vec4f(0);
  let e1 = part[2]; o = lay(o, coat(light(roll(e1, .075)) - .34), sat(.5 - e1.x / px));
  // Head and horn, drawn once and laid between the locks.
  let h = part[0]; var mid = vec4f(0);
  if (h.x < px) {
    var v = light(roll(h, mix(mix(.17, .38, sm(-.68, -.10, g.x)), .23, sm(-.05, .25, g.x))));
    // The jowl stands out over the neck.
    let j = length((g - vec2f(-.03, -.09)) / vec2f(.35, .42)) - 1.;
    v -= .36 * sm(.0, .06, j) * sm(.55, .0, j) * sm(-.05, .20, g.x) * sm(-.62, -.2, g.y);
    v -= .34 * sm(-.40, -.95, g.y) * sm(.1, .3, g.x);
    // White on white still needs a rim.
    let rim = pow(sat(1. + h.x / mix(.060, .110, m.small)), 2.) * mix(.42, .60, m.small);
    mid = vec4f(face(mix(coat(v), hex(0x9C8CC8u), rim), g, px), 1.) * sat(.5 - h.x / px);
  }
  mid = horn(mid, under(q, .08), px);
  for (var i = 0; i < LOCKS + min(i32(m.res), 0); i++) {
    if (i == BEHIND) { o = mid + o * (1. - mid.a); }
    o = strand(o, w, i, px);
  }
  let e0 = part[1];
  if (e0.x < .08) {
    o = vec4f(mix(o.rgb, hex(0x3C1470u) * o.a, .45 * exp(-max(e0.x, 0.) / .022)), o.a);
    var c = coat(light(roll(e0, .08)) + .06);
    c = mix(c, hex(0x9C8CC8u), .50 * sq(sat(1. + e0.x / .035)));
    let inn = e0.x + .026 + .026 * sm(.66, .50, p.y);
    var k = mix(hex(0xB03C8Cu), hex(0xF9A8D2u), sm(.55, .90, p.y)); k = mix(k, k * .80, sm(-.03, .0, inn));
    c = mix(c, k, sat(.5 - inn / (px + .004)));
    o = lay(o, c, sat(.5 - e0.x / px));
  }
  if (m.flip < 1.) {
    let k = hold(.58, .68, .74, .98); let e = 1. - (m.flip - .58) / .42; let s = 1. - e * e;
    let c = p - TIP - vec2f(.05, -.05) - vec2f(.25, .0) * s; let d = star4(turn2(c, s * 1.6), .18 * k + .001);
    let a = max(sat(.5 - d / px), .7 * k * exp(-dot(c, c) / .004)) * step(.001, k);
    o = lay(o, mix(hex(0xFFC21Eu), hex(0xFFF3A8u), exp(-dot(c, c) / .0022)), a);
  }
  return o;
}
