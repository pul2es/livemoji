//! name: Flexed biceps
//! char: 💪
//! kind: free
//! zoom: 1.05
//! turn: 0.30
//! poke: squash=-1.0 hop=1.2 act=7 flip=1.3

// Smooth outlines of arcs that run into each other: the forearm with its palm, and the
// upper arm that lies under it. Middle, radius (below 0 where it is hollow), sine of half
// the opening; and the direction of its middle.
const FORE = vec2i(0, 52);
const UPPER = vec2i(52, 98);
const THUMB = vec2i(98, 122);
const ALL = 122;
const ARC = array<vec4f, ALL>(
  vec4f(-0.00223, -0.78057, -0.43965, 0.16736), vec4f(-2.28860, 0.26443, 2.07422, 0.03596), vec4f(-1.36122, -0.08123, 1.08451, 0.05245), vec4f(-1.43392, -0.06252, 1.15958, 0.04906),
  vec4f(-1.05791, -0.12076, 0.77908, 0.05840), vec4f(-0.57014, -0.13871, 0.29099, 0.15473), vec4f(-0.70792, -0.17743, 0.43410, 0.08573), vec4f(-0.21489, 0.05805, -0.11228, 0.31566),
  vec4f(-0.22127, 0.05933, -0.10577, 0.35827), vec4f(-0.06356, -0.15195, -0.36942, 0.10921), vec4f(-0.00350, -0.28557, -0.51591, 0.08142), vec4f(-0.18800, 0.40971, 0.20343, 0.20286),
  vec4f(-0.16587, 0.38167, 0.16771, 0.20009), vec4f(-0.20750, 0.40441, 0.21514, 0.15722), vec4f(-0.17264, 0.39791, 0.17968, 0.13435), vec4f(-0.15055, 0.39980, 0.15751, 0.15284),
  vec4f(-0.24733, 0.35977, 0.26224, 0.10878), vec4f(0.18929, 0.66505, -0.27051, 0.10549), vec4f(0.31588, 0.71839, -0.40789, 0.10621), vec4f(-0.25938, 0.61015, 0.17747, 0.23842),
  vec4f(-0.30796, 0.57186, 0.23932, 0.38498), vec4f(-0.46515, -0.81383, 1.63390, 0.06098), vec4f(-0.47333, 0.08600, 0.73403, 0.05841), vec4f(-0.54840, 0.67879, 0.13651, 0.30010),
  vec4f(-0.53685, 0.66603, 0.15372, 0.23512), vec4f(0.58977, 0.24127, 1.35775, 0.02738), vec4f(0.92954, 0.13402, 1.71405, 0.02252), vec4f(-0.39276, 0.48682, 0.34549, 0.11106),
  vec4f(-0.39420, 0.48687, 0.34405, 0.10251), vec4f(0.74373, 0.67896, 1.49807, 0.02366), vec4f(-2.85630, -0.10552, -2.18643, 0.01623), vec4f(-1.06526, 0.22426, -0.36529, 0.09672),
  vec4f(-1.10734, 0.22475, -0.40736, 0.12579), vec4f(-1.94990, 0.45243, -1.28015, 0.04032), vec4f(-3.56506, 1.03209, -2.99618, 0.02139), vec4f(0.86708, -0.77610, 1.79062, 0.03578),
  vec4f(0.63239, -0.69942, 1.54373, 0.04340), vec4f(4.88291, -1.68999, 5.90814, 0.01135), vec4f(2.13296, -1.11460, 3.09864, 0.01960), vec4f(-0.35582, -0.69495, 0.57473, 0.10513),
  vec4f(-0.53633, -0.70282, 0.39404, 0.09854), vec4f(-0.75090, -0.75556, 0.17309, 0.21992), vec4f(-0.76332, -0.76570, 0.15705, 0.19450), vec4f(-0.73706, -0.71703, 0.21235, 0.14510),
  vec4f(-0.72313, -0.64954, 0.28127, 0.12419), vec4f(-0.54427, -4.58466, -3.65791, 0.00962), vec4f(-0.81331, 5.69253, 6.62280, 0.00423), vec4f(-0.58961, -0.76475, 0.16164, 0.17070),
  vec4f(-0.59032, -0.76296, 0.16357, 0.17222), vec4f(-0.56137, -0.79572, 0.11985, 0.23209), vec4f(-0.56300, -0.79507, 0.12161, 0.20512), vec4f(-0.04125, -0.77695, -0.40046, 0.06351),
  vec4f(-0.66432, -0.71472, 0.21553, 0.17352), vec4f(-1.10537, 11.06149, 12.00000, 0.00316), vec4f(-0.51768, -2.40636, -1.48067, 0.03041), vec4f(-0.52202, -2.63812, -1.71247, 0.02629),
  vec4f(-0.65239, -4.46321, -3.54221, 0.02268), vec4f(0.15420, 2.41791, 3.38602, 0.02373), vec4f(0.07179, 1.22935, 2.19460, 0.03420), vec4f(0.07171, 1.12933, 2.09458, 0.03583),
  vec4f(0.07288, 1.11292, 2.07813, 0.03653), vec4f(0.13660, 0.67329, 1.63391, 0.04645), vec4f(0.22163, 0.32101, 1.27151, 0.05501), vec4f(0.40593, -0.18870, 0.72950, 0.09559),
  vec4f(0.47369, -0.30215, 0.59737, 0.10043), vec4f(0.62983, -0.47328, 0.36570, 0.16269), vec4f(0.65181, -0.48542, 0.34059, 0.15159), vec4f(0.66327, -0.48774, 0.32890, 0.15685),
  vec4f(0.68723, -0.48497, 0.30478, 0.14507), vec4f(0.71021, -0.47509, 0.27977, 0.15772), vec4f(0.70622, -0.47861, 0.28508, 0.14563), vec4f(0.72486, -0.44858, 0.24975, 0.16571),
  vec4f(0.71450, -0.49435, 0.29667, 0.12624), vec4f(0.67759, 0.71360, -0.91184, 0.04137), vec4f(0.65227, 0.22914, -0.42672, 0.08449), vec4f(0.64537, 0.19849, -0.39531, 0.09115),
  vec4f(0.72986, 0.39615, -0.61027, 0.07418), vec4f(-0.03138, -0.83873, 0.84040, 0.05393), vec4f(0.09506, -0.57327, 0.54636, 0.09952), vec4f(0.12017, -0.47287, 0.44287, 0.12246),
  vec4f(0.12016, -0.43947, 0.40947, 0.14337), vec4f(0.09395, -0.35103, 0.31722, 0.18380), vec4f(0.14356, -0.41523, 0.39836, 0.17886), vec4f(4.98753, -3.40725, 6.09189, 0.01189),
  vec4f(-1.14227, 0.18054, -1.01070, 0.03939), vec4f(-0.46257, -0.29284, -0.18240, 0.21341), vec4f(-0.45921, -0.29855, -0.17577, 0.21719), vec4f(-0.46878, -0.19750, -0.27727, 0.13966),
  vec4f(-0.43189, -0.00124, -0.47697, 0.09792), vec4f(-0.68440, -0.62988, 0.20049, 0.22791), vec4f(-0.68744, -0.59087, 0.16136, 0.28207), vec4f(-0.60229, -0.70293, 0.30210, 0.15514),
  vec4f(-0.56901, -0.72616, 0.34269, 0.16296), vec4f(-0.69797, -0.68879, 0.20842, 0.26208), vec4f(-0.72308, -0.69515, 0.18251, 0.19781), vec4f(-0.50083, -0.52741, 0.46096, 0.07965),
  vec4f(-0.52212, -0.54960, 0.43021, 0.06363), vec4f(-0.67946, -0.76204, 0.16584, 0.16318), vec4f(-0.10746, -0.02830, 0.07783, 0.41476), vec4f(-0.05152, 0.04853, 0.17287, 0.20103),
  vec4f(-0.05403, 0.03754, 0.16160, 0.23105), vec4f(0.03402, -0.31938, -0.20603, 0.18311), vec4f(0.04141, -0.26124, -0.14742, 0.20615), vec4f(0.07128, -0.21161, -0.08949, 0.32786),
  vec4f(0.04850, -0.22021, -0.11384, 0.24540), vec4f(0.25590, -0.24835, 0.09547, 0.28898), vec4f(0.24634, -0.25299, 0.08484, 0.34056), vec4f(0.25891, -0.22516, 0.11538, 0.25736),
  vec4f(0.25989, -0.23534, 0.10515, 0.33859), vec4f(0.12937, -0.10526, 0.28942, 0.12963), vec4f(0.10162, -0.08923, 0.32147, 0.13019), vec4f(0.20119, -0.11600, 0.21836, 0.18980),
  vec4f(0.21737, -0.11406, 0.20207, 0.16698), vec4f(0.20622, -0.11951, 0.21447, 0.15757), vec4f(0.19664, -0.12883, 0.22784, 0.16311), vec4f(0.15656, -0.20738, 0.31603, 0.11835),
  vec4f(0.13698, -0.28931, 0.40026, 0.11886), vec4f(0.13855, -0.70662, 0.81758, 0.05851), vec4f(0.11361, -0.50124, 0.61069, 0.06941), vec4f(0.02576, -0.17069, 0.26867, 0.15620),
  vec4f(0.02439, -0.16857, 0.26614, 0.11300), vec4f(-0.11899, -0.02930, 0.06626, 0.41552));
