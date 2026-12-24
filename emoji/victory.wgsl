//! name: Victory hand
//! char: ✌️
//! kind: free
//! zoom: 1.05
//! turn: 0.32
//! poke: squash=.7 hop=1.8 act=8

// Outlines of arcs that run into each other: the palm with its wrist, and the thumb with
// its ball. Middle, radius (below 0 where it is hollow), sine of half the opening; and
// the direction of its middle.
const PALM = vec2i(0, 46);
const THUMB = vec2i(46, 90);
const ARC = array<vec4f, 90>(
  vec4f(-0.03026, 0.60168, 1.59098, 0.02516), vec4f(0.01772, 2.13341, 3.12346, 0.01282), vec4f(0.01330, 1.35342, 2.34346, 0.01603), vec4f(0.05221, -0.12131, 0.86821, 0.04323),
  vec4f(0.09025, -0.45686, 0.53052, 0.05681), vec4f(0.16377, -0.77583, 0.20319, 0.14695), vec4f(0.17570, -0.79659, 0.17924, 0.14126), vec4f(0.16443, -0.78575, 0.19488, 0.13012),
  vec4f(0.10922, -0.75524, 0.25795, 0.10834), vec4f(1.33502, -1.11796, -1.02039, 0.02754), vec4f(0.93794, -0.97626, -0.59877, 0.06014), vec4f(1.75458, -1.38406, -1.51157, 0.02386),
  vec4f(5.35045, -3.39953, -5.63376, 0.00684), vec4f(-0.37119, -0.08898, 0.97661, 0.03940), vec4f(-0.10763, -0.21491, 0.68451, 0.05038), vec4f(0.09729, -0.28853, 0.46676, 0.07377),
  vec4f(0.13666, -0.29640, 0.42661, 0.07641), vec4f(-0.00612, -0.29007, 0.56953, 0.05731), vec4f(0.02557, -0.28784, 0.53776, 0.08814), vec4f(0.25724, -0.22944, 0.29884, 0.15725),
  vec4f(0.23705, -0.24218, 0.32272, 0.20253), vec4f(0.18912, -0.31221, 0.40758, 0.16161), vec4f(0.18024, -0.34363, 0.44023, 0.17009), vec4f(0.28781, -1.96316, 2.06333, 0.03680),
  vec4f(1.40738, -9.91094, 10.08958, 0.00953), vec4f(1.67078, -11.80346, 12.00000, 0.00802), vec4f(0.14496, -3.06705, 3.13137, 0.01941), vec4f(-0.46044, -0.18805, 0.18941, 0.30559),
  vec4f(-0.47965, -0.17043, 0.16333, 0.22929), vec4f(0.32162, -0.40060, 0.99701, 0.03856), vec4f(1.10813, -0.56215, 1.79994, 0.01967), vec4f(-0.21194, -0.34473, 0.46208, 0.07642),
  vec4f(-0.25454, -0.34430, 0.41948, 0.08472), vec4f(-0.21655, -0.33819, 0.45796, 0.07764), vec4f(-0.19612, -0.33153, 0.47945, 0.07568), vec4f(-0.06405, -0.26505, 0.62730, 0.05791),
  vec4f(0.09284, -0.16177, 0.81514, 0.04441), vec4f(2.75397, 1.95115, 4.21308, 0.00860), vec4f(-4.84944, -4.30210, -5.63145, 0.00547), vec4f(-1.23757, -1.39729, -0.99642, 0.03092),
  vec4f(-2.40740, -2.22448, -2.42916, 0.01002), vec4f(-0.13828, -0.68726, 0.31163, 0.07791), vec4f(-0.17886, -0.72517, 0.25610, 0.10300), vec4f(-0.18932, -0.74004, 0.23791, 0.11078),
  vec4f(-0.17930, -0.71572, 0.26423, 0.11579), vec4f(-0.09503, -0.18999, 0.79666, 0.03863), vec4f(-0.15780, -0.24030, 0.11029, 0.20942), vec4f(-0.10487, -0.11238, 0.24873, 0.09454),
  vec4f(-0.07751, 0.02054, 0.38443, 0.08148), vec4f(0.39952, 11.62631, 12.00000, 0.00262), vec4f(-0.06001, -1.17599, -0.81055, 0.03774), vec4f(0.00416, -0.60813, -0.23907, 0.12701),
  vec4f(0.01834, -0.57128, -0.19958, 0.13257), vec4f(0.07040, -0.50035, -0.11161, 0.23263), vec4f(0.07202, -0.49953, -0.10979, 0.22988), vec4f(-0.00623, -0.49986, -0.18804, 0.13661),
  vec4f(-0.10544, -0.47241, -0.29098, 0.11156), vec4f(0.48572, -0.79040, 0.38028, 0.08558), vec4f(0.36008, -0.74846, 0.24783, 0.13750), vec4f(0.21728, -0.74185, 0.10488, 0.31169),
  vec4f(0.22580, -0.73618, 0.11511, 0.29381), vec4f(0.22871, -0.72903, 0.12283, 0.27679), vec4f(0.22986, -0.73559, 0.11617, 0.30486), vec4f(0.00024, -0.50978, 0.43822, 0.08455),
  vec4f(-0.27116, -0.32102, 0.76881, 0.04376), vec4f(3.46648, -2.46179, -3.53850, 0.00952), vec4f(3.25891, -2.33760, -3.29661, 0.01191), vec4f(-0.27957, -0.10433, 0.88769, 0.04418),
  vec4f(-0.05764, -0.21836, 0.63817, 0.06653), vec4f(0.08620, -0.26948, 0.48553, 0.08730), vec4f(0.10892, -0.27330, 0.46249, 0.08702), vec4f(0.20415, -0.27257, 0.36725, 0.10934),
  vec4f(0.27477, -0.25627, 0.29478, 0.09954), vec4f(0.34798, -0.22304, 0.21437, 0.13628), vec4f(0.34051, -0.22932, 0.22414, 0.13938), vec4f(0.30048, -0.28891, 0.29592, 0.10601),
  vec4f(0.29150, -0.31145, 0.32018, 0.11135), vec4f(0.29158, -0.31099, 0.31972, 0.11151), vec4f(0.29461, -0.35588, 0.36471, 0.09838), vec4f(0.70973, -1.88792, 1.95199, 0.01847),
  vec4f(-0.77835, 2.89647, -3.05847, 0.01267), vec4f(-0.09741, 0.49407, -0.56143, 0.06888), vec4f(-0.12703, 0.70678, -0.77620, 0.04387), vec4f(-0.06892, -0.44142, 0.37347, 0.09088),
  vec4f(-0.09653, -0.32485, 0.25369, 0.11062), vec4f(-0.15725, -0.20052, 0.11532, 0.23783), vec4f(-0.16265, -0.19653, 0.10860, 0.22827), vec4f(-0.07438, -0.21220, 0.19825, 0.12739),
  vec4f(-0.07299, -0.21209, 0.19964, 0.12083), vec4f(-0.15793, -0.24043, 0.11010, 0.21553));
