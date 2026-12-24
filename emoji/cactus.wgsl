//! name: Cactus
//! char: 🌵
//! kind: free
//! zoom: 1.08
//! turn: 0.45
//! poke: squash=-1.0 hop=1.1 act=4 flip=2.0

const STEP = .80;
fn pose() -> mat3x3f { return rx(.10) * ry(-.10); }
fn pulse(a: f32, b: f32) -> f32 { return sq(sin(sat((m.flip - a) / (b - a)) * 3.14159)); }
// The column in x, the right arm in y, the left arm in z.
const KEY = vec3f(-.40, .76, .51);
const WIDE = vec3f(.285, .172, .158);
const RIBS = vec3f(14., 10., 10.);
const DEEP = vec3f(.050, .030, .028);
const GAP = vec3f(.205, .172, .162);
const ELBOW = vec2f(.330, .300);       // radius of the bend
const OUT = vec2f(.625, .605);         // how far out an arm stands
const LOW = vec2f(-.255, -.500);       // height of its shoulder
const TIP = vec2f(.610, .290);
fn bloom_now() -> f32 { let f = m.flip; return sm(.26, .38, f) * sm(.90, .78, f) + .16 * pulse(.33, .47); }
fn duck() -> f32 { return .235 * sm(.0, .20, m.flip) * sm(1., .86, m.flip); }
fn top() -> f32 { return .985 - duck(); }
// The arms beat in turn, right, left, right, left.
fn beat() -> vec2f {
  let f = m.flip; let go = sm(.02, .12, f) * sm(.92, .74, f);
  let a = f * TAU * 3.;
  let b = vec2f(sin(a), sin(a - 2.6));
  return -go * (.13 * b + .14 * b * abs(b) + .07) + m.warm * .035 * vec2f(sin(m.time * 2.3), sin(m.time * 2.3 - 1.3)) - .05 * clamp(m.act, -1., 1.);
}
fn bent(p: vec3f) -> vec3f {
  let h = max(p.y + 1., 0.);
  let k = m.warm * .030 * sin(m.time * 1.7) + .035 * sin(m.flip * TAU * 1.5) * sm(.0, .15, m.flip) * sm(1., .75, m.flip);
  return vec3f(p.x - k * h * h, p.y, p.z);
}

