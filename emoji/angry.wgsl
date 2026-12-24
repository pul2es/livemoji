//! name: Angry
//! char: 😡
//! kind: free
//! turn: 0.42
//! poke: squash=-1.9 act=10 flip=1

fn pose() -> mat3x3f {
  let k = pow(1. - m.flip, 1.4) * sin(m.flip * TAU * 6.);
  return ry(.38 * k) * rz(.07 * k + .012 * m.warm * sin(m.time * 23.));
}
fn rage() -> f32 { return m.act + .15 * m.warm; }

// The family's skin in red, one gradient over the whole ball.
fn red_skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let hot = sat(m.act * 1.7);
  let low = sm(.45, -.75, y);
  var c = mix(hex(0xD21A0Eu), hex(0xEA2C1Cu), sm(-1., -.45, y));
  c = mix(c, hex(0xF93C2Cu), sm(-.60, .12, y));
  c = mix(c, hex(0xFF573Au), sm(.0, .5, y));
  c = mix(c, hex(0xFF3322u), hot * .75);
  c = mix(c, hex(0xDC1E16u), sm(.45, .94, r) * .80);
  c = mix(c, hex(0xB80E08u), sm(.64, .94, r) * low * .85);
  c = mix(c, hex(0x860806u), sm(.84, 1.01, r) * mix(.30, .90, low));
  var k = sm(.014, -.014, r - .912) * pow(sm(.02, .98, y), 1.15);
  k *= mix(1., .55, sm(.45, .9, abs(q.x)));
  c = mix(c, hex(0xFF5A42u), hot * .30 * sm(1., .5, r));
  // Warm on its way to white, or it turns mauve over the dark edge.
  c = mix(c, hex(0xFF7A5Au), sat(k * 2.2) * .85);
  return mix(c, hex(0xFFE9DCu), k * .92);
}

const EYE = vec2f(.296, -.020);
// Half of the face; brow and eye are one shape.
fn feat(p: vec2f) -> f32 {
  let j = rage(); let q = vec2f(abs(p.x), p.y);
  let a = vec2f(.205, .086 - .07 * j); let b = vec2f(.595, .300 - .05 * j);
  let t = sat(dot(q - a, b - a) / dot(b - a, b - a));
  let c = a + (b - a) * t - vec2f(0, .10 * t * (1. - t));
  let brow = length(q - c) - mix(.062, .024, t);
  // The eye runs straight up into the brow, which cuts it off.
  let u = normalize(b - a); let over = dot(q - a, vec2f(-u.y, u.x)) - mix(.035, -.035, sm(.18, .40, q.x));
  let g = q - EYE; let s = vec2f(g.x + .45 * sq(max(g.y + .09, 0.)), select(g.y, g.y * g.y * 1.2 / (g.y + .20), g.y > 0.));
  let eye = smax(ellipse(s, vec2f(.131, .165)), over, .06);
  let mouth = arc(q, vec2f(0, -.725), .290, .80 + .12 * m.small, 0., .056 + .006 * j, .032);
  return min(smin(eye - .012 * m.small, brow, mix(.030, .05, sm(.30, .42, q.x))), mouth) - .010 * m.small;
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  let e = vec2f(.004, 0);
  var g = vec2f(feat(f + e.xy) - feat(f - e.xy), feat(f + e.yx) - feat(f - e.yx));
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.050, .014, sm(.40, .54, abs(f.x)));
  let c = mix(col, hex(0xFF9468u), exp(-o * o / .0003) * sat(-gy * 1.1) * .55);
  var fl = mix(hex(0x3C0604u), hex(0x761208u), sm(-.03, .085, -feat(at + up * .036)));
  let wall = mix(hex(0x300403u), hex(0x96200Cu), sat(-gy * .9 + .10));
  fl = mix(fl, wall, sat(.5 + feat(at) / px * .7));
  fl = mix(fl, hex(0x9C2010u), sm(-.06, -.19, at.y) * sm(-.30, -.20, at.y) * sm(0., -.04, feat(at)) * .7);
  let q = at - vec2f(select(EYE.x, -EYE.x, at.x < 0.), EYE.y);
  fl = mix(fl, hex(0xFFE3DAu), sm(1.12, .80, length((q - vec2f(-.036, .010)) / vec2f(.034, .040))) * (.92 - .7 * m.small));
  return mix(c, fl, sat(.5 - d / px));
}
fn render(at: vec2f, px: f32) -> vec4f {
  var q = squashed(at); let r = length(q); let a = sat((1. - r) / px + .5);
  if (a <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
  let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
  var col = red_skin(q);
  if (p.z > 0.) {
    let f = face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1);
    col = mix(col, f, sm(0., .12, p.z));
  }
  return vec4f(col, 1) * a;
}
