//! name: Candle
//! char: 🕯️
//! kind: free
//! zoom: 1.06
//! turn: 0.42
//! idle: 9
//! poke: squash=-.5 flip=2.3

const KEY = vec3f(-.40, .76, .51);
const MID = .13;      // the candle stands beside the middle, to leave room for the ring
const WAX = .355;     // its radius
const POOL = .280;    // height of the melted wax
const FOOT = -.80;
const LOOP = vec2f(-.735, -.655);
fn pose() -> mat3x3f { return rx(.33); }

// A click: a puff bends the flame away, smoke, and a new flame.
fn flame_on() -> f32 { let f = m.flip; return sm(.085, .02, f) + sm(.66, .78, f) + .22 * bump(f - .80, .035); }
fn glow() -> f32 { let f = m.flip; return (sm(.12, .03, f) + sm(.64, .82, f)) * (1. - .09 * m.warm * (.5 + .5 * sin(m.phase * 1.7) * sin(m.phase * .73 + 1.))); }

// The edge has melted unevenly.
fn lip(a: f32) -> f32 { return .425 + .040 * sin(a + 1.0) + .020 * sin(2. * a + .9) + .012 * sin(3. * a + 2.); }
fn smin4(d: vec4f, k: f32) -> f32 { return smin(smin(d.x, d.y, k), smin(d.z, d.w, k), k); }
// Four drips at once: where, how long, how wide.
fn drips(a: f32, y: f32, z: f32, at: vec4f, end: vec4f, w: vec4f) -> f32 {
  let dx = (fract((a - at) / TAU + .5) - .5) * TAU * WAX;
  let dy = y - clamp(vec4f(y), end, vec4f(.32));
  // A broad root, a thin neck, a heavy drop.
  let r = w * (.66 + .50 * smoothstep(end + .16, end + .01, vec4f(y)) + .75 * smoothstep(end + .06, vec4f(.44), vec4f(y)));
  return smin4(sqrt(dx * dx * .9 + dy * dy + z * z * mix(1., 2.2, sm(.05, .38, y))) - r, .055);
}
fn wax(p: vec3f) -> f32 {
  let q = vec3f(p.x - MID, p.yz); let r = length(q.xz); let a = atan2(q.x, q.z);
  let top = mix(POOL, lip(a), sm(.10, WAX * .93, r));
  let side = r - WAX - .010 * sm(-.2, .35, q.y) - .004 * sin(a * 2. + q.y * 5.);
  let d = smax(side, (q.y - top) * .82, .065);
  let z = r - WAX - .004;
  let one = drips(a, q.y, z, vec4f(-.86, -.40, .12, .80), vec4f(-.36, .11, .235, -.10), vec4f(.038, .034, .026, .042));
  let two = drips(a, q.y, z, vec4f(-1.62, 1.50, 2.6, -2.6), vec4f(-.02, .06, -.2, .0), vec4f(.040, .038, .04, .04));
  return max(smin(d, min(one, two), .050), FOOT - q.y);
}
fn wick(p: vec3f) -> f32 {
  let q = p - vec3f(MID, 0, 0);
  return capsule(q, vec3f(0, POOL - .02, 0), vec3f(.012, POOL + .13, 0), .015 + .006 * m.small);
}
// Spun from one sheet: a dish with a rolled edge, and a cup that grips the candle.
fn holder(p: vec3f) -> f32 {
  let q = vec2f(length(vec2f(p.x - MID, p.z)), p.y);
  var d = max(q.x - .52, abs(q.y - FOOT) - .020);
  d = smin(d, seg(q, vec2f(.52, FOOT), vec2f(.665, FOOT + .115)) - .020, .06);
  d = smin(d, length(q - vec2f(.680, FOOT + .125)) - .034, .012);
  let cup = max(abs(q.x - WAX - .030) - .022, abs(q.y - FOOT - .10) - .10);
  d = smin(d, cup, .05);
  d = smin(d, length(q - vec2f(WAX + .040, FOOT + .195)) - .032, .012);
  // The ring stands upright on the edge of the dish: a band, with a rest for the thumb.
  let t = vec3f(p.x - LOOP.x, p.y - LOOP.y, p.z);
  let k = vec2f(abs(length(t.xy) - .170) - .014, abs(t.z) - .062) + .012;
  let ring = length(max(k, vec2f(0))) + min(max(k.x, k.y), 0.) - .012;
  return min(d, ring);
}
fn parts(p: vec3f) -> vec3f { return vec3f(wax(p), holder(p), wick(p)); }
fn near(t: vec3f) -> f32 { return min(t.x, min(t.y, t.z)); }

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32, t: vec3f }

