//! name: Bicycle
//! char: 🚲
//! kind: free
//! zoom: 1.03
//! turn: 0.30
//! idle: 4
//! poke: squash=-.7 spin=7 flip=1.5

// Everything is a line in space, laid on the picture by its shadow; the wheels lie in
// the plane z = 0. It rides to the left, so the chain is on the far side.
const REAR = vec2f(.575, -.335);
const FORE = vec2f(-.575, -.335);
const FOOT = vec2f(.076, -.405);
const WHEEL = .385;
const SUN = vec3f(-.42, .75, .51);
fn pose() -> mat3x3f { return ry(.30) * rx(.04); }

fn over(c: vec3f, a: f32) { sheet = vec4f(mix(sheet.rgb, c, a), a + sheet.a * (1. - a)); }
var<private> sheet: vec4f;
var<private> size: f32;                 // of a sample
var<private> here: vec2f;               // on the picture
var<private> M: mat2x2f;                // from the plane of the frame to the picture
var<private> back: mat2x2f;             // and the way home
var<private> deep: vec2f;               // where depth goes on the picture
var<private> bold: f32;                 // thicker lines when small

// The wheelie: the front rises, lands and bounces twice.
fn rear_up() -> f32 {
  let f = m.flip;
  return .50 * sm(.04, .32, f) * sm(.60, .38, f) + .075 * sin(3.1416 * sat((f - .59) / .17)) + .022 * sin(3.1416 * sat((f - .76) / .12));
}
// The rear wheel stays where it is, all turns round its hub.
fn on(p: vec3f) -> vec2f { return M * (p.xy - REAR) + deep * p.z + REAR + vec2f(0., .15); }
fn plane(q: vec2f, z: f32) -> vec2f { return back * (q - deep * z - REAR - vec2f(0., .15)) + REAR; }
// What a line covers, even one thinner than a sample.
fn cover(d: f32, w: f32) -> f32 { return sat(.5 - (d - w) / size) * min(1., 2. * w / size + .15); }
fn fill(d: f32) -> f32 { return sat(.5 - d / size); }

// Each material in five tones from dark to light.
const LACK = 0; const STEEL = 1; const HIDE = 2;
const TONES = array<mat3x3f, 3>(
  mat3x3f(.02, .20, .24, .04, .43, .47, .07, .62, .63), mat3x3f(.23, .25, .28, .42, .45, .49, .60, .635, .67), mat3x3f(.20, .09, .04, .43, .21, .09, .59, .33, .16));
const LIGHTS = array<mat2x3f, 3>(mat2x3f(.21, .76, .73, .66, .94, .90), mat2x3f(.75, .785, .815, .96, .97, .98), mat2x3f(.72, .46, .26, .86, .65, .45));
fn blend(v: f32, t: mat3x3f, l: mat2x3f) -> vec3f {
  let k = clamp((vec4f(v) - vec4f(.12, .42, .68, .92)) / vec4f(.36, .32, .22, .07), vec4f(0), vec4f(1)); let e = k * k * (3. - 2. * k);
  return mix(mix(mix(mix(t[0], t[1], e.x), t[2], e.y), l[0], e.z), l[1], e.w);
}
fn steely(v: f32) -> vec3f { return mix(mix(vec3f(.25, .27, .30), vec3f(.60, .635, .67), sm(.12, .72, v)), vec3f(.88, .90, .92), sm(.66, .98, v)); }
fn black(v: f32) -> vec3f { return mix(mix(vec3f(.063, .067, .075), vec3f(.21, .223, .24), sm(.12, .72, v)), vec3f(.44, .465, .49), sm(.68, 1., v)); }
fn tan_side(v: f32) -> vec3f { return mix(mix(vec3f(.35, .21, .09), vec3f(.81, .61, .37), sm(.12, .72, v)), vec3f(.90, .74, .51), sm(.68, .9, v)); }

