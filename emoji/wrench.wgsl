//! name: Wrench
//! char: 🔧
//! kind: free
//! zoom: 1.06
//! turn: 0.42
//! poke: flip=1.5 squash=-.4

const STEP = .88;
const JAW = vec2f(0, .800);
const RING = vec2f(0, -1.000);
const LEAN = .262;      // the jaw stands 15 degrees off the shaft
// Two strokes to the right, each let go again; the last one springs a little past.
fn stroke() -> f32 {
  let f = m.flip;
  let a = sm(.0, .20, f) * sm(.42, .26, f); let b = sm(.42, .62, f) * sm(.84, .68, f);
  return .50 * max(a, b) - .07 * sin(sat((f - .80) / .20) * TAU) * sm(1., .82, f) * step(f, .9999);
}
fn pose() -> mat3x3f {
  return rz(.785 - stroke() + .03 * m.warm * sin(m.time * 2.1)) * rx(.20) * ry(-.30 + .09 * m.warm * sin(m.time * 1.6));
}
// It stands back while it turns, so that it stays in the picture.
var<private> away: f32;
fn set_up() { away = 1. + .34 * sm(0., .5, abs(stroke())); }

fn head(p: vec2f) -> f32 {
  let q = turn2(p - JAW, LEAN);
  let round_ = ellipse(q - vec2f(0, .004), vec2f(.445, .462));
  // Flat sides hold the nut, the throat between them has round corners.
  let slot = box2(q - vec2f(0, .400), vec2f(.176 + .015 * m.small, .535), .090);
  return smax(smax(round_, q.y + .05 * abs(q.x) - .405, .05), -slot, .014);
}
fn shaft(p: vec2f) -> f32 {
  let y = p.y; let w = .124 + .045 * sm(-.1, .55, y) + .022 * sm(-.2, -.85, y) + .040 * m.small;
  return max(abs(p.x) - w, abs(y + .20) - .62) * .97;
}
// A hole with twelve corners.
fn hole(p: vec2f) -> f32 {
  let q = p - RING; let a = abs(fract(atan2(q.x, q.y) / (TAU / 12.) + .5) - .5) * (TAU / 12.);
  return length(q) * cos(.5236 - a) - .163 - .02 * m.small;
}
fn ring(p: vec2f) -> f32 { return length(p - RING) - .278; }
// Along the shaft a hollow with round ends.
fn hollow(p: vec2f) -> f32 {
  let y = clamp(p.y, -.52, .24); return length(p - vec2f(0, y)) - .062 - .040 * sm(-.1, .5, p.y);
}
// A forged edge: half thickness h, rounding e.
fn forged(d: f32, z: f32, h: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - h) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
fn map(p0: vec3f) -> f32 {
  let p = p0 * away; let q = p.xy;
  let e = head(q); let a = forged(e, p.z, .080, .020);
  let b = forged(shaft(q), p.z, .060 + 1.2 * min(e, 0.) - .028 * sm(.012, -.022, hollow(q)) * (1. - m.small), .032);
  let c = max(forged(ring(q), p.z, .125, .034), -min(hole(q), (hole(q) + .108 - abs(p.z)) * .7071));
  return smin(smin(a, b, .034), c, .060) / away;
}
// What chrome sees: a warm floor, a dark horizon, a white window, a cold sky.
fn chrome(u: f32) -> vec3f {
  var c = mix(lin(0x8A7A74u), lin(0x37383Fu), sm(-1., -.50, u));
  c = mix(c, lin(0x7C8593u), sm(-.46, -.12, u)); c = mix(c, lin(0xB9C3CFu), sm(-.14, .12, u));
  c = mix(c, lin(0xF6F9FCu), sm(.10, .34, u)); c = mix(c, lin(0xA9C2DFu), sm(.40, .70, u));
  return mix(c, lin(0x6E8DB2u), sm(.70, 1., u));
}
fn shade(h: Hit) -> vec3f {
  let s = to_world(h.p).xy; let along = dot(s, vec2f(-.7071, .7071)); let across = dot(s, vec2f(.7071));
  let run = m.warm * sin(m.time * 1.9) * .30 + sin(m.flip * TAU) * .5;
  let u = .62 * h.r.y - .52 * h.r.x + .20 * across + .10 * sin(along * 3.1 + 1.2 + run * 3.);
  var c = chrome(u);
  // The flat faces are ground: a wide soft sheen that slides as they turn.
  // Each end takes the light for itself, from its upper left to its foot.
  let o = to_world(vec3f(h.p.xy * away - RING, 0.)).xy;
  let w = along + (.30 + 1.1 * dot(o, vec2f(-.5, .85))) * sm(-.70, -.76, h.p.y * away) + .45 * across - 1.4 * (h.n.x + .27) + 1.4 * h.n.y + run;
  var f = mix(lin(0x595E68u), lin(0x8E98A7u), sm(-1.25, -.55, w));
  f = mix(f, lin(0x6E7988u), bump(w + .10, .26) * .7); f = mix(f, lin(0xF3F7FBu), bump(w - .74, .44));
  f = mix(f, lin(0xD8E1EBu), bump(w + .58, .22)); f = mix(f, lin(0x8FA6C2u), sm(1.1, 1.6, w) * .8);
  f = mix(f, lin(0xC2CCD8u), .40 * m.small);
  c = mix(c, f, sm(.90, .985, abs(h.nl.z)));
  // The floor of the hollow is left rough from the forge.
  let floor_ = sm(-.016, -.030, hollow(h.p.xy * away)) * (1. - m.small);
  c = mix(c, lin(0x68717Eu) * (.80 + .5 * sm(-.7, .5, w)) * (1. + .10 * (noise(h.p.xy * 90.) - .5)), floor_ * .75);
  c *= mix(vec3f(.26, .25, .28), vec3f(1), h.ao);
  return c;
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
