//! name: Avocado
//! char: 🥑
//! kind: free
//! zoom: .99
//! turn: 0.36
//! poke: squash=-.7 act=5 flip=1.5

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
const STEP = .92;
const MID = vec2f(.080, .075);         // brings the fruit to the middle of the picture
const NEST = vec3f(-.010, -.360, .020);  // the middle of the stone
const STONE = vec3f(.332, .362, .320);
const LEAN = -.66;
// The jolt when the stone lands again.
fn jolt() -> f32 { let t = max(m.flip - .66, 0.); return step(.66, m.flip) * exp(-t * 11.) * sin(t * 40.) * sm(1., .85, m.flip); }
fn pose() -> mat3x3f { return rx(-.46) * ry(-.40 + .10 * m.act) * rz(LEAN + .06 * m.warm * sin(m.time * 2.3) + .06 * jolt()); }

// The whole fruit: a pear without a joint, cut in half later.
fn pear(at: vec3f) -> f32 {
  let p = vec3f(at.x + .07 * at.y * at.y - .02, at.y, at.z); let r = length(vec2f(p.x, p.z * 1.05));
  let a = length(vec2f(r, p.y + .335)) - .690; let b = length(vec2f(r * 1.04, p.y - .625)) - .350;
  return smin(a, b, .76) * .93;
}
// Where the stone is on its way: 0 in its nest, 1 on top of its leap.
fn leap() -> f32 { let t = sat(m.flip / .66); return 4. * t * (1. - t); }
fn in_stone(p: vec3f) -> vec3f {
  let h = leap(); let u = p - NEST - to_local(vec3f(.08 * h, .60 * h, .75 * sm(0., .45, h))); let a = TAU * sm(.06, .94, sat(m.flip / .66));
  return vec3f(u.x, turn2(u.yz, -a));
}
fn stone(p: vec3f) -> f32 { let q = in_stone(p); return ellipsoid(vec3f(q.x, q.y - .10 * q.x * q.x, q.z), STONE); }
fn nest(p: vec3f) -> f32 { return ellipsoid(p - NEST + vec3f(0, 0, .02), STONE + .006); }
fn map(p: vec3f) -> f32 { return min(smax(smax(pear(p), p.z, .045), -nest(p), .030), stone(p)); }

fn shade(h: Hit) -> vec3f {
  let p = h.p; let fine = 1. - m.small; let st = stone(p); let d = -pear(p); let brown = st < .002; let q = in_stone(p);
  let out = atan2(p.x, p.y - NEST.y);
  // One look at the grain serves all three matters.
  var at = vec2f(out * 24., p.z * 34.); if (d > .015) { at = vec2f(out * 30., 7.); }
  var g = vec3f(0);
  var cloud = 0.;
  for (var i = 0; i < select(3, 6, brown) + min(i32(m.res), 0); i++) {
    var a = at + vec2f(f32(i & 1), f32(i >> 1u)) * .35;
    if (brown) { let j = i % 3; a = select(select(q.zx, q.yz, j == 1), q.xy, j == 0) * select(6.5, 17., i > 2) + 9. * f32(i); }
    let v = noise(a); g = vec3f(g.yz, v); cloud += v * select(.24, .10, i > 2);
  }
  if (brown) {
    // Lacquered brown, lighter and darker in long clouds.
    let v = sm(-.80, 1., h.key) + (cloud - .51) * 1.05 * fine - .10;
    var c = mix(lin(0x330E08u), lin(0x742A0Cu), sm(.02, .36, v)); c = mix(c, lin(0xAE521Au), sm(.28, .58, v)); c = mix(c, lin(0xDC8E40u), sm(.54, .92, v));
    c = mix(c, lin(0x300F06u), pow(h.edge, 2.4) * .70);
    c += lin(0xD0701Cu) * sm(.45, 1., dot(h.r, normalize(vec3f(-.55, -.62, .56)))) * .22;
    let run = m.warm * vec2f(sin(m.time * 1.9), .5 * sin(m.time * 1.3));
    let l = (h.n.xy - vec2f(-.26 + .34 * run.x, .47 + .26 * run.y)) * vec2f(3.6, 5.6);
    c = mix(c, lin(0xFFD3A0u), exp(-pow(dot(l, l), 1.5)) * .74);
    return c * mix(vec3f(.34, .22, .16), vec3f(1), h.ao);
  }
  // Skin: nearly black, green in the light, set with small bumps.
  let k = .75 * h.key + (g.y - g.z) * .95 * fine + (.5 - g.x) * .35 * fine;
  var c = mix(lin(0x14150Eu), lin(0x37382Au), sm(-.80, -.12, k)); c = mix(c, lin(0x5F6248u), sm(-.20, .45, k)); c = mix(c, lin(0x9A9E7Cu), sm(.35, .95, k) * .8);
  c += lin(0x8A8E78u) * pow(h.edge, 3.) * mix(.12, .40, sm(-.8, .1, h.n.y));
  // Flesh, from the green under the skin to butter around the stone.
  let e = d + .005 * (g.x - .5); let o = nest(vec3f(p.xy, NEST.z));
  var f = mix(lin(0x3E6410u), lin(0x86B02Au), sm(.014, .040, e)); f = mix(f, lin(0xC2D850u), sm(.030, .080, e));
  f = mix(f, lin(0xE8EC7Cu), sm(.06, .17, e)); f = mix(f, lin(0xF9F3A8u), sm(.40, .02, o) * .9 * sm(.06, .20, e));
  f *= 1. + .035 * (g.x - .5) * fine;
  // The face falls off gently from the lamp.
  f *= mix(vec3f(.82, .84, .58), vec3f(1.03), sm(-.9, .7, dot(to_world(p), normalize(vec3f(-.35, .90, .2)))));
  // The nest, and the shade that the stone throws down and to the right.
  f = mix(f, mix(lin(0x5E420Eu), lin(0xDACB64u), sm(-.10, 1., h.key)) * mix(.60, 1., sm(-.34, -.05, p.z)), sm(-.004, -.04, p.z) * sm(.03, .0, nest(p)));
  let lies = 1. - select(0., .9 * sm(0., .5, leap()), m.flip < 1.);
  f *= mix(vec3f(1), vec3f(.62, .46, .20), sm(.115, .0, stone(p - to_local(vec3f(.040, -.050, 0.)))) * .8 * lies);
  c = mix(c, f, sm(.008, .016, d));
  return c * mix(vec3f(.46, .38, .16), vec3f(1), h.ao);
}

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
// One loop marches the beam of the pixel and its samples, one looks around the point;
// so it compiles faster than kind `march`.
fn render(on: vec2f, px: f32) -> vec4f {
  let s = m.squash; let none = min(i32(m.res), 0); let d = to_local(vec3f(0, 0, -1)); let at = on - MID; let mid = spot.at - MID;
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.)); let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  let wide = spot.r * max(sqrt(s), 1. / s); var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var h = 1.;
  for (var i = 0; i < 110 + none; i++) {
    if (t > 3.8) { break; }
    h = map(select(o, o0, beam) + d * t) * STEP;
    if (beam) { if (h - wide < .002) { beam = false; spot.start = t; h = 1.; } else { t += h - wide; } continue; }
    if (h < .0006) { break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (h > .006) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; let known = abs(t - air.y) < .015;
  for (var i = 0; i < select(9, 4, known) + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let v = map(p + select(nl * far, c * .0007, i < 4));
    if (i < 4) { g += c * v; if (i == 3) { nl = normalize(g); } } else { shut += max(far - v, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * shut), t); }
  let n = to_world(nl);
  let c = shade(Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), air.x, 1. - sat(n.z)));
  return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