// The bars, from far to near: both ends with their half widths, how far the middle is
// bent aside, and what they are of (+100: cut flat). 2 and 18 are the cranks.
struct Bar { a: vec4f, b: vec4f, bend: vec3f, of_what: i32 }
const NO = vec3f(0); const NO4 = vec4f(0);
const BARS = array<Bar, 22>(
  Bar(vec4f(-.435, .345, .0, .0135), vec4f(-.340, .392, -.265, .0135), vec3f(-.060, .022, -.030), STEEL),
  Bar(vec4f(-.350, .394, -.256, .0205), vec4f(-.215, .370, -.30, .0205), NO, HIDE + 100),
  Bar(NO4, NO4, NO, STEEL),
  // Stays and fork.
  Bar(vec4f(.575, -.335, .035, .0115), vec4f(.096, -.405, .02, .0175), NO, LACK),
  Bar(vec4f(.575, -.335, .035, .0100), vec4f(.250, .155, .018, .0135), NO, LACK),
  Bar(vec4f(-.575, -.335, .035, .0105), vec4f(-.389, .067, .014, .0205), vec3f(.024, -.034, 0.), LACK),
  // Down tube, top tube, seat post, seat tube with its clamp.
  Bar(vec4f(-.378, .100, .0, .0245), vec4f(.076, -.405, .0, .0245), NO, LACK),
  Bar(vec4f(-.350, .186, .0, .0205), vec4f(.259, .180, .0, .0205), NO, LACK),
  Bar(vec4f(.263, .197, .0, .0130), vec4f(.315, .367, .0, .0130), NO, STEEL),
  Bar(vec4f(.076, -.405, .0, .0225), vec4f(.263, .197, .0, .0225), NO, LACK),
  Bar(vec4f(.262, .203, .0, .0240), vec4f(.267, .220, .0, .0240), NO, STEEL + 100),
  // Stem and head.
  Bar(vec4f(-.350, .190, .0, .0135), vec4f(-.311, .313, .0, .0140), NO, STEEL),
  Bar(vec4f(-.311, .313, .0, .0140), vec4f(-.437, .346, .0, .0165), NO, STEEL),
  Bar(vec4f(-.392, .058, .0, .0275), vec4f(-.340, .218, .0, .0275), NO, STEEL + 100),
  Bar(vec4f(-.387, .073, .0, .0275), vec4f(-.345, .203, .0, .0275), NO, LACK + 100),
  // The rail of the saddle, hubs, and the near half of the handlebar.
  Bar(vec4f(.215, .372, .02, .0060), vec4f(.440, .385, .03, .0060), vec3f(.040, -.034, 0.), STEEL),
  Bar(vec4f(.575, -.335, .02, .0150), vec4f(.575, -.335, .045, .0130), NO, STEEL),
  Bar(vec4f(-.575, -.335, .02, .0150), vec4f(-.575, -.335, .045, .0130), NO, STEEL),
  Bar(NO4, NO4, NO, STEEL),
  Bar(vec4f(.076, -.405, .07, .0230), vec4f(.076, -.405, .09, .0230), NO, STEEL),
  Bar(vec4f(-.435, .345, .0, .0135), vec4f(-.340, .392, .265, .0135), vec3f(-.060, .022, .030), STEEL),
  Bar(vec4f(-.350, .394, .256, .0205), vec4f(-.215, .370, .30, .0205), NO, HIDE + 100));
fn bar(b: Bar) {
  let of_what = b.of_what % 100; let flat_end = b.of_what > 99; var edge = 9.; var s = 0.; var up = 0.;
  // A bent bar goes in short pieces; the nearest one counts.
  let parts = select(1, 9, any(b.bend != NO)); var a = on(b.a.xyz);
  for (var i = 1; i <= parts; i++) {
    let t = f32(i) / f32(parts); let c = on(mix(b.a.xyz, b.b.xyz, t) + b.bend * 6.75 * t * sq(1. - t));
    let d = c - a; let long = max(length(d), 1e-4); let dir = d / long; let p = here - a; a = c;
    let along = dot(p, dir); let w = mix(b.a.w, b.b.w, mix(t - 1. / f32(parts), t, sat(along / long))) * bold;
    // Across the bar, towards the light.
    var n = vec2f(-dir.y, dir.x); let u = dot(n, vec2f(-.36, .93)); n *= sign(u);
    let e = select(w, .006, flat_end); let across = dot(p, n);
    let q = vec2f(max(along - long, -along), abs(across) - w) + vec2f(select(0., e, flat_end), e);
    let o = length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - e;
    if (o < edge) { edge = o; s = across / w; up = abs(u); }
  }
  // It shades a little what lies close behind it.
  sheet = vec4f(sheet.rgb * mix(vec3f(1), vec3f(.62, .60, .62), sq(sat(1. - edge / .022))), sheet.a);
  var c = blend(.46 + .40 * s + .10 * up + .16 * m.small, TONES[of_what], LIGHTS[of_what]);
  c = mix(c, LIGHTS[of_what][1], bump(s - .40, .15) * select(.85, .30, of_what == HIDE));
  over(c, fill(edge));
}

