//! name: Folded hands
//! char: 🙏
//! kind: free
//! zoom: 1.02
//! turn: 0.30
//! poke: flip=1.7 squash=-.8

// Three outlines of the right half as arcs that run into each other: the hand, the finger
// that stands behind it, the sleeve. Middle, radius (below 0 where it is hollow), sine of
// half the opening; and the direction of its middle. The left half is its mirror.
const HAND = 32;
const BEHIND = 50;
const ALL = 66;
const ARC = array<vec4f, ALL>(
  vec4f(-16.6667, 0.7188, -16.6667, 0.00113), vec4f(16.6667, 0.7563, 16.6667, 0.00112), vec4f(0.1257, 0.7750, 0.1257, 0.32017), vec4f(0.0940, 0.7992, 0.0858, 0.44349),
  vec4f(0.0940, 0.7972, 0.0878, 0.42578), vec4f(0.0732, 0.7800, 0.1148, 0.33873), vec4f(4.3945, 0.7800, -4.2065, 0.02141), vec4f(6.8632, 0.8858, -6.6775, 0.01349),
  vec4f(0.7363, 0.4574, -0.5356, 0.09772), vec4f(-4.5636, -0.9842, 4.9568, 0.01061), vec4f(-7.3673, -1.6832, 7.8464, 0.00803), vec4f(7.9183, 1.8682, -7.8464, 0.00803),
  vec4f(0.9196, 0.1232, -0.6334, 0.09295), vec4f(1.1826, 0.2440, -0.9228, 0.06395), vec4f(0.8491, 0.0356, -0.5295, 0.11189), vec4f(2.0104, 1.1908, -2.1676, 0.02750),
  vec4f(1.1814, 0.2701, -0.9286, 0.08072), vec4f(0.0380, -1.5081, 1.1855, 0.06331), vec4f(0.6775, -0.7460, 0.1906, 0.48487), vec4f(0.6517, -0.7424, 0.2167, 0.43831),
  vec4f(0.6911, -0.8107, 0.1377, 0.39763), vec4f(0.8945, -0.1399, 0.8387, 0.07098), vec4f(0.7335, -0.4850, 0.4579, 0.14958), vec4f(-0.8417, -2.2219, -1.8869, 0.03669),
  vec4f(2.5176, 2.0777, 3.5694, 0.01315), vec4f(0.1148, -0.8363, -0.2074, 0.22076), vec4f(0.0554, -1.0746, -0.4531, 0.06974), vec4f(0.1160, -0.4977, 0.1271, 0.24191),
  vec4f(0.1031, -0.5168, 0.1039, 0.23450), vec4f(0.0974, -0.5200, 0.0974, 0.24933), vec4f(-16.6666, -0.4950, -16.6667, 0.00150), vec4f(16.6666, -0.4450, 16.6667, 0.00150),
  vec4f(-16.6666, 0.7375, -16.6667, 0.00225), vec4f(16.6666, 0.8125, 16.6667, 0.00225), vec4f(0.1089, 0.8500, 0.1089, 0.36337), vec4f(0.1000, 0.8582, 0.0968, 0.40183),
  vec4f(0.1000, 0.8516, 0.1034, 0.39724), vec4f(0.0929, 0.8450, 0.1131, 0.36803), vec4f(4.5795, 0.8450, -4.3735, 0.02088), vec4f(6.7174, 0.9343, -6.5133, 0.01402),
  vec4f(1.1031, 0.5418, -0.8853, 0.06198), vec4f(1.1300, 0.5470, -0.9127, 0.06012), vec4f(-15.5810, -4.9097, 16.6667, 0.00211), vec4f(-0.1442, 0.0596, 0.4498, 0.07789),
  vec4f(-1.0500, -0.0838, 1.3668, 0.03529), vec4f(0.7675, 0.0738, -0.4575, 0.10492), vec4f(-0.2267, -0.2302, 0.5821, 0.07169), vec4f(0.6065, -0.1016, -0.2609, 0.15835),
  vec4f(-11.6920, -6.3679, 13.5420, 0.00456), vec4f(0.7882, -0.1517, -0.4007, 0.15232),
  vec4f(-2.4218, -1.8486, -2.8527, 0.05931), vec4f(2.3057, -0.8610, 1.9769, 0.08542), vec4f(0.2272, -0.9336, -0.1029, 0.14889), vec4f(0.3807, -0.8804, 0.0596, 0.25144),
  vec4f(0.3458, -0.8742, 0.0242, 0.44274), vec4f(0.7717, -1.6943, 0.9483, 0.01259), vec4f(0.2640, -0.6534, -0.2098, 0.27508), vec4f(-0.5181, -0.1634, -1.1328, 0.05291),
  vec4f(0.0563, -0.4436, -0.4936, 0.12528), vec4f(-0.9782, -0.2311, -1.5498, 0.04019), vec4f(0.6589, -0.4321, 0.0997, 0.25235), vec4f(0.6055, -0.3930, 0.0334, 0.61406),
  vec4f(0.2718, -1.2190, 0.9243, 0.01841), vec4f(0.3738, -0.9909, 0.6744, 0.02522), vec4f(-6.6337, -15.3662, 16.6667, 0.01717), vec4f(9.0137, 14.0662, -16.6667, 0.01717));
