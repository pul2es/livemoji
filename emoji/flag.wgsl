//! name: Flag
//! char: 🚩
//! kind: march
//! zoom: 1.05
//! turn: 0.34
//! idle: 5
//! poke: flip=1.9

const STEP = .58;
const POLE = -.83;      // where the pole stands
const THICK = .042;
const HEAD = .80;       // upper corner of the cloth at the pole
const FOOT = -.38;
const LONG = 1.76;      // from the pole to the tip
fn pose() -> mat3x3f { return rx(.20) * ry(-.16); }
// The hoist: how far down the cloth is, how much of it is still gathered, and the crack
// that runs through it when the wind takes it.
fn low() -> f32 { let f = m.flip; return select(0., .52 * sm(.0, .12, f) * sm(.62, .20, f), f < 1.); }
fn slack() -> f32 { let f = m.flip; return select(0., sm(.0, .12, f) * sm(.76, .56, f), f < 1.); }
fn crack() -> f32 { let f = m.flip; return select(0., sm(.56, .64, f) * exp(-7. * max(f - .64, 0.)) * sm(1., .9, f), f < 1.); }
fn wind() -> f32 { return m.phase + TAU * 3. * m.flip; }
// How far the cloth stands out from its plane; x runs from the pole, 0 to 1 along it.
fn wave(q: vec2f) -> f32 {
  let x = q.x / (1. - .56 * slack()); let k = 1. - exp(-x * x * 5. - x * .8); let s = x + .42 * q.y * (1. - .3 * x);
  return k * ((.150 + .04 * crack() - .055 * slack()) * sin(4.9 * s - 1.0 - wind()) + .026 * sin(9.0 * x + 7.5 * q.y - 2. * wind() + .4));
}
fn droop(x: f32) -> f32 { let k = x * x / (x + .5); return -.06 * k + (.108 + .05 * crack()) * k * sin(4.2 * x + .55 - wind()); }
// Along the cloth from the pole, up from its middle line.
fn plan(p: vec3f) -> vec2f { let x = p.x - POLE; return vec2f(x, p.y - (HEAD + FOOT) * .5 + low() - droop(max(x, 0.))); }
fn edge(q: vec2f) -> f32 {
  let half = (HEAD - FOOT) * .5; let l = LONG * (1. - .56 * slack());
  return max((abs(q.y) - half * (1. - q.x / l)) * .95, -q.x);
}
fn cloth(p: vec3f) -> f32 { let q = plan(p); return max(edge(q), abs(p.z - wave(q)) - .010); }
fn pole(p: vec3f) -> f32 {
  let q = p - vec3f(POLE, 0, 0);
  let bar = min(cyl(q + vec3f(0, .06, 0), THICK + .022 * m.small, .90, .014), cyl(q - vec3f(0, .835, 0), .064, .016, .010));
  return min(bar, length(q - vec3f(0, .915, 0)) - .082);
}
// Two rings hold the cloth.
fn rings(p: vec3f) -> f32 {
  let y = p.y - (HEAD + FOOT) * .5 + low(); let q = vec3f(p.x - POLE, abs(y) - .52, p.z);
  return length(vec2f(length(q.xz) - THICK - .010, q.y)) - .016;
}
fn map(p: vec3f) -> f32 { return min(cloth(p), min(pole(p), rings(p))); }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = plan(p); let metal = min(pole(p), rings(p));
  if (metal < cloth(p)) {
    let u = h.n.x + .12 * h.n.y;
    var c = mix(lin(0x565D68u), lin(0xAFB8C4u), sm(-.98, -.55, u));
    c = mix(c, vec3f(1), bump(u + .36, .20)); c = mix(c, lin(0x2B313Du), bump(u - .34, .22) * .88);
    c = mix(c, lin(0xA9B6C6u), sm(.58, .92, u));
    if (p.y > .84) {
      // The knob mirrors the sky, a dark horizon and the ground.
      let y = h.r.y;
      c = mix(lin(0x3A414Eu), lin(0x98A3B2u), sm(-.10, -.9, y)); c = mix(c, lin(0x2A303Cu), bump(y + .16, .15) * .9);
      c = mix(c, lin(0xC9D4E1u), sm(-.02, .35, y)); c = mix(c, lin(0x7F93AEu), sm(.55, .98, y));
      c = mix(c, vec3f(1), lamp(h.r, normalize(vec3f(-.45, .62, .64)), vec2f(.20, .16), .14));
    }
    let near = sm(.05, .0, abs(q.y) - .60) * sm(.02, .046, p.x - POLE);
    return c * mix(vec3f(.34, .33, .38), vec3f(1), h.ao) * mix(vec3f(1), vec3f(.95, .50, .48), near * .8);
  }
  // Satin: the light lies along the folds.
  let n = h.n * sign(h.n.z + 1e-4); let d = edge(q);
  // Fine folds that fan out from the upper corner; too shallow to bend the outline.
  let fan = atan2(q.y - .62, q.x + .12); let far = length(q - vec2f(-.12, .62));
  let w = dot(n, normalize(vec3f(-.66, .42, .62))) + (.055 * sin(fan * 21. + 2.2 * far - wind()) + .030 * sin(fan * 37. - 1.5 * far + .8)) * sm(.1, .6, far) * sm(1.9, .9, far) * (1. - m.small);
  var c = mix(lin(0x6A040Au), lin(0x98070Eu), sm(-.05, .32, w)); c = mix(c, lin(0xC91218u), sm(.24, .54, w));
  c = mix(c, lin(0xEB3630u), sm(.52, .80, w)); c = mix(c, lin(0xFF8C7Cu), sm(.78, .98, w) * .80);
  c *= mix(.86, 1.06, sm(-.6, .5, q.y));
  // The hems, sewn down with a seam.
  let seam = max(bump(d + .050, .0045), bump(q.x - .085, .0045) * step(d, -.050));
  c *= 1. + (.16 * max(bump(d + .040, .005), bump(q.x - .075, .005) * step(d, -.04)) - .46 * seam) * (1. - m.small);
  c *= mix(vec3f(.55, .40, .42), vec3f(1), sm(.035, .10, q.x));
  return c * mix(vec3f(.45, .3, .3), vec3f(1), h.ao);
}
