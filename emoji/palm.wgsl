//! name: Raised hand
//! char: ✋
//! kind: free
//! zoom: 1.05
//! turn: 0.32
//! poke: flip=1.2

// The palm with its wrist and thumb, an outline of arcs that run into each other. Middle,
// radius (below 0 where it is hollow), sine of half the opening; and the direction of its
// middle.
const PALM = vec2i(0, 66);
const ARC = array<vec4f, 66>(
  vec4f(-0.15948, -0.80884, 0.14281, 0.23276), vec4f(0.03930, -0.07015, 0.90778, 0.03763), vec4f(0.09824, 0.24033, 1.22381, 0.02884), vec4f(0.01438, -0.40153, 0.57649, 0.06113),
  vec4f(0.01430, -0.41212, 0.56590, 0.06217), vec4f(-0.06740, 0.28396, 1.26675, 0.02782), vec4f(-0.02113, 0.01835, 0.99714, 0.03495), vec4f(0.19166, -0.84226, 0.11062, 0.30067),
  vec4f(0.20897, -0.85736, 0.08765, 0.23960), vec4f(0.08316, -0.82741, 0.21698, 0.09920), vec4f(-0.13692, -0.81971, 0.43718, 0.05153), vec4f(0.56423, -0.77187, -0.26559, 0.08463),
  vec4f(0.54599, -0.77001, -0.24725, 0.13474), vec4f(0.69515, -0.82815, -0.40734, 0.08226), vec4f(0.75270, -0.86236, -0.47430, 0.08066), vec4f(1.60515, -1.57724, -1.58683, 0.02418),
  vec4f(7.74180, -7.25088, -9.94438, 0.00409), vec4f(-0.92928, 0.89863, 1.95530, 0.02081), vec4f(-1.39505, 1.30123, 2.57095, 0.01656), vec4f(1.76005, -1.24834, -1.48552, 0.02866),
  vec4f(1.79851, -1.28324, -1.53746, 0.02588), vec4f(-0.39732, 0.92724, 1.57828, 0.02521), vec4f(-0.14714, 0.69958, 1.24003, 0.03007), vec4f(-4.48229, 4.19203, 6.80696, 0.00548),
  vec4f(0.14998, 0.54322, 0.91020, 0.03382), vec4f(0.76332, 0.12402, 0.16730, 0.18106), vec4f(0.77363, 0.12155, 0.15669, 0.17419), vec4f(0.83991, 0.12919, 0.08997, 0.29441),
  vec4f(0.84327, 0.13209, 0.08554, 0.27229), vec4f(0.83551, 0.10761, 0.11122, 0.21267), vec4f(0.83585, 0.10480, 0.11405, 0.22586), vec4f(0.94582, -0.06400, 0.31551, 0.08351),
  vec4f(1.14075, -0.27549, 0.60313, 0.05276), vec4f(-1.64810, 2.17333, -3.10826, 0.01025), vec4f(0.17475, 0.50531, -0.63742, 0.04631), vec4f(0.45322, 0.19854, -0.22311, 0.13129),
  vec4f(0.46512, 0.17531, -0.19701, 0.10930), vec4f(0.49915, 0.04460, -0.06194, 0.33015), vec4f(0.49988, 0.04623, -0.06372, 0.33861), vec4f(0.77607, 0.18365, -0.37221, 0.06149),
  vec4f(1.43494, 0.41570, -1.07075, 0.02536), vec4f(0.24757, 0.06409, 0.16758, 0.16002), vec4f(0.27279, 0.08169, 0.13683, 0.19120), vec4f(0.22116, 0.00231, 0.23153, 0.11437),
  vec4f(0.17878, -0.11471, 0.35598, 0.15506), vec4f(0.14728, -0.98667, 1.22852, 0.04543), vec4f(0.15810, -1.18389, 1.42603, 0.04619), vec4f(0.11811, -0.91419, 1.15338, 0.05708),
  vec4f(0.03028, -0.58594, 0.81359, 0.06992), vec4f(-0.17584, -0.10029, 0.28601, 0.19553), vec4f(-0.18100, -0.09523, 0.27878, 0.18035), vec4f(0.04715, -0.19524, 0.52788, 0.09638),
  vec4f(0.11165, -0.20967, 0.59398, 0.07191), vec4f(0.40539, -0.23208, 0.88857, 0.04814), vec4f(0.47987, -0.23058, 0.96307, 0.04458), vec4f(0.11647, -0.27048, 0.59748, 0.07174),
  vec4f(0.08447, -0.27875, 0.56443, 0.07203), vec4f(0.17250, -0.24183, 0.65989, 0.06165), vec4f(0.30806, -0.16412, 0.81614, 0.04417), vec4f(9.48610, 6.22668, 12.00000, 0.00301),
  vec4f(-0.98235, -1.15661, -0.81020, 0.03154), vec4f(-0.37883, -0.78607, -0.10201, 0.24311), vec4f(-0.39279, -0.78690, -0.11600, 0.16249), vec4f(-0.16534, -0.84910, 0.11980, 0.15746),
  vec4f(-0.20574, -0.85109, 0.07935, 0.21469), vec4f(-0.19016, -0.84293, 0.09695, 0.17708));
