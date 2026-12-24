//! name: Salute
//! char: 🫡
//! kind: free
//! turn: 0.30
//! zoom: 1.04
//! poke: squash=-.8 hop=0.7 act=5 flip=1.4

// The head; all that sits on it is measured in its radius.
const BALL = .820;
const MID = vec2f(.178, -.02);
// It stands to attention and sways no more than it must.
fn pose() -> mat3x3f { return rz(.022 * m.warm * sin(m.time * 1.5) - .035 * m.act); }

fn eye(p: vec2f) -> vec2f { return p - vec2f(select(.300, -.300, p.x < 0.), .130); }
fn eyes(p: vec2f) -> f32 { return ellipse(eye(p), vec2f(.112, .158) + .016 * m.small); }
fn feat(p: vec2f) -> f32 {
  let k = .012 * m.small; let q = vec2f(abs(p.x), p.y);
  let brow = arc(q, vec2f(.330, -.360 + .02 * m.act), .760, .185, .02, .034 + k, .013 + k);
  let lips = seg(p, vec2f(-.215, -.385), vec2f(.215, -.385)) - .036 - .016 * m.small;
  return min(min(eyes(p), brow), lips);
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three looks around the point give the slope, one the roof above it. They share a loop
  // that is not unrolled: it compiles faster.
  let in_eye = sat(.5 - eyes(f) / px);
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

// ---- The hand, palm towards us, x from the end of the forearm to the finger tips, measured
// in the radius of the head. Smooth outlines of arcs that run into each other: the forearm
// with the palm, and the thumb tucked along its lower edge. Middle, radius (below 0 where it
// is hollow), sine of half the opening; and the direction of its middle.
const PALM = vec2i(0, 44);
const THUMB = vec2i(44, 68);
const ALL = 68;
const ARC = array<vec4f, ALL>(
  vec4f(0.08718, -0.00001, 0.09718, 0.14058), vec4f(0.08884, 0.00048, 0.09891, 0.13816), vec4f(0.08064, -0.00466, 0.08924, 0.14655), vec4f(0.08033, -0.00501, 0.08877, 0.14731),
  vec4f(0.10536, 0.05078, 0.14991, 0.20206), vec4f(0.30550, 11.89918, 12.00000, 0.00258), vec4f(0.14242, -1.73506, -1.63522, 0.02068), vec4f(0.16764, -1.27849, -1.17795, 0.02871),
  vec4f(0.20467, -0.95105, -0.84843, 0.03463), vec4f(0.27738, -0.55565, -0.44639, 0.06571), vec4f(0.24034, -0.66995, -0.56654, 0.05717), vec4f(1.05882, 1.12518, 1.40637, 0.02306),
  vec4f(0.78261, 0.43695, 0.66478, 0.04697), vec4f(0.69708, 0.14791, 0.36335, 0.08571), vec4f(0.68597, 0.05259, 0.26739, 0.09495), vec4f(0.69301, -0.04223, 0.17231, 0.14643),
  vec4f(0.65414, 0.05857, 0.28034, 0.12685), vec4f(0.98919, -0.40835, -0.29435, 0.12090), vec4f(1.01044, -0.46155, -0.35164, 0.10733), vec4f(0.92834, 0.03167, 0.14837, 0.24788),
  vec4f(0.95426, -0.00132, 0.10641, 0.22736), vec4f(0.95975, -0.00395, 0.10033, 0.24038), vec4f(0.95847, -0.00400, 0.10161, 0.25597), vec4f(0.89789, -0.04173, 0.17298, 0.15370),
  vec4f(0.86833, -0.07647, 0.21860, 0.16340), vec4f(0.74210, -0.39544, 0.56163, 0.06433), vec4f(0.68308, -0.62843, 0.80198, 0.03645), vec4f(0.62309, -0.96743, 1.14625, 0.02551),
  vec4f(0.64797, -0.76802, 0.94529, 0.02255), vec4f(0.68015, -0.36154, 0.53754, 0.03964), vec4f(0.68017, -0.40966, 0.58566, 0.05153), vec4f(0.69042, -0.50847, 0.68500, 0.04407),
  vec4f(0.72892, -0.70699, 0.88722, 0.03772), vec4f(-0.15464, 2.52302, -2.46146, 0.01360), vec4f(0.14109, 1.31357, -1.21638, 0.02718), vec4f(0.18027, 1.10472, -1.00388, 0.03293),
  vec4f(0.17930, 1.11274, -1.01197, 0.03342), vec4f(0.14548, 1.75393, -1.65404, 0.02045), vec4f(0.29914, -11.89925, 12.00000, 0.00258), vec4f(0.10551, -0.05106, 0.15023, 0.20166),
  vec4f(0.08037, 0.00495, 0.08884, 0.14719), vec4f(0.08058, 0.00471, 0.08916, 0.14668), vec4f(0.08889, -0.00049, 0.09896, 0.13809), vec4f(0.08721, -0.00001, 0.09721, 0.14052),
  vec4f(0.42874, -0.08203, 0.03880, 0.47378), vec4f(0.81479, 0.44078, 0.68869, 0.03029), vec4f(0.69503, 0.25616, 0.46863, 0.05684), vec4f(0.75287, 0.37240, 0.59847, 0.04453),
  vec4f(0.82746, 0.56322, 0.80335, 0.03903), vec4f(0.79561, 0.45826, 0.69366, 0.04519), vec4f(0.79635, 0.46181, 0.69728, 0.04159), vec4f(0.85796, 0.96881, 1.20801, 0.02402),
  vec4f(0.81103, 0.32608, 0.56358, 0.04249), vec4f(0.81554, -0.04513, 0.19234, 0.12366), vec4f(0.80062, 0.01091, 0.25033, 0.06216), vec4f(0.88370, -0.19440, 0.02885, 0.47543),
  vec4f(0.88634, -0.19492, 0.02616, 0.41265), vec4f(0.85008, -0.22279, 0.07189, 0.16265), vec4f(0.84182, -0.23515, 0.08676, 0.31451), vec4f(0.81292, 0.32947, -0.47860, 0.05995),
  vec4f(0.79778, 0.10986, -0.25847, 0.11599), vec4f(0.84514, 0.26223, -0.41804, 0.07202), vec4f(0.95651, 0.49548, -0.67651, 0.04216), vec4f(-0.60310, -2.16727, 2.40936, 0.01185),
  vec4f(0.35609, -0.43688, 0.43091, 0.07158), vec4f(0.47288, -0.12927, 0.10188, 0.29045), vec4f(0.47998, -0.16006, 0.13347, 0.16255), vec4f(0.43191, -0.08220, 0.04196, 0.46413));
const MIDDLE = array<vec2f, ALL>(
  vec2f(-0.99008, -0.14052), vec2f(-0.91283, -0.40834), vec2f(-0.76075, -0.64905), vec2f(-0.53924, -0.84215),
  vec2f(-0.21650, -0.97628), vec2f(-0.01429, -0.99990), vec2f(0.03449, 0.99941), vec2f(0.08379, 0.99648),
  vec2f(0.14671, 0.98918), vec2f(0.24511, 0.96950), vec2f(0.36217, 0.93211), vec2f(-0.39377, -0.91921),
  vec2f(-0.32847, -0.94452), vec2f(-0.20051, -0.97969), vec2f(-0.02097, -0.99978), vec2f(0.21928, -0.97566),
  vec2f(0.47523, -0.87986), vec2f(-0.48050, 0.87700), vec2f(-0.26912, 0.96311), vec2f(0.40358, -0.91494),
  vec2f(0.78038, -0.62530), vec2f(0.97939, -0.20199), vec2f(0.95586, 0.29382), vec2f(0.75746, 0.65288),
  vec2f(0.51496, 0.85721), vec2f(0.30739, 0.95158), vec2f(0.21004, 0.97769), vec2f(0.14908, 0.98883),
  vec2f(0.10139, 0.99485), vec2f(0.03935, 0.99923), vec2f(-0.05182, 0.99866), vec2f(-0.14695, 0.98914),
  vec2f(-0.22729, 0.97383), vec2f(0.25071, -0.96806), vec2f(0.21102, -0.97748), vec2f(0.15190, -0.98840),
  vec2f(0.08603, -0.99629), vec2f(0.03225, -0.99948), vec2f(-0.01376, 0.99991), vec2f(-0.21702, 0.97617),
  vec2f(-0.53924, 0.84215), vec2f(-0.76075, 0.64904), vec2f(-0.91285, 0.40829), vec2f(-0.99007, 0.14058),
  vec2f(-0.90425, -0.42701), vec2f(-0.56937, -0.82208), vec2f(-0.49564, -0.86853), vec2f(-0.40516, -0.91424),
  vec2f(-0.32742, -0.94488), vec2f(-0.24676, -0.96908), vec2f(-0.16181, -0.98682), vec2f(-0.09675, -0.99531),
  vec2f(-0.03037, -0.99954), vec2f(0.13569, -0.99075), vec2f(0.31673, -0.94851), vec2f(0.77070, -0.63720),
  vec2f(0.97368, 0.22794), vec2f(0.68317, 0.73025), vec2f(0.26556, 0.96409), vec2f(-0.00884, -0.99996),
  vec2f(-0.18403, -0.98292), vec2f(-0.36480, -0.93109), vec2f(-0.46857, -0.88343), vec2f(0.49514, 0.86881),
  vec2f(0.42097, 0.90708), vec2f(0.06811, 0.99768), vec2f(-0.38001, 0.92498), vec2f(-0.86024, 0.50989));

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

fn over(c: vec4f, t: vec3f, a: f32) -> vec4f { let all = a + c.a * (1. - a); return vec4f(mix(c.rgb, t, a / max(all, 1e-4)), all); }

// The same for parts of one hand, whose outlines often run together.
fn join(c: vec4f, t: vec3f, a: f32) -> vec4f { let all = max(a, c.a); return vec4f(mix(c.rgb, t, a / max(all, 1e-4)), all); }

// From the end of the forearm to the finger tips. A click lets the hand fall and snaps it up
// again, a little too far at first.
struct Hand { a: vec2f, u: vec2f, l: f32 }
const LONG = 1.24;
fn hand() -> Hand {
  let f = m.flip; let fall = sm(.0, .26, f) * sm(.58, .44, f); let over_ = bump(f - .63, .055) * step(f, .999);
  let rest = vec2f(-.530, .465);
  let brow = to_world(vec3f(rest, .71)).xy + vec2f(-.012, .045) * (over_ + .4 * m.act);
  let elbow = vec2f(-1.372, -.388) + vec2f(.10, .30) * (brow - rest);
  let b = mix(brow, vec2f(-.62, -.93), fall) + vec2f(.7, 0) * fall * (1. - fall); let a = mix(elbow, vec2f(-1.33, -.05), fall);
  let l = length(b - a); return Hand(a, (b - a) / l, l);
}
fn in_hand(q: vec2f, h: Hand) -> vec2f {
  let v = q - h.a; return vec2f(dot(v, h.u) / h.l * LONG, dot(v, vec2f(-h.u.y, h.u.x)) / (1. + .12 * m.small));
}
fn see_hand(g: vec2f, h: Hand, px: f32) -> vec4f {
  if (abs(g.x - .615) > .66 || abs(g.y) > .28) { return vec4f(0); }
  let turn = mat2x2f(h.u, vec2f(-h.u.y, h.u.x));
  // Both outlines in one loop, so that it is compiled once.
  var parts: array<Edge, 2>; let two = 2 + min(i32(m.res), 0);
  for (var i = 0; i < two; i++) { parts[i] = body(g, select(THUMB, PALM, vec2<bool>(i == 0))); }
  let palm = parts[0]; let th = parts[1];
  let low = .14 * sm(.08, -.17, g.y);
  var c = vec4f(flesh(light(turn * roll(palm, .20)) - low), sat(.5 - palm.d / px));
  // Little finger, ring, middle and forefinger, each a step nearer.
  let from_y = vec4f(.131, .045, -.045, -.133); let to_y = vec4f(.101, .036, -.030, -.094);
  let tip = vec4f(1.040, 1.160, 1.205, 1.130); let r = vec4f(.045, .047, .048, .047); let n = 4 + min(i32(m.res), 0);
  // They grow out of the palm softly.
  let grown = sm(.64, .84, g.x);
  for (var i = 0; i < n; i++) {
    let e = limb(g, vec2f(.69, from_y[i]), vec2f(tip[i], to_y[i]), r[i], r[i] * .76);
    c = vec4f(mix(c.rgb, FOLD, (.70 - .40 * m.small) * exp(-abs(e.d) / .012) * grown), c.a);
    c = join(c, mix(c.rgb, flesh(light(turn * e.n) - low * (1. - grown)), max(grown, sat(.5 + palm.d / px))), sat(.5 - e.d / px));
  }
  let open_ = sm(.74, .50, g.x);
  c = vec4f(mix(c.rgb, FOLD, (.70 - .40 * m.small) * exp(-abs(th.d) / .014) * (1. - open_)), c.a);
  return join(c, flesh(light(turn * roll(th, .085))), sat(.5 - th.d / px) * mix(1., sm(.0, .07, -th.d) * sat(.5 - palm.d / px), open_));
}
// Its outline without the small forms, for the shade it throws.
fn shape(g: vec2f) -> f32 {
  let t = sat((g.x - .66) / .48); return length(g - vec2f(.66 + .48 * t, .0)) - mix(.17, .10, t);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let ps = px / BALL; var q = q0;
  let h = hand(); var out = vec4f(0);
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z)); }
    // The hand throws its shade down on the temple.
    let sh = shape(in_hand(q0 + vec2f(-.022, .060), h)) - .03 * m.small;
    col = mix(col, min(col, hex(0xC45C08u)), sm(.075, -.05, sh) * (.62 + .2 * m.small));
    col = mix(col, min(col, hex(0x8A3410u)), sm(.022, -.05, sh) * (.45 + .2 * m.small));
    out = vec4f(col, 1) * a;
  }
  let g = see_hand(in_hand(q0, h), h, ps);
  return over(out, g.rgb, g.a);
}
