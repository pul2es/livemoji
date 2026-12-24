//! name: Heart eyes
//! char: 😍
//! kind: face
//! turn: 0.42
//! poke: squash=-2.4 hop=2 act=5

fn pose() -> mat3x3f { return rz(.035 * m.warm * sin(m.time * .7)); }
// Two quick beats, then rest, like a real heart.
fn beat() -> f32 {
  let x = m.time % .9;
  return m.warm * (.06 * exp(-sq(x - .14) / .0035) + .04 * exp(-sq(x - .36) / .005)) + m.act * .6;
}
fn in_heart(p: vec2f) -> vec2f { let s = select(1., -1., p.x < 0.); return turn2(p - vec2f(.385 * s, .165), .07 * s); }
fn heart(p: vec2f) -> f32 { let k = .318 * (1. + beat()); return heart2(in_heart(p) / k) * k - .012 * m.small; }
// How far the heart's face stands out over the point p, for a heart 2 wide.
fn dome(p: vec2f) -> f32 {
  var z = 0.;
  for (var i = 0; i < 3; i++) {
    let w = min(sqrt(p.x * p.x + .002 + .10 * z * z), 1.05);
    let y = p.y - (w * (1.5295 + w * (.4071 * w - 1.4184)) - .0214);
    let h = select(1.0222 + .1855 * w - .2489 * w * w, .65, y > 0.);
    z = .58 * sqrt(max(1. - p.x * p.x - sq(y / h), 0.));
  }
  return z;
}
// The red heart of the set, lit in linear light like it.
fn ruby(p: vec2f) -> vec3f {
  let q = vec3f(p, dome(p)); let e = vec2f(.004, 0); let d = heart3(q, .58);
  let n = to_world(normalize(vec3f(heart3(q + e.xyy, .58), heart3(q + e.yxy, .58), heart3(q + e.yyx, .58)) - d));
  let up = n.y - .10 * n.x; let edge = 1. - sat(n.z); let lobe = sm(.03, .30, abs(p.x)); let low = p + vec2f(0, .30);
  var c = mix(lin(0xFF3527u), lin(0xFF5040u), exp(-dot(low, low) / .16) * .75);
  c = mix(c, lin(0xE01208u), sm(.03, .30, edge) * sm(.10, -.35, up));
  c = mix(c, lin(0x980500u), sm(.16, .85, edge) * sm(.0, -.45, up));
  c = mix(c, lin(0xFF8A80u), sm(.12, .66, up) * mix(.35, 1., lobe) * .90);
  c = mix(c, lin(0xFFE4E0u), sm(.40, .76, up) * lobe * .92);
  let rim = sm(.345, .455, edge) * sm(-.62, -.05, up);
  c = mix(c, mix(lin(0xC40D03u), lin(0xDE2A1Cu), sm(.55, .95, edge)), rim);
  return pow(c, vec3f(1. / 2.2));
}
fn feat(p: vec2f) -> f32 {
  let o = (length((p - vec2f(0, -.27)) / vec2f(.46, .40)) - 1.) * .40;
  return smax(o, p.y - (-.285 + .16 * p.x * p.x), .07);
}
fn paint(s: Skin) -> vec3f {
  let hole = press(s.col, s); var col = hole.col; let f = s.f; let fl = hole.floor_at;
  if (hole.inside > 0.) {
    // Warm dark throat; the tongue rises out of it, round and lit from above.
    var c = mix(hex(0x451005u), hex(0x8A3412u), sm(-.36, -.66, f.y));
    let tongue = (length((fl - vec2f(0, -.70)) / vec2f(.27, .20)) - 1.) * .20;
    c *= mix(.62, 1., sm(.0, .075, tongue));
    var tc = mix(hex(0xD02F3Eu), hex(0xFF6A70u), sm(-.70, -.52, fl.y));
    tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .050, .034) * sm(-.70, -.52, fl.y) * .75);
    tc = mix(tc, hex(0xB81F38u), sm(-.030, .004, tongue) * .55 + bump(fl.x, .022) * sm(-.52, -.52-.12, fl.y) * .30);
    c = mix(c, tc, sat(.5 - tongue / s.px));
    let tf = f + s.par * .022;
    let te = smax(feat(tf) + .012, -(tf.y - (-.405 + .16 * tf.x * tf.x)), .022);
    c = mix(c, c * .50, sm(.060, 0., te));
    // Enamel: shaded by the lip above and towards the corners, a cool edge below.
    var wc = mix(hex(0xCDD0D4u), hex(0xFBFBFAu), sm(.0, .055, -feat(tf + s.up * .018)));
    wc = mix(hex(0xD3D6DAu), wc, sat(sm(.0, .030, -te) * .75 + .25 + .5 * m.small));
    c = mix(c, wc, sat(.5 - te / s.px));
    col = mix(col, c, hole.inside * sat(.5 - (feat(f) + .010) / s.px));
  }
  // The hearts stand proud of the face; their side shows when the head turns.
  col = mix(col, hex(0xD0680Au), sm(.080, -.05, heart(f + s.up * .060)) * .62);
  let high = s.par * .075; var side = 1e3;
  for (var i = 1; i <= 8; i++) { side = min(side, heart(f - high * f32(i) / 8.)); }
  col = mix(col, hex(0x980B05u), sat(.5 - side / s.px));
  let t = f - high; let d = heart(t);
  let h = ruby(in_heart(t) / (.318 * (1. + beat())));
  return mix(col, h, sat(.5 - d / s.px));
}
