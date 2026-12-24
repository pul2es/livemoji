//! name: Loud crying
//! char: 😭
//! kind: face
//! turn: 0.42
//! idle: 6
//! poke: squash=-2.4 hop=1.4 act=7 spin=16

fn sob() -> f32 { return m.warm * (.55 + .45 * sin(m.time * 2.6)) + 1.2 * abs(m.act); }
fn shiver() -> f32 { return sob() * sin(m.time * 19.); }
fn pose() -> mat3x3f { return rz(.016 * shiver()) * rx(-.03 * sob()); }
fn eyes(p: vec2f) -> f32 {
  return arc(vec2f(abs(p.x), -p.y), vec2f(.405, -.300 - .012 * sob()), .200, .98, -.16, .049, .022);
}
fn wail(p: vec2f) -> f32 {
  let j = min(sob(), 1.5);
  let o = (length((p - vec2f(0, -.450)) / vec2f(.265 + .010 * j, .285 + .030 * j)) - 1.) * .27;
  return smax(o, -(p.y - (-.655 - .026 * j - .55 * p.x * p.x)), .13);
}
fn feat(p: vec2f) -> f32 {
  let brow = arc(vec2f(abs(p.x), p.y), vec2f(.285, .240 + .02 * sob()), .310, .48, .46, .038, .015);
  return min(min(eyes(p), brow), wail(p));
}
// Water: a round stream from the lid to the chin that swells in waves and gathers at the end.
fn wave(y: f32) -> f32 { return sin(y * 17. + m.phase) + .5 * sin(y * 29. + m.phase * 1.7 + 1.); }
// A gush swings out around the mouth.
fn mid(y: f32) -> f32 { return .425 + .15 * clamp(m.act, 0., .5) * sm(.05, -.35, y); }
fn water(p: vec2f, h: f32) -> f32 {
  let q = vec3f(abs(p.x) - mid(p.y), p.y, h * 1.35);
  let w = 1. + .80 * clamp(m.act, -.25, .5) + .06 * m.small;
  let y = clamp(q.y, -.665, .22);
  let r = (.112 + .040 * sm(-.30, -.70, y) + .0070 * wave(y)) * w;
  return length(q - vec3f(0, y, 0)) - r;
}
fn glass(col: vec3f, s: Skin) -> vec3f {
  var h = .130; var near = 1e3; var d = 0.;
  let k = .85 / sqrt(1. + dot(s.par, s.par));
  for (var i = 0; i < 18; i++) {
    d = water(s.f - s.par * h, h); near = min(near, d);
    if (d < .0008 || h <= 0.) { break; }
    h = max(h - d * k, 0.);
  }
  let a = sat(1. - (near - .001) / s.px);
  if (a <= 0.) { return col; }
  let f = s.f - s.par * h; let e = vec2f(.003, 0);
  let g = vec3f(water(f + e.xy, h), water(f + e.yx, h), water(f, h + e.x)) - water(f, h);
  // The slope, stood up on the ball.
  let up = vec3f(s.f, sqrt(max(1. - dot(s.f, s.f), 0.))); let side = vec3f(g.xy, 0.);
  let n = to_world(normalize(side - up * dot(side, up) + up * max(g.z, 0.)));
  let edge = 1. - sat(n.z); let x = abs(f.x) - mid(f.y);
  // Clear water: light where it leaves the lid, deeper on its way, light again where it gathers.
  var c = mix(hex(0x6FCDFFu), hex(0x1C8CF2u), sm(.10, -.40, f.y));
  c = mix(c, hex(0x5CCEFFu), sm(-.40, -.72, f.y) * .90);
  // Ripples run down it, bent by the flow.
  let b = sin((f.y - 9. * x * x) * 17. + m.phase);
  c = mix(c, hex(0xA6E6FFu), sm(-1., 1., b) * .26 * sm(.05, -.12, f.y) * (1. - m.small));
  // A deep wall on both sides with a line of light within it.
  c = mix(c, hex(0xB9EEFFu), bump(edge - .30, .12) * .45);
  c = mix(c, hex(0x1268CCu), sm(.42, .95, edge) * .85);
  c = mix(c, hex(0xD2F8FFu), sm(-.30, -.85, n.y) * sm(.10, .45, edge) * sm(1., .72, edge) * .70);
  c = mix(c, hex(0x1C6FC4u), sm(.085, .0, eyes(f)) * .75);
  // A long window on the side of the light, running out to a point at both ends.
  let l = x * select(1., -1., f.x < 0.) + .042;
  let v = sm(.006, -.008, abs(l) - .014 * sm(.03, -.12, f.y) * sm(-.62, -.30, f.y)) * sm(.03, -.05, f.y) * sm(-.62, -.40, f.y);
  c = mix(c, hex(0xF2FDFFu), v * .85);
  return mix(col, c, a);
}
fn paint(s: Skin) -> vec3f {
  let f = s.f;
  var thin = s; thin.par *= mix(.25, 1., sm(-.04, -.12, f.y));
  let hole = press(blush(s.col, f, .40), thin); var col = hole.col * (1. - .24 * m.small * hole.inside); let fl = hole.floor_at;
  if (hole.inside > 0. && f.y < -.1) {
    // Warm dark throat; the tongue rises out of it, round and lit from above.
    var c = mix(hex(0x451005u), hex(0x8A3412u), sm(-.30, -.68, f.y));
    let tongue = (length((fl - vec2f(0, -.70)) / vec2f(.19, .20)) - 1.) * .19;
    c *= mix(.62, 1., sm(.0, .070, tongue));
    var tc = mix(hex(0xD02F3Eu), hex(0xFF6A70u), sm(-.70, -.52, fl.y));
    tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .045, .030) * sm(-.70, -.52, fl.y) * .75);
    tc = mix(tc, hex(0xB81F38u), sm(-.030, .004, tongue) * .55);
    c = mix(c, tc, sat(.5 - tongue / s.px));
    let tf = f + s.par * .022;
    let te = smax(wail(tf) + .015, -(tf.y - (-.270 - .30 * tf.x * tf.x)), .025);
    c = mix(c, c * .50, sm(.060, 0., te));
    // Enamel: shaded by the lip above, a cool edge below.
    var wc = mix(hex(0xCDD0D4u), hex(0xFBFBFAu), sm(.0, .055, -wail(tf + s.up * .018)));
    wc = mix(hex(0xD3D6DAu), wc, sat(sm(.0, .030, -te) * .75 + .25 + .5 * m.small));
    c = mix(c, wc, sat(.5 - te / s.px));
    col = mix(col, c, hole.inside * sat(.5 - (wail(f) + .010) / s.px));
  }
  if (abs(f.x) < .20) { return col; }
  col = mix(col, hex(0xD0680Au), sm(.055, -.05, water(f + s.up * .030, 0.)) * .52 * sm(.03, -.10, f.y) * sat(.5 + eyes(f) / s.px));
  let wet = glass(col, s);
  // The lid stays in front: the water comes from under it.
  let lid = eyes(f) - .014 * m.small;
  return mix(wet, col, max(sat(.5 - lid / s.px), sm(-.01, .01, f.y - .115)));
}