const MIDDLE = array<vec2f, ALL>(
  vec2f(-0.96625, 0.25762), vec2f(0.92386, -0.38272), vec2f(0.95406, -0.29963), vec2f(0.97952, -0.20135),
  vec2f(0.99547, -0.09508), vec2f(0.99298, 0.11829), vec2f(0.93598, 0.35205), vec2f(-0.99227, -0.12411),
  vec2f(-0.84559, 0.53384), vec2f(-0.50711, 0.86188), vec2f(-0.33433, 0.94246), vec2f(0.44723, -0.89442),
  vec2f(0.76394, -0.64529), vec2f(0.94206, -0.33544), vec2f(0.99878, -0.04943), vec2f(0.97163, 0.23649),
  vec2f(0.87701, 0.48047), vec2f(-0.87542, -0.48337), vec2f(-0.95755, -0.28825), vec2f(0.91032, 0.41389),
  vec2f(0.48655, 0.87365), vec2f(0.05191, 0.99865), vec2f(-0.06748, 0.99772), vec2f(-0.41758, 0.90864),
  vec2f(-0.82653, 0.56289), vec2f(-0.94502, 0.32703), vec2f(-0.96015, 0.27948), vec2f(-0.98885, 0.14889),
  vec2f(-0.99792, -0.06449), vec2f(-0.98184, -0.18973), vec2f(0.98040, 0.19702), vec2f(0.99637, 0.08511),
  vec2f(0.99052, -0.13735), vec2f(0.95407, -0.29957), vec2f(0.93378, -0.35785), vec2f(-0.93883, 0.34437),
  vec2f(-0.96314, 0.26902), vec2f(-0.97642, 0.21590), vec2f(-0.98263, 0.18557), vec2f(-0.99810, 0.06168),
  vec2f(-0.98989, -0.14183), vec2f(-0.89483, -0.44641), vec2f(-0.63698, -0.77088), vec2f(-0.34216, -0.93964),
  vec2f(-0.07901, -0.99687), vec2f(-0.03579, 0.99936), vec2f(0.03040, -0.99954), vec2f(0.20472, -0.97882),
  vec2f(0.52337, -0.85211), vec2f(0.81811, -0.57507), vec2f(0.98526, -0.17103), vec2f(-0.99958, 0.02885),
  vec2f(-0.13483, -0.99087), vec2f(0.04062, -0.99917), vec2f(-0.01169, 0.99993), vec2f(0.04500, 0.99899),
  vec2f(0.09386, 0.99559), vec2f(-0.09282, -0.99568), vec2f(-0.03501, -0.99939), vec2f(0.03501, -0.99939),
  vec2f(0.10719, -0.99424), vec2f(0.18925, -0.98193), vec2f(0.28777, -0.95770), vec2f(0.42836, -0.90361),
  vec2f(0.59641, -0.80268), vec2f(0.78521, -0.61923), vec2f(0.93863, -0.34493), vec2f(0.99910, -0.04248),
  vec2f(0.96624, 0.25764), vec2f(0.84483, 0.53503), vec2f(0.64553, 0.76374), vec2f(0.37935, 0.92526),
  vec2f(0.09589, 0.99539), vec2f(-0.01084, -0.99994), vec2f(-0.13638, -0.99066), vec2f(-0.30760, -0.95152),
  vec2f(-0.46017, -0.88783), vec2f(0.47808, 0.87832), vec2f(0.33803, 0.94113), vec2f(0.12207, 0.99252),
  vec2f(-0.14376, 0.98961), vec2f(-0.45554, 0.89022), vec2f(-0.74308, 0.66921), vec2f(-0.85697, 0.51536),
  vec2f(0.84247, -0.53874), vec2f(0.67972, -0.73347), vec2f(0.30828, -0.95130), vec2f(-0.04566, -0.99896),
  vec2f(-0.28008, -0.95998), vec2f(0.15144, 0.98847), vec2f(-0.35588, 0.93453), vec2f(-0.72123, 0.69270),
  vec2f(-0.90228, 0.43115), vec2f(-0.99986, 0.01690), vec2f(-0.90158, -0.43262), vec2f(-0.74767, -0.66407),
  vec2f(-0.64509, -0.76411), vec2f(-0.45605, -0.88995), vec2f(-0.87086, -0.49153), vec2f(-0.41402, -0.91027),
  vec2f(0.00869, -0.99996), vec2f(-0.05766, 0.99834), vec2f(0.32791, 0.94471), vec2f(0.76803, 0.64041),
  vec2f(0.99362, 0.11282), vec2f(-0.98750, -0.15762), vec2f(-0.69746, -0.71663), vec2f(-0.16330, -0.98658),
  vec2f(0.42745, -0.90404), vec2f(0.79383, -0.60813), vec2f(0.92371, -0.38310), vec2f(0.99744, -0.07156),
  vec2f(0.95907, 0.28317), vec2f(0.81787, 0.57540), vec2f(0.59369, 0.80470), vec2f(0.34587, 0.93828),
  vec2f(0.11514, 0.99335), vec2f(-0.06225, 0.99806), vec2f(-0.18915, 0.98195), vec2f(-0.40466, 0.91447),
  vec2f(-0.63398, 0.77335), vec2f(-0.94197, 0.33570));

fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.7)); }

// How full the biceps is, and how far the fist is pulled in.
fn swell() -> f32 { return max(m.act, -.5) + .55 * m.warm * sq(sin(m.time * 1.25)); }

struct Edge { d: f32, n: vec2f }
// Distance to an outline, and a slope that fades from its edge to the middle: every piece
// of the outline pulls it its way, the near ones most, so no ridge shows where they meet.
fn body(p: vec2f, range: vec2i) -> Edge {
  var best = 9.; var g = vec2f(0); var sum = 0.;
  for (var i = range.x; i < range.y + min(i32(m.res), 0); i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = max(length(v), 1e-4); let r = abs(a.z);
    let side = v.x * w.y - v.y * w.x; let in_ = dot(v, w) > 0. && abs(side) <= a.w * l + 3e-4;
    let c = sqrt(max(1. - a.w * a.w, 0.)); let s = select(-a.w, a.w, side > 0.);
    let u = select(vec2f(w.x * c + w.y * s, w.y * c - w.x * s), v / l, in_);
    let foot = a.xy + u * r - p; let d = length(foot);
    if (d < abs(best)) { best = select(d, -d, dot(foot, u) * a.z > 0.); }
    let k = r * a.w / sq(d * d + 1e-6); g += k * u * sign(a.z); sum += k;
  }
  return Edge(best, g / sum);
}
// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);

