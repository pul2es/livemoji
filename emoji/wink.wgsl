//! name: Wink
//! char: 😉
//! kind: face
//! turn: 0.42
//! poke: squash=-1.9 hop=2.4 flip=0.8

const OPEN = vec2f(-.345, .110);
const SHUT = vec2f(.350, .095);
// 0 while the eye is shut, 1 while a click holds it open.
fn wide() -> f32 { return sm(0., .24, m.flip) * sm(.80, .52, m.flip); }
fn pose() -> mat3x3f { return rz(.045 * m.warm * sin(m.time * 1.1) - .20 * sm(0., .35, m.flip) * sm(1., .45, m.flip)); }
fn oval(p: vec2f) -> f32 { return ellipse(p, vec2f(.128, .180)) - .014 * m.small; }
fn brows(p: vec2f) -> f32 {
  let w = wide();
  // One up, the other low over the wink.
  let up = arc(p, vec2f(-.375, .210), .310, .64, -.12, .043, .015);
  return min(up, arc(p, vec2f(.390, .085 + .10 * w), .300, .58, .16, .040, .014));
}
fn feat(p: vec2f) -> f32 {
  let w = wide(); let q = p - SHUT;
  // The lids part: the arc unbends while it fills up to the oval.
  let shut = arc(q, vec2f(0, -.190), .215, .98, -.06, .051, .026);
  let k = 2.9 * (1. - w) * (1. - w); let slope = 2. * k * clamp(q.x, -.2, .2);
  let lids = ellipse(vec2f(q.x, q.y + (k * q.x * q.x - .025 * (1. - w))), mix(vec2f(.215, .048), vec2f(.128, .180), w)) / sqrt(1. + slope * slope);
  let d = min(oval(p - OPEN), mix(shut, lids - .008 * m.small, sm(0., .3, w)));
  // A closed smile that climbs towards the wink.
  let s = arc(vec2f(p.x, -p.y), vec2f(.015, .045), .350, .86 + .08 * m.small, .20, .062 + .012 * m.small, .027 + .010 * m.small);
  return min(min(d, brows(p)), s);
}
fn paint(s: Skin) -> vec3f {
  // Thin strokes are shallower than the eye.
  var t = s; t.par *= mix(.25, 1., sm(.035, -.01, oval(s.f - OPEN)));
  t.par = mix(t.par, s.par, wide() * step(0., s.f.x)) * select(1., .45, brows(s.f) < .03);
  let h = press(blush(s.col, s.f, .5), t); var col = h.col * (1. - .28 * m.small * h.inside); let f = h.floor_at;
  let a = f - OPEN; let b = f - SHUT; let q = select(b, a, f.x < 0.);
  let on = select(sm(.25, .8, wide()), 1., f.x < 0.);
  // Eyes are deeper than the rest, with a warm glow low down and one glint.
  let e = mix(hex(0x421B02u), hex(0x9A5A0Au), sm(.10, -.20, q.y)) * (1. - .25 * m.small);
  col = mix(col, e, sm(.02, -.03, oval(q)) * on * h.inside);
  col = mix(col, hex(0xFFF6E2u), sm(1.12, .80, length((q - vec2f(-.040, .080)) / vec2f(.038, .046))) * select(sm(.6, .95, wide()), 1., f.x < 0.) * h.inside * (.95 - .65 * m.small));
  return col;
}