const MIDDLE = array<vec2f, 66>(
  vec2f(-0.47748, -0.87864), vec2f(-0.22334, -0.97474), vec2f(-0.15809, -0.98742), vec2f(-0.06870, -0.99764),
  vec2f(0.05459, -0.99851), vec2f(0.14415, -0.98956), vec2f(0.20595, -0.97856), vec2f(0.52080, -0.85368),
  vec2f(0.88899, -0.45793), vec2f(0.99099, -0.13394), vec2f(0.99986, 0.01657), vec2f(-0.99986, 0.01661),
  vec2f(-0.97217, 0.23429), vec2f(-0.89870, 0.43855), vec2f(-0.81556, 0.57867), vec2f(-0.75047, 0.66091),
  vec2f(-0.73148, 0.68186), vec2f(0.74278, -0.66954), vec2f(0.76728, -0.64131), vec2f(-0.75946, 0.65055),
  vec2f(-0.72287, 0.69098), vec2f(0.72241, -0.69146), vec2f(0.75952, -0.65049), vec2f(0.78216, -0.62308),
  vec2f(0.80604, -0.59186), vec2f(0.91411, -0.40546), vec2f(0.99818, -0.06030), vec2f(0.91569, 0.40190),
  vec2f(0.55020, 0.83504), vec2f(0.09239, 0.99572), vec2f(-0.34252, 0.93951), vec2f(-0.61393, 0.78936),
  vec2f(-0.71557, 0.69854), vec2f(0.74463, -0.66748), vec2f(0.70569, -0.70852), vec2f(0.56909, -0.82228),
  vec2f(0.35621, -0.93441), vec2f(-0.08168, -0.99666), vec2f(-0.69158, -0.72230), vec2f(-0.92100, -0.38956),
  vec2f(-0.95133, -0.30816), vec2f(0.90105, 0.43371), vec2f(0.69548, 0.71854), vec2f(0.44582, 0.89512),
  vec2f(0.19062, 0.98166), vec2f(-0.00935, 0.99996), vec2f(-0.10083, 0.99490), vec2f(-0.20290, 0.97920),
  vec2f(-0.32537, 0.94559), vec2f(-0.56314, 0.82636), vec2f(-0.82844, 0.56008), vec2f(-0.95030, 0.31135),
  vec2f(-0.98905, 0.14757), vec2f(-0.99961, 0.02798), vec2f(-0.99790, -0.06471), vec2f(-0.98364, -0.18016),
  vec2f(-0.94764, -0.31934), vec2f(-0.89658, -0.44288), vec2f(-0.84476, -0.53515), vec2f(-0.81890, -0.57393),
  vec2f(0.83527, 0.54985), vec2f(0.95383, 0.30036), vec2f(0.99463, -0.10353), vec2f(-0.99409, 0.10860),
  vec2f(-0.96491, -0.26257), vec2f(-0.78994, -0.61318));

// The clap in the air: it draws back, comes forward, hits, and shakes for a moment.
const HIT = .36;
fn size() -> f32 {
  let t = m.flip * 1.2; let a = max(t - HIT, 0.);
  return .985 - .15 * sm(.0, .20, t) * sm(HIT, .24, t) - .045 * sin(a * 22.) * exp(-a * 7.) * sm(1., .9, m.flip);
}
fn shaking() -> f32 { let a = m.flip * 1.2 - HIT; return select(0., sin(a * 38.) * exp(-a * 6.) * sm(1., .9, m.flip), a > 0.); }