// Every limb is laid out straight: across the bend, along it, forwards.
struct Limbs { u: vec3f, lit: vec3f, s: vec3f, z: f32, end: vec3f }
fn limbs(p: vec3f) -> Limbs {
  let t = beat(); let c = cos(t); let s = sin(t);
  // Turned around the shoulder.
  let dx = vec2f(p.x, -p.x) - .20; let dy = p.y - LOW;
  let x = .20 + c * dx + s * dy; let y = LOW + c * dy - s * dx;
  let e = vec2f(x - (OUT - ELBOW)); let f = y - (LOW + ELBOW);
  let up = (f > vec2f(0)) & (e + f > vec2f(0)); let flat_ = (e < vec2f(0)) & !up;
  let a = atan2(e, -f);
  let u = select(select(sqrt(e * e + f * f) - ELBOW, -f - ELBOW, flat_), e - ELBOW, up);
  let round_ = OUT - ELBOW + ELBOW * 1.5708;
  let l = select(select(OUT - ELBOW + ELBOW * a, x, flat_), round_ + f, up);
  // How much the outer side of the bend looks at the lamp.
  let r = sqrt(e * e + f * f); let across = select(select(e / r, vec2f(0), flat_), vec2f(1), up); let down = select(select(-f / r, vec2f(1), flat_), vec2f(0), up);
  return Limbs(vec3f(p.x, u), vec3f(-.55, vec2f(-.55, .55) * across - .60 * down), vec3f(p.y, l), p.z, vec3f(top(), round_ + TIP - LOW - ELBOW));
}
struct Skin { u: vec3f, d: vec3f, rib: vec3f, a: vec3f, k: vec3f, h: vec3f }
fn skins(l: Limbs) -> Skin {
  let a = atan2(l.u, vec3f(l.z)); let k = sqrt(l.u * l.u + l.z * l.z);
  // Limbs are a little slimmer where they begin.
  let w = WIDE * (vec3f(1.) + vec3f(.05, 0., 0.) * cos(l.s * 2.) - vec3f(.10, .16, .16) * smoothstep(vec3f(-.10, .55, .50), vec3f(-1.05, .18, .18), l.s));
  let h = l.s - l.end + w * 1.12; let up = max(h, vec3f(0)) / 1.12;
  let c = cos(a * RIBS * .5); let rib = sqrt(c * c + .020);
  let q = sqrt(k * k + up * up);
  let d = q - w - DEEP * (rib - .85) * smoothstep(vec3f(.0), vec3f(.75), k / w);
  let lit = (l.u * l.lit + l.z * .20 + up * .60) / w;
  return Skin(lit, max(d, vec3f(-9., .05 - l.s.yz)), rib, a, k, h);
}
fn flesh(d: vec3f, y: f32) -> f32 { return smax(smin(d.x, min(d.y, d.z), .045), -.985 - y, .035); }
// A tuft of spines on the crest of a rib: distance, and how far from its root.
fn spines(l: Limbs, k: Skin) -> vec2f {
  let i = select(select(vec3f(0, 0, 1), vec3f(0, 1, 0), k.d.y < k.d.z), vec3f(1, 0, 0), k.d.x < min(k.d.y, k.d.z));
  let n = dot(RIBS, i); let w = dot(WIDE, i); let r = dot(k.k, i); let h = dot(k.h, i); let c = dot(k.d, i); let g = dot(GAP, i);
  let part = TAU / n; let id = round(dot(k.a, i) / part);
  let x = abs(dot(k.a, i) - id * part) * r;
  let s = select(h, w * 1.08 * atan2(h, r), h > 0.); let half = .5 * (id - 2. * floor(id * .5));
  let j = min(round(s / g - half), select(0., 1., half < .2)) + half;
  let y = s - j * g;
  let p = vec3f(x, y, c);
  let long = .070;
  let a = vec3f(.62, .42, .66); let b = vec3f(.50, -.62, .60); let e = vec3f(0., -.08, 1.);
  let t = clamp(vec3f(dot(p, a), dot(p, b), dot(p, e)) / long, vec3f(0), vec3f(1));
  let o = vec3f(length(p - a * t.x * long), length(p - b * t.y * long * .8), length(p - e * t.z * long)) - vec3f(.0070, .0062, .0070) * (1.05 - t);
  let near = min(o.x, min(o.y, o.z));
  // None where an arm leaves the column.
  let bare = step(dot(l.s, i), .36) * (1. - i.x);
  return vec2f(min(near, length(p - vec3f(0, 0, .002)) - .0125) + .3 * bare, length(p) / long);
}
// The flower on top, two rings of petals and the yellow middle.
struct Flower { petal: f32, mid: f32, r: f32, y: f32 }
fn flower(p: vec3f) -> Flower {
  let b = bloom_now(); if (b < .02) { return Flower(9., 9., 0., 0.); }
  let k = .36 * b; let q = (p - vec3f(0., top() - .035, 0.)) / k; let r = length(q.xz); let a = atan2(q.x, q.z);
  let part = TAU / 9.; let v = vec2f(a, a + part * .5); let e = v - part * round(v / part);
  let x = r * cos(e); let z = r * sin(e);
  // Each petal is a pointed blade, hollow like a spoon, and leans back at its tip.
  let lean = vec2f(.62, 1.05); let c = cos(lean); let s = sin(lean); let l = vec2f(.78, .70);
  let u = x * c + q.y * s; let t = clamp(u / l, vec2f(0), vec2f(1));
  let off = q.y * c - x * s - .42 * t * (1. - t) * -1. - .55 * z * z;
  let half = .60 * sqrt(t) * (1. - t * t) * .62 + .02;
  let o = max(abs(z) - half, max(u - l, -u)) * .8; let n = abs(off) - .022;
  let oo = max(o, vec2f(0)); let nn = max(n, vec2f(0));
  let d = sqrt(oo * oo + nn * nn) + min(max(o, n), vec2f(0)) - .012;
  return Flower(min(d.x, d.y) * k * .7, (length(q - vec3f(0, .30, 0)) - .15) * k, length(q), q.y);
}
struct Parts { l: Limbs, k: Skin, body: f32, s: vec2f, f: Flower }
fn parts(at: vec3f) -> Parts {
  let p = bent(at); let l = limbs(p); let k = skins(l); var s = spines(l, k);
  s.x += .5 * m.small + .3 * step(p.y, -.90);
  return Parts(l, k, flesh(k.d, p.y), s, flower(p));
}
fn near(t: Parts) -> f32 { return min(min(t.body, t.s.x), min(t.f.petal, t.f.mid)); }
struct Hit { p: vec3f, n: vec3f, key: f32, ao: f32, edge: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let k = h.t.k; let body = h.t.body; let s = h.t.s; let f = h.t.f;
  let w = h.key; let own = min(f.petal, f.mid);
  if (own < min(body, s.x)) {
    let t = sm(-.5, .9, w);
    if (f.mid < f.petal) { return mix(lin(0xB06A08u), lin(0xFFD83Cu), t) * mix(vec3f(.6, .4, .3), vec3f(1), h.ao); }
    var c = mix(lin(0xB3165Cu), lin(0xF2579Eu), t); c = mix(c, lin(0xFFBBD9u), sm(.35, .85, f.r) * t * .8);
    c = mix(c, lin(0x8E0F4Cu), sm(.42, .15, f.r) * .7);
    return c * mix(vec3f(.6, .25, .4), vec3f(1), h.ao);
  }
  if (s.x < body) {
    var c = mix(lin(0xB9772Cu), lin(0xF0DDAAu), sm(.14, .34, s.y)); c = mix(c, lin(0xFFFBEEu), sm(.3, .7, s.y));
    return c * mix(.66, 1., sm(-.7, .3, w));
  }
  let i = select(select(vec3f(0, 0, 1), vec3f(0, 1, 0), k.d.y < k.d.z), vec3f(1, 0, 0), k.d.x < min(k.d.y, k.d.z));
  let rib = dot(k.rib, i);
  // The round of the whole limb counts more than that of a rib.
  let u = dot(k.u, i);
  let t = .62 * w + .62 * u + .20 * h.p.y;
  var c = mix(lin(0x07300Fu), lin(0x18641Cu), sm(-.95, -.35, t));
  c = mix(c, lin(0x359229u), sm(-.45, .15, t)); c = mix(c, lin(0x6CBF38u), sm(.05, .62, t));
  c = mix(c, lin(0xA2DD5Cu), sm(.50, 1.05, t));
  // Deep blue green in the furrows, a pale wax on the crests.
  c = mix(c, c * vec3f(.36, .58, .55), sm(.72, .22, rib) * (.85 + .10 * m.small));
  c = mix(c, lin(0xC4EE94u), sm(.90, 1.01, rib) * sm(.0, .8, t) * .32);
  c = mix(c, lin(0x0A3014u), pow(h.edge, 3.) * .5);
  c *= mix(.62, 1., sm(-1.02, -.62, h.p.y));
  return c * mix(vec3f(.26, .42, .28), vec3f(1), h.ao);
}

