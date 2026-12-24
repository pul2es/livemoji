//! name: Waving hand
//! char: 👋
//! kind: free
//! zoom: 1.05
//! turn: 0.32
//! poke: squash=.5 hop=1.2 flip=1.5

// The palm with its thumb, an outline of arcs that run into each other. Middle, radius
// (below 0 where it is hollow), sine of half the opening; and the direction of its middle.
// The hand stands upright here, `pose` tilts it.
const PALM = vec2i(0, 48);
const ARC = array<vec4f, 48>(
  vec4f(0.00159, -0.32577, 0.47669, 0.093296), vec4f(-0.00633, -0.29910, 0.50452, 0.088191), vec4f(-0.02795, -0.25603, 0.55270, 0.090782), vec4f(-0.05629, -0.21851, 0.59973, 0.083716),
  vec4f(-0.12989, -0.14910, 0.70090, 0.071309), vec4f(-3.25382, 2.05016, 4.52132, 0.011082), vec4f(2.80674, -2.01865, -2.77837, 0.017048), vec4f(1.06766, -0.76303, -0.63339, 0.074583),
  vec4f(0.99213, -0.68911, -0.52770, 0.085108), vec4f(0.99976, -0.69966, -0.54072, 0.083073), vec4f(1.17141, -1.04666, -0.92786, 0.047723), vec4f(0.68581, 0.22831, 0.43646, 0.101049),
  vec4f(0.78400, 0.07388, 0.25346, 0.124642), vec4f(0.89527, -0.03071, 0.10074, 0.301356), vec4f(0.88966, -0.02991, 0.10641, 0.254527), vec4f(0.90857, -0.02252, 0.08611, 0.309310),
  vec4f(0.90374, -0.03008, 0.09508, 0.350828), vec4f(0.99407, -0.63810, 0.70978, 0.050122), vec4f(1.00140, -0.66708, 0.73967, 0.051079), vec4f(0.87694, -0.32609, 0.37667, 0.099932),
  vec4f(1.01511, -0.55137, 0.64096, 0.060063), vec4f(0.48385, 0.11869, -0.21417, 0.177231), vec4f(0.51308, 0.02869, -0.11954, 0.181626), vec4f(0.51258, 0.01908, -0.10992, 0.196931),
  vec4f(0.52090, 0.03639, -0.12912, 0.200407), vec4f(0.56776, 0.07746, -0.19143, 0.136681), vec4f(0.69992, 0.14054, -0.33787, 0.082164), vec4f(0.29757, 0.02449, 0.08088, 0.325630),
  vec4f(0.29230, 0.01721, 0.08986, 0.395102), vec4f(0.70676, -2.18861, 2.33429, 0.016555), vec4f(0.75569, -2.40859, 2.55964, 0.020134), vec4f(-1.52554, 6.19763, -6.34379, 0.008125),
  vec4f(-1.75239, 7.11329, -7.28714, 0.008489), vec4f(0.34581, -2.01726, 2.08140, 0.029710), vec4f(-0.06889, -0.60338, 0.60796, 0.053184), vec4f(-0.25710, -0.14773, 0.11497, 0.271094),
  vec4f(-0.23028, -0.16729, 0.14816, 0.257878), vec4f(2.36382, -0.44950, 2.75757, 0.014339), vec4f(3.93472, -0.57495, 4.33347, 0.009832), vec4f(0.20567, -0.35086, 0.59769, 0.071107),
  vec4f(0.15457, -0.35507, 0.54642, 0.080365), vec4f(0.16836, -0.35165, 0.56063, 0.078340), vec4f(0.08130, -0.38847, 0.46610, 0.084161), vec4f(-0.02754, -0.45801, 0.33694, 0.116050),
  vec4f(-0.02069, -0.45094, 0.34679, 0.119671), vec4f(-0.00611, -0.42604, 0.37564, 0.110595), vec4f(-0.00334, -0.41734, 0.38477, 0.111422), vec4f(0.00314, -0.34098, 0.46141, 0.093092));
const MIDDLE = array<vec2f, 48>(
  vec2f(0.19392, -0.98102), vec2f(0.36804, -0.92981), vec2f(0.52789, -0.84931), vec2f(0.66749, -0.74462), vec2f(0.77456, -0.63250), vec2f(0.82402, -0.56656),
  vec2f(-0.82062, 0.57147), vec2f(-0.76485, 0.64421), vec2f(-0.65255, 0.75775), vec2f(-0.51633, 0.85639), vec2f(-0.40012, 0.91646), vec2f(0.44854, -0.89376),
  vec2f(0.63755, -0.77041), vec2f(0.90114, -0.43352), vec2f(0.99339, 0.11482), vec2f(0.77321, 0.63415), vec2f(0.20941, 0.97783), vec2f(-0.19634, 0.98053),
  vec2f(-0.29444, 0.95567), vec2f(-0.43503, 0.90041), vec2f(-0.57309, 0.81949), vec2f(0.47257, -0.88130), vec2f(0.13101, -0.99138), vec2f(-0.24690, -0.96904),
  vec2f(-0.60477, -0.79640), vec2f(-0.83513, -0.55006), vec2f(-0.93481, -0.35514), vec2f(0.81822, 0.57491), vec2f(0.21867, 0.97580), vec2f(-0.20091, 0.97961),
  vec2f(-0.23671, 0.97158), vec2f(0.24836, -0.96867), vec2f(0.23223, -0.97266), vec2f(-0.25282, 0.96751), vec2f(-0.33209, 0.94325), vec2f(-0.61805, 0.78614),
  vec2f(-0.93262, 0.36086), vec2f(-0.99558, 0.09389), vec2f(-0.99756, 0.06980), vec2f(-0.99994, -0.01115), vec2f(-0.98678, -0.16205), vec2f(-0.94872, -0.31612),
  vec2f(-0.88499, -0.46561), vec2f(-0.77449, -0.63259), vec2f(-0.60489, -0.79631), vec2f(-0.40671, -0.91356), vec2f(-0.19512, -0.98078), vec2f(0.00850, -0.99996));

