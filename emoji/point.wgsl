//! name: Pointing right
//! char: 👉
//! kind: free
//! zoom: 1.08
//! turn: 0.32
//! poke: flip=1.1

// Outlines of arcs that run into each other: the palm with its wrist, and the thumb with
// its ball. Middle, radius (below 0 where it is hollow), sine of half the opening; and
// the direction of its middle.
const PALM = vec2i(0, 44);
const THUMB = vec2i(44, 80);
const ARC = array<vec4f, 80>(
  vec4f(-0.61294, 0.01772, 0.40671, 0.18189), vec4f(4.26256, -0.13462, 5.28458, 0.01423), vec4f(4.17227, -0.13437, 5.19429, 0.01474), vec4f(-0.61974, -0.26239, 0.40057, 0.18772),
  vec4f(-0.76214, -0.32334, 0.24567, 0.10910), vec4f(-0.89867, -0.42143, 0.07756, 0.32836), vec4f(-0.89342, -0.40308, 0.09665, 0.28222), vec4f(-0.77165, -0.80583, -0.32411, 0.08739),
  vec4f(-0.78600, -0.68546, -0.20288, 0.15037), vec4f(-0.80648, -0.79596, -0.31526, 0.09742), vec4f(-0.86207, -0.93576, -0.46572, 0.07974), vec4f(-1.88960, -2.65739, -2.47067, 0.01508),
  vec4f(1.38292, 2.46795, 3.61033, 0.01274), vec4f(-0.15963, -0.08935, 0.62382, 0.07354), vec4f(-0.20028, -0.18670, 0.51833, 0.08926), vec4f(-0.19532, -0.16416, 0.54140, 0.08549),
  vec4f(-0.19825, -0.22832, 0.47718, 0.09164), vec4f(-0.16856, -0.44214, 0.26131, 0.16573), vec4f(-0.15810, -0.46269, 0.23824, 0.16923), vec4f(-0.16572, -0.45545, 0.24876, 0.16227),
  vec4f(-0.23928, -0.42138, 0.32983, 0.16885), vec4f(12.03820, -1.55626, -12.00000, 0.00471), vec4f(4.11522, -0.73966, -4.03506, 0.01495), vec4f(-0.66091, -0.11956, 0.78116, 0.07700),
  vec4f(-0.46277, -0.11460, 0.58295, 0.08776), vec4f(-0.51112, -0.12444, 0.63230, 0.08095), vec4f(-0.56477, -0.14481, 0.68968, 0.07479), vec4f(-0.66914, -0.20355, 0.80944, 0.06377),
  vec4f(-0.51389, -0.08790, 0.61586, 0.07261), vec4f(-0.28362, 0.14245, 0.29015, 0.15271), vec4f(-0.28289, 0.14386, 0.28857, 0.15130), vec4f(-0.28279, 0.14442, 0.28799, 0.15160),
  vec4f(-0.28575, 0.16710, 0.26512, 0.13271), vec4f(-0.25450, 0.09231, 0.34618, 0.10200), vec4f(-0.13027, -0.08924, 0.56616, 0.06165), vec4f(-0.90254, 0.78511, -0.60041, 0.05815),
  vec4f(-0.77705, 0.60445, -0.38045, 0.08028), vec4f(-0.75929, 0.56734, -0.33930, 0.08994), vec4f(-0.74619, 0.51931, -0.28952, 0.10448), vec4f(-0.74421, 0.48466, -0.25481, 0.11853),
  vec4f(-0.70647, 0.69127, -0.46484, 0.07272), vec4f(-0.88936, 0.15074, 0.10579, 0.30511), vec4f(-0.89692, 0.17574, 0.07967, 0.32227), vec4f(-0.76521, 0.08158, 0.24158, 0.11158),
  vec4f(-10.85487, -6.33198, -12.00000, 0.00499), vec4f(-0.41036, -0.12644, 0.14893, 0.37296), vec4f(-0.41294, -0.13579, 0.13923, 0.31900), vec4f(-0.49807, 0.07736, 0.36875, 0.12607),
  vec4f(-0.47368, 0.04410, 0.32751, 0.13709), vec4f(-0.48574, 0.05352, 0.34282, 0.13108), vec4f(-0.60117, 0.10234, 0.46814, 0.08865), vec4f(2.63561, -0.63013, -2.85048, 0.01462),
  vec4f(0.53228, -0.08908, -0.67868, 0.05246), vec4f(0.13291, 0.05977, -0.25247, 0.13983), vec4f(0.12754, 0.06374, -0.24579, 0.14372), vec4f(0.23468, -0.07866, -0.42399, 0.08389),
  vec4f(0.30225, -0.20941, -0.57118, 0.07022), vec4f(0.90155, -1.92273, -2.38628, 0.01685), vec4f(-0.16093, 1.47836, 1.17690, 0.02995), vec4f(0.19552, 0.53907, 0.17225, 0.20057),
  vec4f(0.21216, 0.52179, 0.14826, 0.18889), vec4f(0.25780, 0.50118, 0.09818, 0.27895), vec4f(0.25503, 0.50078, 0.10098, 0.26797), vec4f(0.24016, 0.48867, 0.12015, 0.22762),
  vec4f(0.23954, 0.48730, 0.12166, 0.24622), vec4f(0.26136, 0.17557, 0.43416, 0.07101), vec4f(0.40604, -0.49660, 1.12172, 0.03449), vec4f(-0.24816, 1.76994, -1.23735, 0.03127),
  vec4f(-0.26140, 1.82957, -1.29843, 0.03331), vec4f(0.12109, -0.67026, 1.23049, 0.03514), vec4f(0.02214, -0.23219, 0.78138, 0.05435), vec4f(-0.02263, -0.10186, 0.64358, 0.06595),
  vec4f(0.00136, -0.14992, 0.69729, 0.05971), vec4f(0.22712, -0.49273, 1.10776, 0.03763), vec4f(0.43141, -0.75725, 1.44199, 0.02768), vec4f(6.04980, -7.25428, 10.03139, 0.00398),
  vec4f(0.70822, -1.17583, 1.93941, 0.02562), vec4f(-0.53434, 0.09993, 0.15854, 0.29921), vec4f(-0.52690, 0.09849, 0.16611, 0.36460), vec4f(-10.86191, -6.32039, -12.00000, 0.00542));
