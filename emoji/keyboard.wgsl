//! name: Keyboard
//! char: ⌨️
//! kind: free
//! zoom: 1.065
//! turn: 0.24
//! idle: 2.6
//! poke: squash=-.4 flip=1.9

const HALF = vec2f(.955, .400);     // of the case
const U = .1395;                    // one unit of the keys, 13 wide and 5 deep
const TALL = .032;                  // how far the caps stand above the case
const WELL = -.022;                 // floor below them
fn pose() -> mat3x3f { return rz(.012 * m.warm * sin(m.time * 2.)) * rx(.94) * ry(.26); }
const EYE = 6.;                     // seen from this near, so what is close looks larger
fn slab(d: f32, z: f32, half: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - half) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
fn field(q: vec2f) -> f32 { return box2(q, vec2f(6.5, 2.5) * U + .008, .022); }
// The key at a place: its middle and its half size.
fn key_at(q: vec2f) -> vec4f {
  if (m.small > .5) {
    // In text three rows of large keys.
    let u = vec2f(13., 5.) * U / vec2f(6., 3.); let row = clamp(floor(q.y / u.y + 1.5), 0., 2.); let x = q.x / u.x + 3.;
    var c = clamp(floor(x), 0., 5.) + .5; var h = .5;
    if (row == 1. && x > 4.) { c = 5.; h = 1.; }
    if (row == 2. && x > 1. && x < 5.) { c = 3.; h = 2.; }
    return vec4f((c - 3.) * u.x, (row - 1.) * u.y, h * u.x, .5 * u.y);
  }
  let row = clamp(floor(q.y / U + 2.5), 0., 4.); let x = q.x / U + 6.5;
  // Width of the first and the last key of the rows.
  let a = select(select(select(1., 1.5, row > .5), 1.75, row > 1.5), 2.25, row > 2.5);
  let b = select(select(select(2., 1.5, row > .5), 2.25, row > 1.5), 2.75, row > 2.5);
  var c = clamp(floor(x - a), 0., 12. - a - b) + a + .5; var h = .5;
  if (x < a) { c = a * .5; h = c; }
  if (x > 13. - b) { c = 13. - b * .5; h = b * .5; }
  if (row > 3.5) {
    let e = min(x, 13. - x); c = clamp(floor(e / 1.25), 0., 2.) * 1.25 + .625; h = .625;
    c = select(13. - c, c, x < 6.5);
    if (e > 3.75) { c = 6.5; h = 2.75; }
  }
  return vec4f((c - 6.5) * U, (row - 2.) * U, h * U, .5 * U);
}
// How far a key is pressed: a wave while touched, quick typing after a click.
fn dip(k: vec4f) -> f32 {
  let wave = m.warm * sq(.5 + .5 * sin(k.x * 4.6 + k.y * 2.5 - m.phase)) * .55;
  let when = .03 + .74 * hash(vec2f(k.x * 37.3 + 5., k.y * 51.3 + 1.)); let f = (m.flip - when) / .075;
  return max(wave * sm(.0, .1, m.flip), sm(.0, .6, f) * sm(2.6, 1., f));
}
fn cap(p: vec3f, k: vec4f) -> f32 {
  let y = p.y - TALL + .026 * dip(k);
  // The caps narrow upwards.
  let e = .0135 + .008 * m.small - .22 * clamp(-y, 0., .05);
  return slab(box2(p.xz - k.xy, k.zw - e, .016), y + .04, .04, .007) * .97;
}
fn keys(p: vec3f) -> f32 {
  let k = key_at(p.xz); let side = k.zw - abs(p.xz - k.xy);
  // A neighbour may stand higher than the key right below.
  let next = max(min(side.x, side.y), 0.) + .006;
  return max(min(cap(p, k), next), max(p.y - TALL, field(p.xz) - .01));
}
fn board(p: vec3f) -> f32 {
  let d = slab(box2(p.xz, HALF, .058), p.y + .036, .036, .010);
  return smax(d, -max(field(p.xz), WELL - p.y), .005);
}
fn map(p: vec3f) -> f32 { return min(board(p), keys(p)); }

