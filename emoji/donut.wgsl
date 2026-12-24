//! name: Doughnut
//! char: 🍩
//! kind: free
//! zoom: 1.06
//! turn: 0.42
//! poke: squash=-1.0 hop=1.4 flip=1.6

const KEY = vec3f(-.40, .76, .51);
const RING = .625;
const TUBE = vec3f(.362, .335, .50);   // half its width, its height, its depth below
const MID = vec2f(0., .045);
// Touched, it rolls slowly on its edge, so that the sheen travels round.
fn pose() -> mat3x3f {
  let t = m.time * 1.5; return rz(-.05) * rx(-.66 + .13 * m.warm * sin(t)) * ry(.13 * m.warm * sin(t * .8));
}
// A click: it turns like a wheel, and the sprinkles leave the glaze for a moment.
var<private> wheel: vec2f; var<private> size: f32 = 1.;
fn set_wheel() {
  let t = sat(m.flip); let a = select(TAU * (1. - pow(1. - t, 3.)), 0., m.flip >= 1.);
  wheel = vec2f(cos(a), sin(a)); size = 1.;
  if (m.flip < 1.) { size = 1. - .20 * sm(.0, .16, t) * sm(.80, .50, t); }
}
fn wheeled(p: vec3f) -> vec3f { return vec3f(wheel.x * p.x + wheel.y * p.y, wheel.x * p.y - wheel.y * p.x, p.z); }

struct Parts { dough: f32, glaze: f32, line: f32 }
fn parts(p: vec3f) -> Parts {
  let rho = length(p.xy); let q = vec2f(rho - RING, p.z); let a = atan2(p.y, p.x);
  let puff = 1. + .006 * sin(a * 3. + 1.) + .004 * sin(a * 5.);
  let r = vec2f(TUBE.x, select(TUBE.z, TUBE.y, q.y > 0.)) * puff; let s = q / r; let l = length(s);
  let d = l * (l - 1.) / max(length(s / r), 1e-3);
  // The glaze ran down in waves: deep outside, short in the hole.
  let wave = .044 * sin(a * 9. + 1.3 * sin(a * 2.) + 1.) + .022 * sin(a * 16. + 2. + sin(a * 3.));
  let line = q.y - mix(.115 + .020 * sin(a * 5. + 1.1) + .010 * sin(a * 8.), .080 + wave, sm(-.16, .16, q.x));
  let glaze = smax(d - .030, -line * .8, .045);
  return Parts(d, glaze, line);
}

struct Hit { p: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, under: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let t = h.t; let fine = 1. - m.small; let edge = 1. - sat(h.n.z); var w = sm(-.6, 1., h.key);
  if (t.glaze < t.dough) {
    w += .10 * m.small;
    var c = mix(lin(0x1C0A06u), lin(0x3C190Fu), sm(.05, .40, w)); c = mix(c, lin(0x5E2F20u), sm(.34, .72, w)); c = mix(c, lin(0x7C4938u), sm(.70, 1., w));
    // One wide soft window with a brighter heart, and the sky along the far edge.
    let z = vec2f(h.r.x + .40, h.r.y - .62); let f = sm(-.5, .5, h.r.z);
    c = mix(c, lin(0xC2A095u), .70 * exp(-dot(z, z) / .20) * f);
    // The room shines back weakly from the other side.
    c = mix(c, lin(0x9C7468u), .34 * exp(-(sq(h.r.x - .62) + sq(h.r.y - .10)) / .10) * f);
    c += lin(0xFFE9DCu) * exp(-dot(z, z) / .016) * .34 * f;
    c = mix(c, lin(0x9A6E60u), pow(edge, 3.) * sm(-.1, .9, h.n.y) * .55);
    c *= mix(vec3f(1), vec3f(.42, .34, .32), h.under * fine);
    return c * mix(vec3f(.45, .34, .30), vec3f(1), h.ao);
  }
  let z = h.p.z / .335; let q = vec2f(length(h.p.xy), z);
  // Fried dough is lit through: even its shade stays warm.
  var c = mix(lin(0x9A4E14u), lin(0xC87E2Au), sm(.0, .34, w)); c = mix(c, lin(0xE09E48u), sm(.28, .66, w)); c = mix(c, lin(0xF4C478u), sm(.62, 1., w));
  // The paler belt where the two sides met in the fat.
  let belt = exp(-sq((z + .16) / .27)); c = mix(c, mix(lin(0xE2AE62u), lin(0xFBE4B0u), sm(.0, .7, w)), belt * .70);
  c *= 1. + .16 * (noise(vec2f(atan2(h.p.y, h.p.x) * 14., z * 9.)) - .5) * fine;
  // Below the glaze lies its short shade.
  c *= mix(vec3f(1), vec3f(.46, .26, .14), sm(-.085, .0, t.line));
  return c * mix(vec3f(.44, .24, .12), vec3f(1), h.ao);
}

