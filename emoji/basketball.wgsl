//! name: Basketball
//! char: 🏀
//! kind: free
//! turn: 1.1
//! idle: 0.7
//! poke: squash=-2.4 hop=4.8 spin=12 flip=1.35

// Local space: two seams are the great circles x = 0 and y = 0, two more are loops
// around the ends of the x axis that come close to the middle one.
fn pose() -> mat3x3f { return rz(-.34) * rx(-.40) * ry(.02 + m.phase); }
// Two bounces after the flight that the hop gives: height, size, flatness.
fn bounce() -> vec3f {
  let f = m.flip; if (f >= 1.) { return vec3f(0, 1, 1); }
  let away = 1. - .16 * sm(0., .16, f) * sm(1., .70, f);
  let a = sat((f - .30) / .34); let b = sat((f - .64) / .24);
  let hit = exp(-sq((f - .29) / .042)) * .15 + exp(-sq((f - .64) / .038)) * .10 + exp(-sq((f - .89) / .035)) * .04;
  return vec3f(4. * a * (1. - a) * .30 + 4. * b * (1. - b) * .13, away, 1. - hit);
}
struct Seam { d: f32, side: vec3f }   // distance, and the way out of it along the ball
fn seam(P: vec3f) -> Seam {
  let k = P.y * P.y + P.z * P.z + 1e-4; let w = P.y * P.y / k;
  let F = abs(P.x) - .335 - .435 * w * (1.42 - .42 * w);
  let e2 = .87 * (1.42 - .84 * w) * P.y * P.z / (k * k);
  var g = vec3f(sign(P.x), -e2 * P.z, e2 * P.y);
  g -= P * dot(P, g); let l = max(length(g), .05);
  let e = vec3f(asin(clamp(P.x, -1., 1.)), asin(clamp(P.y, -1., 1.)), F / l); let a = abs(e);
  if (a.x < a.y && a.x < a.z) { return Seam(a.x, vec3f(sign(e.x), 0, 0)); }
  if (a.y < a.z) { return Seam(a.y, vec3f(0, sign(e.y), 0)); }
  return Seam(a.z, g / l * sign(e.z));
}
// Pebbles stand on the ball like the seeds of a sunflower, each a little off its place:
// the way from the middle of the nearest one, and the gap to the next, in pebbles.
const MANY = 8200.; const GOLD = 1.6180339887; const WIDE = .0392;
fn pebble(P: vec3f) -> vec4f {
  let at = vec2f(atan2(P.z, P.y), P.x - 1. + 1. / MANY);
  // Two neighbours of every seed span a net; it tells which seeds are near.
  let k = max(2., floor(log(MANY * 7.0248 * max(1. - P.x * P.x, 1e-4)) / .9624236));
  let f0 = pow(GOLD, k) / 2.2360680; let F = round(vec2f(f0, f0 * GOLD));
  let G = TAU * (fract((F + 1.) * (GOLD - 1.)) - (GOLD - 1.)); let H = -2. * F / MANY;
  let det = G.x * H.y - G.y * H.x;
  let c = floor(vec2f(H.y * at.x - G.y * at.y, G.x * at.y - H.x * at.x) / det);
  var a = 9.; var b = 9.; var to = vec3f(0); let n = 16 + min(i32(m.res), 0);
  for (var j = 0; j < n; j++) {
    let i = floor(clamp(-dot(H, c + vec2f(f32(j % 4), f32(j / 4)) - 1.) * .5 * MANY + .5, 0., MANY - 1.));
    let h = vec2f(hash(vec2f(i, 3.)), hash(vec2f(7., i))) - .5;
    let x = 1. - (2. * i + 1.) / MANY; let r = sqrt(1. - x * x);
    let phi = TAU * fract(i * (GOLD - 1.)) + h.x * .5 * WIDE / max(r, .02);
    let v = (P - vec3f(x + h.y * .5 * WIDE * r, r * cos(phi), r * sin(phi))) / WIDE; let d = dot(v, v);
    if (d < a) { b = a; a = d; to = v; } else if (d < b) { b = d; }
  }
  return vec4f(to, sqrt(b) - sqrt(a));
}
fn render(at: vec2f, px: f32) -> vec4f {
  let b = bounce(); let flat = b.z;
  let u = vec2f(at.x * sqrt(flat), (at.y + 1. - b.x) / flat - 1.);
  var q = squashed((u + vec2f(0, 1)) / b.y - vec2f(0, 1)); let r = length(q); let al = sat((1. - r) * b.y / px + .5);
  if (al <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let N = vec3f(q, sqrt(1. - dot(q, q))); let P = to_local(N); let S = seam(P);
  let fine = 1. - m.small; let wide = .030 + .016 * m.small;
  let out = to_world(S.side);
  // The leather turns down into the channel; the rubber in it lies in a hollow.
  let lean = exp(-sq(max(S.d - wide, 0.) / .035)) * .55 * fine;
  let on = sm(.10, .45, N.z);
  var grain = vec3f(0); var high = 1.;
  if (m.small < .5) { let g = pebble(P); high = sm(.0, .42, g.w); grain = to_world(g.xyz) * (1.3 - high); }
  let K = normalize(vec3f(-.40, .76, .51));
  let smooth_ = normalize(N - out * lean);
  let n = normalize(smooth_ + grain * .30 * on);
  let l = mix(dot(smooth_, K), dot(n, K), .75);
  var c = mix(hex(0x7E2C08u), hex(0xBC4E12u), sm(-.75, -.05, l));
  c = mix(c, hex(0xE27020u), sm(-.15, .45, l)); c = mix(c, hex(0xF48E3Au), sm(.38, .82, l));
  c = mix(c, hex(0xFFB468u), sm(.72, 1.05, l) * .8);
  // Between the pebbles it is redder and darker.
  c = mix(c, c * vec3f(.86, .66, .52), (1. - high) * .60 * on * fine);
  c = mix(c, mix(hex(0x6E2406u), hex(0xC45A18u), sm(-.6, .7, q.y)), sm(.76, 1., r) * .65);
  // The channel.
  let k = S.d / wide; let nk = normalize(N - out * k * k * k * 1.1);
  let lk = dot(nk, K);
  var ink = mix(hex(0x0E0C0Cu), hex(0x2A2726u), sm(-.4, .5, lk)); ink = mix(ink, hex(0x5E5854u), sm(.62, 1., lk));
  c = mix(c, hex(0x5A1E06u), exp(-max(S.d - wide, 0.) / .014) * .60);
  c = mix(c, ink, sat(.5 - (S.d - wide) / px));
  return vec4f(c, 1) * al;
}