const MIDDLE = array<vec2f, ALL>(
  vec2f(1.0000, -0.0000), vec2f(-1.0000, -0.0000), vec2f(-0.9474, 0.3202), vec2f(-0.4435, 0.8963), vec2f(0.4258, 0.9048), vec2f(0.9409, 0.3387),
  vec2f(-0.9998, -0.0214), vec2f(-0.9984, -0.0563), vec2f(-0.9860, -0.1669), vec2f(0.9677, 0.2522), vec2f(0.9722, 0.2341), vec2f(-0.9722, -0.2341),
  vec2f(-0.9436, -0.3311), vec2f(-0.8802, -0.4746), vec2f(-0.7834, -0.6215), vec2f(-0.6893, -0.7245), vec2f(-0.6070, -0.7947), vec2f(0.5930, 0.8052),
  vec2f(0.9336, 0.3583), vec2f(0.8290, -0.5592), vec2f(0.1144, -0.9934), vec2f(-0.3572, -0.9340), vec2f(-0.5534, -0.8329), vec2f(0.6442, 0.7649),
  vec2f(-0.6260, -0.7798), vec2f(0.4502, 0.8930), vec2f(0.1737, 0.9848), vec2f(-0.3420, -0.9397), vec2f(-0.7380, -0.6748), vec2f(-0.9684, -0.2493),
  vec2f(1.0000, -0.0000), vec2f(-1.0000, -0.0000),
  vec2f(1.0000, 0.0000), vec2f(-1.0000, -0.0000), vec2f(-0.9316, 0.3634), vec2f(-0.4018, 0.9157), vec2f(0.3972, 0.9177), vec2f(0.9298, 0.3680),
  vec2f(-0.9998, -0.0209), vec2f(-0.9984, -0.0558), vec2f(-0.9913, -0.1314), vec2f(-0.9679, -0.2513), vec2f(0.9512, 0.3085), vec2f(0.9725, 0.2329),
  vec2f(0.9926, 0.1215), vec2f(-0.9817, -0.1904), vec2f(0.9748, 0.2231), vec2f(-0.9517, -0.3072), vec2f(0.8931, 0.4499), vec2f(-0.8168, -0.5770),
  vec2f(0.9893, 0.1461), vec2f(-0.9928, -0.1201), vec2f(0.9831, 0.1833), vec2f(-0.9968, -0.0795), vec2f(-0.8061, 0.5917), vec2f(-0.4497, 0.8932),
  vec2f(0.6687, -0.7435), vec2f(0.8743, -0.4853), vec2f(0.9466, -0.3223), vec2f(0.9868, -0.1617), vec2f(-0.9297, 0.3684), vec2f(-0.2737, 0.9618),
  vec2f(0.3916, 0.9201), vec2f(0.4314, 0.9022), vec2f(0.4542, 0.8909), vec2f(-0.4542, -0.8909));