// ---- Sprinkles, sunk by half: place and colour, direction.
const SPOT = array<vec4f, 40>(
  vec4f(-0.261,-0.354,0.321,6.), vec4f(0.014,0.661,0.363,2.), vec4f(0.087,-0.879,0.272,0.), vec4f(-0.665,-0.605,0.258,3.), vec4f(-0.558,-0.140,0.362,4.), vec4f(-0.234,0.739,0.337,5.), vec4f(0.743,0.322,0.321,1.), vec4f(-0.345,-0.709,0.331,2.), vec4f(-0.795,0.097,0.325,1.), vec4f(0.374,0.140,0.297,3.), vec4f(0.530,-0.781,0.208,4.), vec4f(-0.834,-0.449,0.203,0.), vec4f(0.832,-0.241,0.286,6.), vec4f(-0.701,0.471,0.301,0.), vec4f(0.279,0.380,0.335,6.), vec4f(-0.481,-0.494,0.360,5.), vec4f(-0.365,0.422,0.360,4.), vec4f(0.070,-0.562,0.361,5.), vec4f(-0.801,-0.244,0.305,2.), vec4f(-0.174,-0.924,0.213,3.), vec4f(0.138,0.920,0.225,1.), vec4f(0.780,-0.543,0.199,1.), vec4f(-0.658,0.667,0.217,3.), vec4f(0.471,-0.126,0.341,4.), vec4f(-0.430,0.049,0.317,2.), vec4f(-0.431,0.775,0.269,6.), vec4f(0.502,-0.490,0.358,5.), vec4f(0.498,0.730,0.272,0.), vec4f(0.293,0.617,0.361,3.), vec4f(0.757,0.014,0.343,0.), vec4f(0.725,0.550,0.248,4.), vec4f(-0.925,-0.098,0.225,6.), vec4f(-0.661,0.249,0.357,5.), vec4f(0.290,-0.535,0.365,1.), vec4f(-0.286,0.906,0.200,3.), vec4f(0.503,0.392,0.365,2.), vec4f(-0.168,0.516,0.357,1.), vec4f(-0.141,-0.540,0.360,4.), vec4f(0.564,0.075,0.361,6.), vec4f(0.930,0.153,0.210,5.));
const ALONG = array<vec3f, 40>(
  vec3f(0.606,0.659,-0.446), vec3f(-1.000,-0.020,0.004), vec3f(0.870,0.414,0.268), vec3f(-0.404,0.875,0.266), vec3f(-0.062,0.998,-0.022), vec3f(-0.731,-0.664,0.159), vec3f(-0.407,0.914,0.005), vec3f(-0.540,0.815,0.212), vec3f(0.792,0.508,0.340), vec3f(-0.305,-0.869,-0.390), vec3f(0.029,0.684,0.729), vec3f(0.678,-0.592,0.435), vec3f(-0.441,-0.888,0.129), vec3f(0.841,0.465,0.277), vec3f(-0.662,-0.655,-0.364), vec3f(0.879,-0.476,0.042), vec3f(0.611,-0.776,-0.159), vec3f(-0.999,0.045,-0.024), vec3f(0.848,0.137,0.512), vec3f(0.293,0.560,0.775), vec3f(-0.618,-0.458,0.639), vec3f(0.003,0.779,0.627), vec3f(-0.552,-0.802,0.229), vec3f(-0.721,-0.668,-0.183), vec3f(0.792,-0.426,-0.437), vec3f(0.933,0.030,0.359), vec3f(-0.980,-0.164,0.108), vec3f(-0.697,-0.398,0.596), vec3f(-0.334,-0.932,0.138), vec3f(-0.832,-0.478,0.281), vec3f(-0.823,0.376,0.426), vec3f(-0.053,0.997,0.061), vec3f(0.480,-0.864,0.150), vec3f(-0.784,0.619,-0.036), vec3f(0.221,-0.536,0.814), vec3f(-0.978,-0.208,0.027), vec3f(-0.674,-0.733,-0.097), vec3f(-0.106,0.983,-0.148), vec3f(-0.797,0.596,-0.095), vec3f(-0.611,0.337,0.716));
const SUGAR = array<vec3u, 7>(vec3u(0x9C9690u, 0xEDEAE4u, 0xFFFFFFu), vec3u(0x8E0E1Au, 0xE23440u, 0xFF8078u), vec3u(0xA84404u, 0xF58A1Cu, 0xFFC06Cu),
  vec3u(0xA07608u, 0xF4D22Au, 0xFFF088u), vec3u(0x146A14u, 0x3CBB34u, 0x92E87Cu), vec3u(0x0A5490u, 0x2C9FE8u, 0x90D8FFu), vec3u(0x94286Cu, 0xEE66B0u, 0xFFB0D8u));
