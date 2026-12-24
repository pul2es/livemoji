//! name: Rose
//! char: 🌹
//! kind: free
//! zoom: 1.05
//! turn: 0.42
//! poke: squash=-.6 hop=.5 act=5 flip=2.4

const KEY = vec3f(-.40, .76, .51);
const STEP = .80;
const BASE = vec3f(.0, -.20, .0);     // where the bloom sits on its stem
fn pose() -> mat3x3f { return rx(.34) * rz(-.05); }

// Twelve petals in four rings of three, the outer ones first. How far each is shut:
// all close at once and open one by one, from the outside.
fn shut(n: vec2f) -> vec2f {
  let f = m.flip; let t = saturate((f - .24 - .046 * n) / .24);
  return sm(.0, .15, f) * (1. - t * t * (3. - 2. * t)) * step(f, .9999);
}
// Distance to the nearest petal of a ring, how far below its rim, its number, which side.
struct Petal { d: f32, rim: f32, n: f32, off: f32, x: f32 }
const ROUND = vec4f(.460, .375, .270, .155);
const TALL = vec4f(.80, .98, 1.04, 1.03);
const FLARE = vec4f(.44, .27, .18, .10);
const NECK = vec4f(.04, .15, .22, .20);
const LOWEST = vec4f(.02, .46, .56, .60);
const FIRST = vec4f(-.55, .55, -.35, .9);
fn ring(q: vec3f, ang: f32, far: f32, j: i32, one: vec4f) -> Petal {
  let flare = dot(FLARE, one);
  // Of its three petals the two nearest count.
  let part = TAU / 3.; let b = ang - dot(FIRST, one); let id = round(b / part); let a0 = b - id * part; let side = select(-1., 1., a0 > 0.);
  let a = vec2f(a0, a0 - side * part); var n = vec2f(id, id + side); n = n - 3. * floor(n / 3.) + f32(j) * 3.;
  let s = shut(n);
  let wave = m.warm * sin(m.time * 2.2 - n * .55);
  let R = dot(ROUND, one) * (1. - .24 * s + .02 * wave); let T = dot(TALL, one) * (1. + (.10 - .03 * f32(j)) * s);
  let w = 1.30 + .15 * f32(j); let x = a / w; let x2 = min(x * x, vec2f(1.6)); let x6 = x2 * x2 * x2;
  // The rim: high in the middle with a soft point, down to the base at both sides.
  let point = max(1.10 - sqrt(x * x * 9. + .02), vec2f(0));
  let top = T * (.98 - .30 * x2 - .62 * x6 + .045 * point * point);
  let slope = T * (.60 * abs(x) + 3.72 * x2 * x2 * abs(x)) / (w * R);
  let e = max((q.y - top) / sqrt(1. + slope * slope), (abs(x) - 1.) * w * R * .9);
  // The cup: round below, a neck above, and the rim rolls outwards.
  let y0 = .36; let low = min(q.y - y0, 0.) * R / y0;
  let up = max(q.y - y0, 0.) / (T - y0); // The side that lies under the next petal stays flat.
  let tuck = smoothstep(vec2f(-.95), vec2f(-.30), x) * sm(dot(LOWEST, one), dot(LOWEST, one) + .44, q.y);
  let c = clamp(1. + e / .30, vec2f(0), vec2f(1.4)); let curl = c * c * c * tuck;
  let neck = dot(NECK, one) * (1. - s) + (.62 + .08 * f32(j)) * s;
  let f = R * (1. + .075 * x - neck * up * up + (flare * (1. + .30 * wave) * (1. - s) + .02) * curl)
    + .012 * sin(a * 4.6 + n * 1.7) * min(c, vec2f(1)) * (1. - s);
  let r = sqrt(far * far + low * low) - f;
  // The edge is cut square to the petal, however far it leans.
  let lean = flare * R * 10. * c * c * tuck * (1. - s); let long = sqrt(1. + lean * lean);
  let h = abs(r) / long - .0012 - .002 * c * tuck; let g = e * long + lean * r / long;
  let o = max(g, vec2f(0)); let i = max(h, vec2f(0));
  let d = sqrt(o * o + i * i) + min(max(g, h), vec2f(0)) - .0062;
  let k = select(vec2f(0, 1), vec2f(1, 0), d.x < d.y);
  return Petal(dot(d, k), dot(g, k), dot(n, k), dot(r, k), dot(x, k));
}

