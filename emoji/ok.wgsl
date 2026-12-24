//! name: OK hand
//! char: 👌
//! kind: free
//! zoom: 1.03
//! turn: 0.32
//! poke: squash=-.6 hop=1.2 act=8

// Two outlines of arcs that run into each other: the palm with its thumb, and the index
// finger. Middle, radius (below 0 where it is hollow), sine of half the opening; and the
// direction of its middle.
const HAND = vec2i(0, 50);
const INDEX = vec2i(50, 90);
const ARC = array<vec4f, 90>(
  vec4f(0.76646, 1.27097, 2.30966, 0.028378), vec4f(0.23043, -0.30530, 0.64473, 0.101181), vec4f(0.21416, -0.43473, 0.51428, 0.113362), vec4f(0.21939, -0.48576, 0.46299, 0.125731),
  vec4f(0.21871, -0.48392, 0.46495, 0.124630), vec4f(0.19956, -0.45619, 0.49865, 0.116326), vec4f(0.16825, -0.42797, 0.54080, 0.112266), vec4f(0.05489, -0.36479, 0.67058, 0.090739),
  vec4f(-0.01037, -0.34268, 0.73949, 0.085918), vec4f(-0.89530, -0.20471, 1.63511, 0.038971), vec4f(-0.73789, -0.21681, 1.47723, 0.044403), vec4f(0.53188, -0.20140, 0.20737, 0.301856),
  vec4f(0.54719, -0.19035, 0.18849, 0.294771), vec4f(0.27035, -0.95597, 1.00262, 0.057896), vec4f(0.11665, -1.60917, 1.67367, 0.037837), vec4f(0.06282, -1.95281, 2.02150, 0.031333),
  vec4f(0.14374, -1.08260, 1.14753, 0.049151), vec4f(0.13870, -0.18467, 0.24958, 0.220681), vec4f(0.12472, -0.15578, 0.21749, 0.188460), vec4f(0.09228, -0.12609, 0.17351, 0.233862),
  vec4f(0.10133, -0.12859, 0.18290, 0.176888), vec4f(-0.52688, -0.18324, -0.44769, 0.073229), vec4f(-0.36023, -0.19322, -0.28073, 0.133111), vec4f(-0.34671, -0.19780, -0.26645, 0.140108),
  vec4f(-0.32180, -0.21513, -0.23611, 0.134481), vec4f(-0.31434, -0.22412, -0.22443, 0.141342), vec4f(-0.31787, -0.21598, -0.23330, 0.125648), vec4f(-0.32934, -0.14374, -0.30645, 0.095975),
  vec4f(-0.32981, -0.15722, -0.29295, 0.102324), vec4f(-0.34617, -0.22416, -0.22405, 0.133299), vec4f(-0.33087, -0.19661, -0.25556, 0.134487), vec4f(-0.30902, -0.17439, -0.28672, 0.120096),
  vec4f(-0.25597, -0.14165, -0.34906, 0.083864), vec4f(-0.99455, -0.44103, 0.44788, 0.065450), vec4f(-0.84629, -0.35691, 0.27742, 0.102951), vec4f(-0.70728, -0.23440, 0.09213, 0.297537),
  vec4f(-0.70583, -0.22860, 0.08616, 0.294371), vec4f(-0.68969, -0.27234, 0.13278, 0.195981), vec4f(-0.68868, -0.27344, 0.13427, 0.225354), vec4f(-0.60516, -0.30567, 0.22379, 0.137464),
  vec4f(-0.55409, -0.31040, 0.27509, 0.143966), vec4f(-0.46322, -0.29232, 0.36774, 0.108189), vec4f(-0.42709, -0.27647, 0.40719, 0.114702), vec4f(-0.35333, -0.22119, 0.49936, 0.093738),
  vec4f(-0.31253, -0.17649, 0.55989, 0.090559), vec4f(-0.15176, 0.08080, 0.86328, 0.058873), vec4f(0.02023, 0.44545, 1.26645, 0.042510), vec4f(-3.02270, -7.74674, -7.47262, 0.007211),
  vec4f(-1.78925, -4.56728, -4.06229, 0.014628), vec4f(2.91827, 6.58801, 8.04561, 0.007386), vec4f(0.64249, 1.06668, -1.06088, 0.044543), vec4f(-0.28578, -0.21754, 0.52371, 0.089954),
  vec4f(-0.24258, -0.12713, 0.42350, 0.115597), vec4f(-0.28584, -0.32618, 0.62720, 0.078340), vec4f(-0.28748, -0.35487, 0.65594, 0.076870), vec4f(-0.29205, -0.30785, 0.60870, 0.082797),
  vec4f(-0.29044, -0.31383, 0.61489, 0.085920), vec4f(-0.33080, -0.22687, 0.51903, 0.101638), vec4f(-0.35598, -0.19293, 0.47676, 0.095964), vec4f(-0.39292, -0.15917, 0.42672, 0.107096),
  vec4f(-0.44901, -0.12662, 0.36187, 0.095268), vec4f(-0.59985, -0.07412, 0.20216, 0.168853), vec4f(-0.62843, -0.07424, 0.17357, 0.147248), vec4f(-0.67203, -0.08773, 0.12793, 0.197987),
  vec4f(-0.68347, -0.09733, 0.11299, 0.173117), vec4f(-0.69928, -0.12468, 0.08141, 0.237013), vec4f(-0.69926, -0.12421, 0.08187, 0.228155), vec4f(-0.70879, -0.10257, 0.10552, 0.178891),
  vec4f(-0.73373, -0.07708, 0.14118, 0.163329), vec4f(-0.09004, -0.40265, -0.58016, 0.040255), vec4f(-0.32545, -0.25871, -0.30423, 0.087610), vec4f(-0.29294, -0.28746, -0.34763, 0.076742),
  vec4f(-0.29587, -0.28393, -0.34304, 0.080361), vec4f(-0.32267, -0.23840, -0.29021, 0.094869), vec4f(-0.32790, -0.22371, -0.27461, 0.101654), vec4f(-0.32992, -0.20923, -0.25999, 0.107308),
  vec4f(-0.32989, -0.20891, -0.25967, 0.112022), vec4f(-0.32134, -0.18136, -0.23082, 0.125815), vec4f(-0.32395, -0.18558, -0.23579, 0.127812), vec4f(-0.43198, -0.28846, -0.38497, 0.078685),
  vec4f(-2.79778, -1.91895, -3.25821, 0.010277), vec4f(0.03862, -0.04893, 0.13916, 0.233949), vec4f(0.05379, -0.02216, 0.16993, 0.270353), vec4f(0.05193, 0.03629, 0.22842, 0.204494),
  vec4f(0.07863, -0.01987, 0.16623, 0.219036), vec4f(0.07818, -0.01950, 0.16681, 0.218303), vec4f(0.06065, -0.01512, 0.18488, 0.183271), vec4f(0.10774, -0.00928, 0.13743, 0.243268),
  vec4f(0.09122, -0.02094, 0.15765, 0.231293), vec4f(0.90419, 1.50648, -1.57264, 0.023826));