var<private> under: f32;
// The first one on the ray: distance, slope; `tone` is its colour.
var<private> tone: i32;
fn sprinkles(o: vec3f, d: vec3f, p: vec3f) -> vec4f {
  var best = vec4f(9., 0, 0, 0); under = 0.;
  let r = .026 * (1. + .55 * m.small); let half = .050 * (1. + .35 * m.small);
  for (var i = 0; i < 40 + min(i32(m.res) - 1, 0); i++) {
    if (m.small > .5 && i % 2 == 1) { continue; }
    let s = SPOT[i]; var at = s.xyz; var along = ALONG[i]; let e = length(at.xy); let u = vec3f(at.xy * (1. - RING / e), at.z * 1.15);
    let n = u / length(u); at -= n * .004; var h = 0.;
    if (m.flip < 1.) {
      let t = sat((m.flip - .06 - .16 * fract(f32(i) * .618)) / .52); h = 4. * t * (1. - t);
      at += h * (n * .10 + vec3f(0., 0., .20 + .20 * fract(f32(i) * .382)));
      let b = cross(n, along); let k = t * TAU * .5 * f32(1 + i % 2) * 2.; along = along * cos(k) + (b * .4 + n * .9165) * sin(k);
    }
    at = vec3f(wheel.x * at.x - wheel.y * at.y, wheel.y * at.x + wheel.x * at.y, at.z);
    along = vec3f(wheel.x * along.x - wheel.y * along.y, wheel.y * along.x + wheel.x * along.y, along.z);
    // The dark ring of glaze round it.
    let f = p - at - vec3f(.006, -.010, 0.); let l = clamp(dot(f, along), -half, half); let g = f - along * l;
    under = max(under, sm(r * r * 3.6, r * r * .9, dot(g, g)) * (1. - sm(.0, .25, h)));
    // Ray and capsule.
    let oa = o - at + along * half; let ba = along * 2. * half; let baba = dot(ba, ba); let bard = dot(ba, d); let baoa = dot(ba, oa); let rdoa = dot(d, oa); let oaoa = dot(oa, oa);
    let a = baba - bard * bard; var b = baba * rdoa - baoa * bard; var c = baba * oaoa - baoa * baoa - r * r * baba; var q = b * b - a * c;
    if (q < 0.) { continue; }
    var z = (-b - sqrt(q)) / a; let y = baoa + z * bard;
    if (y <= 0. || y >= baba) {
      let oc = select(oa - ba, oa, y <= 0.); b = dot(d, oc); c = dot(oc, oc) - r * r; q = b * b - c;
      if (q < 0.) { continue; }
      z = -b - sqrt(q);
    }
    if (z < best.x) { let v = oa + d * z; best = vec4f(z, (v - ba * sat(dot(v, ba) / baba)) / r); tone = i32(s.w); }
  }
  return best;
}

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
// Like kind `march`. The way, the slope and the shade share one loop, so that the
// long formula stands in the shader only once.
fn render(on_screen: vec2f, px: f32) -> vec4f {
  set_wheel();
  let at = (on_screen - MID) / size; let mid = (spot.at - MID) / size;
  let s = m.squash; let wide = spot.r / size * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 1.); let fine = clamp(px * .3, .0006, .0025);
  var on = -1; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = Parts(); var looks = 9;
  for (var i = 0; i < 100 + min(i32(m.res) - 1, 0); i++) {
    var q = select(o, o0, beam) + d * t;
    // Four looks for the slope, five for the shade, the last at the point itself.
    let e = (vec3f(f32(((on + 3) >> 1u) & 1), f32((on >> 1u) & 1), f32(on & 1)) * 2. - 1.) * .0007;
    let far = .0096 * f32((on - 3) * (on - 3)) + .01;
    if (on >= 0 && on < 4) { q += e; } else if (on >= 4 && on < looks) { q += nl * far; }
    own = parts(wheeled(q)); let v = min(own.dough, own.glaze);
    if (on < 0) {
      let h = v * .92 - select(0., wide, beam);
      if (beam && h < .002) { beam = false; spot.start = t; continue; }
      if (h < fine) { on = 0; if (abs(t - air.y) < .012) { looks = 4; } continue; }
      t += h; if (t > 3. || i > 85) { break; }
    } else {
      if (on < 4) { g += e * v; if (on == 3) { nl = normalize(g); } }
      else if (on < looks) { shut += max(far - v, 0.) * k; k *= .65; }
      else { break; }
      on++;
    }
  }
  if (beam) { spot.start = 3.; }
  if (on < 0) { t = 9.; }
  let p = o + d * t; let e = sprinkles(o, d, p);
  if (e.x < t) {
    let n = to_world(e.yzw); let w = sm(-.75, .95, dot(n, normalize(KEY))); let u = SUGAR[tone];
    var c = mix(lin(u.x), lin(u.y), sm(.0, .55, w)); c = mix(c, lin(u.z), sm(.66, 1., w) * .75);
    return vec4f(pow(c, vec3f(1. / 2.2)), 1.);
  }
  if (on < 0) { return vec4f(0); }
  if (looks == 9) { air = vec2f(sat(1. - 3.4 * shut), t); }
  let n = to_world(nl);
  let h = Hit(wheeled(p), n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), air.x, under, own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
