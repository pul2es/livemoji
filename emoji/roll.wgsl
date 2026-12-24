//! name: Eye roll
//! char: 🙄
//! kind: face
//! turn: 0.40
//! poke: squash=-1.0 act=3 flip=2.0

// The click: the eyes go once round, then the mouth lets out a sigh.
fn sigh() -> f32 { return sm(.50, .68, m.flip) * sm(.98, .80, m.flip); }
fn round_() -> f32 { return sm(.0, .74, m.flip); }
fn pose() -> mat3x3f {
  let a = TAU * round_();
  return rz(.05 * sin(a) + .028 * m.warm * sin(m.time * 1.1)) * rx(.10 * sigh() - .05 * (1. - cos(a)));
}

const EYE = vec2f(.402, .030);
const BALL = .308;
fn feat(p: vec2f) -> f32 {
  let s = sigh(); let q = vec2f(abs(p.x), p.y);
  // Brows, high and round.
  let up = .045 * sin(TAU * round_()) + .020 * m.warm * sin(m.time * 1.9) - .05 * s;
  // Text has no room for them.
  let brow = arc(q, vec2f(.408, .175 + up), .372, .53, .03, .033, .009) + .2 * m.small;
  // A short flat slot; the breath makes it narrow and round.
  let o = p - vec2f(0, -.520 - .015 * s);
  let mouth = box2(o, vec2f(.200 - .100 * s + .02 * m.small, .036 + .034 * s), .036 + .030 * s);
  return min(brow, mouth);
}

// Where the eyes look, as an angle from straight up and one away from the viewer.
fn gaze() -> vec3f {
  let a = .12 + TAU * round_() + m.warm * (.62 * sin(m.time * 1.35) + .9 * m.look.x);
  let t = (.97 - .22 * m.small) - .16 * sq(sin(.5 * TAU * round_()));
  return vec3f(sin(a) * sin(t), cos(a) * sin(t), cos(t));
}
fn eye(col0: vec3f, s: Skin) -> vec3f {
  let r1 = BALL + .030 * m.small; let e = vec2f(abs(s.f.x) - EYE.x, s.f.y - EYE.y); let l = length(e); let d = l - r1;
  if (d > .16) { return col0; }
  let sx = select(1., -1., s.f.x < 0.);
  // The socket: the brow side in shade, a lit edge below.
  let u = e.y / max(l, 1e-3);
  var col = mix(col0, hex(0xC8660Au), sm(.090, -.02, d) * mix(.28, .72, sm(-.5, .8, u)));
  col = mix(col, hex(0xFFF07Au), bump(d - .022, .016) * sm(-.35, -.95, u) * .75);
  let k = min(l / r1, 1.); let n = vec3f(e.x * sx / r1, e.y / r1, sqrt(1. - k * k));
  // A wet white ball: light in the middle, cool at the edge.
  var c = mix(hex(0xF4F5F8u), hex(0xFFFFFFu), sm(.75, .1, length(n.xy - vec2f(-.12, -.18))));
  c = mix(c, hex(0xC3C8D6u), sm(.55, .97, k) * .80);
  c = mix(c, hex(0x7E8298u), sm(.86, 1.02, k) * .75);
  // Iris and pupil lie on the ball, so they grow narrow towards its edge.
  let g = gaze(); let a = acos(clamp(dot(n, g), -1., 1.)) * r1; let w = s.px * 1.2 / max(n.z, .30);
  let ir = .148 + .050 * m.small; let v = dot(n.xy - g.xy, vec2f(0, 1.));
  var ic = mix(hex(0xB06A2Cu), hex(0x4A230Eu), sm(-.34, .22, v));
  ic = mix(ic, hex(0x2A1208u), sm(ir - .040, ir - .004, a) * .85);
  ic = mix(ic, hex(0x140805u), sat(.5 - (a - .082 - .070 * m.small) / w));
  c = mix(c, ic, sat(.5 - (a - ir) / w));
  // The upper lid shades the ball and what is painted on it.
  c *= mix(vec3f(1), vec3f(.52, .54, .68), sm(.38, 1.10, n.y + .10 * k) * .72);
  let o = n.xy - g.xy - vec2f(-.150, -.045);
  c = mix(c, hex(0xFFF9F0u), sat(.5 - (length(o * vec2f(1., 1.25)) - .062) * r1 / s.px) * (1. - .7 * m.small) * .92);
  return mix(col, c, sat(.5 - d / s.px));
}
fn paint(s: Skin) -> vec3f {
  var t = s; t.par *= .30;
  let h = press(s.col, t);
  return eye(h.col * (1. - .30 * m.small * h.inside), s);
}
