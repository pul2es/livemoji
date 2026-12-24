//! name: Burger
//! char: 🍔
//! kind: free
//! zoom: 1.08
//! turn: 0.40
//! poke: squash=-1.9 hop=.3 flip=1.7

const KEY = vec3f(-.40, .76, .51);
const STEP = .95;
fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.7)) * rx(.13 - .38 * m.look.y); }

// How far each layer stands above its place: patty, tomato, leaf, upper bun.
var<private> lift: vec4f;
var<private> size: f32 = 1.;
const LEAN = vec4f(.05, -.08, .09, -.13);
fn set_layers() {
  lift = m.warm * (.5 + .5 * sin(m.time * 2.6 - vec4f(0., .5, 1., 1.5))) * vec4f(.006, .018, .030, .045);
  if (m.flip < 1.) {
    // The upper ones leave first and come home last.
    let t = saturate((m.flip - vec4f(.17, .13, .09, .05)) / vec4f(.50, .58, .66, .74));
    let h = 4. * t * (1. - t); let e = saturate((m.flip - vec4f(.67, .71, .75, .79)) / .20);
    lift += h * vec4f(.19, .40, .60, .92) + sin(e * 3.14159) * (1. - e) * vec4f(.02, .035, .05, .08);
  }
  size = 1. / (1. + .55 * sm(0., 1., lift.w));
}

struct Parts { base: f32, patty: f32, cheese: f32, tomato: f32, leaf: f32, bun: f32, rim: f32 }
fn at_layer(p: vec3f, up: f32, lean: f32, mid: f32) -> vec3f {
  let a = lean * min(up * 2., 1.); return vec3f(p.x + a * (p.y - up - mid), p.y - up - a * p.x, p.z);
}
const BUN = vec2f(.915, .700);   // radius and height of the dome
const BROW = .215;               // where it is widest
// A little fuller than an egg.
fn dome(p: vec3f) -> f32 {
  let y = p.y - BROW; let r = vec2f(BUN.x, select(.205, BUN.y, y > 0.));
  let q = vec2f(length(p.xz), y) / r; let z = q * q;
  return max((z.x + z.y - .35 * z.x * z.y - 1.) / max(2. * length(q * (1. - .35 * z.yx) / r), 1e-3), (length(q) - 1.15) * .7);
}
fn ruffle(a: f32) -> vec2f { return vec2f(sin(a * 11. + .9 * sin(a * 3. + 1.)), sin(a * 24. + 2. + sin(a * 5.))); }
fn parts(at: vec3f) -> Parts {
  let p = vec3f(at.x, (at.y + .92) / size - .92, at.z) / vec3f(size, 1., size);
  // Lower bun.
  let r0 = length(p.xz);
  let foot = vec2f(r0 - .845 - .03 * sm(-.92, -.65, p.y), abs(p.y + .745) - .175);
  let q0 = foot + vec2f(.13); let base = smax(length(max(q0, vec2f(0))) + min(max(q0.x, q0.y), 0.) - .13, p.y + .585, .05);
  // Patty with its slice of cheese.
  let b = at_layer(p, lift.x, LEAN.x, -.4); let rb = length(b.xz); let ab = atan2(p.x, p.z);
  let lump = .009 * sin(ab * 19. + 3. * sin(b.y * 13.)) + .007 * sin(ab * 37. + b.y * 31.);
  let q1 = vec2f(rb - .895, abs(b.y + .390) - .180) + .125;
  let round = length(max(q1, vec2f(0))) + min(max(q1.x, q1.y), 0.) - .125;
  let patty = round - lump * .8;
  // The slice is measured along the patty: over its top, then down its side.
  let s = rb + max(-.215 - b.y, 0.) + 5. * max(-.50 - b.y, 0.); let e = turn2(b.xz / max(rb, 1e-3) * s, .46);
  let rim = box2(e, vec2f(.835), .10) + .010 * sin(ab * 7.);
  let bead = .013 * sm(-.12, -.02, rim);
  let cheese = smax(abs(round - .024) - .020 - bead, rim, .035);
  // Two slices of tomato.
  let c = at_layer(p, lift.y, LEAN.y, -.1);
  let l = vec3f(c.x + .375, c.y + .118 - .05 * c.x, c.z - .24); let r = vec3f(c.x - .385, c.y + .100 + .06 * c.x, c.z - .27);
  let tl = vec2f(length(l.xz) - .515, abs(l.y) - .058) + .045; let tr = vec2f(length(r.xz) - .505, abs(r.y) - .058) + .045;
  let tomato = min(length(max(tl, vec2f(0))) + min(max(tl.x, tl.y), 0.), length(max(tr, vec2f(0))) + min(max(tr.x, tr.y), 0.)) - .045;
  // The leaf.
  let d = at_layer(p, lift.z, LEAN.z, .02); let rd = length(d.xz); let w = ruffle(ab); let k = sm(.50, .98, rd);
  let sheet = d.y - .035 + .085 * k * k - k * (.060 * w.x + .024 * w.y);
  let leaf = smax(abs(sheet) * .72 - .013, rd - .955 - .028 * w.y - .018 * w.x, .02);
  // Upper bun.
  let u = at_layer(p, lift.w, LEAN.w, .3);
  let bun = smax(dome(u), .050 - u.y, .06);
  return Parts(base * size, patty * size, cheese * size, tomato * size, leaf * size, bun * size, rim);
}
fn near(t: Parts) -> f32 { return min(min(min(t.base, t.patty), min(t.cheese, t.tomato)), min(t.leaf, t.bun)); }

