//! name: Watermelon
//! char: 🍉
//! kind: free
//! zoom: 1.02
//! turn: 0.36
//! poke: squash=-.9 act=5 hop=.5 flip=1.5

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
const STEP = .95;
const MID = vec2f(.080, .375);     // brings the slice to the middle of the picture
const WIDE = 1.02;                 // angle between the two cuts
// A wedge out of a ball, that rocks on its rind.
fn rock() -> f32 { return .085 * m.warm * sin(m.time * 2.6) + .16 * m.act * cos(m.time * 9.); }
fn pose() -> mat3x3f { return rx(-.40) * ry(-.36) * rz(-.62 + rock()); }
fn map(p: vec3f) -> f32 {
  let back = p.y * sin(WIDE) - p.z * cos(WIDE);
  return smax(length(p) - 1., smax(p.z, back, .035), .030);
}
// The seeds: angle from straight down, distance from the middle, size.
const SEEDS = array<vec3f, 8>(vec3f(-1.17, .635, .97), vec3f(-.62, .655, .90), vec3f(-.05, .640, 1.0), vec3f(.52, .665, .93), vec3f(1.10, .640, .98), vec3f(-.84, .325, .90), vec3f(.10, .315, .95), vec3f(1.02, .290, .88));
// A drop with its tip up: below 0 inside.
const LEAN = .55;
fn drop2(p: vec2f, k: f32) -> f32 {
  // An egg drawn out to a blunt point.
  let y = clamp(p.y / k, -.060, .086); let u = (y + .060) / .146;
  let w = .0900 * sqrt(max(u * (1. - u), 0.)) * (1.28 - .92 * u); let e = abs(p.x / k) - w;
  return k * (e * mix(.95, .72, u) + select(0., length(vec2f(max(e, 0.), p.y / k - y)) - max(e, 0.) * .8, abs(p.y / k - y) > 0.));
}
// In text five seeds are enough.
fn spare(i: i32) -> bool { return m.small > .5 && (i == 1 || i == 3 || i == 6); }
fn flight(i: i32) -> f32 { return sat((m.flip - .02 - .05 * f32((i * 5) % 8)) / .60); }

