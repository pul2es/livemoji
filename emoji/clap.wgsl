//! name: Clapping hands
//! char: 👏
//! kind: free
//! zoom: 1.03
//! turn: 0.30
//! poke: flip=1.15 squash=-.7

// The outline of one hand, fingers up, as arcs that run into each other: middle, radius
// (below 0 where it is hollow), sine of half the opening; and the direction of its middle.
const N = 54;
const ARC = array<vec4f, N>(
  vec4f(-17.1692, -0.2680, -16.6667, 0.00683), vec4f(4.2060, 0.3926, 4.7187, 0.02411), vec4f(-0.4037, 0.4731, 0.1083, 0.34701), vec4f(-0.4180, 0.4858, 0.0892, 0.40985),
  vec4f(-0.4180, 0.4795, 0.0955, 0.38141), vec4f(-0.4192, 0.4783, 0.0972, 0.37588), vec4f(14.3971, 0.7369, 14.7214, 0.00357), vec4f(9.8506, 0.6900, 10.1746, 0.00516),
  vec4f(-0.2133, 0.6900, 0.1107, 0.37908), vec4f(-0.2150, 0.6917, 0.1083, 0.38628), vec4f(-0.2150, 0.6950, 0.1050, 0.39356), vec4f(-0.2202, 0.6900, 0.1122, 0.37176),
  vec4f(-2.3645, 0.6900, -2.2565, 0.01053), vec4f(2.1475, 0.7850, 2.2565, 0.01053), vec4f(0.0075, 0.7850, 0.1165, 0.37576), vec4f(0.0040, 0.7884, 0.1116, 0.38959),
  vec4f(0.0040, 0.7867, 0.1133, 0.38612), vec4f(0.0023, 0.7850, 0.1157, 0.37924), vec4f(-16.5486, 0.7612, 16.6667, 0.00142), vec4f(16.7846, 0.7137, -16.6667, 0.00143),
  vec4f(0.2390, 0.6900, 0.1210, 0.36905), vec4f(0.2320, 0.6966, 0.1114, 0.39624), vec4f(0.2320, 0.6934, 0.1146, 0.38941), vec4f(0.2285, 0.6900, 0.1195, 0.37593),
  vec4f(3.1169, 0.6900, -2.7689, 0.03800), vec4f(7.6717, 1.0369, -7.3369, 0.01435), vec4f(1.7575, 0.4153, -1.3901, 0.04090), vec4f(-0.9745, -0.1003, 1.3901, 0.04090),
  vec4f(0.6047, 0.0622, 0.1975, 0.26643), vec4f(0.4946, 0.1157, 0.0750, 0.58847), vec4f(0.4897, 0.0811, 0.1100, 0.35342), vec4f(0.4653, 0.0602, 0.1420, 0.28073),
  vec4f(-0.4769, -0.0722, 1.0935, 0.05268), vec4f(3.8545, 0.0760, -3.2404, 0.01780), vec4f(0.3283, -0.1705, 0.2945, 0.28730), vec4f(6.9172, -3.8821, -7.2679, 0.01215),
  vec4f(0.2332, -0.3281, 0.3022, 0.22189), vec4f(0.5142, -0.7098, -0.1718, 0.37169), vec4f(0.9100, -0.7796, -0.5737, 0.10014), vec4f(13.4120, -0.4535, -13.0799, 0.00441),
  vec4f(0.2632, -0.9127, 0.0768, 0.36785), vec4f(0.2408, -0.8931, 0.1066, 0.27424), vec4f(0.0084, -0.1328, 0.9016, 0.07643), vec4f(0.0000, -0.0748, 0.9602, 0.07179),
  vec4f(0.0000, -0.1722, 0.8628, 0.08183), vec4f(0.0127, -0.0953, 0.9407, 0.07509), vec4f(-0.2469, -0.8944, 0.1005, 0.29569), vec4f(-0.2562, -0.9016, 0.0888, 0.33054),
  vec4f(0.6957, -0.9182, 1.0409, 0.05065), vec4f(-0.7708, -0.7431, -0.4360, 0.12019), vec4f(-0.8922, -0.7580, -0.5584, 0.16030), vec4f(0.8699, 0.0805, 1.3931, 0.06495),
  vec4f(0.3885, -0.0759, 0.8869, 0.10529), vec4f(1.6840, 0.0582, 2.1893, 0.04285));
