//! name: Softball
//! char: 🥎
//! kind: free
//! turn: 0.9
//! idle: 0.9
//! poke: squash=-1.5 hop=5 spin=11

fn pose() -> mat3x3f { return rz(-.45) * rx(m.phase) * ry(.55) * rz(.5); }
// The seam lies on the ball: a cos t + b cos 3t, a sin t - b sin 3t, c sin 2t.
const A = .75; const B = .25; const C = .8660254;
fn seam(t: f32) -> vec3f { return vec3f(A * cos(t) + B * cos(3. * t), A * sin(t) - B * sin(3. * t), C * sin(2. * t)); }
fn along(t: f32) -> vec3f { return vec3f(-A * sin(t) - 3. * B * sin(3. * t), A * cos(t) - 3. * B * cos(3. * t), 2. * C * cos(2. * t)); }
// Both legs of the V start in the seam and lean the same way.
fn stitch(at: vec2f, cell: f32) -> f32 {
  let s = vec2f(at.x, abs(at.y)); var d = 1e3;
  for (var i = -1.; i <= 1.; i += 1.) { d = min(d, seg(s - vec2f(i * cell, 0), vec2f(-.022, .026), vec2f(.026, .112))); }
  return d - .0245 - .012 * m.small;
}
fn render(at: vec2f, px: f32) -> vec4f {
  var q = squashed(at); let r = length(q); let al = sat((1. - r) / px + .5);
  if (al <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let N = vec3f(q, sqrt(1. - dot(q, q))); let P = to_local(N);
  // Leather grain.
  let g = P * 46.;
  let grain = vec3f(sin(g.x + 2. * sin(g.y * .9)), sin(g.y + 2. * sin(g.z * 1.1)), sin(g.z + 2. * sin(g.x * .8)));
  let n = normalize(N + to_world(grain) * .014 * N.z * (1. - m.small));
  // The nearest point of the seam: a rough search, then a few Newton steps.
  var best = -2.; var t = 0.;
  for (var i = 0; i < 40; i++) { let k = f32(i) * TAU / 40.; let e = dot(P, seam(k)); if (e > best) { best = e; t = k; } }
  for (var i = 0; i < 4; i++) { let d = along(t); t += dot(P - seam(t), d) / dot(d, d); }
  let c = seam(t); var dt = along(t); let speed = length(dt); dt /= speed;
  let side = cross(c, dt); let u = dot(P - c, side);
  let M = mix(52., 26., m.small); let cell = TAU / M * speed; let s = (fract(t * M / TAU) - .5) * cell;
  let l = dot(n, normalize(vec3f(-.24, .70, .67)));
  var col = mix(hex(0x769604u), hex(0xBCDA00u), sm(-.80, .0, l));
  col = mix(col, hex(0xE4FA14u), sm(-.10, .55, l));
  col = mix(col, hex(0xF8FF60u), sm(.42, .98, l));
  // The rim is a deeper green, strongest at the foot.
  col = mix(col, mix(hex(0x5E7A06u), hex(0xB4CC08u), sm(-.7, .6, q.y)), sm(.72, 1., r) * mix(.62, .45, sm(-.5, .7, q.y)));
  let up = to_local(vec3f(-.35, .93, 0)); let us = dot(up, side); let ss = dot(up, dt);
  // The two hides swell towards the seam and meet in a groove.
  col *= vec3f(1.) - vec3f(.34, .30, .30) * exp(-u * u / .0016) * sat(.55 + sign(u) * us * .8);
  col = mix(col, hex(0xFBFF8Eu), bump(abs(u) - .05, .03) * sat(sign(u) * us) * sm(-.3, .5, l) * .45);
  col = mix(col, hex(0x3E4A00u), sat(.5 - (abs(u) - .0085) / px) * .9);
  let S = vec2f(s, u); let to = vec2f(ss, us);
  col = mix(col, col * vec3f(.50, .46, .3), sm(.026, -.010, stitch(S + to * .022, cell)) * .8);
  let st = stitch(S, cell);
  var red = mix(hex(0x860614u), hex(0xEA1A30u), sm(-.55, .35, l));
  red = mix(red, hex(0x7C0312u), sm(-.012, .0, st) * .55);
  red = mix(red, hex(0xFF7C7Cu), sm(-.010, -.021, stitch(S - to * .010, cell)) * sm(-.2, .6, l) * .7);
  return vec4f(mix(col, red, sat(.5 - st / px)), 1) * al;
}
