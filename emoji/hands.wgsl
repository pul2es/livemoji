//! name: Heart hands
//! char: 🫶
//! kind: free
//! zoom: 1.02
//! turn: 0.32
//! poke: flip=1.6

// The left hand; the right one is its mirror. First the fore finger, palm, wrist and thumb
// in one line, then the middle finger that looks out behind. Arcs that run into each
// other: middle, radius (below 0 where it is hollow), sine of half the opening; and the
// direction of its middle.
const HAND = vec2i(0, 54);
const THUMB = vec2i(54, 90);
const SECOND = vec2i(90, 122);
const ARC = array<vec4f, 122>(
  vec4f(-0.12087, 0.42715, 0.11908, 0.14854), vec4f(-0.09116, 0.43436, 0.08851, 0.19808), vec4f(-0.11280, 0.41835, 0.11543, 0.17708), vec4f(-0.59506, -0.32116, 0.99829, 0.02080),
  vec4f(6.03539, 10.85886, -12.00000, 0.00205), vec4f(-1.17045, -1.18466, 2.03462, 0.01212), vec4f(-0.57069, -0.12256, 0.81488, 0.03103), vec4f(-0.32856, 0.37615, 0.26050, 0.09666),
  vec4f(-0.32081, 0.40546, 0.23018, 0.11252), vec4f(-0.32173, 0.37764, 0.25801, 0.10051), vec4f(-0.31739, 0.35218, 0.28384, 0.10403), vec4f(-0.28481, 0.26989, 0.37235, 0.07948),
  vec4f(-0.25932, 0.22698, 0.42226, 0.07590), vec4f(-0.11350, 0.04960, 0.65188, 0.04925), vec4f(-0.05205, -0.01171, 0.73869, 0.04817), vec4f(-0.09824, 0.02624, 0.67891, 0.05240),
  vec4f(-0.08559, 0.01790, 0.69405, 0.05483), vec4f(0.05510, -0.05415, 0.85212, 0.04468), vec4f(0.19801, -0.11187, 1.00625, 0.04047), vec4f(0.98706, -0.35849, 1.83294, 0.02223),
  vec4f(0.96706, -0.35320, 1.81226, 0.02256), vec4f(0.13615, -0.17319, 0.96207, 0.04246), vec4f(-0.03113, -0.15159, 0.79340, 0.04737), vec4f(-0.21196, -0.14551, 0.61247, 0.06132),
  vec4f(-0.37716, -0.16027, 0.44661, 0.07644), vec4f(-0.58738, -0.21218, 0.23007, 0.14720), vec4f(-0.60318, -0.22160, 0.21168, 0.14264), vec4f(-0.66645, -0.28994, 0.11855, 0.24921),
  vec4f(-0.66778, -0.29527, 0.11305, 0.23827), vec4f(-0.68844, -0.21006, 0.20073, 0.13687), vec4f(-0.70262, -0.18488, 0.22963, 0.13517), vec4f(-0.81254, -0.07459, 0.38535, 0.08103),
  vec4f(-0.89360, -0.01613, 0.48529, 0.07018), vec4f(-0.97607, 0.02726, 0.57847, 0.05892), vec4f(-0.92713, 0.00848, 0.52605, 0.05883), vec4f(-0.72277, -0.04342, 0.31521, 0.09788),
  vec4f(-0.71952, -0.04359, 0.31196, 0.08863), vec4f(-1.13191, -0.09536, 0.72757, 0.03812), vec4f(-7.09980, -1.31218, 6.81826, 0.00485), vec4f(-0.03771, 0.19918, -0.40374, 0.08157),
  vec4f(-0.10983, 0.19575, -0.33154, 0.10906), vec4f(-0.21857, 0.21453, -0.22120, 0.16227), vec4f(-0.24060, 0.22648, -0.19613, 0.15011), vec4f(-0.22619, 0.21169, -0.21678, 0.13609),
  vec4f(-0.23222, 0.22274, -0.20420, 0.12130), vec4f(-0.24924, 0.28775, -0.13700, 0.17919), vec4f(-0.24984, 0.28207, -0.14270, 0.15158), vec4f(-0.28406, 0.20301, -0.22886, 0.09518),
  vec4f(-0.43865, -0.02337, -0.50298, 0.03307), vec4f(-0.03793, 0.48734, 0.14617, 0.11313), vec4f(-0.04522, 0.47181, 0.12902, 0.13299), vec4f(-0.05876, 0.39371, 0.04975, 0.32865),
  vec4f(-0.06051, 0.39692, 0.05341, 0.36270), vec4f(-0.15454, 0.42918, 0.15282, 0.13478), vec4f(-0.10905, -0.52736, 0.10779, 0.16685), vec4f(-0.14437, -0.53518, 0.14397, 0.12570),
  vec4f(-0.22715, -0.57721, 0.23681, 0.11220), vec4f(-1.57162, -1.69745, 1.98682, 0.01346), vec4f(-9.10333, -8.29572, 12.00000, 0.00238), vec4f(-1.62286, -1.66968, 2.00692, 0.01420),
  vec4f(-1.75498, -1.79304, 2.18767, 0.01107), vec4f(1.84686, 1.72266, -2.84555, 0.00851), vec4f(0.92915, 0.85691, -1.58392, 0.01577), vec4f(0.59673, 0.56257, -1.13993, 0.02191),
  vec4f(0.79278, 0.72140, -1.39224, 0.01921), vec4f(-9.93422, -7.29630, 12.00000, 0.00223), vec4f(0.35312, 0.46262, -0.88527, 0.03147), vec4f(-0.18692, 0.10679, -0.23854, 0.11606),
  vec4f(-0.16987, 0.11301, -0.25669, 0.11176), vec4f(-0.47292, 0.07463, 0.04879, 0.50923), vec4f(-0.47249, 0.07573, 0.04760, 0.56157), vec4f(0.29534, -0.64600, 1.10138, 0.02932),
  vec4f(-0.33171, -0.12231, 0.28441, 0.15425), vec4f(-0.19066, -0.17965, 0.43666, 0.10116), vec4f(0.00659, -0.21624, 0.63728, 0.08043), vec4f(-0.40981, -0.20691, 0.22077, 0.22684),
  vec4f(-0.46744, -0.23371, 0.15722, 0.17891), vec4f(-0.49091, -0.25764, 0.12370, 0.22519), vec4f(-0.47645, -0.21423, 0.16945, 0.16332), vec4f(-0.47381, -0.61564, -0.23197, 0.12005),
  vec4f(-0.45857, -0.55174, -0.16627, 0.16267), vec4f(-0.71715, -0.96339, -0.65241, 0.04198), vec4f(-1.06899, -1.43117, -1.23773, 0.02667), vec4f(-0.69071, -0.98043, -0.64929, 0.05080),
  vec4f(-2.09853, -2.34812, -2.61208, 0.01230), vec4f(-0.05831, -0.46133, 0.16685, 0.18903), vec4f(-0.07401, -0.49433, 0.13031, 0.17092), vec4f(-0.08003, -0.55396, 0.07038, 0.30581),
  vec4f(-0.08277, -0.54919, 0.07587, 0.28861), vec4f(-0.13171, -0.52468, 0.13061, 0.17248), vec4f(-0.08166, 0.51816, 0.08074, 0.22937), vec4f(-0.10026, 0.51242, 0.10021, 0.18655),
  vec4f(-0.12936, 0.48915, 0.13746, 0.16389), vec4f(-0.35153, 0.14026, 0.55109, 0.04140), vec4f(-0.59888, -0.33001, 1.08244, 0.02419), vec4f(-0.53193, -0.18625, 0.92386, 0.02834),
  vec4f(-0.42652, 0.07832, 0.63906, 0.04078), vec4f(-0.32381, 0.41327, 0.28872, 0.08997), vec4f(-0.32201, 0.42855, 0.27333, 0.10116), vec4f(-0.31410, 0.33603, 0.36619, 0.07568),
  vec4f(-0.30486, 0.29774, 0.40558, 0.07678), vec4f(-0.29396, 0.27125, 0.43422, 0.07174), vec4f(-0.29005, 0.26466, 0.44189, 0.07260), vec4f(-0.24873, 0.21349, 0.50766, 0.06323),
  vec4f(-0.21829, 0.18428, 0.54984, 0.06514), vec4f(-0.18840, 0.16228, 0.58695, 0.06104), vec4f(-0.08446, 0.10383, 0.70620, 0.04877), vec4f(2.65255, -1.10115, 3.69672, 0.00933),
  vec4f(-0.21471, 0.09782, 0.58887, 0.04867), vec4f(-0.61386, 0.22071, 0.17124, 0.16527), vec4f(-0.32486, 0.23036, 0.46039, 0.06069), vec4f(-0.72819, 0.16741, 0.05219, 0.47270),
  vec4f(-0.72634, 0.17142, 0.05660, 0.76560), vec4f(-0.20648, 0.03417, -0.48107, 0.13867), vec4f(0.47501, -0.37095, -1.27389, 0.06525), vec4f(-0.23109, 0.18495, -0.37522, 0.21672),
  vec4f(-0.26987, 0.26189, -0.28906, 0.18071), vec4f(-0.28172, 0.37592, -0.17441, 0.29132), vec4f(-0.30255, 0.33667, -0.21884, 0.21928), vec4f(-0.06788, 0.51174, 0.07393, 0.55389),
  vec4f(-0.06298, 0.49210, 0.05369, 0.38091), vec4f(-0.11507, 0.52367, 0.11460, 0.18951));