// Mince: clumps, and crumbs between them. Its height, and how it falls away from the light.
fn mince(p: vec2f) -> vec2f {
  let q = p + .22 * vec2f(sin(p.y * 1.3 + 4.), sin(p.x * 1.1)); var h = vec2f(0);
  for (var i = 0; i < 6 + min(i32(m.res) - 1, 0); i++) {
    let j = i % 3; let f = select(select(5.1, 2.3, j == 1), 1., j == 0);
    let v = noise((q + select(vec2f(0), vec2f(-.16, .26), i > 2)) * f + f * 7.) * select(select(.28, .55, j == 1), 1., j == 0);
    h += select(vec2f(v, 0.), vec2f(0., v), i > 2);
  }
  return vec2f(h.x, h.x - h.y);
}
struct Hit { p: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, under: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let t = h.t; let lo = near(t); let fine = 1. - m.small; let edge = 1. - sat(h.n.z);
  let y = (h.p.y + .92) / size - .92; let a = atan2(h.p.x, h.p.z); let w = sm(-.55, 1., h.key);
  let shine = lamp(h.r, normalize(vec3f(-.42, .74, .52)), vec2f(.26, .14), .42);
  // Four tones from dark to light, where on them, the sheen, the shade in the corners.
  var c0: u32; var c1: u32; var c2: u32; var c3: u32; var v = w; var glow = vec3f(0); var deep: vec3f;
  if (lo == t.leaf) {
    let u = y - lift.z; let r = length(h.p.xz) / size;
    c0 = 0x1F5A04u; c1 = 0x4C9C10u; c2 = 0x7CCB22u; c3 = 0xB6EC58u; deep = vec3f(.30, .42, .12);
    // Paler veins run out to the edge.
    let q = a * 9. + .5 * sin(r * 9. + a * 4.);
    v = .62 * sm(-.60, .95, h.key) + .42 * sm(-.10, .07, u) - .03 + .09 * sm(.20, .0, abs(fract(q) - .5)) * sm(.99, .75, r) * fine;
    glow = vec3f(.11, .16, .05) * shine;
  } else if (lo == t.tomato) {
    c0 = 0x7E0C0Cu; c1 = 0xCE2618u; c2 = 0xEE4B32u; c3 = 0xFF8A6Cu; deep = vec3f(.42, .16, .14);
    glow = vec3f(.40, .21, .15) * sm(.2, .0, abs(h.r.y - .44)) * sm(.75, .0, abs(h.r.x + .30));
  } else if (lo == t.cheese) {
    c0 = 0xB56008u; c1 = 0xF0A014u; c2 = 0xFFC230u; c3 = 0xFFE07Cu; deep = vec3f(.62, .32, .12);
    glow = vec3f(.20, .17, .09) * shine;
  } else if (lo == t.patty) {
    let f = mince(vec2f(a * 13., (y - lift.x) * 15.) * mix(1., .5, m.small));
    // Lit from above like a relief.
    v = .02 + .56 * w + .72 * f.y + .50 * (f.x - .86);
    c0 = 0x1A0A06u; c1 = 0x46200Fu; c2 = 0x7C3E20u; c3 = 0xB97247u; deep = vec3f(.40, .28, .22);
    glow = vec3f(.12, .06, .03) * shine;
  } else {
    let top = lo == t.bun; let u = select(1., y - lift.w, top);
    v = select(.02 + .78 * w + .16 * sm(-.92, -.55, y), .01 + .60 * w + .40 * sm(-.05, .85, u), top) - .14 * pow(edge, 3.);
    c0 = 0x642304u; c1 = 0xAE5414u; c2 = 0xD57C27u; c3 = 0xF4B560u; deep = vec3f(.47, .25, .13);
  }
  var c = mix(lin(c0), lin(c1), sm(.04, .36, v)); c = mix(c, lin(c2), sm(.28, .64, v)); c = mix(c, lin(c3), sm(.60, 1.04, v));
  if (lo == t.bun) {
    let u = y - lift.w;
    // Baked darkest on top, pale at the foot where it did not reach the heat.
    c = mix(c, c * vec3f(.84, .60, .38), sm(.30, .95, u) * .55);
    c = mix(c, lin(0xE8B06Au) * (.35 + .75 * w), sm(.17, .06, u) * sm(-.5, .1, h.n.y) * .45);
    // One broad sheen across the shoulder, and a faint mottling of the crust.
    let z = vec2f(h.n.x + .20, h.n.y - .52) / vec2f(.62, .26);
    c = mix(c, lin(0xFFCF7Eu), .46 * exp(-dot(z, z)));
    c *= 1. + .13 * (noise(vec2f(a * 9., u * 13.)) - .5) * fine;
    c *= mix(vec3f(1), vec3f(.74, .56, .42), h.under * fine);
  }
  if (lo == t.base) { c = mix(c, lin(0xF0C88Cu) * (.4 + .7 * w), sm(-.66, -.59, y) * .6); }
  return (c + glow) * mix(deep, vec3f(1), h.ao);
}