const MIDDLE = array<vec2f, 80>(
  vec2f(-0.97716, 0.21251), vec2f(-0.99986, 0.01700), vec2f(-0.99993, -0.01197), vec2f(-0.97686, -0.21389),
  vec2f(-0.87092, -0.49142), vec2f(-0.57548, -0.81781), vec2f(0.00748, -0.99997), vec2f(-0.20463, 0.97884),
  vec2f(0.03235, 0.99948), vec2f(0.27719, 0.96081), vec2f(0.44239, 0.89682), vec2f(0.52539, 0.85086),
  vec2f(-0.52737, -0.84963), vec2f(-0.45214, -0.89195), vec2f(-0.30141, -0.95350), vec2f(-0.13082, -0.99141),
  vec2f(0.04615, -0.99893), vec2f(0.29976, -0.95402), vec2f(0.59799, -0.80150), vec2f(0.82716, -0.56196),
  vec2f(0.96533, -0.26104), vec2f(-0.99532, 0.09667), vec2f(-0.99349, 0.11391), vec2f(0.99865, -0.05201),
  vec2f(0.99363, 0.11268), vec2f(0.96055, 0.27811), vec2f(0.90572, 0.42389), vec2f(0.83842, 0.54502),
  vec2f(0.75647, 0.65403), vec2f(0.59068, 0.80690), vec2f(0.32092, 0.94711), vec2f(0.02263, 0.99974),
  vec2f(-0.25964, 0.96571), vec2f(-0.47761, 0.87857), vec2f(-0.61454, 0.78889), vec2f(0.61730, -0.78672),
  vec2f(0.50274, -0.86444), vec2f(0.34885, -0.93718), vec2f(0.16091, -0.98697), vec2f(-0.06183, -0.99809),
  vec2f(-0.25076, -0.96805), vec2f(0.01620, 0.99987), vec2f(-0.58265, 0.81272), vec2f(-0.87330, 0.48719),
  vec2f(0.85715, 0.51506), vec2f(-0.60646, -0.79512), vec2f(0.05525, -0.99847), vec2f(0.48499, -0.87452),
  vec2f(0.69634, -0.71771), vec2f(0.86203, -0.50686), vec2f(0.95193, -0.30631), vec2f(-0.97201, 0.23495),
  vec2f(-0.95407, 0.29959), vec2f(-0.87900, 0.47682), vec2f(-0.70982, 0.70438), vec2f(-0.53206, 0.84671),
  vec2f(-0.39564, 0.91841), vec2f(-0.31422, 0.94935), vec2f(0.32664, -0.94515), vec2f(0.53511, -0.84478),
  vec2f(0.81724, -0.57629), vec2f(0.99001, -0.14098), vec2f(0.91610, 0.40094), vec2f(0.61100, 0.79163),
  vec2f(0.17796, 0.98404), vec2f(-0.14048, 0.99008), vec2f(-0.24401, 0.96977), vec2f(0.24714, -0.96898),
  vec2f(0.18408, -0.98291), vec2f(-0.18589, 0.98257), vec2f(-0.27300, 0.96201), vec2f(-0.38655, 0.92227),
  vec2f(-0.49915, 0.86651), vec2f(-0.58104, 0.81388), vec2f(-0.63292, 0.77422), vec2f(-0.65711, 0.75379),
  vec2f(-0.67914, 0.73401), vec2f(-0.88010, 0.47478), vec2f(-0.98342, -0.18134), vec2f(0.85234, 0.52299));

fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.9)); }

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

// How far it has gone to the right: two jabs with a spring, or a small nudge while touched.
fn jab() -> f32 {
  let t = m.flip * 1.1;
  let two = -.09 * bump(t - .08, .06) + .10 * bump(t - .21, .065) - .05 * bump(t - .34, .06) + .11 * bump(t - .50, .075) - .035 * bump(t - .70, .07) + .012 * bump(t - .85, .06);
  return two * sm(1., .9, m.flip) + m.warm * .028 * sin(m.time * 4.2) * sm(.8, 1., m.flip);
}

// Three folded fingers at once, middle to little: middles, half sizes.
const FX = vec3f(.130, .128, .098); const FY = vec3f(-.093, -.354, -.590);
const FW = vec3f(.262, .250, .214); const FH = vec3f(.136, .129, .115);

const SIZE = .93;

fn render(at: vec2f, px: f32) -> vec4f {
  let push = jab(); let q = (at - vec2f(-.012 + push * mix(.5, 1., sm(-1., .1, at.x)), .035)) / SIZE;
  let g = under(q, .0); let palm = line(g, PALM);
  // The fore finger grows out of the palm, a little thinner towards the tip.
  let p = under(q, .05); let t = clamp(p.x, -.3, .925); let u = p - vec2f(t, .165 + .012 * t); let l = length(u);
  let f = l - (.129 - .013 * sat(t) + .004 * sm(.65, .9, t));
  let d = smin(palm.x, f, .06); let k = sat(.5 + .5 * (f - palm.x) / .20);
  let way = mix(u / max(l, 1e-4), palm.yz, k); let base = vec3f(d, way / max(length(way), .35));
  let h = under(q, .14 * sm(-.50, .05, g.x)) - vec2f(0., .9 * push * sq(max(g.x + .35, 0.))); let thumb = line(h, THUMB);
  // Folded fingers.
  let e = under(q, .14); let r = FH * .97; let x = e.x - FX; let y = e.y - FY + x * vec3f(.0, .02, .03) + .22 * x * x - .004; let a = abs(x) - FW + r; let b = abs(y) - FH + r;
  let v0 = max(a, vec3f(0)); let v1 = max(b, vec3f(0));
  let fd = sqrt(v0 * v0 + v1 * v1) + min(max(a, b), vec3f(0)) - r; let fold = min(min(fd.x, fd.y), fd.z);
  let e1 = px / SIZE; var a0 = sat(.5 - d / e1); let a1 = sat(.5 - thumb.x / e1); let a2 = sat(.5 - fold / e1);
  // Where the ball of the thumb runs into the palm.
  let in_ = sm(-.12, -.42, h.x + .35 * h.y);
  let hol = abs(thumb.x);
  a0 = max(a0, sat(.5 - smin(d, thumb.x, .001 + .03 * in_) / e1));
  let cover = max(max(a0, a1), a2);
  if (cover <= 0.) { return vec4f(0); }
  var c = flesh(light(roll(base, mix(.125, mix(.30, .20, sm(-.62, -.80, g.x)), k))) - .10 * sm(-.05, -.75, g.y) - .28 * exp(-hol / .07) * (1. - in_));
  c = mix(c, FOLD, .75 * exp(-max(fold, 0.) / .022));
  c = mix(c, FOLD, .80 * exp(-hol / mix(.022, .034, m.small)) * (1. - in_));
  if (a1 > 0.) {
    let tc = flesh(light(roll(thumb, .15) * (1. - sm(-.09, -.27, h.x + .35 * h.y) * sm(.30, .10, h.y))));
    c = mix(c, tc, a1 * mix(1., sm(.0, .22, -thumb.x), in_ * sm(.36, .16, h.y)));
  }
  if (a2 > 0.) {
    let one = vec3f(fd == vec3f(fold)); let pick = one / dot(one, vec3f(1));
    let hh = dot(FH, pick); let hw = dot(FW, pick); let xx = dot(x, pick); let yy = dot(y, pick) / hh;
    let ee = max(abs(xx) - (hw - hh), 0.) / hh * sign(xx); let n0 = vec2f(ee, yy); let n = n0 * min(length(n0), 1.) * .95;
    var s = flesh(light(n) - .30 * sm(.0, -.24, xx + hw - .30) - .05 * sm(-.1, -.6, e.y));
    let o = fd + one * 9.; let next = min(min(o.x, min(o.y, o.z)), f + .004);
    s = mix(s, FOLD, .80 * exp(-max(next - fold, 0.) * .5 / mix(.013, .022, m.small)));
    c = mix(c, s, a2);
  }
  return vec4f(c * cover, cover);
}