const MIDDLE = array<vec2f, N>(
  vec2f(0.9997, 0.0241), vec2f(-1.0000, -0.0067), vec2f(-0.9317, 0.3633), vec2f(-0.4099, 0.9122), vec2f(0.3814, 0.9244), vec2f(0.9200, 0.3920),
  vec2f(-0.9999, -0.0139), vec2f(-1.0000, -0.0052), vec2f(-0.9254, 0.3791), vec2f(-0.3863, 0.9224), vec2f(0.3936, 0.9193), vec2f(0.9283, 0.3718),
  vec2f(0.9999, 0.0105), vec2f(-0.9999, -0.0105), vec2f(-0.9267, 0.3758), vec2f(-0.3896, 0.9210), vec2f(0.3861, 0.9224), vec2f(0.9253, 0.3792),
  vec2f(1.0000, 0.0000), vec2f(-1.0000, 0.0000), vec2f(-0.9294, 0.3690), vec2f(-0.3962, 0.9181), vec2f(0.3894, 0.9211), vec2f(0.9266, 0.3759),
  vec2f(-0.9993, -0.0380), vec2f(-0.9959, -0.0902), vec2f(-0.9894, -0.1451), vec2f(0.9894, 0.1451), vec2f(-0.9834, 0.1814), vec2f(-0.4702, 0.8826),
  vec2f(0.4802, 0.8772), vec2f(0.9114, 0.4116), vec2f(0.9962, 0.0868), vec2f(-0.9986, -0.0520), vec2f(0.9755, -0.2198), vec2f(-0.8772, 0.4802),
  vec2f(0.7568, -0.6537), vec2f(-0.8497, 0.5273), vec2f(-0.9972, 0.0742), vec2f(-0.9995, -0.0305), vec2f(0.9422, -0.3352), vec2f(0.5434, -0.8395),
  vec2f(0.2184, -0.9759), vec2f(0.0718, -0.9974), vec2f(-0.0818, -0.9966), vec2f(-0.2367, -0.9716), vec2f(-0.5764, -0.8172), vec2f(-0.9494, -0.3140),
  vec2f(-0.9977, 0.0681), vec2f(1.0000, 0.0017), vec2f(0.9602, 0.2794), vec2f(-0.9290, -0.3701), vec2f(-0.9783, -0.2072), vec2f(-0.9982, -0.0603));

fn pose() -> mat3x3f { return rz(.785 + .012 * m.warm * sin(m.time * 5.)); }

// ---- Motion: how far the hands are apart (0 touching), and the burst after each hit.
const LAST = .72;
fn beat() -> f32 { return m.flip / LAST * 3.; }
fn apart() -> f32 {
  let b = beat();
  let quick = select(0., abs(sin(b * 3.1416)) * sm(.0, .25, b), b < 3.);
  return max(quick, m.warm * .42 * abs(sin(m.time * 2.5)) * sm(3., 3.6, b));
}
fn pulse(t: f32) -> f32 { return t * 5.5 * exp(1. - t * 5.5); }
fn burst() -> f32 {
  let b = beat(); let calm = sm(3.4, 4.1, b);
  let quick = select(select(pulse(fract(b)), pulse(b - 3.) * (1. - calm), b > 3.), 0., b < 1.);
  return quick + m.warm * .35 * pulse(fract(m.time * 2.5 / 3.14159)) * calm;
}

// Distance to the outline and the way out of it.
fn line(p: vec2f) -> vec3f {
  var b = vec3f(9., 0., 1.); var near = 9.;
  for (var i = 0; i < N + min(i32(m.res), 0); i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = length(v); let d = l - abs(a.z);
    // Where two fingers touch, the one that holds the point answers.
    let far = abs(d) + select(0., .006, d * a.z > 0.);
    if (far < near && dot(v, w) > 0. && abs(v.x * w.y - v.y * w.x) <= a.w * l + select(7e-3, 1e-3, d * a.z > 0.)) { near = far; b = vec3f(d, v / max(l, 1e-4)) * sign(a.z); }
  }
  return b;
}
// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.66, .30, .03);
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return -.04 + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.20, .98));
}
fn roll(d: f32, way: vec2f, wide: f32) -> vec2f { let s = 1. - sat(d / wide); return way * s * sqrt(s); }

// Adds a second slope, but not twice where both tell of the same edge.
fn join(a: vec2f, b: vec2f) -> vec2f { return a + b * (1. - sat(dot(a, b) / max(max(dot(a, a), dot(b, b)), 1e-5))); }

// The partings of the fingers: from the tips down to the knuckles.
const FROM_ = array<vec2f, 3>(vec2f(-.322, .480), vec2f(-.108, .690), vec2f(.118, .690));
const TO_ = array<vec2f, 3>(vec2f(-.302, .010), vec2f(-.094, .110), vec2f(.130, .120));

