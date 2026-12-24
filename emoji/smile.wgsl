//! name: Smile
//! char: 😊
//! kind: face
//! turn: 0.42
//! poke: squash=-2.6 hop=3.2 act=9

fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * .8) + .05 * m.act * sin(m.time * 16.)); }
fn joy() -> f32 { return m.act + .45 * m.warm; }
fn feat(p: vec2f) -> f32 {
  let j = joy(); let q = vec2f(abs(p.x), p.y);
  var d = arc(q, vec2f(.365, -.075 + .02 * j), .200, .98, 0., .047, .024);
  d = min(d, arc(q, vec2f(.40, .115 + .075 * j), .300, .68, .16, .039, .014 + .010 * m.small));
  // Two circles cut the mouth out. Past its corners the way to them is what
  // counts, or their shade would run up the cheeks.
  let lo = -.215 - .03 * j; let hi = .085 + .075 * j; let r = .290 + .04 * j;
  let low = length(p - vec2f(0, lo)) - r; let top = .400 - length(p - vec2f(0, hi));
  let up = (r * r - .16 + (hi - lo) * (hi - lo)) / (2. * (hi - lo));
  let tip = length(q - vec2f(sqrt(r * r - up * up), lo + up));
  let s = max(smax(low, top, .03), mix(-1., tip - .015, step(0., min(low, top))));
  return min(d, s - .012);
}
fn paint(s: Skin) -> vec3f {
  var t = s;
  // Thin strokes are shallower than the mouth.
  t.par *= select(.3, 1., s.f.y < -.13);
  let h = press(blush(s.col, s.f, .66 + .22 * joy()), t);
  // The mouth is a little redder than the strokes, and glows low down.
  let deep = sm(-.13, -.17, s.f.y) * h.inside;
  return h.col * (1. - .26 * m.small * h.inside) * mix(vec3f(1), mix(vec3f(.98, .80, .70), vec3f(.98, .84, .72), sm(-.20, -.50, h.floor_at.y)), deep);
}