const MIDDLE = array<vec2f, 90>(
  vec2f(-0.05645, -0.99841), vec2f(-0.01849, -0.99983), vec2f(0.01036, -0.99995), vec2f(0.06957, -0.99758),
  vec2f(0.16889, -0.98563), vec2f(0.36538, -0.93086), vec2f(0.61569, -0.78799), vec2f(0.80489, -0.59342),
  vec2f(0.92251, -0.38597), vec2f(-0.95072, 0.31005), vec2f(-0.91990, 0.39215), vec2f(-0.88374, 0.46798),
  vec2f(-0.86896, 0.49488), vec2f(0.88462, -0.46632), vec2f(0.92287, -0.38510), vec2f(0.96348, -0.26777),
  vec2f(0.99272, -0.12046), vec2f(0.99991, 0.01308), vec2f(0.98744, 0.15802), vec2f(0.91916, 0.39388),
  vec2f(0.72020, 0.69376), vec2f(0.42398, 0.90567), vec2f(0.10440, 0.99454), vec2f(-0.10295, 0.99469),
  vec2f(-0.14892, 0.98885), vec2f(-0.16300, 0.98663), vec2f(-0.18675, 0.98241), vec2f(-0.49499, 0.86890),
  vec2f(-0.87222, 0.48912), vec2f(-0.97106, 0.23883), vec2f(-0.98332, 0.18189), vec2f(-0.99624, 0.08663),
  vec2f(-0.99722, -0.07451), vec2f(-0.97202, -0.23490), vec2f(-0.92469, -0.38073), vec2f(-0.86568, -0.50059),
  vec2f(-0.81000, -0.58643), vec2f(-0.77778, -0.62853), vec2f(0.77581, 0.63096), vec2f(0.79826, 0.60232),
  vec2f(0.82224, 0.56914), vec2f(-0.78170, -0.62366), vec2f(-0.65653, -0.75430), vec2f(-0.48120, -0.87661),
  vec2f(-0.27152, -0.96243), vec2f(-0.11999, -0.99277), vec2f(-0.56736, -0.82347), vec2f(-0.29326, -0.95603),
  vec2f(-0.12108, -0.99264), vec2f(-0.03841, -0.99926), vec2f(0.07472, 0.99720), vec2f(0.23759, 0.97136),
  vec2f(0.47961, 0.87748), vec2f(0.76301, 0.64639), vec2f(0.97225, 0.23392), vec2f(0.99118, -0.13250),
  vec2f(0.92802, -0.37252), vec2f(-0.91798, 0.39662), vec2f(-0.98308, 0.18317), vec2f(-0.96358, -0.26741),
  vec2f(-0.63260, -0.77448), vec2f(-0.10605, -0.99436), vec2f(0.46532, -0.88514), vec2f(0.76974, -0.63835),
  vec2f(0.84516, -0.53451), vec2f(-0.86298, 0.50525), vec2f(-0.85195, 0.52362), vec2f(0.86841, -0.49584),
  vec2f(0.91790, -0.39680), vec2f(0.96791, -0.25131), vec2f(0.99684, -0.07941), vec2f(0.99314, 0.11694),
  vec2f(0.94718, 0.32071), vec2f(0.84572, 0.53363), vec2f(0.66789, 0.74426), vec2f(0.46649, 0.88453),
  vec2f(0.26435, 0.96443), vec2f(0.04419, 0.99902), vec2f(-0.16531, 0.98624), vec2f(-0.27931, 0.96020),
  vec2f(0.28487, -0.95857), vec2f(0.20578, -0.97860), vec2f(0.09430, -0.99554), vec2f(-0.14110, 0.99000),
  vec2f(-0.33671, 0.94161), vec2f(-0.63992, 0.76844), vec2f(-0.91872, 0.39491), vec2f(-0.99885, 0.04792),
  vec2f(-0.97988, -0.19957), vec2f(-0.85808, -0.51352));