const MIDDLE = array<vec2f, 122>(
  vec2f(0.99604, 0.08888), vec2f(0.90582, 0.42366), vec2f(0.68594, 0.72766), vec2f(0.52870, 0.84881),
  vec2f(-0.51180, -0.85911), vec2f(0.50223, 0.86474), vec2f(0.46446, 0.88560), vec2f(0.34776, 0.93759),
  vec2f(0.14509, 0.98942), vec2f(-0.06778, 0.99770), vec2f(-0.26937, 0.96304), vec2f(-0.44083, 0.89759),
  vec2f(-0.57456, 0.81846), vec2f(-0.67230, 0.74028), vec2f(-0.74114, 0.67135), vec2f(-0.80482, 0.59352),
  vec2f(-0.86374, 0.50393), vec2f(-0.90955, 0.41559), vec2f(-0.94161, 0.33670), vec2f(-0.96086, 0.27702),
  vec2f(-0.97230, 0.23372), vec2f(-0.98544, 0.17004), vec2f(-0.99672, 0.08092), vec2f(-0.99962, -0.02773),
  vec2f(-0.98632, -0.16485), vec2f(-0.92496, -0.38006), vec2f(-0.77711, -0.62937), vec2f(-0.47508, -0.87994),
  vec2f(-0.00261, -1.00000), vec2f(0.36653, -0.93041), vec2f(0.60372, -0.79719), vec2f(0.76101, -0.64875),
  vec2f(0.85012, -0.52658), vec2f(0.91088, -0.41267), vec2f(0.95307, -0.30274), vec2f(0.98867, -0.15009),
  vec2f(0.99935, 0.03612), vec2f(0.98674, 0.16228), vec2f(0.97886, 0.20453), vec2f(-0.99167, -0.12881),
  vec2f(-0.99809, 0.06172), vec2f(-0.94473, 0.32786), vec2f(-0.79747, 0.60336), vec2f(-0.59389, 0.80455),
  vec2f(-0.36885, 0.92949), vec2f(-0.07593, 0.99711), vec2f(0.25352, 0.96733), vec2f(0.48277, 0.87575),
  vec2f(0.59093, 0.80672), vec2f(-0.52432, -0.85152), vec2f(-0.30044, -0.95380), vec2f(0.16239, -0.98673),
  vec2f(0.76378, -0.64547), vec2f(0.98099, -0.19405), vec2f(0.99874, 0.05009), vec2f(0.94149, 0.33704),
  vec2f(0.83523, 0.54989), vec2f(0.75958, 0.65041), vec2f(0.75038, 0.66101), vec2f(0.74052, 0.67203),
  vec2f(0.72330, 0.69053), vec2f(-0.72153, -0.69238), vec2f(-0.73813, -0.67466), vec2f(-0.76303, -0.64636),
  vec2f(-0.78896, -0.61444), vec2f(0.79969, 0.60041), vec2f(-0.81730, -0.57621), vec2f(-0.89324, -0.44957),
  vec2f(-0.97182, -0.23573), vec2f(0.78982, 0.61334), vec2f(-0.21828, 0.97589), vec2f(-0.74840, 0.66324),
  vec2f(-0.85722, 0.51495), vec2f(-0.95973, 0.28092), vec2f(-0.99471, 0.10273), vec2f(-0.97877, -0.20497),
  vec2f(-0.81669, -0.57708), vec2f(-0.52153, -0.85323), vec2f(-0.15680, -0.98763), vec2f(0.11349, 0.99354),
  vec2f(0.38709, 0.92204), vec2f(0.56701, 0.82371), vec2f(0.62219, 0.78286), vec2f(0.68093, 0.73234),
  vec2f(0.72577, 0.68794), vec2f(-0.59260, -0.80550), vec2f(-0.26899, -0.96314), vec2f(0.20867, -0.97799),
  vec2f(0.72689, -0.68675), vec2f(0.95799, -0.28680), vec2f(0.99770, 0.06772), vec2f(0.88381, 0.46785),
  vec2f(0.66811, 0.74406), vec2f(0.50175, 0.86501), vec2f(0.44396, 0.89605), vec2f(0.39629, 0.91813),
  vec2f(0.33192, 0.94331), vec2f(0.20598, 0.97856), vec2f(0.01604, 0.99987), vec2f(-0.16034, 0.98706),
  vec2f(-0.30852, 0.95122), vec2f(-0.44600, 0.89503), vec2f(-0.57020, 0.82150), vec2f(-0.67627, 0.73665),
  vec2f(-0.76507, 0.64395), vec2f(-0.84007, 0.54248), vec2f(-0.89449, 0.44709), vec2f(-0.91895, 0.39438),
  vec2f(-0.94027, 0.34043), vec2f(-0.99121, 0.13227), vec2f(-0.99558, -0.09397), vec2f(-0.79778, -0.60295),
  vec2f(0.42659, -0.90445), vec2f(-0.92214, 0.38686), vec2f(-0.82441, 0.56599), vec2f(-0.63299, 0.77416),
  vec2f(-0.28139, 0.95959), vec2f(0.19090, 0.98161), vec2f(0.65089, 0.75917), vec2f(-0.33613, -0.94182),
  vec2f(0.59318, -0.80507), vec2f(0.93788, -0.34697));