fn pose() -> mat3x3f { return rx(.10 * m.warm * (1. - cos(m.time * 2.1))); }

// ---- Motion: how far the hands are apart, and the glow once they are pressed together.
fn apart() -> f32 { let f = m.flip; return sm(.0, .17, f) * sm(.34, .20, f); }
fn glow() -> f32 { let f = m.flip; return sm(.29, .46, f) * sm(.98, .56, f); }

fn line(p: vec2f, first: i32, end: i32) -> vec3f {
  var b = vec3f(9., 0., 1.);
  for (var i = first; i < end + min(i32(m.res), 0); i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = length(v); let d = l - abs(a.z);
    if (abs(d) < abs(b.x) && dot(v, w) > 0. && abs(v.x * w.y - v.y * w.x) <= a.w * l + 1e-3) { b = vec3f(d, v / max(l, 1e-4)) * sign(a.z); }
  }
  return b;
}
// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.66, .30, .03);
// Blue cloth.
fn cloth(v: f32) -> vec3f {
  var c = mix(hex(0x0B2F6Eu), hex(0x1C58ACu), sm(.0, .38, v)); c = mix(c, hex(0x4286DAu), sm(.30, .72, v));
  return mix(c, hex(0x76AEF0u), sm(.70, 1.05, v));
}
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
// `side` mirrors a slope back to where it belongs.
fn light(n: vec2f, side: f32) -> f32 {
  let w = R * vec3f(n.x * side, n.y, sqrt(max(1. - dot(n, n), 0.)));
  return -.04 + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.10, .98));
}
fn roll(d: f32, way: vec2f, wide: f32) -> vec2f { let s = 1. - sat(d / wide); return way * s * sqrt(s); }
fn full(n: vec2f) -> vec2f { return n * min(1., .97 / max(length(n), 1e-4)); }
fn join(a: vec2f, b: vec2f) -> vec2f { return a + b * (1. - sat(dot(a, b) / max(max(dot(a, a), dot(b, b)), 1e-5))); }
// Where the two hands touch; above `top` the round tip goes its own way.
fn seam_roll(p: vec2f, top: f32) -> vec2f { return roll(max(p.x, 0.), vec2f(-1, 0), .094) * .97 * step(p.y, top + .004); }
struct Half { p: vec2f, side: f32 }
// The half a point belongs to; the hands open like a book that stands on the wrists.
fn half_at(at: vec2f, z: f32) -> Half {
  let g = under(at, z); let side = select(-1., 1., g.x > 0.); let k = apart();
  var p = vec2f(abs(g.x), (g.y + .02) * 1.02);
  p = turn2(p - vec2f(.35, -.75), .10 * k) + vec2f(.35, -.75); p.x -= .045 * k;
  return Half(p, side);
}
// The thumbs stand side by side before the fingers; below they grow into the palms.
// Distance, the way out, the place along it.
const TIP = vec2f(.077, .005); const ROOT = vec2f(.112, -.40);
fn thumb(p: vec2f) -> vec4f {
  let d = ROOT - TIP; let v = p - TIP; let t = dot(v, d) / dot(d, d); let o = v - d * sat(t) - vec2f(.10 * sq(max(t, 0.)), 0.); let l = length(o);
  return vec4f(l - (.071 + .037 * sat(t) + .10 * sq(max(t, 0.))), o / max(l, 1e-4), t);
}