fn brass(h: Hit) -> vec3f {
  let r = h.r; let y = r.y - .20 * r.x;
  var v = mix(.12, .42, sm(-.95, -.10, y));
  v = mix(v, .10, bump(y - .04, .13) * .9);
  v = mix(v, .74, sm(.10, .40, y)); v = mix(v, .44, sm(.50, 1., y));
  v += .55 * lamp(r, normalize(vec3f(-.70, .42, .58)), vec2f(.11, .5), .13) + .38 * lamp(r, normalize(vec3f(.12, .90, .42)), vec2f(.7, .05), .10);
  v -= .30 * lamp(r, normalize(vec3f(.42, .30, .80)), vec2f(.10, .9), .30);
  v += .22 * lamp(r, normalize(vec3f(.95, .25, .15)), vec2f(.12, .9), .25);
  v = .42 + (v - .42) * 1.22;
  var c = gold(clamp(v, .04, 1.) * mix(.7, 1., h.ao));
  // The candle stands mirrored in the dish.
  let q = vec2f(length(vec2f(h.p.x - MID, h.p.z)), h.p.y);
  let m_ = sm(.62, .42, q.x) * step(q.x, .6) * step(q.y, FOOT + .10) * step(WAX + .05, q.x);
  c = mix(c, lin(0xF0C890u) * .55, m_ * .16);
  return c * mix(vec3f(.42, .30, .20), vec3f(1), h.ao);
}
fn shade(h: Hit) -> vec3f {
  let g = glow(); let q = vec3f(h.p.x - MID, h.p.yz);
  if (h.t.z < min(h.t.x, h.t.y)) {
    let e = sm(.10, .13, q.y - POOL) * sm(.05, .09, m.flip) * sm(.80, .55, m.flip);
    return mix(lin(0x2A1C16u), lin(0xFF5A18u), e);
  }
  if (h.t.y < h.t.x) { return brass(h); }
  let r = length(q.xz); let in_ = sm(WAX * 1.02, WAX * .72, r) * sm(.2, .8, h.nl.y + .4);
  // Wax: matt and milky. Light wanders in it, so the shade stays warm and pale.
  let w = .85 * h.key + .10;
  var c = mix(lin(0xA67F63u), lin(0xDCC2A4u), sm(-.55, .10, w)); c = mix(c, lin(0xF4E5CDu), sm(-.05, .55, w)); c = mix(c, lin(0xFDF6E9u), sm(.50, 1., w));
  c *= mix(1., .82, sm(.1, -.75, q.y));
  c *= mix(vec3f(.62, .46, .36), vec3f(1), h.ao);
  c = mix(c, lin(0xB08A72u), pow(h.edge, 3.) * .55);
  c += lin(0xFFF6E8u) * lamp(h.r, normalize(vec3f(-.55, .45, .70)), vec2f(.10, .25), .30) * .16 * (1. - in_);
  // The flame shines through the top of it, and lights the pool.
  let deep = exp(-max(lip(atan2(q.x, q.z)) - q.y, 0.) / .24);
  let through = mix(lin(0xFFB868u), lin(0xFFEDB4u), sm(.25, .95, deep)) * (.80 + .34 * sm(-.3, .9, w)) * mix(vec3f(.80, .62, .44), vec3f(1), h.ao);
  c = mix(c, through, g * deep * .80 * (1. - in_));
  let hot = mix(lin(0xFFC24Eu), lin(0xFFF3BCu), sm(.32, .06, r));
  c = mix(c, mix(lin(0xE9D3B4u) * mix(.75, 1., h.ao), hot, g), in_ * .92);
  return c;
}

fn over(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(mix(a.rgb, c, k), a.a + k - a.a * k); }

