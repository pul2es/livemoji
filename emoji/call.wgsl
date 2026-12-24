//! name: Call me hand
//! char: 🤙
//! kind: free
//! zoom: 1.03
//! turn: 0.32
//! poke: flip=1.5

// The hand with its thumb, its little finger and the wrist, as arcs that run into each
// other: middle, radius (below 0 where it is hollow), sine of half the opening; and the
// direction of its middle.
const HAND = vec2i(0, 78);
const ARC = array<vec4f, 78>(
  vec4f(-0.43373, 0.85196, 0.09156, 0.23969), vec4f(-0.34429, 0.81894, 0.18690, 0.12007), vec4f(-0.29200, 0.81302, 0.23952, 0.12550), vec4f(1.60832, 1.07842, 2.15829, 0.01404),
  vec4f(-3.05325, 0.29339, -2.56892, 0.01473), vec4f(-2.04593, 0.43265, -1.55202, 0.02438), vec4f(-1.89884, 0.44572, -1.40435, 0.03029), vec4f(-2.03920, 0.44178, -1.54477, 0.02754),
  vec4f(-2.04104, 0.44183, -1.54660, 0.03253), vec4f(-1.55173, 0.39663, -1.05521, 0.04764), vec4f(-1.42862, 0.37328, -0.92991, 0.04472), vec4f(-1.55382, 0.40887, -1.06007, 0.03924),
  vec4f(-3.07492, 0.97343, -2.68256, 0.01387), vec4f(-0.06794, -0.23858, 0.55949, 0.06638), vec4f(-0.16153, -0.21465, 0.46289, 0.08154), vec4f(0.04748, -0.23289, 0.67270, 0.05621),
  vec4f(0.10176, -0.23151, 0.72699, 0.05921), vec4f(0.05408, -0.23842, 0.67882, 0.06339), vec4f(-0.04235, -0.26519, 0.57874, 0.07812), vec4f(-0.29979, -0.38238, 0.29588, 0.15151),
  vec4f(-0.30954, -0.39113, 0.28278, 0.14769), vec4f(-0.21562, -0.23550, 0.46456, 0.09052), vec4f(-0.19006, -0.16794, 0.53679, 0.07643), vec4f(-0.16625, -0.05548, 0.65174, 0.06301),
  vec4f(-0.15685, 0.05815, 0.76576, 0.05554), vec4f(-0.17109, 0.55657, 1.26438, 0.03367), vec4f(-0.23008, 1.16961, 1.88026, 0.02414), vec4f(-1.64925, 11.18936, 12.00000, 0.00378),
  vec4f(0.69070, -4.49477, -3.85773, 0.01044), vec4f(0.34785, -1.76583, -1.10734, 0.03635), vec4f(0.33909, -1.59840, -0.93968, 0.03995), vec4f(0.33772, -1.64779, -0.98909, 0.03796),
  vec4f(0.31908, -1.82709, -1.16935, 0.03248), vec4f(0.01222, -3.63038, -2.99857, 0.01267), vec4f(0.11538, -3.10502, -2.46317, 0.01464), vec4f(0.48258, -1.48703, -0.80404, 0.04480),
  vec4f(-0.12047, -3.35171, -2.76382, 0.01178), vec4f(0.86512, -0.53286, 0.22237, 0.14490), vec4f(0.86274, -0.58520, 0.16997, 0.14457), vec4f(0.88345, -0.66818, 0.08444, 0.28214),
  vec4f(0.88514, -0.66977, 0.08213, 0.26021), vec4f(0.86298, -0.66464, 0.10487, 0.20650), vec4f(0.86356, -0.66453, 0.10429, 0.21975), vec4f(0.82265, -0.69445, 0.15497, 0.14988),
  vec4f(0.79326, -0.73405, 0.20428, 0.14049), vec4f(-0.01679, -2.90912, 2.52531, 0.01148), vec4f(1.76657, 2.23767, -2.92169, 0.01183), vec4f(-0.63511, -4.19734, 3.94688, 0.00876),
  vec4f(-0.40861, -3.55644, 3.26713, 0.01050), vec4f(2.84091, 6.29240, -7.10393, 0.00483), vec4f(1.07977, 1.12300, -1.64277, 0.02247), vec4f(0.51531, -0.31814, -0.09503, 0.36222),
  vec4f(0.51789, -0.31687, -0.09790, 0.40618), vec4f(5.05392, -2.13049, -4.98307, 0.00873), vec4f(-1.56496, 0.65094, 2.19649, 0.02396), vec4f(0.15158, 0.02458, 0.36924, 0.14117),
  vec4f(0.17239, 0.02319, 0.34838, 0.15013), vec4f(0.21434, 0.03322, 0.30525, 0.17077), vec4f(0.22813, 0.04222, 0.28878, 0.18639), vec4f(0.12241, -0.10656, 0.47129, 0.11547),
  vec4f(0.03923, -0.31102, 0.69203, 0.09992), vec4f(-0.20229, -1.59333, 1.99689, 0.03478), vec4f(0.30004, 2.69569, -2.32145, 0.01455), vec4f(-0.00976, 0.58428, -0.18743, 0.17736),
  vec4f(-0.01825, 0.56883, -0.16981, 0.16300), vec4f(0.00451, 0.58966, -0.20066, 0.13846), vec4f(0.00928, 0.59204, -0.20598, 0.12525), vec4f(0.23726, 0.64112, -0.43919, 0.05911),
  vec4f(0.80722, 0.69471, -1.01166, 0.02972), vec4f(-1.06749, 0.63038, 0.86415, 0.03479), vec4f(-0.70313, 0.66837, 0.49781, 0.06283), vec4f(-0.46059, 0.72507, 0.24873, 0.12501),
  vec4f(-0.42883, 0.74161, 0.21293, 0.13029), vec4f(-0.40461, 0.76381, 0.18007, 0.15354), vec4f(-0.40669, 0.76017, 0.18426, 0.14767), vec4f(-0.41281, 0.73338, 0.21174, 0.12884),
  vec4f(-0.41399, 0.76813, 0.17697, 0.11461), vec4f(-0.43786, 0.85655, 0.08539, 0.23255));