fn pose() -> mat3x3f { return rz(.014 * m.warm * sin(m.time * 1.3)); }

// How hard the hands press together: a gentle beat, and in a click a squeeze, then they
// spring open and close again.
fn press_() -> f32 {
  let f = m.flip; let x = fract(m.time / 1.15);
  let beat = m.warm * (.026 * bump(x - .22, .085) + .015 * bump(x - .47, .095)) * max(sm(.09, .0, f), sm(.6, .9, f));
  return .012 + beat + .055 * sm(.0, .11, f) * sm(.24, .13, f) - .050 * sm(.14, .25, f) * sm(.56, .32, f) + .012 * bump(f - .60, .05);
}
// The heart of a click: middle, size and how much of it is there.
fn love() -> vec4f {
  let f = m.flip; let born = sat((f - .13) / .22);
  let size = .255 * sm(.0, .55, born) * (1. + .30 * sin(born * 3.1416) * born) + .06 * sm(.35, .8, f) - .20 * sm(.80, 1., f);
  return vec4f(.035 * sin((f - .3) * 11.) * sm(.3, .5, f), -.01 + .61 * sm(.30, 1.02, f), size, sm(.13, .17, f) * sm(.98, .84, f));
}
fn red(p: vec2f) -> vec3f {
  var lo = 0.; var hi = .62;
  for (var i = 0; i < 11 + min(i32(m.res), 0); i++) { let z = (lo + hi) * .5; if (heart3(vec3f(p, z), .58) < 0.) { lo = z; } else { hi = z; } }
  let s = vec3f(p, lo); let e = .004; let v = heart3(s, .58);
  let n = R * normalize(vec3f(heart3(s + vec3f(e, 0, 0), .58), heart3(s + vec3f(0, e, 0), .58), heart3(s + vec3f(0, 0, e), .58)) - v);
  // Matter and light of the red heart of the set.
  let up = n.y - .10 * n.x; let edge = 1. - sat(n.z); let w = p + vec2f(0, .30);
  var c = mix(lin(0xFF3527u), lin(0xFF5040u), exp(-dot(w, w) / .16) * .60);
  c = mix(c, lin(0xE01208u), sm(.03, .30, edge) * sm(.10, -.35, up));
  c = mix(c, lin(0x980500u), sm(.16, .85, edge) * sm(.0, -.45, up));
  let lobe = sm(.03, .30, abs(p.x));
  c = mix(c, lin(0xFF8A80u), sm(.12, .66, up) * mix(.35, 1., lobe) * .90);
  c = mix(c, lin(0xFFF1EFu), sm(.44, .80, up) * lobe * .92);
  c = mix(c, lin(0xFF8A80u), sm(.12, .34, edge) * sm(-.25, .15, up) * sm(.55, .25, up) * .55);
  c = mix(c, mix(lin(0xC40D03u), lin(0xDE2A1Cu), sm(.55, .95, edge)), sm(.345, .455, edge) * sm(-.62, -.05, up));
  return pow(c, vec3f(1. / 2.2));
}

