//! name: Lock
//! char: 🔒
//! kind: march
//! zoom: 1.055
//! turn: 0.42
//! poke: squash=-1.2 flip=1.7

const STEP = .95;
const MID = vec3f(0, -.42, 0);      // middle of the body
const SIZE = vec3f(.700, .510, .235);
const LEG = .405;                   // from the middle to a leg of the shackle
const BEND = .325;                  // where its arch begins
const THICK = .100;
fn pose() -> mat3x3f {
  let f = m.flip; let snap = exp(-sq((f - .80) / .05)) * sin((f - .80) * 90.);
  return rz(.022 * m.warm * sin(m.time * 2.2) + .035 * snap) * rx(.17) * ry(-.24);
}
// How far the shackle has sprung up, and how far it has swung: the tangent of half the angle.
fn lift() -> f32 {
  let f = m.flip; let on = sm(.02, .10, f) * sm(.79, .73, f);
  return .165 * on + .035 * sm(.04, .10, f) * sm(.20, .10, f) + .02 * m.warm * (.5 - .5 * cos(m.time * 3.));
}
fn swing() -> f32 { let f = m.flip; return .44 * sm(.13, .34, f) * sm(.70, .52, f); }
// A milled block: small round corners, a narrow polished edge.
fn body(p: vec3f) -> f32 {
  let q = p - MID; let e = .030;
  let w = vec2f(box2(q.xy, SIZE.xy, .075), abs(q.z) - SIZE.z) + e;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
// The shackle turns about its left leg.
fn shackle(p: vec3f) -> f32 {
  let a = swing(); let t = vec2f(1. - a * a, 2. * a) / (1. + a * a);
  let h = vec3f(p.x + LEG, p.y - lift(), p.z);
  let q = vec3f(h.x * t.x + h.z * t.y - LEG, h.y - BEND, h.z * t.x - h.x * t.y);
  let arch = length(vec2f(length(q.xy) - LEG, q.z));
  let foot = select(-.75, -.36, q.x > 0.);
  let leg = length(vec3f(abs(q.x) - LEG, min(q.y - foot - .04, 0.), q.z));
  return select(leg, arch, q.y > 0.) - THICK - .025 * m.small;
}
fn map(p: vec3f) -> f32 { return min(body(p), shackle(p)); }
fn keyhole(q: vec2f) -> f32 {
  let k = .78 * (1. + .55 * m.small); let p = q / k;
  let slot = smax(abs(p.x) - .026 - .10 * (.05 - p.y), abs(p.y + .080) - .090, .012);
  return min(length(p - vec2f(0, .050)) - .066, slot) * k;
}
// Polished steel: a pale sky, a dark horizon, a grey floor.
fn bar(h: Hit) -> vec3f {
  let y = h.r.y - .25 * h.r.x;
  var c = mix(lin(0x59616Eu), lin(0xB4BCC8u), sm(-.25, -.95, y));
  c = mix(c, lin(0x2C323Du), bump(y + .16, .17) * .9);
  c = mix(c, lin(0xDCE4EEu), sm(-.04, .30, y)); c = mix(c, lin(0x8FA2BCu), sm(.50, .98, y));
  c = mix(c, vec3f(1), lamp(h.r, normalize(vec3f(-.72, .10, .66)), vec2f(.13, 1.8), .16) * .95);
  c = mix(c, lin(0x3A414Eu), lamp(h.r, normalize(vec3f(.55, .0, .80)), vec2f(.12, 1.4), .34) * .45);
  return mix(c, lin(0xE4EAF2u), lamp(h.r, normalize(vec3f(.95, .0, .10)), vec2f(.12, 1.4), .22) * .8);
}
// Brass by brightness: olive brown, ochre, straw, pale light.
fn brass(v: f32) -> vec3f {
  var c = mix(lin(0x33210Au), lin(0x7E5A16u), sm(.0, .28, v));
  c = mix(c, lin(0xBE9230u), sm(.20, .50, v)); c = mix(c, lin(0xE3BE58u), sm(.42, .70, v));
  c = mix(c, lin(0xF8E49Eu), sm(.66, .88, v)); return mix(c, lin(0xFFFCF0u), sm(.86, 1.06, v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = p - MID;
  if (shackle(p) < body(p)) {
    let c = bar(h);
    // Low on the legs it mirrors the brass.
    let low = p.y - MID.y - SIZE.y;
    return mix(c, c * vec3f(1., .78, .42), sm(.22, .02, low) * .7) * mix(vec3f(.25, .24, .28), vec3f(1), h.ao) * mix(.45, 1., sm(.0, .07, low));
  }
  let flat_ = max(abs(h.nl.x), max(abs(h.nl.y), abs(h.nl.z)));
  // Brushed from side to side: the light spreads up and down into broad soft bands.
  let a = select(p.x, p.z, abs(h.nl.x) > .7);
  let brush = (noise(vec2f(a * 1.6 + 9., p.y * 125.)) + noise(vec2f(a * .9, p.y * 57.)) - 1.) * (1. - m.small);
  let u = q.x + 1.5 * (h.n.x + .24) + .10 * q.y;
  var v = .52 + .28 * bump(u + .34, .17) + .12 * bump(u + .28, .42) - .24 * bump(u - .30, .24) + .10 * bump(u - .66, .12) + .16 * q.y;
  v = mix(v, .80 - .25 * bump(u - .2, .3), sm(.6, .9, h.n.y));
  v = mix(v, select(.62, .32, h.n.x > 0.) + .16 * q.y, sm(.6, .9, abs(h.nl.x)));
  v += brush * .075;
  // The polished edge.
  let e = .30 + .75 * sm(-.1, .85, h.key) + .25 * bump(h.nl.x - .6, .3) * sm(.5, .2, abs(h.nl.y));
  v = mix(e, v, sm(.90, .985, flat_));
  if (h.nl.y > .6) { let d = length(vec2f(abs(q.x) - LEG, q.z)) - THICK - .022; v = mix(v, .02, sat(.5 - d / .008)); }
  var c = brass(v * mix(.35, 1., h.ao));
  if (q.z > .2) {
    let f = q.xy - vec2f(0, -.02); let d = keyhole(f); let up = to_local(vec3f(0, 1, 0)).xy;
    // A fine lit rim, darkness, and a little of the wall inside.
    let lit = dot(f, vec2f(.5, -.85)) / max(length(f), .02);
    c = mix(c, brass(.55 + .45 * lit), sm(.015, .008, d));
    let wall = keyhole(f + to_local(vec3f(0, 0, 1)).xy * -.10);
    c = mix(c, mix(lin(0x140B04u), lin(0x5E3F10u), sat(.5 + wall / .012)), sat(.5 - d / .006));
  }
  return c;
}
