//! name: Dizzy
//! char: 😵‍💫
//! kind: face
//! turn: 0.40
//! idle: 1.1
//! poke: squash=-1.6 spin=16

const K = .0235;
fn pose() -> mat3x3f {
  return rz(.07 * m.warm * sin(m.time * 1.1) + .012 * min(m.spin, 14.) * sin(m.time * 7.)) * rx(.06 * m.warm * sin(m.time * 1.7));
}
// The outer end of a spiral runs out thinner over its last quarter turn.
fn wide(t: f32, t1: f32) -> f32 { return .0365 * mix(.50, 1., sm(0., 1.8, t1 - t)); }
fn spiral(at: vec2f, turn: f32) -> f32 {
  let p = turn2(at, -turn); let t0 = 1.7; let t1 = mix(14.2, 11.4, m.small); let k = K * mix(1., 1.24, m.small);
  let r = length(p); let ph = atan2(p.y, p.x);
  // The nearest winding, or the last one that the stroke has.
  var t = ph + TAU * floor((r / k - ph) / TAU + .5);
  t -= TAU * step(t1, t); t += TAU * step(t, t0);
  let far = max(t, r / k); let d = abs(r - k * t) * far / sqrt(far * far + 1.) - wide(t, t1);
  return min(d, min(length(p - k * t0 * vec2f(cos(t0), sin(t0))) - wide(t0, t1), length(p - k * t1 * vec2f(cos(t1), sin(t1))) - wide(t1, t1)));
}
fn wave(p: vec2f) -> f32 {
  var x = clamp(p.x, -.40, .40); let am = .036 + .02 * min(m.spin / 14., 1.);
  let steps = max(4, i32(m.grid));
  for (var i = 0; i < steps; i++) {
    let a = x * 11. + m.phase * 1.3; let y = -.545 + am * sin(a); let dy = am * 11. * cos(a);
    x = clamp(x + ((p.x - x) + (p.y - y) * dy) / (1. + dy * dy) * .8, -.40, .40);
  }
  return length(p - vec2f(x, -.545 + am * sin(x * 11. + m.phase * 1.3))) - .047 * (1. - (.50 - .28 * m.small) * sm(.18, .40, abs(x)));
}
fn feat(p: vec2f) -> f32 {
  if (p.y < -.36) { return min(wave(p), .2); }
  // Neither spiral reaches the middle, so one is enough for each half.
  return spiral(vec2f(.385 - abs(p.x), p.y - .10), m.phase + select(0., 1.1, p.x > 0.));
}
fn paint(s: Skin) -> vec3f { var t = s; t.par *= .5; let h = press(s.col, t); return h.col * (1. - .26 * m.small * h.inside); }