// Where the ray of this pixel meets the height z over the plane of the arm.
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return -.04 + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.20, .98));
}
fn roll(b: Edge, wide: f32) -> vec2f { let s = 1. - sat(-b.d / wide); return b.n * s * sqrt(s) * .97; }

const ELBOW = vec2f(-.66, -.66);
const FIST = vec2f(-.36, .60);
fn fold_in(p: vec2f, a: f32) -> vec2f { return ELBOW + turn2(p - ELBOW, a); }

// The four fingers, little to fore: middle, foot, top and half width.
const SIDE = vec4f(-.262, -.090, .092, .268); const LOW = vec4f(-.06, -.07, -.04, .0);
const TOP = vec4f(.265, .320, .325, .275); const WIDE = vec4f(.106, .115, .118, .115);

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let s = swell(); let bent = .15 * s;
  var c = vec3f(0); var cover = 0.;
  // The upper arm; its muscle rises.
  var p = under(q, 0.);
  p.y -= .17 * s * bump(p.x - .22, .42) * sm(-.80, .05, p.y);
  let up = body(p, UPPER); let a0 = sat(.5 - up.d / px);
  let f = fold_in(under(q, .13 * sm(-.7, .3, q.y)), bent * sm(-.95, -.35, q.y)); let arm = body(f, FORE); let a1 = sat(.5 - arm.d / px);
  // At the elbow one runs into the other; above it the forearm lies in front, in a fold.
  let joined = sm(-.38, -.68, f.y);
  let low = .10 * sm(-.2, -.95, p.y);
  if (a0 > 0.) {
    // Around the ball of the biceps the arm sinks in a little.
    let e = ellipse(turn2(p - vec2f(.10, -.34), .20), vec2f(.48, .31));
    let sink = sm(-.20, .05, e) * exp(-max(e, 0.) / .16) * sm(.06, -.22, p.y);
    c = flesh(light(roll(up, .46)) - low - (.17 + .08 * s) * sink);
    c = mix(c, FOLD, .62 * exp(-max(arm.d, 0.) / .050) * (1. - joined));
  }
  // After a click a sheen runs over the muscle.
  let run = sin(sat(m.flip) * 3.14159) * bump(p.x - mix(-.45, 1.0, m.flip) + .35 * (p.y + .2), .13);
  c = mix(c, hex(0xFFEFA6u), .75 * run * sm(.02, .20, -up.d) * sm(-.65, -.10, p.y));
  let crease = bump(f.y + .50, .10) * sm(-.60, -.42, f.x);
  if (a1 > 0.) {
    let w = sq(max(-up.d, 0.)); let k = joined * w / (w + sq(max(-arm.d, 0.)) + 1e-6);
    let both = Edge(mix(arm.d, min(arm.d, up.d), joined), mix(arm.n, up.n, k));
    c = mix(c, flesh(light(roll(both, mix(.34, .46, joined))) - low), a1 * (1. - joined * a0 * sm(mix(.06, .20, sm(-.58, -.78, f.y)), .0, -arm.d) * sm(-.76, -.58, p.x)));
    c = mix(c, FOLD, .42 * crease * exp(min(arm.d, 0.) / .040));
  }
  cover = max(a0, a1);
  // The fist: four fingers curled to the palm, and the thumb across them.
  let g = turn2(fold_in(under(q, .13), bent) - FIST, .30);
  if (max(abs(g.x), abs(g.y)) < .56) {
    // The fingers melt into one round fist; only soft creases part them.
    let v = g.y - clamp(vec4f(g.y), LOW, TOP - WIDE); let u = g.x - SIDE - .10 * SIDE * g.y;
    let d = sqrt(u * u + v * v) - WIDE;
    let all = smin(smin(d.x, d.y, .09), smin(d.z, d.w, .09), .09);
    let near = min(min(d.x, d.y), min(d.z, d.w)); let one = vec4f(d == vec4f(near)); let pick = one / dot(one, vec4f(1));
    let other = d + one * 9.; let gap = min(min(other.x, other.y), min(other.z, other.w)) - near;
    let e = vec2f(dot(u, pick), dot(v, pick)) / dot(WIDE, pick);
    c = mix(c, FOLD, .70 * exp(-max(all, 0.) / .030) * cover);
    let n = e * min(length(e), 1.) * .62 + vec2f(g.x, g.y - .06) * vec2f(.8, 1.);
    var t = flesh(light(n / max(1., length(n) / .97)) - .10 * sm(.16, -.14, g.y));
    t = mix(t, FOLD, .72 * exp(-gap / .022) * sm(.03, -.06, all));
    let a = sat(.5 - all / px);
    c = mix(c, t, a / max(max(a, cover), 1e-4)); cover = max(a, cover);
    let th = body(g, THUMB); let open_ = sm(-.07, -.18, g.y);
    c = mix(c, FOLD, .75 * exp(-max(th.d, 0.) / .025) * cover * (1. - open_));
    let b = sat(.5 - th.d / px) * mix(1., max(sm(.0, .14, -th.d), sm(-.28, -.12, g.y) * sm(.2, .6, th.n.x)) * a1, open_);
    c = mix(c, flesh(light(roll(th, .16) * (1. - .75 * open_ * sm(.4, -.3, th.n.x) * sm(.08, .24, g.x)))), b / max(max(b, cover), 1e-4)); cover = max(b, cover);
  }
  return vec4f(c * cover, cover);
}