fn metal(v: f32) -> vec3f {
  let c = mix(lin(0x4A4F57u), lin(0x9BA1AAu), sm(.0, .45, v)); return mix(c, lin(0xEDEFF2u), sm(.40, 1., v));
}
fn shade(p: vec3f, nl: vec3f, open: f32) -> vec3f {
  let ao = mix(vec3f(.16, .17, .22), vec3f(1), open); let far = -p.z * .5 - p.x * .16; let key = dot(to_world(nl), normalize(vec3f(-.40, .76, .51)));
  if (keys(p) < board(p)) {
    let k = key_at(p.xz); let on = dip(k); let q = p.xz - k.xy; let wide = k.z / k.w; let small = m.small > .5; let home = abs(k.y) < .01;
    var top = lin(0xF5F6F6u); var low = lin(0x9AA0ABu);
    if (!small && wide > 1.1 && wide < 5.) { top = lin(0xB4BBC5u); low = lin(0x5C6370u); }
    if (home && wide > select(2., 1.5, small) && k.x > 0.) { top = lin(0x3E8BEAu); low = lin(0x173F8Cu); }
    // Each cap is a shallow dish, so its light runs across it.
    let dish = -.07 * q.x / k.z + .05 * q.y / k.w;
    var c = mix(low * mix(.55, 1.15, sm(-.6, .6, key)), top * (.90 + .16 * far + dish), sm(.80, .97, nl.y));
    // The upper edge catches the light.
    c = mix(c, min(top * 1.3, vec3f(.99)), bump(nl.y - .80, .14) * sm(.1, .7, key) * .8);
    // Two small ridges for the forefingers.
    if (home && !small && wide < 1.1 && abs(abs(k.x - .25 * U) - 1.5 * U) < .02) {
      let e = q - vec2f(0, .040); c *= 1. - .42 * sat(.5 - box2(e, vec2f(.019, .003), .003) / .004) + .25 * sat(.5 - box2(e - vec2f(0, .005), vec2f(.018, .0012), .001) / .004);
    }
    return c * mix(vec3f(1), vec3f(.82, .84, .88), on) * ao;
  }
  if (p.y < WELL + .005 && field(p.xz) < 0.) { return lin(0x1B1D22u) * ao; }
  let brush = (noise(vec2f(p.x * 2.2, p.z * 110.)) + noise(vec2f(p.x * 1.1 + 7., p.z * 60.)) - 1.) * (1. - m.small);
  // Brushed along its length, so the lamp spreads into broad soft bands.
  let u = p.x + .35 * p.z; let sheen = .30 * bump(u + .48, .22) - .16 * bump(u - .10, .24) + .22 * bump(u - .62, .15);
  if (nl.y > .85) { return metal(.54 + .22 * far + sheen + brush * .06) * ao; }
  return metal(.24 + .20 * key + .75 * bump(nl.y - .62, .20) + .45 * sheen) * mix(vec3f(1), ao, .5);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(0, 0, EYE)); let d = to_local(normalize(vec3f(q, -EYE)));
  // Nothing stands higher than the keys: begin there, and end below the case.
  var t = (TALL + .001 - o.y) / d.y; let end = (-.074 - o.y) / d.y; let none = min(i32(m.res), 0);
  let a = (o + d * t).xz; if (box2(a, HALF, .05) > .10) { return vec4f(0); }
  var h = 0.; var hit = false;
  for (var i = 0; i < 44 + none; i++) {
    h = map(o + d * t); if (h < .0006) { hit = true; break; }
    t += h * .92; if (t > end) { break; }
  }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.;
  for (var i = 0; i < 8 + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .008 * f32((i - 3) * (i - 3)) + .004;
    let e = map(p + select(n * far, c * .0007, i < 4));
    if (i < 4) { g += c * e; } else { ao += max(far - e, 0.) * k; k *= .65; }
  }
  return vec4f(pow(clamp(shade(p, n, sat(1. - 5. * ao)), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