// One hand. `b` is what `line` said.
fn hand(p: vec2f, b: vec3f) -> vec3f {
  let finger = sm(-.20, .24, p.y - .25 * p.x);
  let thumb = sm(.36, .46, p.x) * sm(-.60, -.20, p.y);
  let wide = mix(mix(mix(.40, .098, finger), .098, thumb), .11, sm(-.70, -.94, p.y));
  var n = roll(-b.x, b.yz, mix(wide, .098, sm(.32, .10, length(p - vec2f(.408, .045))))) * .97;
  var dark = 0.;
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let a = FROM_[i]; let d = TO_[i] - a; let h = dot(p - a, d) / dot(d, d);
    let v = p - a - d * sat(h); let l = length(v);
    let fade = sm(1.16, .80, h);
    // Above the notch the outline itself goes on.
    if (h > -.01) { let o = p - a - d * min(h, 1.); let k = length(o); n = join(n, -roll(k, o / max(k, 1e-4), .098) * .97 * mix(.55, 1., fade) * (1. - .5 * m.small)); }
    dark = max(dark, exp(-sq(max(l - .003, 0.) / mix(.0135, .026, m.small))) * mix(.8, 1., fade));
  }
  // The thumb lies against the side of the palm, whose edge runs over it.
  let c = p - vec2f(-.052, -.003); let r = length(c) - .4625; let a = atan2(c.y, c.x) - .104;
  let t = sm(-.95, -.10, a);
  if (a < .01) { n = join(n, -c / max(length(c), 1e-3) * sign(r) * roll(abs(r), vec2f(1, 0), .098).x * .97 * t * select(mix(.25, 1., sm(-.22, .0, a)), 1., r > 0.)); }
  let e = max(a, 0.) * .46; let s = length(vec2f(r, e));
  dark = max(dark, exp(-max(s, 0.) / select(.009, .024, r > 0.)) * .80 * t);
  let l = length(n); n *= min(1., .97 / max(l, 1e-4));
  return mix(flesh(light(n) - .08 * sm(.35, -.75, p.y - .3 * p.x) - .13 * sm(-.42, -.03, b.x) * (1. - finger) * sm(.20, .62, length(p - vec2f(.408, .045)))), FOLD, dark * mix(.86, .58, m.small));
}

// ---- Wedges of sound: tip, direction, length, half width.
const WEDGE = array<vec4f, 6>(
  vec4f(-.800, .505, 2.75, .165), vec4f(-.660, .690, 2.18, .250), vec4f(-.455, .765, 1.58, .175),
  vec4f(.250, .640, 1.52, .175), vec4f(.420, .600, .96, .250), vec4f(.560, .420, .32, .165));

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let gap = apart(); let out = burst();
  var col = vec3f(0); var cover = 0.;
  for (var i = 0; i < 6 + min(i32(m.res), 0); i++) {
    let w = WEDGE[i]; let u = vec2f(cos(w.z), sin(w.z));
    let size = (1. - .45 * gap + .16 * out + .34 * m.small);
    let p = (q - w.xy - u * (.055 * out - .05 * gap) - m.look * vec2f(.10, -.10)) / size;
    let x = dot(p, u); let y = abs(p.x * u.y - p.y * u.x);
    let k = .40;
    let e = vec2f((y - x * k) / sqrt(1. + k * k), x + .25 * y * y / w.w - w.w) + .012;
    let d = (length(max(e, vec2f(0))) + min(max(e.x, e.y), 0.) - .012) * size;
    let a = sat(.5 - d / px);
    if (a > cover) { col = mix(hex(0x5F6062u), hex(0x929395u), sm(-.10, .16, p.y - .4 * p.x)); cover = a; }
  }
  var near = 9.; var front = vec4f(0);
  for (var i = 0; i < 2 + min(i32(m.res), 0); i++) {
    // The nearer hand first, then the other behind it; they hinge at the wrists.
    let s = f32(i);
    var p = under(q - vec2f(.045, -.075), mix(.09, -.09, s)) / .900;
    p -= vec2f(-.115 + .060 * sm(.35, -.25, p.y) - .125 * sm(-.30, -.72, p.y), .035) * s;
    p = turn2(p + vec2f(0, .8), mix(1., -1., s) * (.145 * gap) ) - vec2f(0, .8);
    p.x -= mix(.07, -.03, s) * gap;
    let b = line(p); let d = b.x * .900;
    if (d < px) {
      var c = hand(p, b);
      if (i == 1) {
        c = mix(c * vec3f(.985, .95, .88), FOLD, .74 * exp(-max(near, 0.) / mix(.030, .034, m.small)) * mix(1., .45, gap));
        let a = sat(.5 - d / px);
        col = mix(col, c, a); cover = max(cover, a);
      } else { front = vec4f(c, sat(.5 - d / px)); }
    }
    near = min(near, d);
    if (front.a >= 1.) { break; }
  }
  let all = front.a + cover * (1. - front.a);
  return vec4f(front.rgb * front.a + col * cover * (1. - front.a), all);
}
