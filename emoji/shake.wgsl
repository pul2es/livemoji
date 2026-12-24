//! name: Handshake
//! char: 🤝
//! kind: free
//! zoom: 1.04
//! turn: 0.30
//! poke: flip=1.3

// Outlines of arcs that run into each other: the front hand without its fingers, and the
// other one with its thumb. Middle, radius (below 0 where it is hollow), sine of half the
// opening; and the direction of its middle.
const FRONT = vec2i(0, 44);
const BACK = vec2i(44, 102);
const ARC = array<vec4f, 102>(
  vec4f(-0.64742, 0.36242, 0.32792, 0.12699), vec4f(-0.39802, 0.29965, 0.58510, 0.07157), vec4f(-0.43162, 0.30313, 0.55132, 0.07389), vec4f(-0.74929, 0.28896, 0.23333, 0.17243),
  vec4f(-0.77628, 0.27783, 0.20414, 0.16224), vec4f(-0.74689, 0.30346, 0.24314, 0.13675), vec4f(-0.69081, 0.38917, 0.34556, 0.11144), vec4f(-1.10583, -0.72690, -0.84518, 0.04580),
  vec4f(-0.95304, -0.40869, -0.49219, 0.08768), vec4f(-0.97427, -0.43823, -0.52856, 0.08169), vec4f(-1.15962, -0.62305, -0.79031, 0.05714), vec4f(0.08382, 0.36138, 0.79564, 0.05676),
  vec4f(-0.02566, 0.25238, 0.64115, 0.05664), vec4f(-1.58192, -1.69505, -1.85172, 0.01964), vec4f(-2.57561, -2.84300, -3.37002, 0.01057), vec4f(-0.04406, -0.04045, 0.40663, 0.08728),
  vec4f(-0.07524, -0.09021, 0.34790, 0.12252), vec4f(-0.13422, -0.27169, 0.15708, 0.26373), vec4f(-0.13647, -0.26157, 0.16745, 0.28993), vec4f(-0.62243, 0.20301, 0.83975, 0.06030),
  vec4f(-0.97565, 0.46723, 1.28086, 0.04170), vec4f(-1.92175, 1.05885, 2.39671, 0.02230), vec4f(-1.13510, 0.61446, 1.49322, 0.03459), vec4f(0.00578, 0.07033, 0.22922, 0.21998),
  vec4f(0.05840, 0.07026, 0.17660, 0.18934), vec4f(-0.03805, 0.03178, 0.28044, 0.12054), vec4f(-0.10757, -0.01797, 0.36593, 0.09664), vec4f(-0.50155, -0.43581, 0.94022, 0.03776),
  vec4f(-1.08150, -1.15227, 1.86199, 0.01694), vec4f(7.26615, 9.91441, -12.00000, 0.00263), vec4f(-2.59997, -3.02738, 4.27361, 0.00715), vec4f(-0.36498, -0.00522, 0.51480, 0.05926),
  vec4f(-0.31018, 0.09090, 0.40416, 0.09187), vec4f(-0.27427, 0.19431, 0.29469, 0.12553), vec4f(-0.28419, 0.07431, 0.41510, 0.12045), vec4f(-0.46771, 1.21871, -0.74392, 0.06755),
  vec4f(-0.46120, 0.94529, -0.47043, 0.09150), vec4f(-0.42982, 1.14043, -0.66807, 0.06457), vec4f(-0.39548, 1.25608, -0.78871, 0.04769), vec4f(-0.19047, 1.76333, -1.33582, 0.02818),
  vec4f(-3.02078, -4.24155, 5.30264, 0.00551), vec4f(-0.84829, 0.50257, 0.08475, 0.32598), vec4f(-0.85088, 0.51340, 0.07362, 0.31625), vec4f(-0.71072, 0.39711, 0.25575, 0.09552),
  vec4f(0.84858, 0.50302, 0.08425, 0.32764), vec4f(-2.54113, 7.79846, -7.96022, 0.00367), vec4f(0.37649, 1.39651, -0.92478, 0.04024), vec4f(0.42989, 1.24890, -0.76780, 0.04844),
  vec4f(0.46435, 1.11405, -0.62862, 0.05636), vec4f(0.50954, 0.78730, -0.29877, 0.11795), vec4f(0.50863, 0.77811, -0.28953, 0.11749), vec4f(0.66239, 1.22045, -0.75783, 0.04515),
  vec4f(1.23201, 2.47941, -2.13966, 0.02065), vec4f(-0.29607, -0.55739, 1.25992, 0.03506), vec4f(-0.15183, -0.21246, 0.88605, 0.05012), vec4f(-0.07923, 0.02578, 0.63700, 0.06963),
  vec4f(-0.05738, 0.16435, 0.49672, 0.07081), vec4f(-0.05522, 0.31116, 0.34988, 0.10027), vec4f(-0.05909, 0.33171, 0.32898, 0.10482), vec4f(-0.09255, 0.41167, 0.24230, 0.14166),
  vec4f(-0.08039, 0.39665, 0.26162, 0.12899), vec4f(0.59859, -0.10006, 1.10290, 0.03084), vec4f(5.20604, -3.05258, 6.57518, 0.00496), vec4f(-3.59542, 2.46520, -3.81287, 0.00855),
  vec4f(0.70685, -0.33555, 1.32073, 0.02244), vec4f(-0.28108, 0.24621, 0.17423, 0.16772), vec4f(-0.30511, 0.25096, 0.14973, 0.15925), vec4f(-0.37361, 0.24238, 0.08070, 0.28673),
  vec4f(-0.37681, 0.23964, 0.07649, 0.26680), vec4f(-0.36791, 0.26611, 0.10442, 0.19875), vec4f(-0.36832, 0.27145, 0.10976, 0.21831), vec4f(-0.41311, 0.35041, 0.20055, 0.12153),
  vec4f(-0.48016, 0.42100, 0.29790, 0.10141), vec4f(1.05892, -0.65006, -1.57718, 0.01925), vec4f(0.16841, 0.02197, -0.46155, 0.06249), vec4f(-0.07481, 0.25855, -0.12225, 0.23006),
  vec4f(-0.08179, 0.27859, -0.10103, 0.20285), vec4f(-0.08169, 0.27996, -0.09965, 0.20553), vec4f(-0.08780, 0.26843, -0.11271, 0.22559), vec4f(-0.22849, 0.16625, -0.28659, 0.09069),
  vec4f(-0.40424, 0.08211, -0.48144, 0.07712), vec4f(1.50036, 0.65485, 1.50741, 0.02470), vec4f(0.93330, 0.45329, 0.90560, 0.06184), vec4f(0.97805, 0.47576, 0.95567, 0.05861),
  vec4f(0.78811, 0.35063, 0.72822, 0.08349), vec4f(0.53909, 0.11876, 0.38796, 0.15536), vec4f(0.52560, 0.09460, 0.36028, 0.13900), vec4f(0.48149, -0.09363, 0.16695, 0.28990),
  vec4f(0.47958, -0.08853, 0.17240, 0.26510), vec4f(-0.22287, 0.47500, 1.07296, 0.04413), vec4f(10.66930, -6.75431, -12.00000, 0.00339), vec4f(1.21213, -0.38535, -0.59817, 0.06793),
  vec4f(1.19525, -0.37036, -0.57560, 0.06706), vec4f(1.77879, -1.04920, -1.47078, 0.02630), vec4f(-0.03746, 1.30338, 1.50133, 0.02033), vec4f(0.82924, 0.27045, 0.15295, 0.19574),
  vec4f(0.81218, 0.27930, 0.17217, 0.23287), vec4f(0.31388, 0.28359, 0.67049, 0.06137), vec4f(0.32558, 0.28493, 0.65871, 0.06358), vec4f(0.65270, 0.36549, 0.32181, 0.12931),
  vec4f(0.71037, 0.39705, 0.25608, 0.09543), vec4f(0.85110, 0.51366, 0.07332, 0.31751));
