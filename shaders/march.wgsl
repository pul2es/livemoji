// kind: march. The file gives:
//   const STEP = .9;                 lower it if the surface tears (.6 for bent shapes)
//   fn pose() -> mat3x3f             how the thing is held
//   fn map(p: vec3f) -> f32          distance to the thing, in local space, inside a ball of radius ~1.5
//   fn shade(h: Hit) -> vec3f        its colour in linear light

struct Hit {
  p: vec3f,     // local point
  nl: vec3f,    // local normal
  n: vec3f,     // world normal
  r: vec3f,     // world reflection, for `lamp`
  key: f32,     // light from the key lamp, -1..1
  ao: f32,      // 0 in deep corners, 1 in the open
  edge: f32,    // 1 where the surface turns away from the viewer
}
const KEY = vec3f(-.40, .76, .51);

fn slope(p: vec3f) -> vec3f {
  let e = vec2f(1, -1) * .0007;
  return normalize(e.xyy * map(p + e.xyy) + e.yyx * map(p + e.yyx) + e.yxy * map(p + e.yxy) + e.xxx * map(p + e.xxx));
}
fn open(p: vec3f, n: vec3f) -> f32 {
  var o = 0.; var k = 1.;
  for (var i = 1; i <= 5; i++) { let d = .0096 * f32(i * i) + .01; o += max(d - map(p + n * d), 0.) * k; k *= .65; }
  return sat(1. - 3.2 * o);
}
// The rays of a pixel share most of their way. This goes it once, as a beam as
// wide as the pixel, and tells how far it is free.
fn free_way() -> f32 {
  let s = m.squash; let r = spot.r * max(sqrt(s), 1. / s);
  let q = vec2f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  var t = 0.;
  for (var i = 0; i < 60; i++) {
    let h = map(o + d * t) * STEP - r;
    if (h < .002) { break; }
    t += h;
    if (t > 4.) { break; }
  }
  return t;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  if (spot.start < 0.) { spot.start = 0.; if (m.grid > 1.) { spot.start = free_way(); } }
  var t = spot.start; var h0 = 0.; var near = false;
  if (t > 4.) { return vec4f(0); }
  for (var i = 0; i < 110; i++) {
    let h = map(o + d * t); h0 = h;
    if (h < .0005) { near = true; break; }
    t += h * STEP;
    if (t > 4.) { break; }
  }
  // Out of steps beside a long flat side is a miss too.
  if (!near && (t > 4. || h0 > .01)) { return vec4f(0); }
  let p = o + d * t; let nl = slope(p); let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), open(p, nl), 1. - sat(n.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
