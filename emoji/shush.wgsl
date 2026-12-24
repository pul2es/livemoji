//! name: Quiet, please
//! char: 🤫
//! kind: free
//! turn: 0.32
//! zoom: 1.06
//! poke: squash=-1.0 hop=0.8 act=5 flip=1.6

// The head; all that sits on it is measured in its radius.
const BALL = .920;
const MID = vec2f(.0, .105);
fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.1) - .05 * hush(.10, .30, .70, .92)) * rx(-.5 * max(m.look.y, 0.)); }

// ---- The click, told in the time of `flip`: two taps on the lips and a wink.
fn hush(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn lift() -> f32 { return hush(.02, .13, .13, .24) + .85 * hush(.26, .37, .37, .48); }
fn wide() -> f32 { return 1. - hush(.40, .50, .68, .80); }
// The eyes look out for who is listening.
fn glance() -> vec2f { let s = sin(m.time * 1.7); return vec2f(.062 * m.warm * s * (1.5 - .5 * s * s), 0.); }

fn eye(p: vec2f) -> vec2f { return p - vec2f(select(.330, -.330, p.x < 0.), .205) - glance(); }
fn eyes(p: vec2f) -> f32 {
  let q = eye(p); let w = select(1., wide(), p.x > 0.);
  // The lids meet in an arch.
  let k = 2.7 * (1. - w) * (1. - w); let slope = 2. * k * clamp(q.x, -.2, .2);
  return ellipse(vec2f(q.x, q.y + k * q.x * q.x - .03 * (1. - w)), mix(vec2f(.205, .040), vec2f(.107, .148), w) + .014 * m.small) / sqrt(1. + slope * slope);
}
fn brows(p: vec2f) -> f32 {
  let k = .010 * m.small; let r = step(0., p.x);
  return arc(vec2f(abs(p.x), p.y), vec2f(.365, .125 - .05 * r * (1. - wide()) + .035 * lift()), .330, .42, .05, .032 + k, .012 + k);
}
const LIPS = vec2f(0., -.250);
fn lips(p: vec2f) -> f32 { let q = p - LIPS; return ellipse(vec2f(q.x, q.y - .35 * q.x * q.x), vec2f(.172 + .10 * m.small, .046 + .024 * m.small)); }
fn feat(p: vec2f) -> f32 { return min(min(eyes(p), brows(p)), lips(p)); }
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three looks around the point give the slope, one the roof above it. They share a loop
  // that is not unrolled: it compiles faster.
  let in_eye = sat(.5 - eyes(f) / px) * select(1., wide(), f.x > 0.);
  let sunk = par * mix(.014, .050, in_eye);
  var g = vec2f(0); var roof = 0.; let looks = 4 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + (sunk + up * .036) * f32(i == 3)); g += o * x; roof -= x * f32(i == 3);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let q = eye(f + sunk);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x3A1902u), hex(0x945606u), sm(.10, -.18, q.y)), in_eye);
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + (d + dot(g, sunk)) / px * .7));
  fl *= 1. - .24 * m.small;
  fl = mix(fl, hex(0xFFF8E4u), sm(1.12, .80, length((q - vec2f(-.034, .070)) / vec2f(.034, .041))) * (.95 - .80 * m.small) * in_eye);
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The hand. Smooth outlines of arcs that run into each other: the palm, and the thumb.
// Middle, radius (below 0 where it is hollow), sine of half the opening; and the direction
// of its middle.
const PALM = vec2i(0, 34);
const THUMB = vec2i(34, 66);
const ALL = 66;
const ARC = array<vec4f, ALL>(
  vec4f(0.44147, -0.19167, 0.61109, 0.06749), vec4f(0.08060, -0.10484, 0.23993, 0.16978), vec4f(0.09009, -0.10384, 0.24946, 0.13255), vec4f(0.44389, 0.03378, 0.62909, 0.05296),
  vec4f(1.10230, 0.37398, 1.37019, 0.02278), vec4f(-0.80518, -0.72447, -0.83095, 0.03755), vec4f(-1.20093, -0.91435, -1.26990, 0.01942), vec4f(0.21264, -0.30245, 0.27042, 0.09084),
  vec4f(0.16165, -0.33662, 0.20905, 0.12035), vec4f(0.15425, -0.34474, 0.19805, 0.12693), vec4f(0.16526, -0.32381, 0.22170, 0.14830), vec4f(0.19181, -0.18335, 0.36465, 0.09079),
  vec4f(0.19185, -0.17695, 0.37105, 0.09074), vec4f(0.22090, -0.33963, 0.20580, 0.16210), vec4f(0.23016, -0.35648, 0.18657, 0.13498), vec4f(0.12334, -0.24701, 0.33953, 0.07465),
  vec4f(-0.05045, -0.11539, 0.55753, 0.04824), vec4f(2.98807, -1.98536, -3.01029, 0.00894), vec4f(5.15241, -3.37132, -5.58037, 0.00666), vec4f(0.04509, -0.00396, 0.53714, 0.06908),
  vec4f(0.12309, -0.04113, 0.45073, 0.08395), vec4f(0.05831, -0.02274, 0.51807, 0.07310), vec4f(0.10610, -0.02900, 0.46988, 0.06941), vec4f(0.18216, -0.02833, 0.39382, 0.08273),
  vec4f(0.23025, -0.01986, 0.34498, 0.10051), vec4f(0.37278, 0.03637, 0.19176, 0.17880), vec4f(0.35812, 0.02310, 0.21154, 0.20663), vec4f(0.24501, -0.23069, 0.48939, 0.09091),
  vec4f(0.21523, -0.35390, 0.61615, 0.07754), vec4f(0.14171, -1.24889, 1.51415, 0.03163), vec4f(0.15608, -0.47975, 0.74488, 0.05206), vec4f(0.10772, 0.08470, 0.17836, 0.21271),
  vec4f(0.13883, 0.02962, 0.24162, 0.26523), vec4f(0.70449, -0.29406, 0.89334, 0.07419), vec4f(-0.02100, -0.25324, 0.06053, 0.41918), vec4f(-0.16512, -0.20041, 0.21402, 0.12947),
  vec4f(-0.15050, -0.20175, 0.19934, 0.12536), vec4f(0.38163, -0.11604, -0.33965, 0.07395), vec4f(0.22606, -0.11785, -0.18407, 0.12166), vec4f(0.16261, -0.10284, -0.11887, 0.18647),
  vec4f(0.15474, -0.09737, -0.10929, 0.18324), vec4f(0.16326, -0.10996, -0.12449, 0.16149), vec4f(0.17146, -0.13955, -0.15519, 0.16071), vec4f(0.09443, -1.60928, -1.62694, 0.01553),
  vec4f(0.28211, 0.63516, 0.62533, 0.04312), vec4f(0.28356, 0.12461, 0.11478, 0.22889), vec4f(0.29049, 0.11079, 0.09932, 0.18017), vec4f(0.32235, 0.08147, 0.05603, 0.30884),
  vec4f(0.32511, 0.08115, 0.05324, 0.29788), vec4f(0.28793, 0.06136, 0.09537, 0.17163), vec4f(0.27539, 0.04754, 0.11403, 0.21650), vec4f(0.20186, -0.18996, 0.36265, 0.06956),
  vec4f(0.15833, -0.45796, 0.63417, 0.05140), vec4f(0.06149, -2.12057, 2.29959, 0.01419), vec4f(0.09518, -0.99043, 1.16895, 0.02808), vec4f(0.07099, -0.07397, 0.25217, 0.12914),
  vec4f(0.06147, -0.04149, 0.21832, 0.14472), vec4f(0.06345, -0.04455, 0.22197, 0.14239), vec4f(0.06901, -0.04932, 0.22929, 0.14499), vec4f(0.11009, -0.06757, 0.27424, 0.12161),
  vec4f(0.14483, -0.07369, 0.30953, 0.10520), vec4f(0.35419, -0.06606, 0.51902, 0.06296), vec4f(0.15123, -0.09933, 0.31335, 0.09189), vec4f(0.00764, -0.15117, 0.16069, 0.17711),
  vec4f(0.08669, -0.08423, 0.26427, 0.13336), vec4f(-0.02385, -0.24555, 0.06872, 0.45961));