// The flame: round below, drawn out to a point, blown about by the air.
fn fire(a: vec4f, p: vec2f, px: f32) -> vec4f {
  let on = flame_on(); if (on < .02) { return a; }
  let puff = sm(.0, .06, m.flip) * step(m.flip, .3);
  let tall = (.53 + .05 * m.small) * on * (1. + .07 * m.warm * sin(m.phase * 1.31) + .04 * m.warm * sin(m.phase * 2.3));
  let v = (p.y + .055) / tall; let k = sat(v);
  let bend = m.warm * (.040 * sin(m.phase - 2.4 * v) + .020 * sin(m.phase * 1.9 - 4. * v)) + .42 * puff + .030 * sin(4.4 * k - 1.2);
  let x = p.x - bend * k * k;
  // Half its width over its height: widest at a third.
  let w = (.138 + .03 * m.small) * mix(.6, 1., on) * sqrt(k) * pow(1. - k, .86) * 2.02;
  let s = max(abs(x) - w, max(-v, v - 1.) * tall) * .80;
  let cov = sat(.5 - s / px);
  if (cov <= 0.) { return a; }
  let u = abs(x) / max(w, .01);
  // Palest inside, colour at the outline and at the tip.
  let heat = (1. - u * u) * sm(1.05, .55, k);
  var c = mix(hex(0xF58A12u), hex(0xFFB422u), sm(.0, .30, heat));
  c = mix(c, hex(0xFFD84Cu), sm(.18, .50, heat)); c = mix(c, hex(0xFFF3A8u), sm(.42, .74, heat)); c = mix(c, hex(0xFFFEF0u), sm(.66, .96, heat));
  c = mix(c, hex(0xFFA81Eu), .45 * m.small);
  // Around the wick it is thin and blue.
  let low = sm(.24, .0, k);
  c = mix(c, hex(0xF0A850u), low * .55); c = mix(c, hex(0x6E9BE8u), sm(.13, .0, k) * .75 * (1. - m.small));
  let wk = seg(p, vec2f(0, -.10), vec2f(.012, .045)) - .014;
  c = mix(c, hex(0x5A2A12u), sat(.5 - wk / px) * .85);
  return over(a, c, cov * mix(1., .62, sm(.16, .0, k)));
}
// A thin thread that curls more the higher it is.
fn smoke(a: vec4f, p: vec2f, px: f32) -> vec4f {
  let f = m.flip; if (f > .85 || f < .06) { return a; }
  let rise = .80 * sm(.03, .30, f); let y = p.y - .03; let k = sat(y / .75);
  let x = p.x - (.10 * k * sin(y * 8.5 - f * 24.) + .05 * k * sin(y * 17. - f * 33. + 1.)) - .05 * k;
  let w = .010 + .030 * k;
  let d = abs(x) / w;
  let body = exp(-d * d * .8) * sm(-.01, .03, y) * sm(rise, rise * .6, y) * sm(.74, .52, y) * sm(.84, .60, f);
  return over(a, hex(0x959197u), body * .80);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let e = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(e, 2.));
  let o0 = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let none = min(i32(m.res) - 1, 0);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false; var last = 1.;
  for (var i = 0; i < 120 + none; i++) {
    if (t > 3.6) { break; }
    let h = near(parts(select(o, o0, beam) + d * t)) * .95 - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0006) { hit = true; break; }
    t += h; last = h;
  }
  // Out of steps in a narrow groove is a hit all the same.
  hit = hit || (!beam && last < .003);
  if (beam) { spot.start = 9.; }
  var out_ = vec4f(0);
  if (hit) {
    let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = vec3f(0);
    for (var i = 0; i < 10 + none; i++) {
      let j = f32(i - 3); let far = .0096 * j * j + .01;
      let c = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0010;
      own = parts(p + select(select(nl * far, c, i < 4), vec3f(0), i == 9)); let v = near(own);
      if (i < 4) { g += c * v; if (i == 3) { nl = normalize(g); } }
      else if (i < 9) { shut += max(far - v, 0.) * k; k *= .65; }
    }
    let n = to_world(nl);
    let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z), own);
    out_ = vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  }
  let tip = to_world(vec3f(MID, POOL + .11, 0)).xy;
  return fire(smoke(out_, e - tip, px), e - tip, px);
}
