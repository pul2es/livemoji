//! name: Football
//! char: ⚽
//! kind: free
//! turn: 1.1
//! idle: 0.6
//! poke: squash=-2.4 hop=4.6 spin=13 flip=1.25

// Local space holds the twelve corners of an icosahedron, with one of them in front.
fn pose() -> mat3x3f { return rz(.35) * rx(-.20 + m.phase) * ry(-.13) * rz(.13) * rx(.5535744); }
// Two bounces after the flight that the hop gives: how high, and how flat on the ground.
fn bounce() -> vec3f {
  let f = m.flip; if (f >= 1.) { return vec3f(0, 1, 1); }
  let away = 1. - .15 * sm(0., .18, f) * sm(1., .62, f);
  let a = sat((f - .30) / .34); let b = sat((f - .64) / .24);
  let hit = exp(-sq((f - .29) / .045)) * .10 + exp(-sq((f - .64) / .04)) * .06 + exp(-sq((f - .89) / .035)) * .03;
  return vec3f(4. * a * (1. - a) * .27 + 4. * b * (1. - b) * .10, away, 1. - hit);
}
// All seams near P: they part the panel of P from its neighbours.
struct Seams { near: f32, tilt: vec3f, dark: f32, mate: f32, side: vec3f }
fn face(P: vec3f, i: i32) -> vec4f {
  // x..z: direction over distance of the plane, six corners lie nearer than five. w: 1 for a pentagon.
  let k = i / 5; let j = i % 5; var v = vec3f(0);
  if (i == 15) { v = vec3f(.57735027); }
  else if (j == 0) { v = vec3f(0, .52573111, .85065081); } else if (j == 1) { v = vec3f(0, -.52573111, .85065081); }
  else if (j == 2) { v = vec3f(0, .35682209, .93417236).xzy; } else if (j == 3) { v = vec3f(0, .93417236, -.35682209); }
  else { v = vec3f(.57735027, .57735027, -.57735027); }
  if (k == 1) { v = v.zxy; } else if (k == 2) { v = v.yzx; }
  let five = f32(j < 2 && i < 15);
  return vec4f(v * mix(1.0265, 1., five), five);
}
fn seams(P: vec3f, w: f32) -> Seams {
  let s = select(vec3f(-1), vec3f(1), P >= vec3f(0)); let q = P * s; let n = 16 + min(i32(m.res), 0);
  var best = vec4f(0); var top = -9.;
  for (var i = 0; i < n; i++) { let f = face(q, i); let d = dot(q, f.xyz); if (d > top) { top = d; best = f; } }
  var o = Seams(9., vec3f(0), best.w, 0., vec3f(0));
  for (var i = 0; i < n; i++) {
    let f = face(q, i); let g = best.xyz - f.xyz; let l = length(g);
    if (l > .01) {
      let d = (top - dot(q, f.xyz)) / l; o.tilt -= g / l * exp(-d / w);
      if (d < o.near) { o.near = d; o.mate = f.w; o.side = g / l; }
    }
  }
  o.tilt *= s; o.side *= s;
  return o;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let b = bounce(); let flat = b.z;
  let u = vec2f(at.x * sqrt(flat), (at.y + 1. - b.x) / flat - 1.);
  var q = squashed((u + vec2f(0, 1)) / b.y - vec2f(0, 1)); let r = length(q); let al = sat((1. - r) * b.y / px + .5);
  if (al <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let N = vec3f(q, sqrt(1. - dot(q, q))); let P = to_local(N); let S = seams(P, .062);
  // Fine pebbles of leather, gone where a pixel is wider than they are.
  let g = P * 210.; let bent = g + 1.9 * sin(g.yzx * .83 + 1.3 * sin(g.zxy * .61));
  let grain = sin(bent.yzx + bent.zxy * .4) * sm(.014, .004, px * f32(m.grid));
  let fine = 1. - m.small;
  // Panels are puffed: they turn down towards their seams.
  let n = normalize(N + to_world(S.tilt) * .85 * fine + to_world(grain) * .034 * N.z * fine);
  let l = dot(n, normalize(vec3f(-.32, .72, .62)));
  // White leather in cool shade.
  var c = mix(hex(0x70757Fu), hex(0xB9BDC4u), sm(-.75, .02, l));
  c = mix(c, hex(0xDFE1E5u), sm(-.10, .52, l)); c = mix(c, hex(0xFAFAF8u), sm(.52, 1.04, l));
  c = mix(c, mix(hex(0x676C78u), hex(0xB6BBC4u), sm(-.6, .7, q.y)), sm(.78, 1., r) * .70);
  // Black leather: neutral, a broad dull sheen and a lighter edge above.
  var k = mix(hex(0x141518u), hex(0x2C2E32u), sm(-.70, .20, l)); k = mix(k, hex(0x4C4F54u), sm(.15, .85, l)); k = mix(k, hex(0x6C7076u), sm(.80, 1.0, l) * .35);
  k += hex(0x8A8E94u) * pow(r, 14.) * sm(-.2, .8, q.y) * .28;
  let wide = .007 + .012 * m.small;
  let ink = select(sat(.5 - S.near / px), sat(.5 + S.near / px), S.dark > .5);
  let mixed = max(S.dark, S.mate);
  c = mix(c, k, mix(S.dark, ink, mixed));
  // The seam itself: a dark thread of shade, soft on both sides.
  let deep = mix(hex(0x5A606Cu), hex(0x0E0F12u), S.dark);
  c = mix(c, deep, exp(-S.near / .016) * mix(.55, .8, S.dark) * mix(1., .6, m.small * S.dark));
  c = mix(c, deep * .8, sat(.5 - (S.near - wide) / max(px, .006)) * .75);
  // The lower lip of a seam catches the light.
  let up = to_local(normalize(vec3f(-.32, .90, .25)));
  let lip = bump(S.near - wide - .012, .009) * sat(-dot(S.side, up) - .1) * fine * sm(-.5, .4, l);
  c = mix(c, mix(vec3f(1), hex(0x9A9EA4u), S.dark), lip * mix(.75, .55, S.dark));
  return vec4f(c, 1) * al;
}