fn wheel(hub: vec2f) {
  let p = plane(here, 0.) - hub; let r = length(p); if (r > WHEEL + .08) { return; }
  let g = (p / max(r, 1e-4)) * back; let gl = length(g); let light = dot(g, SUN.xy) / gl; let fine = 1. - m.small;
  // Spokes in two families that cross, each a tangent of the hub.
  let lean = asin(min(.026 / max(r, .026), 1.)); let a = atan2(p.y, p.x) - m.phase;
  let k = abs(fract((vec2f(a) + vec2f(lean, .26 - lean)) * 12. / TAU) - .5) * TAU / 12. * r / gl;
  over(mix(hex(0x737C85u), hex(0xB4BCC4u), sm(-.3, .3, p.y)), cover(min(k.x, k.y), .0030) * step(r, WHEEL - .035) * fine);
  // A polished rim inside a black tyre with a tan side.
  let rim = (r - (WHEEL - .044)) / gl;
  over(steely( .66 + .24 * light * sm(.004, -.004, rim + .004) - .26 * light * sm(-.004, .004, rim + .004)), cover(abs(rim), .0135) * fine);
  let d = (r - WHEEL) / gl; let w = .031 * mix(1., 1.65, m.small); let u = clamp(d / w, -1., 1.);
  let v = .5 + .5 * (u * light * .86 + sqrt(1. - u * u) * SUN.z);
  var t = mix(black( v), tan_side( v), sat(.5 + (-.45 * w - d) / size) * fine);
  t = mix(t, mix(hex(0x565C63u), hex(0x959CA4u), sm(-.4, .4, p.y)), m.small);
  over(t, cover(abs(d), w));
  over(steely( .5 + .4 * dot(p, SUN.xy) / .03), fill((r - .030) / gl) * fine);
}
// The pedal stays level.
fn pedal(tip: vec2f, z: f32) {
  let p = plane(here, z) - tip; let body = box2(p, vec2f(.056, .020) * mix(1., 1.3, m.small), .008);
  over(black( .62 + p.y * 16.), fill(body));
  over(mix(hex(0xD96F0Cu), hex(0xF7A63Au), sm(-.008, .008, p.y)), fill(box2(abs(p) - vec2f(.026, 0.), vec2f(.015, .008), .003)) * (1. - m.small));
}
// Leather drawn over a frame: a narrow nose, a dip to sit in, a high back.
fn saddle() {
  let p = plane(here, 0.); let t = (p.x - .140) / .330; let k = sat(t);
  let top = .404 + k * (.004 + k * (-.055 + k * .100)); let foot = .382 - .030 * sq(sin(k * 3.1416)) - .010 * k;
  let o = smax(smax(p.y - top, foot - p.y, .020), (abs(t - .5) - .5) * .330, .034) - .004 * m.small;
  let v = (p.y - foot) / (top - foot);
  var c = blend(.10 + .80 * v, TONES[HIDE], LIGHTS[HIDE]); c = mix(c, LIGHTS[HIDE][1], .45 * bump(v - .74, .11) * sm(.0, .2, t) * sm(1., .8, t));
  c = mix(c, hex(0x2C1206u), .5 * bump(o + .010, .0022) * (1. - m.small));
  over(c, fill(o));
  let nail = length(p - vec2f(.437, .418)) - .0075;
  over(mix(hex(0x8C5A12u), hex(0xF4CF62u), sm(-.006, .006, p.y - .418)), fill(nail) * (1. - m.small));
}
fn render(at: vec2f, px: f32) -> vec4f {
  size = px; bold = mix(1., 1.75, m.small);
  here = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let x = to_world(vec3f(1, 0, 0)).xy; let y = to_world(vec3f(0, 1, 0)).xy; deep = to_world(vec3f(0, 0, 1)).xy;
  let a = rear_up() - .012 * m.warm * sin(m.time * 6.1); let c = cos(a); let s = sin(a);
  M = mat2x2f(x * c - y * s, x * s + y * c);
  back = mat2x2f(M[1].y, -M[0].y, -M[1].x, M[0].x) * (1. / determinant(M));
  sheet = vec4f(0);
  let step_on = -2.05 + m.phase * .4;
  for (var i = 0; i < 21 + min(i32(m.grid), 1); i++) {
    var b = BARS[i];
    if (i == 2) {
      let k = plane(here, -.05) - FOOT; let kr = length(k);
      let e = REAR - FOOT; let el = length(e); let ev = e / el; let across = dot(k, vec2f(-ev.y, ev.x));
      let along = dot(k, ev); let kk = sat(along / el); let ring = abs(length(k - e * kk) - mix(.092, .036, kk));
      let ka = atan2(k.y, k.x) - step_on; let arm = abs(fract(ka * 5. / TAU) - .5) * TAU / 5. * kr;
      over(steely( .55 + .4 * dot(k, SUN.xy) / .09), max(cover(abs(kr - .076), .011), cover(arm, .010) * step(kr, .08)));
      over(mix(hex(0x2A2E33u), hex(0x68707Au), sm(-.4, .6, cos((along * sign(across) - m.phase * .037) * 235.) * (1. - m.small))), cover(ring, .0068 * bold));
    }
    // The cranks: a far one before the wheels, a near one later.
    let far = i < 7; let turn_to = step_on + select(0., 3.1416, far); let z = select(.075, -.075, far);
    let tip = FOOT + .195 * vec2f(cos(turn_to), sin(turn_to));
    if (i == 2 || i == 18) { b = Bar(vec4f(FOOT, z, .0165), vec4f(tip, z, .0125), NO, STEEL); }
    if (i == 2 || i == 19) { pedal(tip, z * 1.9); }
    if (i == 16) { saddle(); }
    bar(b);
    if (i == 2) { for (var j = 0; j < i32(min(m.grid, 1.)) * 2; j++) { wheel(select(FORE, REAR, j == 0)); } }
  }
  return vec4f(sheet.rgb * sheet.a, sheet.a);
}
