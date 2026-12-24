//! name: Hammer
//! char: 🔨
//! kind: free
//! zoom: 1.06
//! turn: 0.42
//! poke: flip=1.25

const STEP = .82;
const EYE = vec2f(.0, .770);     // middle of the head, where the shaft goes through
const BLOW = .40;                // when it strikes
// Back over the shoulder, down, a jolt, and home.
fn swing() -> f32 {
  let f = m.flip; let b = f - BLOW;
  let strike = -.62 * sm(.0, .28, f) + .92 * sq(sat((f - .29) / (BLOW - .29))) - .30 * sm(.62, 1., f);
  return strike + step(0., b) * .16 * exp(-b * 13.) * sin(b * -75.) * sm(1., .9, f);
}
fn pose() -> mat3x3f {
  return rz(.71 + swing() + .035 * m.warm * sin(m.time * 2.1)) * rx(.37) * ry(-.52 + .08 * m.warm * sin(m.time * 1.5));
}
var<private> away: f32;          // it stands back while it swings, to stay in the picture
var<private> shift: vec3f;       // the middle of the thing
var<private> fly: f32;           // the way of the sparks, 0 when there are none
fn set_up() {
  shift = to_local(vec3f(-.100 - .10 * sm(.05, .3, swing()), .045, 0.));
  away = 1. + .22 * sm(0., -.55, swing()) + .44 * sm(0., .34, swing()) + .05 * m.warm;
  fly = select(0., (m.flip - BLOW) / .24, m.flip > BLOW && m.flip < BLOW + .24);
}
// ---- Wood: oval, thin under the head, a belly for the hand and a flared end.
fn shaft(p: vec3f) -> f32 {
  let y = p.y;
  let r = .116 - .024 * sm(.55, .22, y) + .032 * sm(.25, -.45, y) - .014 * sm(-.50, -.88, y) + .028 * sm(-.88, -1.14, y) + .02 * m.small;
  let d = (length(vec2f(p.x, p.z * 1.22)) - r) * .84;
  return max(smax(d, -1.235 - y, .09), y - .990);
}
// ---- Steel.
fn head(p: vec3f) -> f32 {
  let q = vec3f(p.xy - EYE, p.z); let x = q.x;
  // Neck and striking face, turned on a lathe.
  let r = length(q.yz - vec2f(.015, 0));
  let neck = max(r - .108 - .040 * sm(-.34, -.50, x) + .6 * max(x + .20, 0.), max(-.55 - x, x + .02)) * .9;
  let c = vec2f(r - .188, abs(x + .585) - .090);
  let face = max(max(c.x, c.y), (c.x + c.y + .032) * .7071);
  // Cheeks and claw are one forging: a block around the eye runs out into a bow that
  // thins to the tips, chamfered all along, split by a narrow wedge.
  let o = q.xy - vec2f(.06, -.480); let a = atan2(max(o.x, 0.), o.y); let t = sat(a / 1.18);
  let bow = max(abs(length(o) - .500) - mix(.140, .014, pow(t, .85)) - .025 * m.small, max((a - 1.18) * .48, -o.x));
  let side = smin(box2(q.xy, vec2f(.170, .195), .035), bow, .13);
  let wide = abs(q.z) - .146 - .030 * sm(.15, .70, x);
  let split = (.120 * (t - .24) - abs(q.z)) * .95;
  let claw = max(max(max(side, wide), (side + wide + .038) * .7071), split);
  return smin(smin(claw, neck, .07), smin(face, neck, .03), .01);
}
fn sparks(p: vec3f) -> f32 {
  if (fly <= 0. || fly > .86) { return 9.; }
  let q = vec3f(p.x - EYE.x + .70, abs(p.y - EYE.y - .015) - .20, p.z) / 1.5;
  // Streaks, pointed at both ends.
  let d = vec3f(-.10, .33, .05); let o = q - d * (.15 + .60 * sqrt(fly)); let l = length(d); let v = dot(o, d) / l; let w = .015 + .12 * (1. - fly * fly);
  return (length(o - d * v / l) - .30 * (w - .012) * (1. - abs(v) / w) + max(abs(v) - w, 0.) * .5) * 1.2;
}
fn map(p0: vec3f) -> f32 {
  let p = p0 * away + shift; return min(min(head(p), shaft(p)), sparks(p)) / away;
}
fn chrome(u: f32) -> vec3f {
  var c = mix(lin(0x8A7A74u), lin(0x37383Fu), sm(-1., -.50, u));
  c = mix(c, lin(0x7C8593u), sm(-.46, -.12, u)); c = mix(c, lin(0xB9C3CFu), sm(-.14, .12, u));
  c = mix(c, lin(0xF6F9FCu), sm(.10, .34, u)); c = mix(c, lin(0xA9C2DFu), sm(.40, .70, u));
  return mix(c, lin(0x6E8DB2u), sm(.70, 1., u));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p * away + shift; let s = to_world(h.p).xy;
  if (sparks(p) < .004) { return mix(lin(0xF07A08u), lin(0xFFE55Au), sm(.3, .95, h.n.z)); }
  if (shaft(p) < head(p)) {
    let w = dot(h.n, normalize(vec3f(.30, .62, .62)));
    var c = mix(lin(0x6B3C16u), lin(0xB9803Fu), sm(-.45, .30, w)); c = mix(c, lin(0xDDAE6Cu), sm(.15, .72, w));
    c = mix(c, lin(0xF1D09Au), sm(.62, .98, w));
    // Year rings cut lengthwise, and fine pores.
    let x = p.x + .45 * p.z; let g = noise(vec2f(x * 34. + 2.2 * noise(vec2f(p.y * 1.3, 4.)), p.y * 1.1 + 7.));
    let f = noise(vec2f(x * 130., p.y * 5.));
    c *= mix(vec3f(1), vec3f(.80, .70, .56), (sm(.46, .74, g) * .95 + .35 * sm(.55, .9, f)) * (1. - m.small));
    c = mix(c, lin(0xFFF0D2u), .5 * bump(dot(h.n, normalize(vec3f(.50, .62, .60))) - 1., .035));
    c = mix(c, lin(0x4A230Cu), .72 * exp(-max(EYE.y - .200 - p.y, 0.) / .045));
    // On top the end grain, held by a steel wedge.
    if (p.y > .985) {
      c = mix(lin(0xAA7A45u), lin(0xCB9D66u), .5 + .5 * sin(length(vec2f(p.x + .16, p.z)) * 150.) * (1. - m.small));
      c = mix(lin(0xD5DBE2u), c, sat(.5 + (max(abs(p.z) - .013, abs(p.x) - .078)) / .006));
    }
    return c * mix(vec3f(.40, .28, .20), vec3f(1), h.ao);
  }
  let run = m.warm * sin(m.time * 1.9) * .35;
  let u = .62 * h.r.y - .30 * h.r.x + .25 * dot(s - vec2f(-.5, .5), vec2f(-.2, .8)) + run;
  var c = chrome(u);
  // The cheeks are ground flat: a soft sheen that slides.
  let w = -.17 + 1.5 * dot(s - vec2f(-.32, .32), vec2f(.15, .95)) - 1.3 * (h.n.x + .13) + 1.2 * (h.n.y + .55) + run;
  var f = mix(lin(0x4C515Bu), lin(0x7F8998u), sm(-.50, .12, w)); f = mix(f, lin(0xE9EFF5u), bump(w - .44, .30));
  f *= 1. + .07 * (noise(vec2f(p.x * 6., p.y * 150.)) - .5) * (1. - m.small);
  c = mix(c, f, sm(.86, .97, abs(h.nl.z)) * sm(-.24, -.14, p.x));
  return c * mix(vec3f(.26, .25, .28), vec3f(1), h.ao);
}

// ---- A solid like those of `march`, with a marcher of its own that compiles faster.
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, ao: f32, edge: f32 }
// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.); set_up();
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false;
  let steps = 120 + none; let fine = clamp(px * .15, .0004, .0015);
  for (var i = 0; i < steps; i++) {
    if (t > 4.) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * STEP;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    if (h < fine) { hit = true; t += min(h, 0.); break; }
    t += h;
  }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.;
  // The slope from four looks around the point, then the open air above it from five.
  let known = abs(t - air.y) < .015; let looks = select(9, 4, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0007, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  n = normalize(g); let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, n, w, reflect(vec3f(0, 0, -1), w), air.x, 1. - sat(w.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