// Distance to an outline, and a slope that fades from its edge to the middle: every piece
// of the outline pulls it its way, the near ones most, so no ridge shows where they meet.
fn line(p: vec2f, part: vec2i) -> vec3f {
  var best = 9.; var g = vec2f(0); var sum = 0.;
  for (var i = part.x; i < part.y + min(i32(m.res), 0); i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = max(length(v), 1e-4); let r = abs(a.z);
    let side = v.x * w.y - v.y * w.x; let in_ = dot(v, w) > 0. && abs(side) <= a.w * l + 3e-4;
    let c = sqrt(max(1. - a.w * a.w, 0.)); let s = select(-a.w, a.w, side > 0.);
    let u = select(vec2f(w.x * c + w.y * s, w.y * c - w.x * s), v / l, in_);
    let foot = a.xy + u * r - p; let d = length(foot);
    if (d < abs(best)) { best = select(d, -d, dot(foot, u) * a.z > 0.); }
    let k = r * a.w / sq(d * d + 1e-6); g += k * u * sign(a.z); sum += k;
  }
  return vec3f(best, g / sum);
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
fn roll(b: vec3f, wide: f32) -> vec2f { let s = 1. - sat(-b.x / wide); return b.yz * s * sqrt(s) * .97; }

// The wrist: middle, half size, its lean.
const WRIST = vec2f(-.665, -.315); const ARM = vec2f(.165, .355); const LEAN = -.434;

fn hands(q: vec2f, px: f32) -> vec4f {
  let s = press_();
  var g = under(q, .028); let side = select(1., -1., g.x > 0.); g.x = -abs(g.x) - s;
  var b = under(q, .0); b.x = -abs(b.x) - s;
  let hand = line(g, HAND); let thumb = line(b, THUMB); let second = line(b, SECOND);
  let o = turn2(b - WRIST, -LEAN); let ow = o.x / (1. - .20 * o.y - 5. * sq(max(o.y + .08, 0.))); let cuff = box2(vec2f(ow, o.y - .35 * ow * ow), ARM, .06);
  let cn = vec2f(sign(o.x) * pow(sat(1. - (ARM.x - abs(ow)) / .17), 1.5), min(sign(o.y), 0.) * pow(sat(1. - (ARM.y - abs(o.y)) / .10), 1.5) * .8) * .97;
  let a0 = sat(.5 - hand.x / px); let a1 = sat(.5 - second.x / px); let a2 = sat(.5 - thumb.x / px); let a3 = sat(.5 - cuff / px);
  let cover = max(max(a0, a1), max(a2, a3));
  if (cover <= 0.) { return vec4f(0); }
  let flip_ = vec2f(side, 1.);
  let near = exp(-max(hand.x, 0.) / .05); let fold = exp(-max(hand.x, 0.) / .016);
  var c = flesh(light(roll(second, .12) * flip_) - .10 - .25 * near);
  c = mix(c, FOLD, .78 * fold);
  var t = flesh(light(roll(thumb, .14) * flip_) - .06 - .34 * exp(-max(hand.x, 0.) / .07));
  t = mix(t, FOLD, .70 * fold);
  c = mix(c, t, a2);
  let open_ = sm(.12, .02, abs(o.x)) * sm(-.10, -.30, g.y);
  var w = flesh(light(turn2(cn, LEAN) * flip_));
  w = mix(w, FOLD, .55 * exp(-max(hand.x, 0.) / .035) * (1. - open_));
  c = mix(c, w, a3);
  // Two soft folds where the finger bends, on its inner side.
  let f1 = bump(turn2(g - vec2f(-.335, .42), .42).x, .030) * exp(min(hand.x, 0.) / .050) * sm(.30, .40, g.y) * sm(.56, .46, g.y);
  let f2 = bump(turn2(g - vec2f(-.44, .23), 1.35).x, .034) * exp(min(hand.x, 0.) / .060) * sm(-.36, -.40, g.x);
  let h = flesh(light(roll(hand, .20) * flip_ * (1. - .9 * open_)) - .26 * f1 - .22 * f2);
  c = mix(c, h, a0 * mix(1., sm(.0, .16, -hand.x), open_));
  c = mix(c, FOLD, .85 * exp((g.x + s) / .013) * sm(-.004, .010, s));
  return vec4f(c * cover, cover);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let o = hands(at, px); let l = love();
  if (l.w <= 0.) { return o; }
  let p = turn2(under(at, .16) - l.xy, .10 * sin((m.flip - .3) * 9.) * sm(.3, .5, m.flip)) / max(l.z, 1e-3);
  if (max(abs(p.x), abs(p.y)) > 1.1) { return o; }
  let a = sat(.5 - heart2(p) * l.z / px) * l.w;
  if (a <= 0.) { return o; }
  return vec4f(red(p) * a, a) + o * (1. - a);
}