// ---- Sesame: small drops that lie flat on the dome. Where they are, where they point.
const SEED = array<vec3f, 27>(
  vec3f(0.237,0.760,0.602), vec3f(0.032,0.860,0.421), vec3f(-0.285,0.889,0.099), vec3f(0.021,0.911,0.118), vec3f(-0.091,0.841,-0.474), vec3f(-0.001,0.680,0.744), vec3f(-0.463,0.625,0.641), vec3f(0.727,0.685,-0.132), vec3f(-0.289,0.839,-0.392), vec3f(-0.599,0.762,-0.234), vec3f(-0.143,0.895,-0.225), vec3f(0.134,0.856,-0.415), vec3f(-0.769,0.652,0.034), vec3f(0.707,0.531,0.468), vec3f(0.792,0.561,0.252), vec3f(-0.707,0.640,0.327), vec3f(0.504,0.709,0.504), vec3f(0.483,0.820,0.234), vec3f(-0.184,0.856,0.397), vec3f(0.125,0.907,-0.121), vec3f(-0.422,0.830,0.289), vec3f(0.195,0.532,0.824), vec3f(0.548,0.807,-0.133), vec3f(0.362,0.853,-0.265), vec3f(0.290,0.858,0.317), vec3f(-0.429,0.857,-0.062), vec3f(-0.267,0.728,0.638));
const ALONG = array<vec3f, 27>(
  vec3f(0.519,0.367,-0.772), vec3f(-0.258,0.351,-0.900), vec3f(-0.698,-0.231,0.677), vec3f(-0.781,-0.048,0.623), vec3f(-0.918,0.093,0.386), vec3f(0.501,-0.591,0.632), vec3f(0.857,0.106,0.504), vec3f(0.070,-0.223,-0.972), vec3f(0.644,0.411,0.645), vec3f(-0.533,-0.511,-0.674), vec3f(-0.560,-0.223,-0.798), vec3f(0.658,0.195,0.728), vec3f(-0.627,-0.625,-0.464), vec3f(-0.227,0.791,-0.569), vec3f(0.536,-0.400,-0.744), vec3f(-0.554,-0.724,0.412), vec3f(-0.211,-0.405,0.890), vec3f(0.484,-0.402,0.777), vec3f(0.786,-0.090,0.612), vec3f(-0.994,0.102,-0.027), vec3f(0.868,0.226,0.442), vec3f(-0.006,-0.835,0.550), vec3f(-0.608,0.419,0.675), vec3f(-0.164,0.284,0.945), vec3f(0.969,-0.228,-0.097), vec3f(-0.653,-0.214,0.726), vec3f(-0.868,-0.437,0.236));
