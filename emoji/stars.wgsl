//! name: Star struck
//! char: 🤩
//! kind: face
//! turn: 0.42
//! poke: squash=-2.4 hop=2.4 act=6 flip=0.95

const HIGH = .072;
const FIFTH = TAU / 5.;
fn pose() -> mat3x3f { return rz(.035 * m.warm * sin(m.time * .8)); }
// Two fifths of a turn, a little too far, and back: ends where it began.
fn spin() -> f32 {
  let x = m.flip; if (x >= 1.) { return 0.; }
  return 2. * FIFTH * (1. - exp(-6. * x) * cos(9. * x) * (1. - x * x * x));
}
fn swell() -> f32 { return 1. + .35 * m.act + .035 * m.warm * sin(m.time * 5.) + .06 * m.small; }
fn in_star(p: vec2f) -> vec2f {
  let s = select(1., -1., p.x < 0.);
  return turn2(p - vec2f(.395 * s, .185), s * (.16 + spin())) / swell();
}
// Five points. One side of a point is measured, and its mirror image across
// the dent is blended in, so that the dents are as round as the tips.
fn flank(q: vec2f, tip: vec2f, e: vec2f) -> f32 {
  let k = q - tip; let h = sat(dot(k, e) / dot(e, e));
  return length(k - e * h) * sign(k.y * e.x - k.x * e.y);
}
fn star2(p: vec2f) -> f32 {
  var a = atan2(p.x, p.y); a = abs(a - FIFTH * floor(a / FIFTH + .5));
  let q = length(p) * vec2f(sin(a), cos(a)); let u = vec2f(sin(FIFTH * .5), cos(FIFTH * .5));
  let tip = vec2f(0, .268 + .045 * m.small); let e = (.142 - .040 * m.small) * u - tip;
  return smin(flank(q, tip, e), flank(2. * dot(q, u) * u - q, tip, e), .060);
}
fn star(p: vec2f) -> f32 { return star2(in_star(p)) * swell() - .054 + .012 * m.small; }
fn feat(p: vec2f) -> f32 {
  let o = (length((p - vec2f(0, -.27)) / vec2f(.50, .45)) - 1.) * .45;
  return smax(o, p.y - (-.265 + .16 * p.x * p.x), .07);
}
fn paint(s: Skin) -> vec3f {
  let hole = press(s.col, s); var col = hole.col; let f = s.f; let fl = hole.floor_at;
  if (hole.inside > 0.) {
    // Warm dark throat; the tongue rises out of it, round and lit from above.
    var c = mix(hex(0x451005u), hex(0x8A3412u), sm(-.36, -.66, f.y));
    let tongue = (length((fl - vec2f(0, -.73)) / vec2f(.29, .21)) - 1.) * .21;
    c *= mix(.62, 1., sm(.0, .075, tongue));
    var tc = mix(hex(0xD02F3Eu), hex(0xFF6A70u), sm(-.73, -.54, fl.y));
    tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .050, .034) * sm(-.73, -.54, fl.y) * .75);
    tc = mix(tc, hex(0xB81F38u), sm(-.030, .004, tongue) * .55 + bump(fl.x, .022) * sm(-.55, -.55-.12, fl.y) * .30);
    c = mix(c, tc, sat(.5 - tongue / s.px));
    let tf = f + s.par * .022;
    let te = smax(feat(tf) + .012, -(tf.y - (-.400 + .16 * tf.x * tf.x)), .022);
    c = mix(c, c * .50, sm(.060, 0., te));
    // Enamel: shaded by the lip above and towards the corners, a cool edge below.
    var wc = mix(hex(0xCDD0D4u), hex(0xFBFBFAu), sm(.0, .055, -feat(tf + s.up * .018)));
    wc = mix(hex(0xD3D6DAu), wc, sat(sm(.0, .030, -te) * .75 + .25 + .5 * m.small));
    c = mix(c, wc, sat(.5 - te / s.px));
    col = mix(col, c, hole.inside * sat(.5 - (feat(f) + .010) / s.px));
  }
  if (f.y < -.35) { return col; }
  col = mix(col, hex(0xD0680Au), sm(.080, -.05, star(f + s.up * .060)) * .62);
  let high = s.par * HIGH; var side = 1e3;
  for (var i = 1; i <= 8; i++) { side = min(side, star(f - high * f32(i) / 8.)); }
  col = mix(col, mix(hex(0x9A2004u), hex(0xD2500Au), sm(.05, .45, f.y)), sat(.5 - side / s.px));
  let t = f - high; let d = star(t);
  if (d > s.px) { return col; }
  let c0 = vec2f(.395 * select(1., -1., t.x < 0.), .185); let y = t.y - c0.y;
  // Red candy glass: a light inside, deep in the foot, a warm edge where it meets the sky.
  let o = vec2f(t.x - c0.x, y + .03);
  var h = mix(hex(0xE02303u), hex(0xFF4A10u), sm(-.26, -.02, y)); h = mix(h, hex(0xFF7A14u), sm(-.02, .26, y));
  h = mix(h, hex(0xFF8A30u), exp(-dot(o, o) / .010) * .60);
  h = mix(h, hex(0xAE1503u), sm(-.075, .0, d) * sm(.14, -.16, y) * .85);
  h = mix(h, hex(0xDE3A04u), sm(-.050, -.012, d) * sm(-.10, .10, y) * .85);
  // The window keeps an even way from the outline, crisp above, and melts away downwards.
  h = mix(h, hex(0xFFEBB8u), sm(-.032, -.046, d) * pow(sm(-.06, .25, y), 1.4) * .95 * (1. - .6 * m.small));
  h = mix(h, hex(0xFFB436u), bump(d + .011, .012) * mix(.10, .85, sm(-.20, .16, y)) * (1. - .8 * m.small));
  return mix(col, h, sat(.5 - d / s.px));
}
