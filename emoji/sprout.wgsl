//! name: Sprout
//! char: 🌱
//! kind: march
//! zoom: 1.15
//! turn: 0.36
//! poke: squash=-.6 act=9

const STEP = .72;
const FOOT = -1.0;
const FORK = vec3f(.05, .06, .0);
fn pose() -> mat3x3f { return rx(.10); }
// How low it ducks; below 0 it stretches.
fn duck() -> f32 { return clamp(m.act, -.30, .75); }
fn sway() -> f32 { return m.warm * (.060 * sin(m.time * 2.1) + .025 * sin(m.time * 3.7)); }
// Undoes the bending of the plant.
fn upright(p: vec3f) -> vec3f {
  let h = max(p.y - FOOT, 0.); let k = .22 * duck();
  return vec3f(p.x - sway() * h * h, p.y + h * k / (1. - k), p.z);
}
// Two leaves at once: the one that rises to the right in x, the one that spreads to the left in y.
// At the size of text they open like a V. For each its distance, 0..1 along, -1..1 across, and the distance to its outline.
struct Leaves { d: vec2f, vein: vec2f, along: vec2f, across: vec2f, rim: vec2f }
const L = vec2f(.98, .96);
const W = vec2f(.318, .287);
fn flap() -> f32 { return .40 * duck() + .04 * m.warm * sin(m.time * 4.2); }
fn leaves(p: vec3f) -> Leaves {
  let q = p - FORK; let a = mix(vec2f(1.42, .37), vec2f(1.02, .74), m.small) - flap(); let c = cos(a); let s = sin(a); let side = vec2f(q.x, -q.x);
  let x = c * side + s * q.y; let t = c * q.y - s * side;
  let u = x / L; let k = saturate(u);
  // Bent in the plane of the picture and tipped back, so that we look upon the face.
  let v = t + vec2f(.58, .74) * (1. - .85 * m.small) * k * k - vec2f(.04, .10) * k; let z0 = q.z - vec2f(.16, .10) * k;
  let y = .92 * v - .39 * z0; let z = .39 * v + .92 * z0 - .55 * y * y;
  // Widest before the middle, drawn out to a fine tip, after a short stalk.
  let j = saturate((u - .07) / .93);
  let w = W * (3.62 - .7 * m.small) * pow(j + .0001, vec2f(1.15)) * (1. - max(u, j)) * (1.35 - .42 * j * j) + .022 * (1. - k) + .03 * m.small * (1. - k);
  let e = (abs(y) - w) * .80;
  let far = max(e, max(-x, x - L - .03));
  let thick = .020 * smoothstep(vec2f(-.01), vec2f(.13), -far) + .012 * exp(-900. * y * y) * (1. - k);
  let h = abs(z) - thick; let o = max(far, vec2f(0)); let i = max(h, vec2f(0));
  let d = sqrt(o * o + i * i) + min(max(far, h), vec2f(0)) - .0075 + .0065 * k * k * k;
  // Where the point lies along the bent rib.
  let g = vec2f(.04, .10) - 2. * vec2f(.58, .74) * k;
  return Leaves(d, u + y * g / (L * (1. + g * g)), u, y / max(w, vec2f(.01)), far);
}
fn mid(y: f32) -> f32 { let j = sat((y - FOOT) / (FORK.y - FOOT)); return mix(-.04, FORK.x, j) + .20 * j * (1. - j); }
fn stem(p: vec3f) -> f32 {
  let y = clamp(p.y, FOOT - .1, FORK.y); let j = (y - FOOT) / (FORK.y - FOOT);
  let d = length(p - vec3f(mid(y), y, 0)) * .96 - mix(.064, .040, j) - .028 * m.small;
  return smax(d, FOOT - p.y + .25 * p.x, .02);
}
fn map(at: vec3f) -> f32 {
  let p = upright(at); let l = leaves(p).d;
  return smin(smin(stem(p), l.x, .035), l.y, .035);
}
fn shade(h: Hit) -> vec3f {
  let p = upright(h.p); let b = leaves(p); let l = b.d; let k = select(vec2f(1, 0), vec2f(0, 1), l.y < l.x);
  let u = dot(b.along, k); let v = dot(b.across, k); let e = dot(b.rim, k);
  let w = sm(-.7, 1., h.key);
  var stalk = mix(lin(0x2F8A10u), lin(0x86CF2Au), w); stalk = mix(stalk, lin(0xC6F070u), sm(.7, 1., w) * .6);
  // Side veins run forward from the rib; the blade swells between them.
  let f = dot(b.vein, k) * 8. - abs(v) * 1.7; let r = abs(fract(f) - .5);
  let on = sm(.02, .12, u) * sm(1., .80, u) * sm(1.02, .75, abs(v)) * (1. - m.small);
  let vein = sm(.44, .5, r) * on; let swell = (fract(f) - .5) * sm(.5, .40, r) * on;
  let t = w + swell * .42 - v * .16 - .12 * u;
  var g = mix(lin(0x0D5A12u), lin(0x2E9A1Au), sm(.10, .50, t));
  g = mix(g, lin(0x74CB28u), sm(.42, 1.0, t));
  g = mix(g, lin(0x9ADA58u), vein * .40);
  g = mix(g, lin(0xC6EF8Cu), exp(-sq(v / .070)) * sm(1., .5, u) * .75);
  g = mix(g, lin(0x9ADC40u), exp(-sq(e / .012)) * .35);
  g += vec3f(.75, 1., .45) * lamp(h.r, normalize(vec3f(-.35, .60, .70)), vec2f(.30, .10), .45) * .30;
  let c = mix(stalk, g, sm(-.004, .02, stem(p) - min(l.x, l.y)) * sm(.0, .10, u));
  return c * mix(vec3f(.35, .50, .25), vec3f(1), h.ao);
}
