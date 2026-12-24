//! name: Pizza
//! char: 🍕
//! kind: free
//! zoom: .98
//! turn: 0.42
//! poke: act=6 hop=1.6 flip=1.4

const KEY = vec3f(-.40, .76, .51);
const STEP = .80;
const MID = vec2f(.225, -.085);   // brings the slice to the middle of the picture
const TIP = vec2f(0., -1.07);
const FAR = 1.85;                 // from the tip to the middle of the crust
const SIDE = vec2f(.9211, .3894); // cosine and sine of half the angle
fn pose() -> mat3x3f { return rx(-.50) * rz(.60 + .025 * m.warm * sin(m.time * 2.2)); }

// How far the slice is lifted and the cheese drawn out at its tip; springs back below 0.
fn pull() -> f32 {
  let f = m.flip; let t = max(f - .46, 0.);
  return sm(0., .32, f) * step(f, .46) + step(.46, f) * exp(-t * 9.) * cos(t * 26.) * sm(1., .8, f);
}
struct Parts { dough: f32, cheese: f32, meat: f32, side: f32, r: f32, a: f32, e: f32, top: f32, q: vec2f, ring: f32 }
fn slab(x: vec2f) -> f32 { return length(max(x, vec2f(0))) + min(max(x.x, x.y), 0.); }
fn parts(at: vec3f) -> Parts {
  let u = pull(); let k = 1. - .13 * max(u, 0.);
  var p = at / k + vec3f(0, .02 - .10 * u, 0);
  // The tip hangs, more so after a push.
  p.z += (.06 + .10 * m.act) * sq(max(.15 - p.y, 0.));
  let q = p.xy - TIP; let r = length(q); let a = atan2(q.x, q.y);
  let side = sqrt(q.x * q.x + .0022) * SIDE.x - q.y * SIDE.y;
  // Dough: thin under the cheese, a puffed rim outside.
  let rim = FAR + .004 * sin(a * 9. + .5);
  let c = vec2f(r - rim, p.z - .055);
  let ring = length(c) - .148 - .005 * sin(a * 8. + 2.) + .10 * a * a;
  let base = slab(vec2f(r - rim + .06, abs(p.z + .028) - .024)) - .012;
  let dough = smax(smin(base, ring, .06), side, .022);
  // Cheese: a soft sheet that runs over the cut in drops.
  let hill = .012 * sin(p.x * 9. + 2.) * sin(p.y * 8.) + .007 * sin(p.x * 21. + p.y * 13.);
  let top = p.z - .040 - hill;
  let edge = max(side - .006 - .005 * sin(r * 9.), r - FAR + .085 + .018 * sin(a * 23.) + .012 * sin(a * 41.));
  var cheese = smax(smax(edge, top, .06), -.012 - p.z, .02);
  let v = q.y * SIDE.x + abs(q.x) * SIDE.y - vec3f(.65, .97, 1.41) - select(0., 9., q.x > 0.);
  let long = vec3f(.060, .190, .090) * (1. + .10 * m.warm * sin(m.time * 3. + vec3f(0, 2, 4)) + .8 * m.act * .3);
  let z = p.z - clamp(vec3f(p.z), -long, vec3f(.0)); let s = saturate(-p.z / long);
  let drops = sqrt(v * v + (side - .004) * (side - .004) + z * z) - .026 - .011 * s * s - .030 * (1. - s) * (1. - s);
  cheese = smin(cheese, min(drops.x, min(drops.y, drops.z)), .10);
  // What the tip lets down when it is pulled.
  let l = .02 + .37 * max(u, 0.); let t = sat((.22 - q.y) / l);
  let string = length(vec3f(q.x, q.y - .22 + l * t, p.z - .005 + .03 * t)) - min(.070 * u, .070) * mix(1., .28 + .34 * t * t, sm(0., .75, t));
  cheese = smin(cheese, string, .07);
  // Salami: thin rounds with a curled edge, that lie on the cheese.
  let far = sqrt((q.x - vec4f(-.18, .30, .075, -.585)) * (q.x - vec4f(-.18, .30, .075, -.585)) + (q.y - vec4f(1.13, 1.40, .67, 1.45)) * (q.y - vec4f(1.13, 1.40, .67, 1.45))) - vec4f(.220, .225, .185, .20) * (1. + .12 * m.small);
  let e = min(min(far.x, far.y), min(far.z, far.w));
  let curl = sm(-.075, .0, e);
  let meat = slab(vec2f(max(e, side + .004) + .010, abs(top - .018 - .026 * curl) - .012)) - .010;
  return Parts(dough * k, cheese * k, meat * k, side, r, a, e, top, q, ring);
}
fn near(t: Parts) -> f32 { return min(t.dough, min(t.cheese, t.meat)); }