const MIDDLE = array<vec2f, 78>(
  vec2f(-0.82778, 0.56105), vec2f(-0.97292, 0.23114), vec2f(-0.99992, -0.01293), vec2f(-0.98835, -0.15221),
  vec2f(0.98845, 0.15152), vec2f(0.99362, 0.11275), vec2f(0.99830, 0.05829), vec2f(1.00000, 0.00049),
  vec2f(0.99823, -0.05955), vec2f(0.99025, -0.13932), vec2f(0.97317, -0.23009), vec2f(0.95044, -0.31091),
  vec2f(0.93259, -0.36094), vec2f(-0.95026, 0.31145), vec2f(-0.98581, 0.16786), vec2f(-0.99953, 0.03079),
  vec2f(-0.99642, -0.08458), vec2f(-0.97858, -0.20588), vec2f(-0.93972, -0.34195), vec2f(-0.83685, -0.54743),
  vec2f(-0.63745, -0.77049), vec2f(-0.43705, -0.89944), vec2f(-0.28132, -0.95961), vec2f(-0.14510, -0.98942),
  vec2f(-0.02699, -0.99964), vec2f(0.06220, -0.99806), vec2f(0.11978, -0.99280), vec2f(0.14453, -0.98950),
  vec2f(-0.13501, 0.99084), vec2f(-0.08851, 0.99608), vec2f(-0.01230, 0.99992), vec2f(0.06558, 0.99785),
  vec2f(0.13565, 0.99076), vec2f(0.18024, 0.98362), vec2f(0.20703, 0.97834), vec2f(0.26479, 0.96431),
  vec2f(0.31890, 0.94779), vec2f(-0.18978, -0.98183), vec2f(0.09939, -0.99505), vec2f(0.50610, -0.86248),
  vec2f(0.88192, -0.47141), vec2f(0.99981, -0.01965), vec2f(0.91716, 0.39853), vec2f(0.70956, 0.70464),
  vec2f(0.47720, 0.87879), vec2f(0.33823, 0.94107), vec2f(-0.33855, -0.94095), vec2f(0.34144, 0.93990),
  vec2f(0.32328, 0.94630), vec2f(-0.31791, -0.94812), vec2f(-0.34368, -0.93909), vec2f(-0.67720, -0.73579),
  vec2f(-0.99928, -0.03791), vec2f(-0.92526, 0.37935), vec2f(0.93093, -0.36521), vec2f(0.97839, -0.20675),
  vec2f(0.99647, 0.08400), vec2f(0.91855, 0.39532), vec2f(0.72103, 0.69290), vec2f(0.48125, 0.87658),
  vec2f(0.28237, 0.95931), vec2f(0.15080, 0.98856), vec2f(-0.13076, -0.99141), vec2f(-0.31836, -0.94797),
  vec2f(-0.61787, -0.78628), vec2f(-0.82414, -0.56639), vec2f(-0.94354, -0.33125), vec2f(-0.98833, -0.15231),
  vec2f(-0.99795, -0.06399), vec2f(0.99761, 0.06905), vec2f(0.98613, 0.16600), vec2f(0.93765, 0.34758),
  vec2f(0.81908, 0.57368), vec2f(0.62490, 0.78071), vec2f(0.36407, 0.93137), vec2f(0.09508, 0.99547),
  vec2f(-0.14829, 0.98894), vec2f(-0.47802, 0.87835));