const MIDDLE = array<vec2f, 102>(
  vec2f(-0.93090, 0.36527), vec2f(-0.98473, 0.17407), vec2f(-0.99957, 0.02938), vec2f(-0.97636, -0.21615),
  vec2f(-0.85036, -0.52620), vec2f(-0.65677, -0.75409), vec2f(-0.45082, -0.89262), vec2f(0.39110, 0.92035),
  vec2f(0.51022, 0.86004), vec2f(0.64805, 0.76160), vec2f(0.74728, 0.66451), vec2f(-0.74754, -0.66422),
  vec2f(-0.66753, -0.74458), vec2f(0.63951, 0.76879), vec2f(0.66244, 0.74912), vec2f(-0.60299, -0.79775),
  vec2f(-0.42325, -0.90601), vec2f(-0.04729, -0.99888), vec2f(0.49143, -0.87092), vec2f(0.76317, -0.64619),
  vec2f(0.82503, -0.56509), vec2f(0.85949, -0.51116), vec2f(0.88717, -0.46145), vec2f(0.97519, -0.22139),
  vec2f(0.98219, 0.18792), vec2f(0.87741, 0.47974), vec2f(0.75314, 0.65787), vec2f(0.65807, 0.75296),
  vec2f(0.61590, 0.78782), vec2f(-0.60425, -0.79679), vec2f(0.60033, 0.79975), vec2f(0.54591, 0.83784),
  vec2f(0.41340, 0.91055), vec2f(0.20682, 0.97838), vec2f(-0.03826, 0.99927), vec2f(0.09129, -0.99582),
  vec2f(-0.06776, -0.99770), vec2f(-0.22218, -0.97501), vec2f(-0.33006, -0.94396), vec2f(-0.40069, -0.91621),
  vec2f(0.42136, 0.90689), vec2f(0.09723, 0.99526), vec2f(-0.52816, 0.84914), vec2f(-0.82707, 0.56210),
  vec2f(-0.10098, 0.99489), vec2f(0.41804, -0.90843), vec2f(0.37775, -0.92591), vec2f(0.29424, -0.95573),
  vec2f(0.19260, -0.98128), vec2f(0.01919, -0.99982), vec2f(-0.21510, -0.97659), vec2f(-0.37066, -0.92877),
  vec2f(-0.43095, -0.90238), vec2f(0.41790, 0.90849), vec2f(0.33907, 0.94076), vec2f(0.22418, 0.97455),
  vec2f(0.08544, 0.99634), vec2f(-0.08566, 0.99632), vec2f(-0.28712, 0.95789), vec2f(-0.51273, 0.85855),
  vec2f(-0.72419, 0.68960), vec2f(-0.82492, 0.56525), vec2f(-0.84462, 0.53536), vec2f(0.84270, -0.53839),
  vec2f(-0.85009, 0.52663), vec2f(-0.93459, 0.35572), vec2f(-0.99938, 0.03523), vec2f(-0.91491, -0.40365),
  vec2f(-0.56001, -0.82849), vec2f(-0.12392, -0.99229), vec2f(0.29162, -0.95653), vec2f(0.59545, -0.80339),
  vec2f(0.75865, -0.65150), vec2f(-0.80966, 0.58690), vec2f(-0.75901, 0.65108), vec2f(-0.53720, 0.84345),
  vec2f(-0.13034, 0.99147), vec2f(0.27689, 0.96090), vec2f(0.65570, 0.75502), vec2f(0.85908, 0.51184),
  vec2f(0.93258, 0.36097), vec2f(-0.95023, -0.31154), vec2f(-0.91974, -0.39253), vec2f(-0.86588, -0.50026),
  vec2f(-0.78622, -0.61795), vec2f(-0.61712, -0.78687), vec2f(-0.36127, -0.93246), vec2f(0.06390, -0.99796),
  vec2f(0.58621, -0.81016), vec2f(0.80687, -0.59073), vec2f(-0.83139, 0.55568), vec2f(-0.79089, 0.61196),
  vec2f(-0.70126, 0.71291), vec2f(-0.63170, 0.77521), vec2f(0.62707, -0.77897), vec2f(0.78029, -0.62542),
  vec2f(0.97047, -0.24123), vec2f(0.99861, 0.05278), vec2f(0.98423, 0.17690), vec2f(0.93192, 0.36266),
  vec2f(0.82738, 0.56164), vec2f(0.52758, 0.84950));

fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 3.4 + .8)); }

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

// How high the clasped hands are: two hearty shakes, or a calm up and down.
fn lift() -> f32 {
  let t = m.flip; let calm = sm(.8, 1., t);
  return .20 * sin(t * 12.566) * sm(.0, .10, t) * mix(1., .35, t) * sm(1., .85, t) + .045 * m.warm * calm * sin(m.time * 3.4);
}

// The fingers of the front hand, fore to little: roots, lengths to the middle of the end, radii.
const U = vec2f(.866, -.5);
const RX = vec4f(.085, -.020, -.125, -.215); const RY = vec4f(.185, .000, -.180, -.335);
const FL = vec4f(.640, .690, .655, .520); const FR = vec4f(.112, .108, .103, .090);
// The tips of the other hand, which come up from below.
const TX = vec4f(-.470, -.318, -.150, .010); const TY = vec4f(-.212, -.360, -.474, -.553);
const TR = vec4f(.101, .104, .099, .088);

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x, at.y + .01 - lift() * (1. - .55 * at.x * at.x));
  let b = under(q, .13 * sm(.35, -.1, q.x)); let back = line(b, BACK);
  let g = under(q, .06); let palm = line(g, FRONT);
  // The fingers of the front hand.
  let x = g.x - RX; let y = g.y - RY; let along = x * U.x + y * U.y;
  let t = clamp(along, vec4f(-.2, -.2, -.1, .0), FL); let vx = x - U.x * t; let vy = y - U.y * t;
  let l = sqrt(vx * vx + vy * vy); let f = l - FR;
  let near = min(min(f.x, f.y), min(f.z, f.w));
  let one = vec4f(f == vec4f(near)); let pick = one / dot(one, vec4f(1));
  let o = f + one * 9.; let gap = min(min(o.x, o.y), min(o.z, o.w)) - near;
  let v = vec2f(dot(vx, pick), dot(vy, pick)) / max(dot(l, pick), 1e-4); let s = dot(along, pick);
  let free_ = sm(.02, .30, s);
  let d = smin(palm.x, near, .06);
  // The other hand's tips.
  let e = under(q, .20); let w = vec2f(.34, .94); let tx = e.x - TX; let ty = e.y - TY;
  let tt = clamp(tx * w.x + ty * w.y, vec4f(-.014, -.010, -.006, .0), vec4f(.034, .042, .044, .042)); let ex = tx - w.x * tt; let ey = ty - w.y * tt;
  let tl = sqrt(ex * ex + ey * ey); let tf = tl - TR; let tips = min(min(tf.x, tf.y), min(tf.z, tf.w));

  let a0 = sat(.5 - back.x / px); let a1 = sat(.5 - d / px); let a2 = sat(.5 - tips / px);
  let cover = max(max(a0, a1), a2);
  if (cover <= 0.) { return vec4f(0); }
  // The thumb lies on the front hand, whose fingers lie on the other arm: from one to the
  // other the edge in front changes smoothly.
  let over = sm(-.09, .07, g.x); let h = mix(back.x, -d, over);

  let foot = .10 * sm(.0, -.70, q.y);
  var cb = flesh(light(roll(back, mix(.105, .20, sm(-.2, .3, b.x)) - .04 * sm(.60, .78, b.x))) - over * (.05 + .22 * exp(-max(d, 0.) / .10)) - foot);
  var cf = vec3f(0);
  if (d < .02) {
    let r0 = roll(palm, mix(.22, .16, sm(-.60, -.78, g.x))) * (1. - sm(-.05, .12, s)) * (1. - over * sm(.05, .25, g.y)); let r1 = roll(vec3f(near, v), .105) * free_;
    let n = r0 + r1;
    cf = flesh(light(n / max(1., length(n) / .97)) - foot - .20 * exp(-max(h, 0.) / .07) * (1. - over));
    cf = mix(cf, FOLD, mix(.82, .66, m.small) * exp(-gap * .5 / mix(.012, .022, m.small)) * free_);
  }
  // Where one lies on the other.
  cb = mix(cb, FOLD, .78 * exp(-max(-h, 0.) / mix(.024, .036, m.small)) * over);
  cf = mix(cf, FOLD, .75 * exp(-max(h, 0.) / mix(.024, .044, m.small)) * (1. - over));
  var c = mix(cf, cb, sat(.5 - h / px));
  c = mix(c, FOLD, .75 * exp(-max(tips, 0.) / .022));
  if (a2 > 0.) {
    let on = vec4f(tf == vec4f(tips)); let pk = on / dot(on, vec4f(1)); let oo = tf + on * 9.; let gp = min(min(oo.x, oo.y), min(oo.z, oo.w)) - tips;
    let n = vec2f(dot(ex, pk), dot(ey, pk)) / dot(TR, pk);
    var hc = flesh(light(n * min(length(n), 1.) * .95) - foot);
    hc = mix(hc, FOLD, .82 * exp(-max(gp, 0.) * .5 / mix(.013, .022, m.small)));
    c = mix(c, hc, a2);
  }
  return vec4f(c * cover, cover);
}
