//! name: Red heart
//! char: ❤️
//! kind: march
//! zoom: 1.09
//! turn: 0.42
//! idle: 1
//! poke: squash=-1.2 hop=1.4 act=5

const STEP = .58;
fn pose() -> mat3x3f { return rz(.025 * m.warm * sin(m.time * 1.1)) * ry(.06 * m.warm * sin(m.time * .8)); }
// Lub-dub, then rest. Both beats start and end at nothing, so any phase is right.
fn beat() -> f32 {
  let x = fract(m.phase / .95);
  let b = m.warm * (.045 * exp(-sq(x - .22) / .006) + .028 * exp(-sq(x - .48) / .008)) + .22 * m.act;
  // Many clicks at once must not swell it out of its picture.
  return min(b, min(1.095 * sqrt(m.squash), (2.06 / m.squash - 1.) / .97) - 1.);
}
fn inner(at: vec3f) -> vec3f { return at / (.965 * (1. + beat())); }
fn map(at: vec3f) -> f32 { return heart3(inner(at), .58) * .965 * (1. + beat()); }
fn shade(h: Hit) -> vec3f {
  let p = inner(h.p); let up = h.n.y - .10 * h.n.x;
  // Even red in front with a warm heart of light low in the middle.
  var c = lin(0xFF3527u);
  c = mix(c, lin(0xFF5040u), exp(-dot(p.xy + vec2f(0, .30), p.xy + vec2f(0, .30)) / .16) * .60);
  // The lower sides turn away into dark red.
  c = mix(c, lin(0xE01208u), sm(.03, .30, h.edge) * sm(.10, -.35, up));
  c = mix(c, lin(0x980500u), sm(.16, .85, h.edge) * sm(.0, -.45, up));
  // A big soft lamp above lies on both lobes, whitest under the rim.
  let lobe = sm(.03, .30, abs(p.x));
  c = mix(c, lin(0xFF8A80u), sm(.12, .66, up) * mix(.35, 1., lobe) * .90);
  c = mix(c, lin(0xFFF1EFu), sm(.44, .80, up) * lobe * .92);
  c = mix(c, lin(0xFF8A80u), sm(.12, .34, h.edge) * sm(-.25, .15, up) * sm(.55, .25, up) * .55);
  // The rim, like the wall of a glass drop: deep red, lit a little on its outside.
  let rim = sm(.345, .455, h.edge) * sm(-.62, -.05, up);
  c = mix(c, mix(lin(0xC40D03u), lin(0xDE2A1Cu), sm(.55, .95, h.edge)), rim);
  return c * mix(vec3f(.85, .60, .58), vec3f(1), h.ao);
}