// A click: a loose shake from the wrist, left and right.
fn shake() -> f32 { let f = m.flip; return sin(f * 25.13) * sm(.0, .10, f) * (1. - f) * sm(1., .9, f); }
fn rock() -> f32 { return m.warm * sin(m.time * 2.4); }
fn pose() -> mat3x3f { return ry(.45 * shake()) * rz(0.); }
// Above the wrist everything turns together, and far tips lag a little behind.
fn swing(p: vec2f) -> vec2f {
  let a = .17 * shake() + .055 * rock(); let v = p - WRIST;
  let lag = .06 * sin((m.flip - .035) * 25.13) * sm(.035, .14, m.flip) * (1. - m.flip) * sm(1., .9, m.flip) + .03 * m.warm * sin(m.time * 2.4 - .7);
  return WRIST + turn2(v, -(a + lag * sm(.4, 1.5, length(v))) * sm(-.10, .55, dot(v, vec2f(.91, .41)) + .12));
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

// Three folded fingers, fore to ring: middles, half sizes.
const FX = vec3f(.300, .355, .385); const FY = vec3f(.262, .003, -.250);
const FW = vec3f(.330, .335, .300); const FH = vec3f(.138, .134, .124);
const TILT = .20;
// The wrist: middle and half size.
const WRIST = vec2f(-.665, -.415); const ARM = vec2f(.30, .262);

fn render(at: vec2f, px: f32) -> vec4f {
  let q = at;
  let flat_ = under(q, .05); let g = swing(flat_); var hand = line(g, HAND); hand.x -= .024 * m.small * max(sm(.45, .7, g.x), sm(.4, .6, g.y));
  let p = swing(under(q, .20)); let co = cos(TILT); let si = sin(TILT);
  let u = p.x - FX; let v = p.y - FY; let x = co * u + si * v; let y = co * v - si * u + .05 * x * x;
  let r = FH * .97; let e = abs(x) - FW + r; let f = abs(y) - FH + r;
  let a = max(e, vec3f(0)); let b = max(f, vec3f(0));
  let d = sqrt(a * a + b * b) + min(max(e, f), vec3f(0)) - r;
  let all = min(d.x, min(d.y, d.z));
  let o = turn2(flat_ - WRIST, -.42); let cd = box2(vec2f(o.x - .22 * o.y * o.y, o.y / (1. - .10 * o.x)), ARM, .115);
  let cn = vec2f(sign(o.x) * pow(sat(1. - (ARM.x - abs(o.x)) / .20), 1.5) * .6, sign(o.y) * pow(sat(1. - (ARM.y - abs(o.y)) / .27), 1.5)) * .97;
  // At its rim the wrist goes under the hand in a fold; in the middle one runs into the other.
  let open_ = sm(.20, .04, abs(o.y)) * sm(-.10, -.40, g.x);
  let ac = sat(.5 - cd / px);
  let a0 = sat(.5 - hand.x / px); let a1 = sat(.5 - all / px);
  if (max(max(a0, a1), ac) <= 0.) { return vec4f(0); }

  var c = flesh(light(turn2(cn, .42)));
  c = mix(c, FOLD, .50 * exp(-max(hand.x, 0.) / .045) * (1. - open_) * (1. - m.small));
  let palm = flesh(light(roll(hand, .26) * (1. - .9 * open_)) - .30 * exp(-max(all, 0.) / .12));
  c = mix(c, palm, a0 * mix(1., sm(.0, .22, -hand.x), open_));
  c = mix(c, FOLD, .78 * exp(-max(all, 0.) / mix(.022, .032, m.small)));
  if (a1 > 0.) {
    let one = vec3f(d == vec3f(all)); let pick = one / dot(one, vec3f(1)); let other = d + one * 9.;
    let gap = min(other.x, min(other.y, other.z)) - all;
    let h = dot(FH, pick); let w = dot(FW, pick); let s = dot(x, pick); let t = dot(y, pick) / h;
    let z = max(abs(s) - (w - h), 0.) / h * sign(s); let k = min(length(vec2f(z, t)), 1.);
    // The last bones turn away towards the palm.
    var n = flesh(light(vec2f(co * z - si * t, si * z + co * t) * k * .95) - .30 * sm(.05, -.26, s + w - .36));
    n = mix(n, FOLD, .80 * exp(-gap * .5 / mix(.013, .022, m.small)));
    c = mix(c, n, a1);
  }
  let cover = max(max(a0, a1), ac);
  return vec4f(c * cover, cover);
}