fn pose() -> mat3x3f { return rz(-.16 * clamp(m.act, -.5, .7) + .02 * m.warm * sin(m.time * 1.7)); }

// Distance to an outline and the way out of it. Neighbours share their tangents, so
// the nearest point is always the foot of a plumb line and the ends need no care.
fn line(p: vec2f, part: vec2i) -> vec3f {
  var b = vec3f(9., 0., 1.);
  for (var i = part.x; i < part.y + min(i32(m.res), 0); i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = length(v); let d = l - abs(a.z);
    if (abs(d) < abs(b.x) && dot(v, w) > 0. && abs(v.x * w.y - v.y * w.x) <= a.w * l + 8e-4) { b = vec3f(d, v / max(l, 1e-4)) * sign(a.z); }
  }
  return b;
}

// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);

// Where the ray of this pixel meets the height z over the plane of the hand.
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
// Full and matt: brightest where it faces us, a little more from above.
fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return -.04 + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.20, .98));
}
// The slope of a round edge: b is a line, wide how far in the edge reaches.
fn roll(b: vec3f, wide: f32) -> vec2f { let s = 1. - sat(-b.x / wide); return b.yz * s * sqrt(s) * .97; }

// A straight finger from its root to the middle of its tip: distance and way out.
fn finger(p: vec2f, root: vec2f, a: f32, len: f32, r: f32) -> vec3f {
  let u = vec2f(sin(a), cos(a)); let q = p - root; let t = clamp(dot(q, u), -.3, len); let v = q - u * t; let l = length(v);
  let s = t / len;
  return vec3f(l - r * (1.05 - .10 * s + .035 * sm(.5, .95, s)), v / max(l, 1e-4));
}
// A folded finger: half its width and height.
const H1 = vec2f(.146, .272);
const H2 = vec2f(.137, .240);
fn fold_(p: vec2f, s: vec2f) -> f32 { return box2(p, s, s.x); }
// The V: how far both fingers are open.
fn wide_() -> f32 { return mix(.268, -.022, clamp(m.act / .36, -.25, 1.)) + m.warm * .055 * sin(m.time * 3.1); }

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let g = under(q, .0); let palm = line(g, PALM);
  let v = wide_();
  let p = under(q, .05);
  let f1 = finger(p, vec2f(.015, .02), -v, .825, .144); let f2 = finger(p, vec2f(.337, .02), v, .77, .141);
  // Both fingers grow out of the palm, with a web between them.
  let two = smin(f1.x, f2.x, .004 + .15 * sm(.60, .22, p.y)); let ft = sat(.5 + .5 * (f2.x - f1.x) / .05);
  let d = smin(palm.x, two, .10 + .10 * sm(.3, .5, p.x)); let k = sat(.5 + .5 * (two - palm.x) / .22);
  let way = mix(mix(f2.yz, f1.yz, ft), palm.yz, k);
  let base = vec3f(d, way / max(length(way), .35));
  // The thumb lies on the hand, its ball in the plane of it.
  let h = under(q, .16 * sm(-.62, -.26, g.y)); let thumb = line(h, THUMB);
  // Ring and little finger, folded down: the bend on top, the tips on the palm.
  let e = under(q, .12);
  let o1 = turn2(e - vec2f(-.258, -.028), -.02); let o2 = turn2(e - vec2f(-.537, -.075), -.05);
  let r1 = fold_(o1, H1); let r2 = fold_(o2, H2);
  let fold = min(r1, r2);
  let a0 = sat(.5 - d / px); let a1 = sat(.5 - thumb.x / px); let a2 = sat(.5 - fold / px);
  if (max(max(a0, a1), a2) <= 0.) { return vec4f(0); }

  // Where the ball of the thumb runs into the palm.
  let in_ = sm(-.42, -.74, h.y);
  // At the side the outline of the thumb is that of the hand.
  let side = sm(.0, .06, h.x - .50 + .55 * max(-.42 - h.y, 0.)) * sm(-.13, -.27, h.y);
  let hol = abs(thumb.x) + side;
  let lum = -.50 * exp(-hol / .08) * (1. - in_) * sm(.0, -.30, h.y) + light(roll(base, mix(.15, .19 + .15 * sm(-.95, -.45, g.y), k))) - .10 * sm(-.35, -1., g.y);
  var c = flesh(lum);
  c = mix(c, FOLD, .75 * exp(-max(max(f1.x, f2.x), 0.) * .5 / .013) * sm(.22, .40, p.y) * (1. - k));
  c = mix(c, FOLD, .75 * exp(-max(fold, 0.) / .022) * (1. - a2));
  if (a2 > 0.) {
    let one = r1 < r2; let o = select(o2, o1, one); let s = select(H2, H1, one);
    let n = vec2f(o.x, sign(o.y) * max(abs(o.y) - s.y + s.x, 0.)) / s.x; let l = min(length(n), 1.);
    // They turn away towards the palm, slowly all the way down.
    var t = flesh(light(n * l * .93) - .16 * sm(.4, -1., o.y / s.y) - .30 * exp(-max(thumb.x, 0.) / .06));
    t = mix(t, FOLD, .75 * exp(-max(max(r1, r2), 0.) * .5 / .013));
    c = mix(c, t, a2);
  }

  c = mix(c, FOLD, .82 * exp(-hol / mix(.025, .034, m.small)) * (1. - in_));
  let tc = flesh(light(roll(thumb, .17) * (1. - .9 * in_ * sm(.44, .24, h.x))));
  c = mix(c, tc, a1 * mix(1., sm(.0, .22, -thumb.x), in_));
  let cover = max(max(a0, a1), a2);
  return vec4f(c * cover, cover);
}