fn home(p: vec3f) -> vec3f { return at_layer(vec3f(p.x, (p.y + .92) / size - .92, p.z) / vec3f(size, 1., size), lift.w, LEAN.w, .3); }
// Gives the first one on the ray, and how dark they make the point p of the bun.
var<private> under: f32;
fn seeds(o: vec3f, d: vec3f, p: vec3f) -> vec4f {
  var best = vec4f(9., 0, 0, 0); let w = home(p); under = 0.;
  let u = home(o); let v = home(o + d) - u; let vv = 1. / dot(v, v); let big = 1. + .45 * m.small;
  for (var i = 0; i < 27 + min(i32(m.res) - 1, 0); i++) {
    if (m.small > .5 && i % 2 == 1) { continue; }
    let at = SEED[i]; let tt = ALONG[i]; let k0 = u - at;
    let f = w - at - vec3f(.010, -.016, 0.); let l = dot(f, tt); under = max(under, sm(.0058, .0008, dot(f, f) - .72 * l * l));
    let k = dot(k0, v) * vv; let q = k0 - v * k;
    if (dot(q, q) > .012) { continue; }
    let nn = normalize((at - vec3f(0., BROW, 0.)) / vec3f(BUN.x * BUN.x, BUN.y * BUN.y, BUN.x * BUN.x));
    let b = cross(nn, tt); let c = k0 - nn * .008; let g = clamp(dot(q, tt) / .066, -1., 1.);
    let r = vec3f(.064, .034 * (1. - .42 * g), .024) * big * (.88 + .24 * fract(f32(i) * .618));
    let x = vec3f(dot(c, tt), dot(c, b), dot(c, nn)) / r; let y = vec3f(dot(v, tt), dot(v, b), dot(v, nn)) / r;
    let bb = dot(x, y); let aa = dot(y, y); let di = bb * bb - aa * (dot(x, x) - 1.);
    if (di <= 0.) { continue; }
    let z = (-bb - sqrt(di)) / aa;
    if (z < best.x) { let s = (x + y * z) / r; best = vec4f(z, normalize(s.x * tt + s.y * b + s.z * nn)); }
  }
  return best;
}

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
// Like kind `march`. The way, the slope and the shade share one loop, so that the
// long formula stands in the shader only once.
fn render(on_screen: vec2f, px: f32) -> vec4f {
  let down = vec2f(0., .045 * sm(.1, .3, m.look.y)); let at = on_screen - down; let mid = spot.at - down;
  set_layers();
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .85); let fine = clamp(px * .4, .0006, .0025);
  var on = -1; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = Parts(); var looks = 9;
  for (var i = 0; i < 150 + min(i32(m.res) - 1, 0); i++) {
    var q = select(o, o0, beam) + d * t;
    // Four looks for the slope, five for the shade, the last at the point itself.
    let e = (vec3f(f32(((on + 3) >> 1u) & 1), f32((on >> 1u) & 1), f32(on & 1)) * 2. - 1.) * .0007;
    let far = .0096 * f32((on - 3) * (on - 3)) + .01;
    if (on >= 0 && on < 4) { q += e; } else if (on >= 4 && on < looks) { q += nl * far; }
    own = parts(q); let v = near(own);
    if (on < 0) {
      let h = v * STEP - select(0., wide, beam);
      if (beam && h < .002) { beam = false; spot.start = t; continue; }
      if (h < fine || (i > 130 && h < .01)) { on = 0; if (abs(t - air.y) < .012) { looks = 4; } continue; }
      t += h; if (t > 2.9 || i > 130) { break; }
    } else {
      if (on < 4) { g += e * v; if (on == 3) { nl = normalize(g); } }
      else if (on < looks) { shut += max(far - v, 0.) * k; k *= .65; }
      else { break; }
      on++;
    }
  }
  if (beam) { spot.start = 3.; }
  if (on < 0) { t = 9.; }
  let p = o + d * t; var e = vec4f(9.); under = 0.;
  if (own.bun < .02 * size || (on < 0 && at.y > .2)) { e = seeds(o, d, p); }
  if (e.x < t) {
    let n = to_world(e.yzw); let w = sm(-.5, 1., dot(n, normalize(KEY)));
    var c = mix(lin(0x8A5826u), lin(0xDDB478u), sm(.0, .5, w)); c = mix(c, lin(0xF8E2B8u), sm(.42, .9, w));
    return vec4f(pow(c, vec3f(1. / 2.2)), 1.);
  }
  if (on < 0) { return vec4f(0); }
  if (looks == 9) { air = vec2f(sat(1. - 4.2 * shut), t); }
  let n = to_world(nl);
  let h = Hit(p, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), air.x, under, own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