// ---- Green.
fn middle(y: f32) -> vec2f { let k = BASE.y - y; return vec2f(.10 * k * k + .02 * sin(k * 5.) , 0.); }
fn stem(p: vec3f) -> f32 {
  let y = clamp(p.y, -1.10, BASE.y); let k = BASE.y - y; let c = middle(y);
  let d = length(p - vec3f(c.x, y, c.y)) * .96 - .031 - .032 * sm(.13, .0, k) - .030 * m.small;
  // Three thorns, bent downwards.
  let g = vec3f(-.21, -.46, -.66); let side = vec3f(1., -1., 1.);
  let x = (p.x - c.x) * side; let yy = p.y - BASE.y - g + .9 * max(x - .03, vec3f(0)) ;
  let t = saturate((x - .022) / .070); let q = sqrt(yy * yy + p.z * p.z + sq3(x - .022 - t * .070)) * .8 - .024 * (1. - t) * (1. - t) - .001;
  return smax(smin(d, min(q.x, min(q.y, q.z)), .012), -1.0 - p.y, .015);
}
fn sq3(x: vec3f) -> vec3f { return x * x; }
// Five sepals: along, across, and how far from the outline.
struct Blade { d: f32, u: f32, v: f32, rim: f32 }
fn sepal(q: vec3f, ang: f32, far: f32) -> Blade {
  let part = TAU / 5.; let b = ang - .35; let id = round(b / part); let a = b - id * part;
  let x = far * cos(a) - .02; let z = far * sin(a);
  let L = .52; let u = x / L; let k = sat(u); let h = fract(id * .4 + .2);
  let y = q.y + .035 - (.10 + .34 * h) * k + (.42 + .10 * h) * k * k - .9 * z * z;
  let w = .125 * pow(k + .001, .5) * (1. - k) * (1.35 - .35 * k);
  let e = max(abs(z) - w, max(x - L, -x)) * .85; let t = abs(y) * .78 - .010 * (1. - k * .8) - .006 * exp(-900. * z * z) * (1. - k);
  let o = max(e, 0.); let i = max(t, 0.);
  return Blade(sqrt(o * o + i * i) + min(max(e, t), 0.) - .004, u, z / max(w, .01), e);
}
// Two leaves of the stem at once.
struct Leaves { d: vec2f, u: vec2f, v: vec2f, rim: vec2f }
fn leaves(p: vec3f) -> Leaves {
  let L = vec2f(.80, .74); let at = vec2f(-.70, -.80);
  let c0 = vec2f(middle(at.x).x, middle(at.y).x);
  let a = vec2f(.50, .56) + .05 * m.warm * sin(m.time * 1.9) + .10 * clamp(m.act, -1., 1.); let c = cos(a); let s = sin(a);
  let dx = (p.x - c0) * vec2f(1, -1); let dy = p.y - at;
  let x = c * dx + s * dy; let t = c * dy - s * dx; let u = x / L; let k = saturate(u);
  let v = t + vec2f(.30, .26) * k * k - .10 * k; let z0 = p.z - vec2f(.24, .22) * k;
  let y = .90 * v - .43 * z0; let z = .43 * v + .90 * z0 - .65 * y * y;
  let j = saturate((u - .16) / .84);
  let teeth = abs(fract(u * 11. - abs(y) * 9.) - .5) * .020 * (1. - m.small) * smoothstep(vec2f(.0), vec2f(.2), j) * (1. - j);
  let w = .185 * 3.5 * pow(j + .0001, vec2f(.9)) * (1. - max(u, j)) * (1.30 - .34 * j * j) * .85 + .013 + teeth;
  let e = (abs(y) - w) * .80; let far = max(e, max(-x, x - L));
  let thick = .010 * smoothstep(vec2f(-.01), vec2f(.10), -far) + .012 * exp(-900. * y * y) * (1. - k);
  let h = abs(z) - thick; let o = max(far, vec2f(0)); let i = max(h, vec2f(0));
  return Leaves((sqrt(o * o + i * i) + min(max(far, h), vec2f(0)) - .006) * .9, u, y / max(w, vec2f(.01)), far);
}