// Soft round spots, scattered: 1 in the middle of one, and which it is.
fn spots(p: vec2f, dense: f32) -> vec2f {
  let i = floor(p); var best = vec2f(0);
  for (var k = 0; k < 9 + min(i32(m.res) - 1, 0); k++) {
    let c = i + vec2f(f32(k % 3), f32(k / 3)) - 1.; let a = hash(c); let b = hash(c + 31.7); let z = hash(c + 77.3);
    let v = p - c - .15 - .7 * vec2f(a, b); let u = turn2(v, a * 6.) * vec2f(1., 1. + .7 * b);
    let d = (1. - length(u) / (.22 + .42 * z * z)) * step(1. - dense, b);
    if (d > best.x) { best = vec2f(d, z); }
  }
  return best;
}

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let t = h.t; let q = t.q; let w = sm(-.45, 1., h.key); let fine = 1. - m.small; let lo = near(t);
  let shine = lamp(h.r, normalize(vec3f(-.35, .72, .60)), vec2f(.30, .12), .38);
  let face = sm(.55, .85, 1. - abs(h.nl.z)) * sm(-.03, -.008, t.side) * step(t.dough, min(t.cheese, t.meat));
  // On the cut the pattern runs in the plane of the cut.
  let at = mix(q, vec2f(t.r, h.p.z * 1.3), step(.5, face));
  let g = noise(at * 6. + .9 * noise(at.yx * 11. + 9.)); let g3 = noise(turn2(at, .7) * 48.); let b = spots(at * select(7., 24., lo == t.meat), select(.62, .8, lo == t.meat));
  if (lo == t.meat) {
    var c = mix(lin(0x5E0E0Au), lin(0xA82016u), sm(.0, .55, w)); c = mix(c, lin(0xD2402Au), sm(.45, 1., w));
    // Pale fat in the meat, a dark roasted edge.
    c = mix(c, lin(0xEE9070u), sm(.0, .5, b.x) * .42 * fine);
    c = mix(c, lin(0x7E1A10u), sm(.50, .72, g3) * .40 * fine);
    c = mix(c, lin(0x5E0F0Au), sm(-.045, -.004, t.e) * .72);
    c += lin(0xFFB890u) * shine * .30;
    return c * mix(vec3f(.42, .22, .16), vec3f(1), h.ao);
  }
  if (lo == t.cheese) {
    var c = mix(lin(0xB0620Eu), lin(0xEBA32Cu), sm(.0, .50, w)); c = mix(c, lin(0xFBCB5Eu), sm(.36, .78, w)); c = mix(c, lin(0xFFE79Eu), sm(.75, 1., w));
    let flat_ = sm(.4, .8, h.nl.z);
    // Milky pools, golden blisters with a darker heart.
    c = mix(c, lin(0xFFEBB4u) * mix(.7, 1., w), sm(.55, .85, 1. - g) * .55 * flat_);
    c = mix(c, lin(0xE79A30u), sm(.45, .75, g) * .55 * flat_);
    c = mix(c, lin(0xDE8A24u), sm(.0, .55, b.x) * .75 * flat_ * mix(1., .4, m.small));
    c = mix(c, lin(0xA54C12u), sm(.22, .95, b.x + .22 * (g3 - .5)) * .72 * sm(.25, .55, b.y) * flat_ * fine);
    // Sauce shows at the crust.
    c = mix(c, lin(0xC8401Au), sm(-.07, .0, t.r - FAR + .130 - .04 * (g - .5)) * .7);
    c += lin(0xFFF0C0u) * shine * .28;
    // The salami throws a warm shade.
    c *= mix(vec3f(.58, .34, .20), vec3f(1), sm(-.01, .045, t.e));
    return c * mix(vec3f(.62, .34, .16), vec3f(1), h.ao);
  }
  // Crust: baked darkest on top of the puff, pale where it was cut.
  let up = h.p.z; let bake = sm(.25, .95, h.nl.z) * .5 + .5 * g;
  var c = mix(lin(0x6E2E06u), lin(0xC4721Eu), sm(.0, .5, w)); c = mix(c, lin(0xE8A447u), sm(.42, .85, w)); c = mix(c, lin(0xF9CC7Eu), sm(.82, 1., w) * .7);
  c *= mix(vec3f(1), vec3f(.74, .52, .30), sm(.45, .85, bake) * .60);
  c = mix(c, lin(0x74300Au), sm(.05, .95, b.x + .3 * (g3 - .5)) * .55 * sm(.35, .7, b.y) * fine);
  c *= 1. + .10 * (g3 - .5) * fine;
  var crumb = mix(lin(0xC08A48u), lin(0xFBE6B8u), sm(-.1, .62, w)); crumb = mix(crumb, crumb * vec3f(.76, .62, .46), sm(.45, .75, g3) * fine);
  crumb = mix(crumb, lin(0xB0702Au), sm(-.030, -.004, t.ring) * step(FAR - .2, t.r));
  c = mix(c, crumb, face);
  c += lin(0xFFE0A8u) * shine * .20 * (1. - face);
  return c * mix(vec3f(.46, .26, .14), vec3f(1), h.ao);
}

// Like kind `march`, with the slope and the shade in one loop, for it is long to compile.
fn render(on: vec2f, px: f32) -> vec4f {
  let at = on - MID; let mid = spot.at - MID;
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false;
  for (var i = 0; i < 170; i++) {
    if (t > 4.) { break; }
    let h = near(parts(select(o, o0, beam) + d * t)) * STEP - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0005) { hit = true; break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = Parts();
  // Four for the slope, five for the shade, the last for the point itself.
  // A count the compiler does not know keeps it from unrolling.
  for (var i = 0; i < 10 + min(i32(m.res) - 1, 0); i++) {
    let j = f32(i - 3); let far = .0096 * j * j + .01;
    let e = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0007;
    own = parts(p + select(select(nl * far, e, i < 4), vec3f(0), i == 9)); let v = near(own);
    if (i < 4) { g += e * v; if (i == 3) { nl = normalize(g); } }
    else if (i < 9) { shut += max(far - v, 0.) * k; k *= .65; }
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
