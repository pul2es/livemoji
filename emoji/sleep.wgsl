//! name: Sleeping
//! char: 😴
//! kind: face
//! turn: 0.42
//! poke: squash=-2.2 hop=2.4 act=6 flip=1.3

// Slow breath, 0 in the still picture.
fn breath() -> f32 { return m.warm * sin(m.time * 1.7); }
// Startled: one eye springs open, looks, and falls shut again.
fn awake() -> f32 { return sm(.0, .10, m.flip) * sm(.90, .68, m.flip); }
// It looks up only halfway, so that the eyes stay clear of the letters.
fn pose() -> mat3x3f {
  return rz(.05 + .025 * breath() - .05 * awake()) * rx(.035 * breath() - .08 * awake() + .5 * max(-m.look.y, 0.));
}

fn lids(p: vec2f) -> f32 {
  return arc(vec2f(abs(p.x), -p.y), vec2f(.395, -.150), .222, .96, 0., .050, .022);
}
fn mouth(p: vec2f) -> f32 {
  let b = breath() - .8 * awake();
  return ellipse(p - vec2f(0, -.445), vec2f(.135 + .010 * b, .150 + .034 * b));
}
fn feat(p: vec2f) -> f32 {
  // The lid of the eye that opens draws in, or its ends would stick out.
  return min(lids(p) + .075 * awake() * sm(.05, -.05, p.x), mouth(p));
}

// One round stroke: bar, slant, bar.
fn thick() -> f32 { return .165 - .035 * m.small; }
fn zed(p: vec2f) -> f32 {
  let q = select(p, -p, p.y < 0.); let v = vec2f(.34 + .08 * m.small, .40);
  // Soft in the inner corner only: around the outer one it would swell.
  let k = .09 * sm(.18, .38, length(q - v)) + 1e-4;
  return smin(seg(q, vec2f(-v.x, v.y), v), seg(q, -v, v), k) - thick();
}
// Three of them rise from the brow, each larger than the last; in text a single bold one.
// Gives the distance, how far from the middle of the stroke (0..1), and the height in the letter.
fn letters(p: vec2f) -> vec3f {
  var at = array(vec3f(.030, .315, .150), vec3f(.185, .580, .225), vec3f(.535, .495, .350));
  if (m.small > .5) { at[2] = vec3f(.350, .480, .57); at[1] = at[2]; at[0] = at[2]; }
  var l = vec3f(1e3);
  for (var i = 0; i < 3; i++) {
    let a = at[i]; let t = m.warm * sin(m.time * 1.7 - f32(i) * 1.1);
    let k = a.z * (1. + .05 * t + .25 * m.act);
    let z = turn2(p - a.xy - vec2f(.010, .022) * t, -.16 * (1. - m.small) + .08 * t) / k; let d = zed(z);
    if (d * k < l.x) { l = vec3f(d * k, 1. + d / thick(), z.y); }
  }
  return l;
}
fn paint(s: Skin) -> vec3f {
  let f = s.f;
  var thin = s; thin.par *= mix(.25, 1., sm(-.16, -.24, f.y));
  let hole = press(blush(s.col, f, .50), thin); var col = hole.col * (1. - .22 * m.small * hole.inside);
  if (hole.inside > 0. && f.y < -.2) {
    let c = mix(hex(0x521408u), hex(0xA44020u), sm(-.36, -.58, hole.floor_at.y));
    col = mix(col, c, hole.inside * sat(.5 - (mouth(f) + .012) / s.px));
  }
  // The eye that opens: its lower lid stays, the upper one lifts.
  let o = awake();
  if (o > .01 && f.x < 0.) {
    let r = vec2f(.180, .014 + .171 * o);
    // While it is a slit it follows the curve of the lid.
    let c = f - vec2f(-.395, -.110 + r.y + 2.9 * (1. - o * o) * sq(f.x + .395));
    let d = ellipse(c, r);
    col = mix(col, hex(0x552B00u), sat(.5 - d / s.px) * sm(.0, .12, o));
    let w = d + .024 + .022 * sm(-.2, 1., c.y / r.y); let iris = length(c - vec2f(.015, .165 - r.y)) - .098;
    var e = mix(hex(0xD8D6DCu), hex(0xFFFFFFu), sm(.0, .07, -w));
    e = mix(e, mix(hex(0x7A3E0Cu), hex(0x2E1503u), sm(-.10, .08, c.y)), sat(.5 - iris / s.px));
    e = mix(e, vec3f(1), sat(.5 - (length(c - vec2f(-.020, .205 - r.y)) - .031) / s.px));
    // Nearly shut it is all lashes, or the white would look like a grin.
    col = mix(col, e, sat(.5 - w / s.px) * sm(.30, .55, o));
  }
  // The letters float before the face, so they keep to the screen and only drift with the head.
  let q = s.q; if (q.y < .1 || q.x < -.3) { return col; }
  let lean = vec2f(sin(m.look.x), -sin(m.look.y));
  let p = q - lean * vec2f(.05, .12) + vec2f(.10, 0) * max(lean.y, 0.);
  let back = (vec2f(.008, -.030) - lean * .07) * (1. - .8 * m.small);
  // One loop for the side walls, the shade, the front and its slope: compiled only once.
  var side = 1e3; var shade = 1e3; var l = vec3f(1e3); var g = vec2f(0);
  let count = max(12, i32(m.grid));
  for (var i = 0; i < count; i++) {
    let axis = select(vec2f(0, 1), vec2f(1, 0), i < 10) * (1. - 2. * f32(i & 1));
    var o = axis * .004;
    if (i < 6) { o = -back * f32(i + 1) / 6.; } else if (i == 6) { o = vec2f(-.006, .050) + lean * .05; } else if (i == 7) { o = vec2f(0); }
    let v = letters(p + o);
    if (i < 6) { side = min(side, v.x); } else if (i == 6) { shade = v.x; } else if (i == 7) { l = v; } else { g += axis * v.x / .008; }
  }
  col = mix(col, hex(0xDC8A10u), sm(.055, -.04, shade) * .55);
  col = mix(col, hex(0x0A2F92u), sat(.5 - side / s.px));
  // A nearly flat front, light above and deep below, with a soft turned edge.
  let b = g * sm(.35, 1., l.y); let to_key = dot(b, vec2f(-.30, .95));
  var c = mix(hex(0x1450D6u), hex(0x3F93FFu), sm(-.55, .55, l.z));
  c = mix(c, hex(0x0C3CB4u), sm(.25, 1., -to_key) * .8);
  c = mix(c, hex(0xBFE4FFu), sm(.22, .62, to_key) * (.9 - .4 * m.small));
  return mix(col, c, sat(.5 - l.x / s.px));
}