struct Parts { red: Petal, stem: f32, cup: Blade, leaf: Leaves }
// On the way (`way`) far things are only guessed from below, in the slope and the shade never.
fn parts(at: vec3f, way: bool) -> Parts {
  let sway = m.warm * .05 * sin(m.time * 1.3) + .05 * clamp(m.act, -1., 1.); let h = max(at.y + 1., 0.);
  let p = vec3f(at.x - sway * h * h * .5, at.yz);
  let q = p - BASE; let ang = atan2(q.x, q.z); let far = length(q.xz);
  // Each part has a bound that costs nothing; the part is worked out only where that is
  // less than what was found already, and on the way only when it is near.
  let reach = select(.42, .07, way); let st = stem(p); var low = min(st, reach);
  let c = vec3f(length(q) - .56, max(p.y + .22, max(abs(p.z + .02) - .42, abs(p.x) - .98)), length(q - vec3f(0., .46, 0.)) - .78);
  var cup = Blade(max(c.x, .02), 0., 0., 0.); if (c.x < low) { cup = sepal(q, ang, far); low = min(low, cup.d); }
  var leaf = Leaves(vec2f(max(c.y, .02)), vec2f(0), vec2f(0), vec2f(0)); if (c.y < low) { leaf = leaves(p); low = min(low, min(leaf.d.x, leaf.d.y)); }
  var best = Petal(max(c.z, .02), 0., 0., 0., 0.);
  if (c.z < low) {
    best.d = 9.;
    for (var j = 0; j < 4 + min(i32(m.res), 0); j++) {
      let one = vec4f(vec4i(j) == vec4i(0, 1, 2, 3));
      if (far - dot(ROUND, one) * (1.12 + 2.1 * dot(FLARE, one) * sm(.0, .44, q.y - dot(LOWEST, one))) > low) { continue; }
      let r = ring(q, ang, far, j, one); if (r.d < best.d) { best = r; low = min(low, r.d); }
    }
    best.d = min(best.d, .4);
  }
  return Parts(best, st, cup, leaf);
}
fn near(t: Parts) -> f32 { return min(min(t.red.d, t.stem), min(t.cup.d, min(t.leaf.d.x, t.leaf.d.y))); }

struct Hit { p: vec3f, n: vec3f, key: f32, ao: f32, edge: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let own = h.t; let w = h.key; let lo = near(own);
  if (lo == own.red.d) {
    let r = own.red; let t = w * .75 + .25 * h.p.y;
    var c = mix(lin(0x3E000Eu), lin(0x880318u), sm(-.65, -.10, t)); c = mix(c, lin(0xC80C1Eu), sm(-.20, .35, t));
    c = mix(c, lin(0xE8242Eu), sm(.20, .75, t));
    // The rolled rim catches the light; velvet glows where it turns away.
    let lip = sm(-.16, .0, r.rim);
    c = mix(c, lin(0xF0383Eu), lip * lip * sm(-.2, .9, w) * .55);
    c = mix(c, lin(0xFF6C68u), sm(.60, 1.02, w) * .26 + sm(-.006, .006, r.rim) * sm(.1, 1., w) * .30);
    c = mix(c, lin(0xD8283Cu), pow(h.edge, 2.) * sm(-.3, .5, w) * .25);
    // Fine veins run up to the rim.
    c *= 1. + .10 * (noise(vec2f(r.x * 26. + r.n * 9., r.rim * 2.5)) - .5) * (1. - m.small) * sm(-.0, -.06, r.rim);
    // Inside a petal it is deep.
    let inner = sm(.003, -.003, r.off);
    c = mix(c, c * vec3f(.34, .16, .22), inner * sm(-.05, -.42, r.rim));
    return c * mix(vec3f(.16, .03, .06), vec3f(1), h.ao * sqrt(h.ao));
  }
  if (lo == own.stem) {
    var c = mix(lin(0x1C5A12u), lin(0x4E9A26u), sm(-.6, .3, w)); c = mix(c, lin(0x9AD456u), sm(.3, 1., w));
    return c * mix(vec3f(.30, .45, .25), vec3f(1), h.ao);
  }
  var u = own.cup.u; var v = own.cup.v; var e = own.cup.rim; var leafy = 0.;
  if (lo != own.cup.d) { let k = select(vec2f(0, 1), vec2f(1, 0), own.leaf.d.x < own.leaf.d.y); u = dot(own.leaf.u, k); v = dot(own.leaf.v, k); e = dot(own.leaf.rim, k); leafy = 1.; }
  let f = u * 7. - abs(v) * 1.5; let r = abs(fract(f) - .5);
  let on = leafy * sm(.16, .26, u) * sm(.92, .70, u) * sm(1.02, .75, abs(v)) * (1. - m.small);
  let t = w + (fract(f) - .5) * sm(.5, .40, r) * on * .34 - .10 * v;
  var g = mix(lin(0x0E4A16u), lin(0x2A7E20u), sm(-.35, .30, t)); g = mix(g, lin(0x5CAE30u), sm(.20, .80, t)); g = mix(g, lin(0x96D45Au), sm(.70, 1.15, t));
  g = mix(g, lin(0x8ACB58u), sm(.44, .5, r) * on * .35);
  g = mix(g, lin(0xB4E07Eu), exp(-sq(v / .07)) * sm(1., .5, u) * .6 * leafy);
  g = mix(g, lin(0x9AD460u), exp(-sq(e / .010)) * .30);
  return g * mix(vec3f(.25, .40, .25), vec3f(1), h.ao);
}