const TILT = .70;
// A gentle wave while touched, a hearty one after a click; both from the heel of the hand.
fn swing(late: f32) -> f32 {
  let f = sat(m.flip); let b = f * TAU * 3. - late * sm(.0, .1, f);
  return .075 * m.warm * sin(m.time * 5.2 - late) - (.24 * sin(b) + .08 * (1. - cos(b))) * (1. - f) * (1. - f * f);
}
fn pose() -> mat3x3f { return rz(TILT + swing(0.)); }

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

// Four fingers at once, index to little: roots, angles, lengths to the middle of the tip, radii.
const RX = vec4f(.292, .070, -.147, -.342); const RY = vec4f(-.02, .0, -.03, -.12);
const FA = vec4f(.06, -.015, -.09, -.185); const FL = vec4f(.67, .76, .70, .54); const FR = vec4f(.104, .107, .102, .092);

const PIVOT = vec2f(.0, -.62);
const AT = vec2f(.27, -.70);
const SIZE = 1.11;
// Two arcs that bulge towards `out`.
fn arcs(p: vec2f, out: vec2f) -> f32 {
  let v = vec2f(dot(p, out) + .80, p.x * out.y - p.y * out.x); let r = length(v);
  return max(abs(abs(r - .80) - .065 * (1. - m.small)) - mix(.0235, .05, m.small), max(abs(v.y) - .215 * r, -v.x));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let g = under(q - AT - vec2f(.45 * swing(0.), 0.), .0) / SIZE + PIVOT; let palm = line(g, PALM);
  let a = FA - (swing(1.2) - swing(0.)) * .35;
  let s = sin(a); let c0 = cos(a); let x = g.x - RX; let y = g.y - RY;
  let t = clamp(x * s + y * c0, vec4f(-.28), FL); let vx = x - s * t; let vy = y - c0 * t;
  let l = sqrt(vx * vx + vy * vy); let u = t / FL;
  let f = l - FR * (1.0 - .07 * m.small - .06 * u - 5. * min(t, vec4f(0)) * min(t, vec4f(0)) + .05 * smoothstep(vec4f(.5), vec4f(.95), u));
  // They join in narrow webs: the nearest ones share the pixel.
  let e = exp(-(f - min(min(f.x, f.y), min(f.z, f.w))) / .010); let sum = dot(e, vec4f(1));
  let two = min(min(f.x, f.y), min(f.z, f.w)) - .010 * log(sum);
  let w = e / sum / max(l, vec4f(1e-4));
  let k = sat(.5 + .5 * (two - palm.x) / .16);
  let d = smin(palm.x, two, .09);
  let way = mix(vec2f(dot(vx, w), dot(vy, w)), palm.yz, k);
  let base = vec3f(d, way / max(length(way), .35));

  var c = vec3f(0); var cover = sat(.5 - d * SIZE / px);
  // The ball of the thumb stands out of the hollow of the palm, and ends in a soft crease.
  let ball = length(g - vec2f(.56, -.42)) - .46;
  let fold = exp(-max(ball, 0.) / .13 + min(ball, 0.) / .045) * sm(.06, -.14, g.y) * sm(-.72, -.30, g.y);
  let up = length(g - vec2f(-.10, .22)) - .43; let side = g.x + .06;
  let heart = exp(-max(up, 0.) / .05 + min(up, 0.) / .035) * sm(.0, -.05, g.y) * sm(.27, .08, abs(side));
  let lum = light(roll(base, mix(.103, mix(.30, .125, max(sm(.42, .72, g.x), sm(-.55, -.15, g.y))), k))) - (.14 * fold + .07 * heart) * (1. - m.small) - .10 * sm(-.35, -1., q.y);
  c = flesh(lum);
  // Two arcs on each side of it flash in time with it, one side after the other.
  let now = swing(0.); let live = max(m.warm * .7, sm(0., .06, m.flip) * sm(1., .75, m.flip));
  let flash = 1. - live * .85 * vec2f(sm(-.05, .05, now), sm(.05, -.05, now));
  let push = live * .03;
  let e1 = sat(.5 - arcs(q - vec2f(.41 + push, .75 + push), vec2f(.80, .60)) / px); let e2 = sat(.5 - arcs(q + vec2f(.735 + push, .665 + push), vec2f(-.68, -.733)) / px);
  let grey = max(e1 * flash.x, e2 * flash.y) * (1. - cover);
  c = mix(c, hex(0x6A6E72u), grey / max(grey + cover, 1e-4)); cover += grey;
  return vec4f(c * cover, cover);
}