const MIDDLE = array<vec2f, 90>(
  vec2f(-0.34869, -0.93724), vec2f(-0.22450, -0.97447), vec2f(-0.01147, -0.99993), vec2f(0.22622, -0.97408), vec2f(0.46108, -0.88736), vec2f(0.65996, -0.75130),
  vec2f(0.81333, -0.58180), vec2f(0.91408, -0.40555), vec2f(0.97117, -0.23837), vec2f(0.99332, -0.11542), vec2f(0.99948, -0.03228), vec2f(0.94962, 0.31340),
  vec2f(0.60213, 0.79840), vec2f(0.28502, 0.95852), vec2f(0.19205, 0.98139), vec2f(0.12375, 0.99231), vec2f(0.04354, 0.99905), vec2f(-0.22615, 0.97409),
  vec2f(-0.59738, 0.80196), vec2f(-0.87521, 0.48374), vec2f(-0.99586, 0.09093), vec2f(0.99991, 0.01348), vec2f(0.98137, -0.19212), vec2f(0.89274, -0.45057),
  vec2f(0.73653, -0.67640), vec2f(0.52373, -0.85188), vec2f(0.27965, -0.96010), vec2f(0.06129, -0.99812), vec2f(-0.13687, -0.99059), vec2f(-0.36488, -0.93106),
  vec2f(-0.59887, -0.80084), vec2f(-0.78169, -0.62366), vec2f(-0.89199, -0.45206), vec2f(0.90018, 0.43551), vec2f(0.81432, 0.58041), vec2f(0.51954, 0.85444),
  vec2f(-0.05457, 0.99851), vec2f(-0.52324, 0.85219), vec2f(-0.82782, 0.56099), vec2f(-0.97358, 0.22835), vec2f(-0.99865, -0.05197), vec2f(-0.95389, -0.30016),
  vec2f(-0.86371, -0.50399), vec2f(-0.74046, -0.67211), vec2f(-0.60454, -0.79657), vec2f(-0.47907, -0.87777), vec2f(-0.38773, -0.92177), vec2f(0.35495, 0.93489),
  vec2f(0.37528, 0.92691), vec2f(-0.38198, -0.92417), vec2f(-0.54913, -0.83574), vec2f(0.51053, 0.85986), vec2f(0.32392, 0.94608), vec2f(0.13518, 0.99082),
  vec2f(-0.01977, 0.99980), vec2f(-0.17864, 0.98391), vec2f(-0.34151, 0.93988), vec2f(-0.51101, 0.85957), vec2f(-0.67006, 0.74231), vec2f(-0.80620, 0.59164),
  vec2f(-0.90881, 0.41721), vec2f(-0.98637, 0.16455), vec2f(-0.98845, -0.15157), vec2f(-0.87795, -0.47876), vec2f(-0.64288, -0.76596), vec2f(-0.28113, -0.95967),
  vec2f(0.18345, -0.98303), vec2f(0.56013, -0.82841), vec2f(0.80665, -0.59103), vec2f(-0.87346, 0.48690), vec2f(-0.80417, 0.59440), vec2f(-0.69594, 0.71810),
  vec2f(-0.57489, 0.81823), vec2f(-0.42323, 0.90602), vec2f(-0.23787, 0.97130), vec2f(-0.03082, 0.99952), vec2f(0.18783, 0.98220), vec2f(0.41447, 0.91006),
  vec2f(0.63009, 0.77652), vec2f(0.77619, 0.63050), vec2f(0.82918, 0.55898), vec2f(-0.68294, -0.73047), vec2f(-0.23953, -0.97089), vec2f(0.23559, -0.97185),
  vec2f(0.61674, -0.78717), vec2f(0.89369, -0.44869), vec2f(0.99815, -0.06087), vec2f(0.93264, 0.36081), vec2f(0.66127, 0.75014), vec2f(-0.49074, -0.87131));