fn over(a: vec4f, b: vec4f) -> vec4f { return a + b * (1. - a.a); }
fn ink(c: vec3f, a: f32) -> vec4f { return vec4f(c * a, a); }

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  var out = vec4f(0);
  let shine = glow();
  if (shine > 0.) {
    let r = length((q - vec2f(0, .22)) * vec2f(1.05, 1.));
    out = ink(mix(hex(0xFFE98Au), hex(0xFFB02Eu), sm(.15, .72, r)), 1. * shine * pow(sm(.80, .16, r), 1.2));
  }
  let frame = max(abs(q.x), -q.y) - .985;
  // The finger behind.
  let h1 = half_at(q, .10 - .20 * sm(-.30, .20, q.y)); let b1 = line(h1.p, HAND, BEHIND);
  let h = half_at(q, .10); let p = h.p; let b = line(p, 0, HAND);
  let lap = .012 * sat(1. - apart() * 20.); let seam = -p.x - lap;
  // Where it leaves the hand the outline runs on without a corner.
  let tall = min(b1.x, smin(b1.x, b.x, .001 + .055 * sm(.18, -.06, p.y) * sm(-.31, -.13, p.y)));
  if (tall < px) {
    let n = full(join(roll(-b1.x, b1.yz, .097), seam_roll(h1.p, .850)));
    var c = flesh(light(n, h1.side) - .06);
    c = mix(c, FOLD, .72 * exp(-max(max(b.x, seam), 0.) / .022));
    let d = max(max(tall, -h1.p.x - lap), -.33 - h1.p.y);
    out = over(ink(c, sat(.5 - d / px)), out);
  }
  // The hand.
  if (b.x < px) {
    let finger = sm(-.15, .45, p.y);
    var n = roll(-b.x, b.yz, mix(mix(.25, .094, finger), .094, sm(.24, .06, p.x)));
    let t = thumb(p); let grown = sm(.95, .20, t.w);
    let apart_ = seam_roll(p, .775) * sm(-.60, -.50, p.y);
    n = full(join(n, apart_));
    n = mix(n, full(roll(-t.x, t.yz, .073)), grown * sat(.5 - t.x / px));
    var c = flesh(light(n, h.side) - .13 * sm(.25, -.62, p.y) - .17 * sm(-.30, -.03, b.x) * sm(.03, .16, p.x));
    c = mix(c, FOLD, .74 * exp(-max(t.x, 0.) / .020) * sat(.5 + t.x / px) * grown);
    c = mix(c, FOLD, mix(.85, .62, m.small) * exp(-sq(length(vec2f(p.x, max(p.y - .770, 0.))) / mix(.013, .022, m.small))));
    out = over(ink(c, sat(.5 - max(b.x, seam) / px)), out);
  }
  // The sleeve.
  let hs = half_at(q, .16); let s = hs.p; let e = line(s, BEHIND, ALL);
  if (out.a > 0.) { out = vec4f(mix(out.rgb, FOLD * out.a, .70 * exp(-max(e.x, 0.) / .030) * sm(.2, -.1, s.y)), out.a); }
  if (e.x < px) {
    let axis = normalize(vec2f(.78, -.62)); let u = dot(s - vec2f(.47, -.60), axis); let w = dot(s - vec2f(.47, -.60), vec2f(axis.y, -axis.x) * -1.);
    let round_ = w / .30;
    var v = .88 - .62 * sq(round_ - .02) - .10 * u;
    v -= .16 * exp(-sq((w - .02 - .25 * u) / .035)) * sm(.10, .30, u);
    v = mix(v, .16, .75 * exp(-max(-e.x, 0.) / .022));
    v -= .13 * exp(-sq((w + .13 + .10 * u) / .030)) * sm(.02, .22, u);
    // The hem.
    let hem = length(s - vec2f(-0.009, -0.405)) - 0.644;
    v += (.10 * exp(-sq((hem + .010) / .012)) - .22 * exp(-sq(hem / .007))) * (1. - m.small);
    var c = cloth(v);
    out = over(ink(c, sat(.5 - e.x / px)), out);
  }
  return out * sat(.5 - frame / px);
}
