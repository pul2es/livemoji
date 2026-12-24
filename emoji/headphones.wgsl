//! name: Headphones
//! char: 🎧
//! kind: free
//! zoom: 1.02
//! turn: 0.42
//! poke: squash=-.6 hop=.8 act=8 flip=1.5

// A solid like those of `march`, with a marcher of its own: the waves of sound lie
// around it, half clear.
fn pose() -> mat3x3f {
  return rz(.045 * m.warm * sin(m.time * TAU * .95)) * rx(.13) * ry(-.52);
}
// Two beats in a second while it is touched.
fn beat() -> f32 { let b = .5 + .5 * cos(m.time * TAU * 1.9 - 1.); return m.warm * b * b * b; }
// During a click it stands a little further away, for the waves need room.
fn away() -> f32 { let f = m.flip; return select(0., .20 * sm(0., .14, f) * sm(1., .72, f), f < 1.); }

const R0 = .735;                  // radius of the band
const TOP = .205;                 // its middle
const HUB = -.475;                // the pivot of a cup
const U = .192;                   // from the pivot to the middle of the cup
const TILT = .13;
// The band opens: its ends run outwards, its top stays.
fn bent(p: vec3f) -> vec3f { let k = max(.92 - p.y, 0.); return vec3f(abs(p.x) - .105 * m.act * k * k, p.yz); }
// Cup: x outwards, y up, z forwards.
fn in_cup(p: vec3f) -> vec3f {
  let a = turn2(p.xy - vec2f(R0, HUB), TILT - .16 * m.act) + vec2f(U, 0); return vec3f(a, p.z) / (1. + .045 * beat());
}
fn oval(q: vec3f) -> f32 { return length(vec2f(q.y * q.y / (abs(q.y) + .16), q.z)); }
fn slab(w: vec2f, e: f32) -> f32 { let q = w + e; return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - e; }
// Its face is a shallow dome.
fn shell(s: f32, u: f32) -> f32 { return smax(slab(vec2f(s - .300, abs(u - .050) - .125), .035), (u - .172 + .50 * s * s) * .95, .045); }
fn cushion(s: f32, u: f32) -> f32 { return slab(vec2f(abs(s - .200) - .105, abs(u + .158) - .088), .082); }
fn mesh(s: f32, u: f32) -> f32 { return slab(vec2f(s - .16, abs(u + .09) - .02), .01); }
// The band and, below it, the thinner arm that slides out of it.
fn along(p: vec3f) -> f32 { return select(abs(p.x), length(vec2f(p.x, p.y - TOP)), p.y > TOP) - R0; }
fn band(p: vec3f, r: f32) -> f32 {
  let bold = .022 * m.small;
  let b = slab(vec2f(abs(r) - .026 - bold, abs(p.z) - mix(.056, .084, sm(-.05, .85, p.y))), .018);
  return smax(b, .02 - p.y, .012);
}
fn arm(p: vec3f, r: f32) -> f32 {
  let bold = .016 * m.small;
  let a = max(slab(vec2f(abs(r) - .016 - bold, abs(p.z) - .038), .012), max(p.y - .1, HUB - p.y));
  let h = vec2f(length(p.yz - vec2f(HUB, 0)), abs(r + .022) - .042);
  return min(a, slab(vec2f(h.x - .080, h.y), .016));
}
// Leather padding under the crown.
fn pad(p: vec3f, r: f32) -> f32 {
  let k = sm(-.06, .74, p.y - TOP); let t = .052 * k;
  return max(slab(vec2f(abs(r + .018 + t) - t - .006, abs(p.z) - .092 * min(1.15 * sqrt(k + .0001), 1.)), min(t + .004, .046)), TOP - .05 - p.y);
}
fn map(at: vec3f) -> f32 {
  let p = bent(at); let q = in_cup(p); let s = oval(q); let r = along(p);
  return min(min(min(shell(s, q.x), cushion(s, q.x)), mesh(s, q.x)), min(min(band(p, r), arm(p, r)), pad(p, r)));
}

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
fn three(w: f32, a: vec3f, b: vec3f, c: vec3f) -> vec3f { return mix(mix(a, b, sm(.0, .55, w)), c, sm(.50, 1., w)); }
// Satin aluminium: one wide light, a darker band where it mirrors the horizon.
fn satin(n: vec3f, r: vec3f, key: f32) -> vec3f {
  var c = three(sm(-.75, .95, key), lin(0x535964u), lin(0xB9BFC8u), lin(0xEEF1F4u));
  c = mix(c, lin(0x79818Du), bump(r.y + .22, .22) * .45);
  c = mix(c, lin(0xFCFDFDu), lamp(r, normalize(vec3f(-.50, .62, .60)), vec2f(.8, .08), .22) * .75);
  return mix(c, lin(0x727A87u), pow(1. - sat(n.z), 2.6) * .70);
}
fn shade(h: Hit) -> vec3f {
  let p = bent(h.p); let q = in_cup(p); let s = oval(q); let r = along(p); let u = q.x;
  let sh = shell(s, u); let cu = cushion(s, u); let me = mesh(s, u); let ba = band(p, r); let ar = arm(p, r); let pa = pad(p, r);
  let lo = min(min(min(sh, cu), me), min(min(ba, ar), pa));
  let top = lamp(h.r, normalize(vec3f(-.50, .62, .60)), vec2f(.7, .10), .40);
  var c = satin(h.n, h.r, h.key);
  if (lo == cu || lo == pa) {
    // Soft leather, matt, with a broad sheen and a light line above.
    let g = select(h.p.xy, h.p.zy, abs(h.nl.x) > .7) * 190.; let grain = noise(g) - noise(g + vec2f(-.3, .6));
    let w = sm(-.65, 1., h.key) + grain * .05 * (1. - m.small);
    c = three(w, lin(0x131418u), lin(0x2F3238u), lin(0x5C6068u)) + lin(0x9EA4AEu) * top * .16;
    c += lin(0x8A8E94u) * pow(h.edge, 4.) * sm(-.3, .7, h.n.y) * .35;
    if (lo == cu) {
      // The seam that closes the cushion, and the shade in its hollow.
      c *= 1. - .55 * bump(u + .110, .006) * step(.25, s) * (1. - m.small);
      c *= mix(1., .45, sm(-.03, -.09, s - .2) * sm(-.24, -.10, u));
      c *= mix(.45, 1., sm(-.068, -.100, u));
    } else { c *= mix(1., .55, sm(-.045, -.02, r) * sm(.0, .4, p.y - TOP)); }
  } else if (lo == me) {
    let y = q.y; c = mix(lin(0x0B0C0Fu), lin(0x2A2D33u), sm(.15, -.28, y));
    let d = q.yz * 34.; let hole = length(fract(vec2f(d.x + .5 * floor(d.y), d.y)) - .5);
    c *= mix(1., .55, sm(.36, .24, hole) * (1. - m.small));
  } else if (lo == sh) {
    // The face is turned: its light runs in two soft fans around the pivot.
    let f = sm(.55, .85, h.nl.x * sign(h.p.x)); let a = atan2(q.y, q.z);
    c = mix(c, mix(c, lin(0xC6CBD3u), .30) * (1.08 + .42 * cos(2. * (a - 2.0)) * sm(.0, .14, s)), f * (1. - m.small * .5));
    // A bevelled lip parts the face from the side.
    c = mix(c, lin(0xF6F8FAu), bump(s - .252, .007) * .45 * f * (1. - m.small));
    c *= 1. - .30 * bump(s - .238, .007) * f * (1. - m.small);
    c *= mix(1., .42, exp(-max(cu, 0.) / .016));
    // Shade of the arm and the pivot.
    c *= mix(1., .55, exp(-max(ar, 0.) / .022));
  } else if (lo == ar) {
    // It comes out of the shade of the band.
    c *= mix(1., .45, exp(-max(.02 - p.y, 0.) / .025) * step(p.y, .03));
  }
  return c * mix(vec3f(.34, .35, .42), vec3f(1), h.ao);
}
// Bows of sound that run outwards from both cups. Straight colour, premultiplied.
fn waves(at: vec2f, px: f32) -> vec4f {
  let f = m.flip; if (f >= 1.) { return vec4f(0); }
  let v = vec2f(abs(at.x) - .34, at.y + .40); let r = length(v); let a = abs(atan2(v.y, v.x)); var sum = 0.;
  for (var i = 0; i < 3; i++) {
    let t = (f - .06 - .15 * f32(i)) / .50; if (t <= 0. || t >= 1.) { continue; }
    let wide = .017 * (1. - .4 * t);
    let e = r * max(a - .62, 0.); let d = length(vec2f(r - mix(.30, .625, t), e)) - wide;
    sum = max(sum, sat(.5 - d / px) * sm(0., .25, t) * sm(1., .55, t));
  }
  return vec4f(mix(hex(0x1E86F0u), hex(0x3FB4FFu), sm(-.8, .1, at.y)), 1) * sum;
}
fn slope(p: vec3f) -> vec3f {
  var g = vec3f(0); let n = 4 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) { let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; g += e * map(p + e * .0008); }
  return normalize(g);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let big = 1. - away(); let s = m.squash;
  let u = at / big; let q = vec2f(u.x * sqrt(s), (u.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.6)); let d = to_local(vec3f(0, 0, -1)); let steps = 90 + min(i32(m.res), 0);
  let fine = clamp(px * .2, .0004, .002); var t = 0.; var near = 1e3;
  for (var i = 0; i < steps; i++) {
    let h = map(o + d * t); near = h; if (h < fine || t > 3.2) { break; }
    t += max(h * .92, .0015);
  }
  if (near > max(fine, .004) || t > 3.2) { return waves(at, px); }
  let p = o + d * t; let nl = slope(p); let n = to_world(nl); var ao = 0.; var k = 1.; let looks = 5 + min(i32(m.res), 0);
  for (var i = 1; i <= looks; i++) { let e = .0096 * f32(i * i) + .01; ao += max(e - map(p + nl * e), 0.) * k; k *= .65; }
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(vec3f(-.40, .76, .51))), sat(1. - 3.2 * ao), 1. - sat(n.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
