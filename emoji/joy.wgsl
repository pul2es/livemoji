//! name: Tears of joy
//! char: 😂
//! kind: face
//! turn: 0.42
//! poke: squash=-2.6 hop=2.6 act=8

// Laughter comes in bursts; a click is one more, louder.
fn laugh() -> f32 { return m.warm * (.62 + .38 * sin(m.time * 1.9)) + 1.3 * abs(m.act); }
fn shake() -> f32 { return laugh() * sin(m.time * 17.); }
fn pose() -> mat3x3f { return rz(.028 * shake()) * rx(-.035 * laugh() + .030 * laugh() * sin(m.time * 17. + 1.3)); }
fn feat(p: vec2f) -> f32 {
  let j = min(laugh(), 1.4); let q = vec2f(abs(p.x), p.y);
  // Squeezed eyes and lifted brows.
  let eye = arc(q, vec2f(.350, .065 + .030 * j), .205, 1.02, .04, .047, .036);
  let brow = arc(q, vec2f(.375, .235 + .045 * j), .270, .54, .14, .036, .014);
  let o = (length((p - vec2f(0, -.170)) / vec2f(.505, .515 + .035 * j)) - 1.) * .505;
  let mouth = smax(o, p.y - (-.165 + .13 * p.x * p.x), .09);
  return min(min(eye, brow), mouth);
}
// A tear about its round belly, the tip up at the corner of the eye.
fn in_tear(p: vec2f) -> vec2f {
  let s = select(1., -1., p.x < 0.); let w = shake();
  let q = vec2f(p.x * s, p.y) - vec2f(.700, -.075 - .016 * w * s);
  return turn2(q, -.42 + .10 * w * s) / (1. + .42 * clamp(m.act, -.4, .8) + .035 * w + .10 * m.small);
}
fn drop(q: vec2f) -> f32 {
  // Two circles and their common tangents, the flanks drawn in a little.
  let p = vec2f(abs(q.x), q.y); let r1 = .162; let r2 = .026; let h = .265;
  let b = (r1 - r2) / h; let a = sqrt(1. - b * b); let k = dot(p, vec2f(-b, a));
  if (k < 0.) { return length(p) - r1; }
  if (k > a * h) { return length(p - vec2f(0, h)) - r2; }
  let x = k / (a * h); let y = x * (1. - x);
  return dot(p, vec2f(a, b)) - r1 + .12 * y * y;
}
// The same drop as a solid: turned about its axis, a little flat, half sunk in the cheek.
fn tear(p: vec2f, h: f32) -> f32 { let t = in_tear(p); return drop(vec2f(length(vec2f(t.x, h * 1.25)), t.y)); }
fn glass(col: vec3f, s: Skin) -> vec3f {
  var h = .150; var near = 1e3; var d = 0.;
  let k = 1. / sqrt(1. + dot(s.par, s.par));
  for (var i = 0; i < 18; i++) {
    d = tear(s.f - s.par * h, h); near = min(near, d);
    if (d < .0008 || h <= 0.) { break; }
    h = max(h - d * k * .9, 0.);
  }
  let a = sat(1. - (near - .001) / s.px);
  if (a <= 0.) { return col; }
  let f = s.f - s.par * h; let e = vec2f(.003, 0);
  let g = vec3f(tear(f + e.xy, h), tear(f + e.yx, h), tear(f, h + e.x)) - tear(f, h);
  // The slope, stood up on the ball.
  let up = vec3f(s.f, sqrt(max(1. - dot(s.f, s.f), 0.)));
  let flat_ = vec3f(g.xy, 0.);
  let n = to_world(normalize(flat_ - up * dot(flat_, up) + up * max(g.z, 0.)));
  let edge = 1. - sat(n.z);
  // Water: light gathers in the thin tip and comes back at the foot of the belly.
  let t = in_tear(f); let y = t.y;
  var c = mix(hex(0x1590F2u), hex(0x2CA8FFu), sm(-.10, .06, y));
  c = mix(c, hex(0x74DAFFu), sm(.0, .17, y)); c = mix(c, hex(0xCDF8FFu), sm(.13, .28, y) * (1. - .7 * m.small));
  c = mix(c, hex(0x6FE0FFu), exp(-dot(t + vec2f(0, .085), t + vec2f(0, .085)) / .0060) * .85);
  c = mix(c, hex(0x0A6CD6u), sm(.42, .95, edge) * mix(.95, .70, sm(-.02, .20, y)));
  c = mix(c, hex(0xB4F4FFu), sm(-.35, -.85, n.y) * sm(.12, .45, edge) * sm(.95, .66, edge) * .60);
  // The window in it: a soft oval on the side of the nose, clear above, melting downwards.
  let w = turn2(t - vec2f(.030, .035), -.50);
  c = mix(c, hex(0xF4FEFFu), sm(1.12, .62, length(w / vec2f(.036, .062))) * mix(.45, .97, sm(-.055, .030, w.y)));
  return mix(col, c, a);
}
fn paint(s: Skin) -> vec3f {
  // Thin strokes are shallow, or their far wall would show as a notch.
  var thin = s; thin.par *= mix(.25, 1., sm(-.04, -.12, s.f.y));
  let hole = press(blush(s.col, s.f, .45), thin); var col = hole.col * (1. - .24 * m.small * hole.inside); let f = s.f; let fl = hole.floor_at;
  if (hole.inside > 0. && f.y < -.05) {
    // Warm dark throat; the tongue rises out of it, round and lit from above.
    var c = mix(hex(0x451005u), hex(0x8A3412u), sm(-.30, -.66, f.y));
    let tongue = (length((fl - vec2f(0, -.67)) / vec2f(.32, .24)) - 1.) * .24;
    c *= mix(.62, 1., sm(.0, .075, tongue));
    var tc = mix(hex(0xD02F3Eu), hex(0xFF6A70u), sm(-.68, -.46, fl.y));
    tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .050, .034) * sm(-.68, -.46, fl.y) * .75);
    tc = mix(tc, hex(0xB81F38u), sm(-.030, .004, tongue) * .55 + bump(fl.x, .022) * sm(-.45, -.45-.12, fl.y) * .30);
    c = mix(c, tc, sat(.5 - tongue / s.px));
    let tf = f + s.par * .022;
    let te = smax(feat(tf) + .013, -(tf.y - (-.325 + .13 * tf.x * tf.x)), .025);
    c = mix(c, c * .50, sm(.060, 0., te));
    // Enamel: shaded by the lip above and towards the corners, a cool edge below.
    var wc = mix(hex(0xCDD0D4u), hex(0xFBFBFAu), sm(.0, .055, -feat(tf + s.up * .018)));
    wc = mix(hex(0xD3D6DAu), wc, sat(sm(.0, .030, -te) * .75 + .25 + .5 * m.small));
    c = mix(c, wc, sat(.5 - te / s.px));
    col = mix(col, c, hole.inside * sat(.5 - (feat(f) + .010) / s.px));
  }
  if (abs(f.x) < .34) { return col; }
  // Tears of glass, proud of the cheeks.
  col = mix(col, hex(0xD0680Au), sm(.070, -.05, tear(f + s.up * .045, 0.)) * .50);
  return glass(col, s);
}
