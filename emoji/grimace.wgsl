//! name: Grimacing
//! char: 😬
//! kind: face
//! turn: 0.42
//! poke: squash=-1.3 act=8 flip=1.7

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// It trembles while touched, and shakes when the teeth chatter.
fn rattle() -> f32 { return hold(.0, .08, .55, .85); }
fn pose() -> mat3x3f {
  return rz((.007 * m.warm + .010 * rattle()) * sin(m.time * 43.)) * ry(.010 * m.warm * sin(m.time * 31.));
}
fn wide() -> f32 { return max(m.act, -.2) + .10 * m.warm + .35 * rattle(); }
// How far the lower row hangs down.
fn drop() -> f32 { return .085 * rattle() * (.5 - .5 * cos(m.flip * TAU * 11.)) + .005 * m.warm * (.5 - .5 * cos(m.time * 37.)); }
// The eyes dart to the left, to the right and back.
fn dart() -> f32 { return -sm(.08, .14, m.flip) + 2. * sm(.34, .40, m.flip) - sm(.64, .74, m.flip); }

const LEVEL = -.345;
fn eye(p: vec2f) -> vec2f { return vec2f(p.x - dart() * .078 - select(.300, -.300, p.x < dart() * .078), p.y - .165 - .02 * wide()); }
fn eyes(p: vec2f) -> f32 { return ellipse(eye(p), vec2f(.112, .148) * (1. + .16 * wide())) - .014 * m.small; }
fn mouth(p: vec2f) -> f32 {
  let g = drop();
  return box2(p - vec2f(0, LEVEL - g * .5), vec2f(.600 + .110 * wide(), .212 + .012 * wide() + g * .5), .175);
}
fn feat(p: vec2f) -> f32 { return min(eyes(p), mouth(p)); }

fn paint(s: Skin) -> vec3f {
  let h = press(s.col, s); var col = h.col * (1. - .22 * m.small * h.inside); let f = s.f;
  let q = eye(h.floor_at); let grow = 1. + .16 * wide();
  col = mix(col, mix(hex(0x421B02u), hex(0x9A5A0Au), sm(.09, -.17, q.y)), sm(.02, -.03, eyes(h.floor_at)) * h.inside);
  col = mix(col, hex(0xFFF6E2u), sm(1.12, .80, length((q / grow - vec2f(-.034, .062)) / vec2f(.033, .040))) * h.inside * step(0., f.y) * (.95 - .75 * m.small));
  let d = mouth(f);
  if (d > .0) { return col; }

  // Two rows of eight on one bow: seen from the front they grow narrower to the sides.
  let at = f + s.par * .022; let v = at.y - LEVEL; let y = max(v, -v - drop()); // above the biting edge of its row
  let bow = asin(clamp(at.x / .74, -.99, .99)); let u = bow / .222;
  let in_ = mouth(at) + .030 + .004 * m.small;
  let side = abs(fract(u) - .5); let slim = .222 * .74 * cos(bow);
  // One tooth: straight sides, a small round at the biting corners.
  let t = vec2f((.5 - side) * slim, y);
  let c = vec2f(.008) - (t - vec2f(.0018, .0048 + .032 * m.small));
  let gap = length(max(c, vec2f(0))) + min(max(c.x, c.y), 0.) - .008;
  let roof = mouth(at + s.up * .045);
  var w = mix(hex(0xFBFBF9u), hex(0xDDE0E6u), sm(.05, .20, y) * select(1., .45, v > -.5 * drop()));
  w = mix(w, hex(0xA9AEBAu), sm(.48, 1.05, abs(bow)) * .85);
  w = mix(w, hex(0x8F93A2u), sm(-.050, .025, roof) * .70);
  w = mix(w, hex(0xB7BCC8u), sm(-.020, .0, gap) * .55 * (1. - m.small));
  w = mix(w, hex(0xA2A6B2u), sm(-.030, .002, in_) * .55);
  w = mix(w, vec3f(1), bump(side, .30) * sm(.95, .55, abs(bow)) * sm(.19, .10, y) * sm(.02, .05, y) * .45 * (1. - m.small));
  var deep = mix(hex(0x8A8790u), hex(0x5A2A12u), sm(.030 + .08 * m.small, .006 + .05 * m.small, y));
  deep = mix(deep, hex(0x4A1C0Cu), sat(drop() * 60.));
  let row = mix(deep, w, sat(.5 - gap / s.px));
  return mix(col, row, sat(.5 - in_ / s.px));
}