fn shade(h: Hit) -> vec3f {
  let p = h.p; let fine = 1. - m.small; let r = length(p); let d = 1. - r;
  // Rind: light and dark bands from tip to tip, with ragged edges.
  let around = atan2(-p.z, -p.y); let far = p.x;
  let rag = noise(vec2f(far * 7., around * 6.)) - .5; let rag2 = noise(vec2f(far * 19., around * 13.)) - .5;
  let band = sin(around * 15. + 1.2 + 1.5 * rag + .8 * rag2);
  let k = h.key + .10 * rag2;
  var light = mix(lin(0x3E6E1Au), lin(0x74A836u), sm(-.75, .0, k)); light = mix(light, lin(0xA8CF62u), sm(-.05, .8, k));
  var dark = mix(lin(0x0C2E10u), lin(0x1C5620u), sm(-.75, .0, k)); dark = mix(dark, lin(0x3F8638u), sm(-.05, .8, k));
  var c = mix(light, dark, sm(-.25, .35, band));
  c = mix(c, lin(0x0E3212u), pow(h.edge, 2.6) * .45);
  c += lin(0xC8E8A0u) * exp(-dot(h.n.xy - vec2f(.30, -.05), h.n.xy - vec2f(.30, -.05)) * 14.) * .10;
  // On the cut: a dark line of skin, the pale band, then the red.
  let at = p.xy; let g = noise(at * 34.); let g2 = noise(turn2(at, .7) * 75.); let ray = atan2(p.x, -p.y);
  let wave = .012 * (noise(vec2f(ray * 9., 4.)) - .5);
  var f = mix(lin(0x2C6B1Cu), lin(0x7DB04Au), sm(.012, .040, d)); f = mix(f, lin(0xE4EFBCu), sm(.032, .078, d));
  f = mix(f, lin(0xF6E9CCu), sm(.075, .120, d)); f = mix(f, lin(0xF58A80u), sm(.105, .165, d + wave)); 
  let fall = dot(to_world(p), normalize(vec3f(-.30, .92, .2)));
  var red = mix(lin(0xB40E20u), lin(0xDA2832u), sm(-.92, -.38, fall)); red = mix(red, lin(0xEC504Eu), sm(-.50, .06, fall)); red = mix(red, lin(0xFA9384u), sm(-.06, .55, fall));
  // Sugar: a fine grain, with a few cells that hold light.
  red *= 1. + (.15 * (g - .5) + .12 * (g2 - .5)) * fine;
  red += lin(0xFFB0A0u) * (sm(.72, 1., g2) * .10 + sm(-.035, -.012, p.y) * .16) * fine;
  f = mix(f, red, sm(.135, .235, d + wave));
  f *= mix(vec3f(.80, .80, .72), vec3f(1.02), sm(-1., -.2, fall));
  // Each seed lies in a small pit.
  if (h.nl.z > .5) {
    for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
      if (spare(i)) { continue; }
      let s = SEEDS[i]; let q = turn2(at - s.y * vec2f(sin(s.x), -cos(s.x)), -LEAN * s.x); let e = drop2(q, s.z * (1. + .55 * m.small));
      let gone = sm(0., .12, flight(i)) * sm(1., .9, flight(i));
      let up = turn2(q, LEAN * s.x + .4).y;
      f = mix(f, f * vec3f(.50, .30, .34), sm(.034, .0, e) * mix(.95, .45, sm(-.05, .05, up)));
      f += lin(0xFFC0B0u) * exp(-sq((e - .018) / .013)) * sm(.02, -.07, up) * .10 * fine;
      f = mix(f, lin(0x8A0A18u), sm(.004, -.012, e) * gone * .85);
    }
  }
  c = mix(c, f, sm(.006, .014, d));
  return c * mix(vec3f(.46, .30, .20), vec3f(1), h.ao);
}
// What lies over the slice: the seeds, and drops of juice after a click. `z` is where
// the slice was met; on the rind it is below 0, and no seed shows there.
fn over(under: vec4f, z: f32, o: vec3f, d: vec3f, at: vec2f, px: f32) -> vec4f {
  var c = under;
  for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
    if (spare(i)) { continue; }
    let s = SEEDS[i]; let t = flight(i); let u = 4. * t * (1. - t); let side = sin(s.x); let size = s.z * (1. + .55 * m.small);
    let off = to_local(vec3f(.16 * side + .10 * sin(f32(i) * 2.4), .52 + .12 * sin(f32(i) * 1.7), .45) * u) + vec3f(0, 0, .012);
    // The seed keeps to the plane of the cut, and turns over in the air.
    let w = (off.z - o.z) / d.z; let p = o + d * w;
    if (abs(p.x) < 1.6) {
      let spin = TAU * sm(0., 1., t) * select(-1., 1., i % 2 == 0);
      let q = turn2(p.xy - off.xy - s.y * vec2f(side, -cos(s.x)), -LEAN * s.x + spin); let e = drop2(q, size);
      let a = sat(.5 - e / px) * step(-.2 * u - .01, z);
      if (a > 0.) {
        let deep = sat(-e / (.032 * size)); let out = vec2f(drop2(q + vec2f(.002, 0), size) - e, drop2(q + vec2f(0, .002), size) - e) / .002;
        let n = to_world(normalize(vec3f(turn2(out, LEAN * s.x - spin) * (1. - deep), .25 + deep)));
        let v = dot(n, normalize(KEY));
        var k = mix(lin(0x140A0Au), lin(0x2C1A17u), sm(-.2, .55, v)); k = mix(k, lin(0x593B32u), sm(.50, .98, v));
        let l = (n.xy - vec2f(-.42, .56)) * vec2f(1.5, 1.); k += lin(0xFFE0D0u) * exp(-dot(l, l) * 22.) * .34;
        c = mix(c, vec4f(k, 1.), a);
      }
    }
    // Juice.
    if (m.flip < 1.) {
      let r1 = hash(vec2f(f32(i), 3.)); let r2 = hash(vec2f(f32(i), 8.)); let v = sat((m.flip - .02 - .10 * r1) / .62);
      let start = to_world(vec3f((f32(i) - 3.5) * .20, -.18 - .30 * r2, 0.)).xy + MID;
      let b = start + vec2f((f32(i) - 3.2) * .085 * v, 1.62 * v * (1. + .22 * r1) - 2.1 * v * v);
      let rad = (.030 + .030 * r2) * sm(0., .10, v) * sm(1., .72, v); let q = (at - b) / max(rad, 1e-3); let l = length(q);
      let a = sat(.5 + (1. - l) * rad / px) * step(.004, rad);
      if (a > 0.) {
        var k = mix(lin(0xFF7468u), lin(0xE02630u), sm(.1, .75, l)); k = mix(k, lin(0xA80E1Eu), sm(.65, 1., l) * sm(-.9, .7, q.y + .3));
        k = mix(k, lin(0xFFD8D0u), sm(.42, .15, length(q - vec2f(-.32, .40))) * .9);
        c = mix(c, vec4f(k, 1.), a);
      }
    }
  }
  return c;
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
  var c = vec4f(0); let p = o + d * t;
  if (h <= .006) {
    var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; let known = abs(t - air.y) < .015;
    for (var i = 0; i < select(9, 4, known) + none; i++) {
      let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; let far = .0096 * f32((i - 3) * (i - 3)) + .01;
      let v = map(p + select(nl * far, e * .0007, i < 4));
      if (i < 4) { g += e * v; if (i == 3) { nl = normalize(g); } } else { shut += max(far - v, 0.) * k; k *= .65; }
    }
    if (!known) { air = vec2f(sat(1. - 3.2 * shut), t); }
    let n = to_world(nl);
    c = vec4f(shade(Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), air.x, 1. - sat(n.z))), 1);
  }
  c = over(c, select(9., p.z, h <= .006), o, d, on, px);
  return vec4f(pow(clamp(c.rgb / max(c.a, 1e-4), vec3f(0), vec3f(1)), vec3f(1. / 2.2)) * c.a, c.a);
}
