//! name: Moon
//! char: 🌙
//! kind: march
//! zoom: 1.035
//! turn: 0.5
//! poke: squash=-1 hop=1.5 act=8 flip=1.7

const STEP = .66;
// Rocks like a cradle, less and less.
fn rock() -> f32 { let f = 1. - m.flip; return .50 * sin(m.flip * TAU * 2.) * f * sqrt(f); }
fn pose() -> mat3x3f { return rz(rock() + .07 * m.warm * sin(m.time * 1.8)) * ry(.12) * rx(-.05); }
const HOLE = vec2f(.330, .260);
const MID = vec2f(.045, .035);   // so that the picture is well filled
// Across, the crescent is a blade with a soft crest near its inner edge; it is as wide as
// the two circles allow, so the horns get sharp by themselves.
fn map(p: vec3f) -> f32 {
  let q = p.xy - MID;
  let a = .985 - length(q); let b = length(q - HOLE) - .850 + .05 * m.small;
  let w = (a + b) * .5; var t = (a - b) * .5;
  let k = max(w, .02); t -= .24 * k * sat(1. - t * t / (k * k));
  let z = abs(p.z) * 1.15;
  let round = length(vec2f(t, z)); let sharp = sqrt(t * t + .0016) + z * .72;
  return mix(round, sharp, .42) - w - .004;
}
fn shade(h: Hit) -> vec3f {
  let w = sm(-.70, .97, h.key); let glow = sat(m.act * 1.5 + .12 * m.warm);
  var c = mix(lin(0xCF6E04u), lin(0xFBB51Eu), sm(.0, .45, w));
  c = mix(c, lin(0xFFD848u), sm(.38, .82, w));
  c = mix(c, lin(0xFFEB88u), sm(.74, 1., w));
  c = mix(c, lin(0xD97E10u), pow(h.edge, 2.5) * mix(.60, .15, w));
  c = mix(c, lin(0xFFFCE2u), lamp(h.r, normalize(vec3f(-.58, .66, .48)), vec2f(.30, .03), .22) * .8);
  return c * (1. + .16 * glow) + vec3f(.10, .06, .03) * glow;
}