// What one sample of a pixel found: the point, its slope and shade. The others see
// whether they lie on the same smooth piece, and then take them over.
var<private> kept_p: vec3f; var<private> kept_n: vec3f; var<private> kept_ao: f32 = -1.;
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let none = min(i32(m.res), 0); let fine = clamp(px * .10, .0005, .0015);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .9);
  var g = vec3f(0); var nl = vec3f(0); var dim = 0.; var k = 1.; var own = Parts(); var p = vec3f(0); var look = -1;
  if (kept_ao >= 0.) {
    let f = dot(d, kept_n); let to = dot(kept_p - o, kept_n) / min(f, -.01);
    if (f < -.30 && to - t < .11) { look = 20; p = o + d * to; }
  }
  // One loop with one call of the field: first the way to the surface, then four looks for
  // the slope, five for the shade, and the last at the point itself.
  for (var i = 0; i < 170 + none; i++) {
    if (look < 0) { p = select(o, o0, beam) + d * t; }
    let j = f32(look - 3); let far = .0096 * j * j + .01;
    let e = (vec3f(f32(((look + 3) >> 1u) & 1), f32((look >> 1u) & 1), f32(look & 1)) * 2. - 1.) * .0007;
    own = parts(p + select(select(nl * far, e, look < 4), vec3f(0), look < 0 || look >= 9)); let v = near(own);
    if (look < 0) {
      let h = v * STEP - select(0., wide, beam);
      if (beam && h < .004) { beam = false; spot.start = t; continue; }
      if (h < fine) {
        p += d * v;
        if (kept_ao >= 0. && length(p - kept_p) < 4. * px && abs(dot(p - kept_p, kept_n)) < .0025) { nl = kept_n; look = 20; break; }
        look = 0; continue;
      }
      t += h;
      if (t > 3.1) { break; }
      continue;
    }
    if (look == 20) { if (v < fine * 1.2 && v > -.003) { nl = kept_n; break; } look = -1; continue; }
    if (look < 4) { g += e * v; if (look == 3) { nl = normalize(g); } }
    else if (look < 9) { dim += max(far - v, 0.) * k; k *= .65; }
    else { break; }
    look++;
  }
  if (beam) { spot.start = 9.; }
  if (look < 9) { return vec4f(0); }
  var ao = kept_ao; if (look == 9) { ao = sat(1. - 3.2 * dim); kept_p = p; kept_n = nl; kept_ao = ao; }
  let n = to_world(nl);
  let h = Hit(p, n, dot(n, normalize(KEY)), ao, 1. - sat(n.z), own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
