//! name: Sparkles
//! char: ✨
//! kind: march
//! zoom: 1.05
//! turn: 0.55
//! poke: squash=-.8 hop=1.6 act=6 flip=0.95

const STEP = .8;
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.1)); }
fn burst() -> f32 { return sq(sin(m.flip * TAU * .5)) * step(m.flip, .9999); }
// Middle and size of the three.
fn star(i: i32) -> vec3f {
  if (i == 0) { return vec3f(.195, -.02, .99); }
  if (i == 1) { return vec3f(-.585, .56, .50 + .03 * m.small); }
  return vec3f(-.50, -.59, .43 + .05 * m.small);
}
// The point as a star sees it, and the size of that star.
fn place(p: vec3f, i: i32) -> vec4f {
  let s = star(i); let big = i == 0;
  let f = m.flip; let turn = f * f * f * (f * (f * 6. - 15.) + 10.) * TAU * select(-.5, .5, big);
  // They twinkle one after the other; in the burst they fly apart, smaller, and swell back.
  var k = 1. + m.warm * .08 * sin(m.time * 4. - f32(i) * 2.1);
  k *= 1. - burst() * select(.22, .20, big) + .08 * (m.act - .3 * burst());
  let c = s.xy * (1. + select(.07, 0., big) * burst());
  k *= s.z;
  return vec4f(turn2(p.xy - c, turn) / k, p.z / k, k);
}
// Each side is a hyperbola: a full middle that runs out into needles.
fn flat(p: vec2f) -> f32 {
  let e = .055 + .050 * m.small;
  let q = sqrt(vec2f(sq(p.x / .82), p.y * p.y) + .0006 + .006 * exp(-dot(p.xy, p.xy) * 30.)) + e;
  let k = e * (1. + e) + .003;
  let g = 2. * (q.x * q.y - k) / length(vec2f(q.y / .82, q.x)) * .7;
  return g - .028;
}
fn one(p: vec3f) -> f32 { return sqrt(p.z * p.z + .0008) * .8 + flat(p.xy); }
fn map(p: vec3f) -> f32 {
  var d = 1e3;
  for (var i = 0; i < 3; i++) { let q = place(p, i); d = min(d, max(one(q.xyz), length(q.xyz) - 1.06) * q.w); }
  return d;
}
fn shade(h: Hit) -> vec3f {
  var p = vec4f(0); var lo = 1e3;
  for (var i = 0; i < 3; i++) { let q = place(h.p, i); let d = one(q.xyz) * q.w; if (d < lo) { lo = d; p = q; } }
  // Full of light: a gold rim, a clear body, palest above the middle. The lamp only tints it.
  let deep = sm(.0, .20, -flat(p.xy)); let q = p.xy - vec2f(-.03, .06);
  let w = -.12 * m.small + sm(-.75, 1., h.key) * .42 + deep * .42 + .42 * exp(-dot(q, q) * 14.) + .10 * sm(-.6, .6, p.y) + .12 * burst();
  var c = mix(lin(0xDC6600u), lin(0xFFA80Au), sm(0., .35, w));
  c = mix(c, lin(0xFFD02Au), sm(.28, .62, w));
  c = mix(c, lin(0xFFE95Eu), sm(.58, .92, w));
  return mix(c, lin(0xFFFBCCu), sm(.86, 1.28, w));
}