fn pose() -> mat3x3f { return rz(.03 * shaking() - .09 * sm(.0, .20, m.flip * 1.2) * sm(HIT, .24, m.flip * 1.2) + .018 * m.warm * sin(m.time * 1.7)); }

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

// Four fingers at once, fore to little: roots, angles, lengths to the middle of the tip, radii.
const RX = vec4f(.306, .074, -.156, -.368); const RY = vec4f(-.02, .0, -.02, -.08);
const FA = vec4f(.045, .004, -.036, -.090); const FL = vec4f(.735, .848, .755, .560); const FR = vec4f(.113, .117, .112, .097);

// A line of the palm: part of a circle that thins out at both ends.
fn crease(p: vec2f, c: vec2f, r: f32, mid: f32, half: f32) -> f32 {
  let v = turn2(p - c, -mid); let a = atan2(v.y, v.x) / half;
  return exp(-abs(length(v) - r) / mix(.019, .006, sat(a * a))) * sm(1., .3, abs(a));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s0 = size(); let q = (at - vec2f(.0, -.02 + .012 * shaking())) / s0 + vec2f(.19, .0);
  let g = under(q, .0); let palm = line(g, PALM);
  let open_ = m.warm * (.5 - .5 * cos(m.time * 2.6)) + .6 * abs(shaking());
  let a = FA + vec4f(.075, .02, -.045, -.10) * open_;
  let s = sin(a); let c0 = cos(a); let x = g.x - RX; let y = g.y - RY;
  let t = clamp(x * s + y * c0, vec4f(-.28), FL); let vx = x - s * t; let vy = y - c0 * t;
  let l = sqrt(vx * vx + vy * vy); let u = t / FL;
  let f = l - FR * (1.02 + .02 * m.small - .07 * u - 5. * min(t, vec4f(0)) * min(t, vec4f(0)) + .05 * smoothstep(vec4f(.5), vec4f(.95), u));
  // They join in narrow webs: the nearest ones share the pixel.
  let near = min(min(f.x, f.y), min(f.z, f.w));
  let e = exp(-(f - near) / .008); let sum = dot(e, vec4f(1));
  let two = near - .008 * log(sum);
  let w = e / sum / max(l, vec4f(1e-4));
  let k = sat(.5 + .5 * (two - palm.x) / .16);
  let d = smin(palm.x, two, .08);
  let way = mix(vec2f(dot(vx, w), dot(vy, w)), palm.yz, k);
  let base = vec3f(d, way / max(length(way), .35));
  var cover = sat(.5 - d * s0 / px);

  // The ball of the thumb stands out of the hollow of the palm.
  let r = length(g - vec2f(.45, -.45)); let hollow = sm(.36, .52, r) * exp(-dot(g - vec2f(-.03, -.20), g - vec2f(-.03, -.20)) / .075);
  let life = crease(g, vec2f(.45, -.45), .455, 2.66, .95);
  let head = crease(g, vec2f(.17, -1.18), 1.10, 1.82, .27);
  let heart = crease(g, vec2f(-.20, .66), .62, -1.44, .50);
  let lines = max(life, max(head, heart));
  let wide = mix(.108, mix(mix(.17, .28, sm(-.80, -.55, g.y)), .115, max(sm(.42, .66, g.x), sm(-.5, -.1, g.y))), k);
  var c = flesh(light(roll(base, wide)) - .10 * sm(-.35, -1., g.y) - .22 * hollow);
  c = mix(c, FOLD, .26 * lines * (1. - m.small));

  // As small as text the gaps are lines of shade.
  let o = f + 9. * vec4f(f == vec4f(near));
  c = mix(c, FOLD, .75 * m.small * (1. - k) * exp(-max(min(min(o.x, o.y), min(o.z, o.w)) - near, 0.) / .045));

  // The ring of the hit.
  let b = (m.flip * 1.2 - HIT) / .55;
  let far = abs(length(at - vec2f(0., -.05)) - mix(.55, .90, 1. - sq(1. - sat(b))));
  let ring = select(0., sm(mix(.15, .10, sat(b)), .0, far) * sm(1., .35, b), b > 0.) * (1. - cover) * .95;
  c = mix(c, hex(0xFFAA1Eu), ring / max(ring + cover, 1e-4)); cover += ring;
  return vec4f(c * cover, cover);
}
