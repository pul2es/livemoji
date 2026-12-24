//! name: Pleading
//! char: 🥺
//! kind: face
//! turn: 0.40
//! idle: 3
//! poke: squash=-1.5 act=7 spin=9

fn beg() -> f32 { return clamp(m.act, -.4, .7); }
fn pose() -> mat3x3f { return rz(.025 * m.warm * sin(m.time * .9)) * rx(.05 * m.warm - .10 * beg()); }

// The eyes look at the mouse a little ahead of the head.
fn eye_at() -> vec2f { return vec2f(.368, .010); }
fn gaze() -> vec2f { return vec2f(sin(m.look.x), -sin(m.look.y)) * .085; }
fn eye_r() -> f32 { return .292 * (1. + .20 * beg() + .012 * m.warm * sin(m.time * 2.2)) + .006 * m.small; }

fn feat(p: vec2f) -> f32 {
  let j = beg(); let q = vec2f(abs(p.x), p.y);
  if (p.y > -.30) {
    // Brows that climb towards the middle.
    return arc(q, vec2f(.285, .225 + .07 * j + .05 * m.small), .310, .50, .50, .038, .014 + .014 * m.small) - .004 * m.small;
  }
  // The lip: a small frown with a wave in it that trembles.
  let shake = (.6 * m.warm + 1.6 * abs(m.act)) * .010;
  let y = p.y + .0055 * sin(p.x * 26. + .5) + shake * sin(p.x * 20. + m.time * 27.);
  return arc(vec2f(p.x, y), vec2f(0, -.735), .220, .80, 0., .042, .024) * .95 - .012 * m.small;
}
fn paint(s: Skin) -> vec3f {
  let f = s.f; var t = s; t.par *= .3;
  let hole = press(blush(s.col, f - vec2f(0, .02), .62), t); var col = hole.col * (1. - .24 * m.small * hole.inside);
  let sx = select(1., -1., f.x < 0.); let at = eye_at(); let r = eye_r();
  let e = f - vec2f(at.x * sx, at.y) - gaze() * .35; let d = length(e) - r;
  if (d > .13) { return col; }
  // A socket in the skin, dark above and lit below.
  let up = dot(e, s.up) / r;
  col = mix(col, hex(0xC46406u), sm(.075, -.01, d) * mix(.12, .60, sm(-.7, .8, up)));
  col = mix(col, hex(0xFFF27Au), sm(.034, .0, d) * sm(-.1, -.9, up) * .85);
  // The ball: nearly black above, warm brown light gathers below.
  let i = (e - gaze() * .5) / r; let l = length(i);
  var c = mix(hex(0x1C0803u), hex(0x5A220Au), sm(.30, -.60, i.y));
  c = mix(c, hex(0xC4651Cu), sm(1.05, .10, length((i - vec2f(0, -.70)) / vec2f(.78, .42))) * .80);
  c = mix(c, hex(0x0E0402u), sm(.66, .34, length(i - vec2f(0, .08))) * .85);
  c = mix(c, hex(0x120502u), sm(.78, .98, length(e) / r) * .95);
  // Water along the lower lid; its brim heaves a little.
  let live = (.5 * m.warm + 1.2 * abs(m.act)); let u = e / r;
  let brim = -.77 + .27 * u.x * u.x + .030 * live * sin(u.x * 7. + m.phase) ;
  let w = u.y - brim;
  let inside = sm(.99, .93, length(u));
  c = mix(c, mix(hex(0xC87C48u), hex(0xE6F2FAu), sm(-.02, -.17, w)), sm(.02, -.02, w) * inside * .88);
  c = mix(c, hex(0xFFFDF8u), exp(-sq((w + .016) / .017)) * inside * sm(.72, .30, abs(u.x)) * .95);
  // The sky in the upper curve.
  c = mix(c, hex(0x9A7C96u), sm(.955, .90, l) * sm(.70, .90, length(i - vec2f(0, -.10))) * sm(.15, .9, i.y) * .45);
  // Glints: a big one, a small one across from it, a spark by its side.
  let glow = 1. + .10 * live * sin(m.phase * 2.1);
  let g = i;
  let one = sat(.5 - (length(turn2(g - vec2f(-.29, .37), -.45) / vec2f(1.18, .92)) - (.285 + .09 * m.small) * glow) * r / s.px);
  let two = sat(.5 - (length(turn2(g - vec2f(.34, -.27), -.45) / vec2f(1.2, .9)) - .125 * (2. - glow)) * r / s.px);
  let three = sat(.5 - (length(g - vec2f(.18, .57)) - .045 * glow) * r / s.px);
  c = mix(c, vec3f(1), one * .98);
  c = mix(c, hex(0xFFEBDCu), max(two * .92, three * .85) * (1. - m.small));
  return mix(col, c, sat(.5 - d / s.px));
}