// What one sample of a pixel found: the point, its slope and shade. The others see
// whether they lie on the same smooth piece, and then take them over.
var<private> kept_p: vec3f; var<private> kept_n: vec3f; var<private> kept_ao: f32 = -1.;
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let none = min(i32(m.res), 0); let fine = clamp(px * .6, .0008, .0035);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .9);
  var g = vec3f(0); var nl = vec3f(0); var dim = 0.; var k = 1.; var own = Parts(); var p = vec3f(0); var look = -1;
  if (kept_ao >= 0.) {
    let f = dot(d, kept_n); let to = dot(kept_p - o, kept_n) / min(f, -.01);
    if (f < -.30 && to - t < .11) { look = 20; p = o + d * to; }
  }
  // One loop with one call of the field: first the way to the surface, then four looks for
  // the slope, five for the shade, and the last at the point itself.
  for (var i = 0; i < 100 + none; i++) {
    if (look < 0) { p = select(o, o0, beam) + d * t; }
    let j = f32(look - 3); let far = .015 * j * j + .012;
    let e = (vec3f(f32(((look + 3) >> 1u) & 1), f32((look >> 1u) & 1), f32(look & 1)) * 2. - 1.) * .0010;
    own = parts(p + select(select(nl * far, e, look < 4), vec3f(0), look < 0 || look >= 9), look < 4 || look >= 9); let v = near(own);
    if (look < 0) {
      let h = v * STEP - select(0., wide, beam);
      if (beam && h < .010) { beam = false; spot.start = t; continue; }
      if (h < fine) {
        p += d * v;
        if (kept_ao >= 0. && length(p - kept_p) < 4. * px && abs(dot(p - kept_p, kept_n)) < .0025) { nl = kept_n; look = 20; break; }
        look = 0; continue;
      }
      t += max(h, select(clamp(.0013 * f32(i - 8), 0., .007), 0., beam));
      if (t > 3.1) { break; }
      continue;
    }
    if (look == 20) { if (v < fine * 1.2 && v > -.004) { nl = kept_n; break; } look = -1; continue; }
    if (look < 4) { g += e * v; if (look == 3) { nl = normalize(g); } }
    else if (look < 8) { dim += max(far - v, 0.) * k; k *= .56; }
    else { break; }
    look = select(look + 1, 9, look == 7);
  }
  if (beam) { spot.start = 9.; }
  if (look < 9) { return vec4f(0); }
  var ao = kept_ao; if (look == 9) { ao = sat(1. - 3.2 * dim); kept_p = p; kept_n = nl; kept_ao = ao; }
  let n = to_world(nl);
  let h = Hit(p, n, dot(n, normalize(KEY)), ao, 1. - sat(n.z), own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
