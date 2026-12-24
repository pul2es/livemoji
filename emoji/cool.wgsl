//! name: Cool
//! char: 😎
//! kind: face
//! turn: 0.42
//! poke: squash=-2.2 hop=2.4 act=6 flip=0.95

const HIGH = .085;
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * .9)); }
fn feat(p: vec2f) -> f32 {
  // A smile that is a little higher on one side.
  let q = turn2(p - vec2f(.02, -.115 - .02 * m.act), -.10);
  return arc(vec2f(q.x, -q.y), vec2f(0), .430, .88, 0., .056, .021) - .012 * m.small;
}
// The glasses jump off the nose on a click.
fn worn(p: vec2f) -> vec2f { return turn2(p - vec2f(0, .175 + .28 * m.act), -.14 * m.act); }
fn at_lens(p: vec2f) -> vec2f { return vec2f(abs(p.x) - .412, p.y); }
// One rounded curve without a straight piece, wider at the brow than below.
fn lens(p: vec2f) -> f32 {
  let q = at_lens(p); let y = q.y - .10 * q.x; const N = 2.7;
  let r = vec2f(.318, .240); let u = max(abs(vec2f((q.x - .06 * y) / (1. + .36 * y), y)) / r, vec2f(1e-4));
  let k = pow(pow(u.x, N) + pow(u.y, N), 1. / N);
  return (k - 1.) / length(pow(u / k, vec2f(N - 1.)) / r) * .97;
}
fn rim() -> f32 { return .044 + .012 * m.small; }
fn frame(p: vec2f) -> f32 {
  let b = arc(p, vec2f(0, .010), .125, .95, 0., .034, .036) - .008 * m.small;
  return smin(lens(p) - rim(), b, .07);
}
// The arms are measured along the round of the head. Seen from the front they run
// off its edge; when it turns their round ends come into view at the ears.
fn arms(p: vec2f) -> f32 {
  let around = asin(min(abs(p.x) / sqrt(max(1. - sq(p.y + .175), .05)), 1.));
  return seg(vec2f(around, p.y), vec2f(.78, .150), vec2f(1.60 - .255 * sm(.02, .25, abs(R[0].z)), .125)) - .039;
}
fn tall(p: vec2f) -> f32 {
  let k = sat(min(-frame(p), lens(p)) / .024);
  return sqrt(1. - sq(1. - k)) * .020;
}
fn paint(s: Skin) -> vec3f {
  var thin = s; thin.par *= .5;
  let h = press(s.col, thin); var col = h.col * (1. - .26 * m.small * h.inside); let f = worn(s.f); let high = s.par * HIGH;
  let shade = min(frame(f + s.up * .050), arms(f + s.up * .025));
  col = mix(col, hex(0xC8660Au), sm(.080, -.045, shade) * .55);
  // The arm, then the side wall of the front, then the front itself.
  let arm = arms(f - high * .35);
  col = mix(col, mix(hex(0x07080Cu), hex(0x4A5060u), sm(.10, .19, f.y)), sat(.5 - arm / s.px));
  var side = 1e3;
  for (var i = 0; i < 6; i++) { side = min(side, frame(f - high * (.3 + .7 * f32(i) / 5.))); }
  col = mix(col, hex(0x050609u), sat(.5 - side / s.px));
  let t = f - high; let d = frame(t);
  if (d > s.px) { return col; }
  let l = lens(t); let q = at_lens(t); let e = vec2f(.003, 0);
  // Glossy frame, round across.
  let g = vec2f(tall(t + e.xy) - tall(t - e.xy), tall(t + e.yx) - tall(t - e.yx)) / .006;
  let n = to_world(normalize(vec3f(-g + t * .25, 1.)));
  let r = reflect(vec3f(0, 0, -1), n);
  var c = mix(hex(0x08090Du), hex(0x2A2D38u), sm(-.2, .9, r.y));
  c = mix(c, hex(0xC9D3E2u), lamp(r, normalize(vec3f(-.25, .85, .5)), vec2f(.9, .07), .20) * .70);
  // Curved lenses hold a sky that slides as the head turns.
  let sx = sign(t.x);
  let ln = to_world(normalize(vec3f(q.x * sx * .55 + t.x * .12, q.y * .95, 1.)));
  let sky = mix(q.y * .78, ln.y, .42) + .10 * ln.x;
  var k = mix(hex(0x07090Fu), hex(0x18243Au), sm(-.20, .02, sky));
  k = mix(k, hex(0x3163A8u), sm(-.05, .16, sky));
  k = mix(k, hex(0x9CCBFFu), sm(.09, .26, sky));
  k *= mix(.55, 1., sm(.0, .035, -l));
  // A quiet slanting sheen with one crisp edge, the sign of flat glass.
  let slant = q.x * sx * .8 + q.y * .5 - ln.x * .5;
  k += vec3f(.55, .75, 1.) * sm(.10, .09, slant) * sm(-.16, .10, slant) * mix(.02, .17, sm(-.2, .2, q.y));
  // The glint of a click runs over both lenses.
  let run = mix(-1.35, 1.35, m.flip); let across = t.x + t.y * .45 - run;
  k += vec3f(1.) * (sm(.13, .07, abs(across)) * .75 + sm(.035, .01, abs(across - .21)) * .5);
  c = mix(c, k, sat(.5 - l / s.px));
  return mix(col, c, sat(.5 - d / s.px));
}
