//! name: Broken heart
//! char: 💔
//! kind: march
//! zoom: 1.09
//! turn: 0.36
//! poke: squash=-.8 hop=.8 flip=2

const STEP = .62;
const SIZE = .94;
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 1.1)) * rx(-.45 * m.look.y); }
// How far the halves stand apart: 1 at rest, 0 while a click holds them together.
fn apart() -> f32 {
  let f = m.flip; let gone = sm(0., .20, f) * sm(.62, .615, f);
  let back = sat((f - .615) / .385); let spring = 1. - exp(-back * 9.) * cos(back * 15.);
  return select(1. - gone, mix(spring, 1., sm(.7, 1., back)), f > .615);
}
fn beat() -> f32 { return .075 * bump(m.flip - .34, .035) + .050 * bump(m.flip - .46, .04) - .02 * bump(m.flip - .20, .03); }
// The crack: x for every height, a line with five straight pieces.
fn crack(y: f32) -> f32 {
  return dot(abs(vec4f(y) - vec4f(0.4250, 0.0850, -0.2850, -0.6200)), vec4f(0.7031, -0.8122, 0.6769, -0.3683)) + (-0.1187) + 0.3390 * y;
}
// A point as its half (-1 left, 1 right) sees it.
fn own(at: vec3f, side: f32, a: f32) -> vec3f {
  let shake = m.warm * sin(m.time * 31. + side * 1.2) * .012 * a;
  let q = at / (SIZE * (1. + beat())); let foot = vec2f(.0, -1.);
  return vec3f(turn2(q.xy - vec2f(side * .040 * (1. + .5 * m.small) * a, 0) - foot, side * (.056 * a) + shake) + foot, q.z);
}
// heart3 of depth .58 whose lobe runs straight on past the notch, so that a half has a
// clean corner there instead of a piece of the round notch. Whole, it is heart3 itself.
fn lobed(p: vec3f, side: f32, a: f32) -> f32 {
  let s = p.x * side; let e = .002 + .10 * p.z * p.z; let k0 = .10 - 3. * sat(1. - a); let x = max(s, k0);
  let w0 = sqrt(x * x + e); let dw = x / w0; let w = min(w0 + (s - x) * dw, 1.05);
  let y = p.y - (w * (1.5295 + w * (.4071 * w - 1.4184)) - .0214);
  let h = select(1.0222 + .1855 * w - .2489 * w * w, .65, y > 0.);
  let q = vec3f(p.x, y / h, p.z / .58); let k = length(q);
  let g = vec3f(q.x - q.y / h * (1.5295 + w * (1.2213 * w - 2.8368)) * dw * side, q.y / h, q.z / .58);
  return k * (k - 1.) / max(length(g), 1e-3);
}
fn side_of(at: vec3f) -> f32 { return select(-1., 1., at.x > crack(at.y / SIZE) * SIZE); }
// How far inside the half the point lies, seen from the broken face. The face slants a
// little, so that it shows from the front.
fn face(p: vec3f, side: f32, a: f32) -> f32 {
  return (crack(p.y) - p.x) * side * .77 + (.088 * (p.z + .10) + .024 * m.small) * min(a, 1.);
}
fn map(at: vec3f) -> f32 {
  let a = apart(); let side = side_of(at); let p = own(at, side, a); let d = lobed(p, side, a);
  if (a < .004) { return d * SIZE; }
  return smax(d, face(p, side, a), .034 * sat(a * 3.)) * SIZE;
}
fn shade(h: Hit) -> vec3f {
  let a = apart(); let side = side_of(h.p); let p = own(h.p, side, a); let up = h.n.y - .10 * h.n.x;
  let cut = face(p, side, a); let body = lobed(p, side, a);
  // Light and rim are those of the whole heart.
  var c = lin(0xFF3527u);
  c = mix(c, lin(0xFF5040u), exp(-dot(p.xy + vec2f(0, .30), p.xy + vec2f(0, .30)) / .16) * .60);
  c = mix(c, lin(0xE01208u), sm(.03, .30, h.edge) * sm(.10, -.35, up));
  c = mix(c, lin(0x980500u), sm(.16, .85, h.edge) * sm(.0, -.45, up));
  let lobe = sm(.03, .30, abs(p.x));
  c = mix(c, lin(0xFF8A80u), sm(.12, .66, up) * mix(.35, 1., lobe) * .90);
  c = mix(c, lin(0xFFF1EFu), sm(.44, .80, up) * lobe * .92);
  c = mix(c, lin(0xFF8A80u), sm(.12, .34, h.edge) * sm(-.25, .15, up) * sm(.55, .25, up) * .55);
  let rim = sm(.345, .455, h.edge) * sm(-.62, -.05, up);
  c = mix(c, mix(lin(0xC40D03u), lin(0xDE2A1Cu), sm(.55, .95, h.edge)), rim);
  // The broken face: flat pieces, those that look up are lighter.
  if (a > .004) {
    var f = mix(lin(0x8C0703u), lin(0xC81F14u), sm(-.60, .60, h.n.y));
    f = mix(f, f * .70, sm(.2, -.9, p.y));
    c = mix(c, f, sm(-.012, .004, cut - body) * sat(a * 4.));
  }
  // Before it breaks a fine line runs down from the notch.
  let run = m.flip; if (run < .62 && run > .5) {
    let line = sm(.016, .004, abs(p.x - crack(p.y))) * sm(-.02, .06, p.y - mix(.85, -1.1, sat((run - .52) / .085)));
    c = mix(c, lin(0x7E0502u), line);
  }
  return c * mix(vec3f(.85, .60, .58), vec3f(1), h.ao);
}