fn pose() -> mat3x3f { return rx(.55 * clamp(m.act, -.5, .8)) * rz(.05 * clamp(m.act, -.5, .8) + .02 * m.warm * sin(m.time * 1.7)); }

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

// A finger: distance, way out of its middle line, and how far along it.
fn straight(p: vec2f, a: f32, len: f32, r: f32) -> vec4f {
  let u = vec2f(sin(a), cos(a)); let t = clamp(dot(p, u), -.28, len); let v = p - u * t; let l = length(v);
  let s = t / len; let low = min(t, 0.);
  return vec4f(l - r * (1. - .06 * s + .05 * sm(.5, .95, s) - 5. * low * low), v / max(l, 1e-4), s);
}
// Thumb and index finger bend at their roots when the ring opens.
fn about(p: vec2f, c: vec2f, a: f32) -> vec2f { return turn2(p - c, a * sm(.15, -.45, p.x)) + c; }

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let gape = .30 * clamp(m.act / .36, -.02, 1.1);
  let p = under(q, .0); let palm = line(about(p, vec2f(-.05, -.55), -gape), HAND);
  let finger = line(about(under(q, .10), vec2f(.0, .0), gape), INDEX);
  // Middle, ring and little finger, each one behind the last.
  var fan: array<vec4f, 3>;
  let root = array<vec2f, 3>(vec2f(.165, .0), vec2f(.40, .0), vec2f(.605, -.11));
  let size = array<vec3f, 3>(vec3f(-.10, .80, .135), vec3f(.14, .74, .130), vec3f(.40, .56, .113));
  var near = 9.; var way = vec2f(0); var sum = 0.;
  for (var i = 0; i < 3; i++) {
    let a = size[i].x + m.warm * .05 * sin(m.time * 3.6 - f32(i) * .9) + m.act * .25 * f32(i - 1);
    let one = straight(p - root[i], a, size[i].y, size[i].z); fan[i] = one;
    let e = exp(-one.x / .02); sum += e; way += e * one.yz; near = min(near, one.x);
  }
  way /= max(sum, 1e-9);
  let k = sat(.5 + .5 * (near - palm.x) / .20); let d = smin(palm.x, near, .08);
  let n0 = mix(way, palm.yz, k);
  // The ball of the thumb stands out of the palm, and ends in a soft crease.
  let ball = length(p - vec2f(-.45, -.50)) - .55;
  let foot = -.10 * sm(-.35, -1., p.y) - .09 * (1. - m.small) * exp(-max(ball, 0.) / .14 + min(ball, 0.) / .08) * sm(-.05, -.25, p.y) * sm(-.85, -.50, p.y);
  var c = flesh(foot + light(roll(vec3f(d, n0 / max(length(n0), .35)), mix(.13, mix(.30, .135, max(sm(-.45, -.1, p.y), sm(.0, -.35, p.x))), k))));
  var cover = sat(.5 - d / px);
  for (var i = 2; i >= 0; i--) {
    let o = fan[i]; let w = sm(-.05, .22, o.w);
    c = mix(c, FOLD, .78 * exp(-abs(o.x) / .022) * w);
    c = mix(c, flesh(light(roll(o.xyz, .13))), sat(.5 - o.x / px) * w);
  }
  // The index finger comes towards us out of the palm.
  // At its tip it lies on the thumb, at its root it runs into the palm.
  let kb = select(sat(.5 + .5 * (finger.x - palm.x) / .20), 0., p.x < -.35); let db = select(smin(palm.x, finger.x, .002 + .055 * sm(-.35, -.18, p.x)), finger.x, p.x < -.35);
  let n = mix(finger.yz, palm.yz, kb); let w = sm(.24, .06, p.x + 1.3 * sat(-p.y));
  c = mix(c, FOLD, .80 * exp(-abs(finger.x) / .020) * w * sm(-.6, .5, max(finger.z, -p.x * 2.)));
  let t = flesh(foot + light(roll(vec3f(db, n / max(length(n), .35)), .13)));
  let a1 = sat(.5 - db / px);
  c = mix(c, t, a1 * max(1. - kb, sm(.0, -.05, finger.x)) * w);
  cover = max(cover, a1);
  return vec4f(c * cover, cover);
}