const MIDDLE = array<vec2f, ALL>(
  vec2f(-0.95424, 0.29903), vec2f(-0.99785, 0.06549), vec2f(-0.97181, -0.23577), vec2f(-0.91148, -0.41135),
  vec2f(-0.87773, -0.47916), vec2f(0.88471, 0.46614), vec2f(0.90982, 0.41500), vec2f(-0.87783, -0.47898),
  vec2f(-0.75765, -0.65266), vec2f(-0.57433, -0.81863), vec2f(-0.32939, -0.94419), vec2f(-0.09575, -0.99541),
  vec2f(0.08578, -0.99631), vec2f(0.33308, -0.94290), vec2f(0.59541, -0.80342), vec2f(0.74988, -0.66157),
  vec2f(0.82537, -0.56459), vec2f(-0.84692, 0.53172), vec2f(-0.83852, 0.54487), vec2f(0.87090, -0.49146),
  vec2f(0.93569, -0.35282), vec2f(0.97939, -0.20196), vec2f(0.99816, -0.06069), vec2f(0.99581, 0.09144),
  vec2f(0.96241, 0.27162), vec2f(0.84963, 0.52738), vec2f(0.58703, 0.80957), vec2f(0.32236, 0.94662),
  vec2f(0.15889, 0.98730), vec2f(0.05030, 0.99873), vec2f(-0.03339, 0.99944), vec2f(-0.29535, 0.95539),
  vec2f(-0.70514, 0.70907), vec2f(-0.90240, 0.43089), vec2f(0.70819, -0.70602), vec2f(0.97557, -0.21969),
  vec2f(0.99942, 0.03402), vec2f(-0.99633, -0.08559), vec2f(-0.99392, 0.11007), vec2f(-0.91316, 0.40760),
  vec2f(-0.70266, 0.71153), vec2f(-0.41927, 0.90786), vec2f(-0.10882, 0.99406), vec2f(0.06784, 0.99770),
  vec2f(-0.04028, -0.99919), vec2f(0.23165, -0.97280), vec2f(0.60190, -0.79857), vec2f(0.90905, -0.41668),
  vec2f(0.98263, 0.18557), vec2f(0.78900, 0.61439), vec2f(0.49555, 0.86858), vec2f(0.22859, 0.97352),
  vec2f(0.10938, 0.99400), vec2f(0.04397, 0.99903), vec2f(0.00171, 1.00000), vec2f(-0.15525, 0.98787),
  vec2f(-0.41743, 0.90871), vec2f(-0.65843, 0.75264), vec2f(-0.84529, 0.53430), vec2f(-0.95643, 0.29195),
  vec2f(-0.99762, 0.06891), vec2f(-0.99506, -0.09927), vec2f(-0.96780, -0.25171), vec2f(-0.86557, -0.50079),
  vec2f(-0.67020, -0.74218), vec2f(-0.12285, -0.99242));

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
// A round limb from a to b: distance, and its slope.
fn limb(p0: vec2f, a: vec2f, b: vec2f, ra: f32, rb: f32) -> Edge {
  let e = b - a; let l = length(e); let u = e / l; let v = p0 - a;
  let p = vec2f(dot(v, u), dot(v, vec2f(-u.y, u.x)));
  let t = sat(p.x / l); let q = vec2f(p.x - t * l, p.y); let k = length(q); let r = mix(ra, rb, t);
  let n = q / max(k, 1e-4) * sq(min(k / r, 1.)) * .95;
  return Edge(k - r, u * n.x + vec2f(-u.y, u.x) * n.y);
}

// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);

fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return -.04 + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.20, .98));
}
fn roll(b: Edge, wide: f32) -> vec2f { let s = 1. - sat(-b.d / wide); return b.n * s * sqrt(s) * .97; }

const SIZE = .86;
// The hand goes with the lips; `lift` is how far the finger is off them. The forefinger
// stands on x = 0.
struct Hand { at: vec2f, up: f32, across: vec2f, over: vec2f }
fn in_hand(q: vec2f, h: Hand) -> vec2f {
  let v = turn2(q - h.at, .045 * h.up) / (1. + .055 * h.up); let k = h.across.x * h.over.y - h.over.x * h.across.y;
  return vec2f(v.x * h.over.y - v.y * h.over.x, v.y * h.across.x - v.x * h.across.y) / k / SIZE;
}
fn join(c: vec4f, t: vec3f, a: f32) -> vec4f { let all = max(a, c.a); return vec4f(mix(c.rgb, t, a / max(all, 1e-4)), all); }
// The three curled fingers, little to middle: where they bend, where their tips are
// tucked in, half their width.
const BEND = array<vec4f, 3>(vec4f(.514, .264, .462, -.082), vec4f(.352, .320, .334, -.082), vec4f(.182, .358, .200, -.066));
const WIDE = vec3f(.092, .098, .100);
fn see_hand(g: vec2f, px: f32) -> vec4f {
  if (abs(g.x - .22) > .46 || g.y < -.62 || g.y > .98) { return vec4f(0); }
  // Both outlines in one loop, so that it is compiled once.
  var parts: array<Edge, 2>; let two = 2 + min(i32(m.res), 0);
  for (var i = 0; i < two; i++) { parts[i] = body(g, select(THUMB, PALM, vec2<bool>(i == 0))); }
  let palm = parts[0]; let th = parts[1]; let a0 = sat(.5 - palm.d / px);
  var c = vec4f(flesh(light(roll(palm, .30)) - .12 * sm(-.05, -.48, g.y)), a0);
  let r = .095 + .040 * m.small;
  let e = limb(g, vec2f(.0, .12), vec2f(0., .875 - r), r * 1.10, r);
  c = join(c, flesh(light(e.n) - .16 * sm(.30, .10, g.y)), sat(.5 - e.d / px));
  let n = 3 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) {
    let b = BEND[i]; let w = WIDE[i]; let v = g - (b.xy + b.zw) * .5; let l = length(b.xy - b.zw); let u = (b.xy - b.zw) / l;
    let p = vec2f(v.x * u.y - v.y * u.x, dot(v, u)); let d = box2(p, vec2f(w, l * .5), w * .80);
    let s = vec2f(p.x / w, max(abs(p.y) - l * .5 + w, 0.) / w * sign(p.y)); let k = min(length(s), 1.); let f = s * k * .95;
    c = vec4f(mix(c.rgb, FOLD, .75 * exp(-max(d, 0.) / .020)), c.a);
    c = join(c, flesh(light(vec2f(f.x * u.y + f.y * u.x, f.y * u.y - f.x * u.x)) - .34 * sm(.06, -.21, p.y) - .10 * (1. - m.small) * exp(-sq((p.y - .005 - 2.5 * p.x * p.x) / .022)) * sm(1., .3, abs(p.x) / w)), sat(.5 - d / px));
  }
  // The ball of the thumb runs into the palm.
  let open_ = sm(.03, -.15, g.y);
  c = vec4f(mix(c.rgb, FOLD, .75 * exp(-max(th.d, 0.) / .025) * (1. - open_)), c.a);
  return join(c, flesh(light(roll(th, .13))), sat(.5 - th.d / px) * mix(1., sm(-.01, .15, -th.d) * a0, open_));
}
// Its outline without the small forms, for the shade it throws.
fn shape(g: vec2f) -> f32 {
  return min(seg(g, vec2f(0.), vec2f(0., .80)) - .09, box2(g - vec2f(.22, -.08), vec2f(.36, .42), .22));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let ps = px / BALL; var q = q0;
  let s = R[2].xy; let up = lift();
  let h = Hand(vec2f(s.x * .97, s.y * select(.12, .85, s.y > 0.)) + vec2f(.0, -.735) + vec2f(.015, 0.) * up, up, R[0].xy, R[1].xy);
  var out = vec4f(0);
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z)); }
    // The hand throws its shade down on the lips and the chin, wider while it is lifted.
    let sh = shape(in_hand(q0 + vec2f(-.022, .045) * (1. + up), h)) * SIZE;
    col = mix(col, min(col, hex(0xC45C08u)), sm(.110 + .05 * up, -.03, sh) * (.62 + .20 * m.small));
    col = mix(col, min(col, hex(0x7A2E10u)), sm(.036 + .07 * m.small, -.03, sh) * (.62 + .20 * m.small) * (1. - .7 * up));
    out = vec4f(col, 1) * a;
  }
  let g = see_hand(in_hand(q0, h), ps / SIZE);
  // For text the hand is a step lighter, or it would sink into the face.
  return mix(out, vec4f(mix(g.rgb, hex(0xFFE88Cu), .50 * m.small), 1), g.a);
}
