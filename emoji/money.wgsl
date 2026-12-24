//! name: Money bag
//! char: 💰
//! kind: free
//! zoom: 1.075
//! turn: 0.36
//! poke: hop=1.9 flip=1.7

const STEP = .72;
const FOOT = -.93;
const NECK = .415;
fn pose() -> mat3x3f { return rx(.15 - .70 * m.look.y); }

// ---- Motion: a hop, a heavy landing, and coins that jump out of the mouth.
fn hit() -> f32 {
  let f = m.flip;
  return sm(.155, .205, f) * mix(1., .42, sm(.22, .32, f)) * sm(.80, .58, f) - .12 * sm(.0, .06, f) * sm(.17, .09, f);
}
fn rested(p: vec3f) -> vec3f {
  let k = 1. - .17 * hit(); let g = p.y - FOOT;
  // It sways: the foot stays, the mouth goes furthest.
  let s = m.warm * .075 * sin(m.time * 2.3) * g * (.45 + .30 * g);
  let w = 1. - .35 * (1. - k);
  return vec3f((p.x - s) * w, g / k + FOOT, p.z * w);
}

// Folds that run together at the neck, uneven in width and length. x: the waves of the
// body, -1 in the crease; y: how long each is; z: the waves of the mouth.
fn folds(a: f32) -> vec3f {
  let s = sin(vec3f(a * 2. + .6, a * 3. - .9, a * 2. - .4));
  return sin(vec3f(a * 11. + 1.5 * s.x + 1.1 * s.y, a * 4. + 1.9 + s.z, a * 7. + 1.2 * s.x));
}
const TALL = NECK - FOOT;
// Half the width of the sack at a height.
fn girth(t: f32) -> f32 {
  let low = sqrt(sat(1. - sq(1. - min(t / .34, 1.)))); let u = sat((t - .28) / .72);
  return .910 * mix(.70, 1., low) * mix(.262, 1., pow(max(1. - u * u * sqrt(u), 0.), .60));
}
fn crease(t: f32, length_: f32) -> f32 { return sm(.40 - .28 * length_, .95, t); }
fn body(p: vec3f, r: f32, f: vec3f) -> f32 {
  let t = sat((p.y - FOOT) / TALL);
  let w = f.x * .034 * crease(t, f.y) * sm(1.06, .88, t) + .016 * f.y * sm(.80, .35, t);
  return smax((r - girth(t) - w) * .80, max(FOOT - p.y, p.y - NECK - .03), .10);
}
// The mouth above the cord: a thin frill.
fn frill(p: vec3f, r: f32, f: vec3f) -> f32 {
  let y = p.y - NECK; let t = sat(y / .46);
  let e = r - (.225 + .30 * t * sqrt(sqrt(t)) + f.z * (.022 + .062 * t));
  return smax(abs(e) * .72 - .014, max(-y, y - .440 - .016 * f.y - .022 * f.z) * .9, .012);
}
// Two turns of cord, a knot and its two ends, that lie on the shoulder.
fn cord(p: vec3f, r: f32) -> f32 {
  let y = p.y - NECK - .012 * p.x / max(r, .1);
  let ring = length(vec2f(r - .264, abs(y) - .033)) - .040 - .006 * m.small;
  let q = p - vec3f(.075, NECK - .005, .300); let s = abs(q.x);
  let tail = capsule(vec3f(s, q.y + .5 * q.x * q.x, q.z), vec3f(.02, -.01, .055), vec3f(.105, -.165, .345), .028 - .06 * m.small);
  return min(ring, smin(ellipsoid(q, vec3f(.062, .056, .052)), tail, .02));
}
struct Parts { body: f32, frill: f32, cord: f32, f: vec3f }
fn parts(p: vec3f) -> Parts {
  let r = length(p.xz); let f = folds(atan2(p.x, p.z));
  return Parts(body(p, r, f), frill(p, r, f), cord(p, r), f);
}
fn map(p: vec3f) -> f32 { let s = parts(p); return min(min(s.body, s.frill), s.cord) * .92; }

// ---- Coins: middle and age of each.
const COIN = .145;
fn coin_at(i: f32) -> vec4f {
  let t = sat((m.flip - .19 - .022 * i) / (.45 + .03 * i));
  return vec4f((i - 1.5) * .27 * sin(t * 3.14159), .30 + 2.40 * t * (1. - t) - .07 * abs(i - 1.5), .05 * (i - 1.5), t);
}
struct Seen { t: f32, col: vec3f }
fn coins(o0: vec3f, d0: vec3f) -> Seen {
  var best = Seen(9., vec3f(0));
  for (var i = 0; i < 4 + min(i32(m.res), 0); i++) {
    let c = coin_at(f32(i)); let turn = rz(.5 * sin(f32(i) * 2.)) * rx(.95 * sin(c.w * 8. + f32(i) * 2.1));
    let o = (o0 - c.xyz) * turn; let d = d0 * turn;
    // The face towards us, then the rim.
    let side = -sign(d.z); let h = .026; let t = (side * h - o.z) / d.z; let p = o.xy + d.xy * t; let r = length(p);
    var n = vec3f(0); var at = 9.; var v = 0.;
    if (r < COIN) { at = t; n = vec3f(0, 0, side); v = -.20 * bump(r - COIN * .74, .010) + .14 * bump(r - COIN * .92, .014) - .16 * sat(.5 - box2(p, vec2f(.018, .062), .01) / .012); }
    else {
      let a = dot(d.xy, d.xy); let b = dot(o.xy, d.xy); let k = b * b - a * (dot(o.xy, o.xy) - COIN * COIN);
      if (k > 0.) { let e = (-b - sqrt(k)) / a; let q = o + d * e; if (abs(q.z) < h) { at = e; n = vec3f(q.xy / COIN, 0.); v = -.12; } }
    }
    if (at < best.t) { best = Seen(at, gold(sat(.44 + .46 * dot(to_world(turn * n), normalize(KEY)) + v))); }
  }
  return best;
}

// ---- The sign: one half of the S as arcs, the other half is the same turned round.
const ARC = array<vec4f, 8>(
  vec4f(0.0606, 0.1647, -0.1675, 0.37530), vec4f(0.0050, 0.0503, -0.2947, 0.22423), vec4f(0.0050, 0.0176, -0.3274, 0.23862), vec4f(-0.0852, 0.1900, -0.1328, 0.51795),
  vec4f(-0.1140, 0.1900, -0.1040, 0.39550), vec4f(0.1225, 0.4401, -0.4482, 0.09937), vec4f(0.2503, 0.6446, -0.6893, 0.04704), vec4f(0.9780, 2.0973, -2.3141, 0.01403));
const MIDDLE = array<vec2f, 8>(
  vec2f(0.7426, 0.6697), vec2f(0.2242, 0.9745), vec2f(-0.2386, 0.9711), vec2f(-0.8554, 0.5180), vec2f(-0.9185, -0.3955), vec2f(-0.6116, -0.7912),
  vec2f(-0.4894, -0.8720), vec2f(-0.4353, -0.9003));

fn dollar(p0: vec2f) -> f32 {
  let half = .060 + .024 * m.small; var d = 9.;
  for (var i = 0; i < 16 + min(i32(m.res), 0); i++) {
    let p = select(p0, -p0, i > 7); let a = ARC[i & 7]; let w = MIDDLE[i & 7]; let v = p - a.xy; let l = length(v);
    if (dot(v, w) > 0. && abs(v.x * w.y - v.y * w.x) <= a.w * l + 2e-3) { d = min(d, abs(l - abs(a.z)) - half); }
  }
  return min(d, box2(p0, vec2f(.042 + .012 * m.small, .462), .004));
}
// Sackcloth from its deepest fold (0) to the light (1).
fn sack(v: f32) -> vec3f {
  var c = mix(lin(0x4F2C0Au), lin(0x8A5716u), sm(.0, .30, v)); c = mix(c, lin(0xC08F30u), sm(.22, .54, v));
  c = mix(c, lin(0xDDB44Eu), sm(.48, .78, v)); return mix(c, lin(0xEDD27Cu), sm(.74, 1., v));
}
fn weave(q: vec2f) -> f32 { return (noise(q * vec2f(150., 38.)) + noise(q * vec2f(38., 150.)) - 1.) * (1. - m.small); }

// Its colour in linear light.
fn shade(p: vec3f, nl: vec3f, key: f32, ao: f32, px: f32) -> vec3f {
  let s = parts(p); let a = atan2(p.x, p.z); let low = min(s.body, min(s.frill, s.cord));
  let warm = mix(vec3f(.42, .26, .12), vec3f(1), ao);
  if (low == s.cord) {
    let v = sm(-.6, 1., key) + .16 * select(sin(a * 26. + (p.y - NECK) * 60.), sin(p.y * 95. - abs(p.x - .075) * 90.), p.y < NECK - .066) * (1. - m.small);
    var c = mix(lin(0x2A1206u), lin(0x5E2F12u), sm(.1, .55, v)); c = mix(c, lin(0xA8682Eu), sm(.55, 1.05, v));
    return c * warm;
  }
  let w = sm(-.75, 1.02, key); let cloth = weave(vec2f(a * .9, p.y));
  if (low == s.frill) {
    let y = (p.y - NECK) / .46; let inside = step(dot(nl.xz, p.xz), 0.);
    let v = mix(.12 + .86 * w - .28 * sm(.45, .05, y), .06 + .30 * y * y + .10 * w, inside);
    return sack(v) * (1. + .07 * cloth) * warm;
  }
  let t = (p.y - FOOT) / TALL;
  // Creases gather shade; the foot is dark; under the cord it is darkest.
  let v = .08 + .92 * w - .35 * sm(.3, -1., s.f.x) * crease(t, s.f.y) - .16 * sm(.30, .0, t) - .35 * sm(.90, 1.02, t);
  var c = sack(v) * (1. + .07 * cloth);
  if (p.z > 0.) {
    let d = dollar(vec2f(a * .80, (p.y + .300) * 1.) * (1. - .10 * m.small));
    let ink = mix(lin(0x1E1210u), lin(0x4A3A36u), sm(.15, 1., v)) * (1. + .10 * cloth);
    c = mix(c, ink, sat(.5 - d / (px * 1.2)));
  }
  return c * warm;
}
const KEY = vec3f(-.40, .76, .51);
fn go(o: vec3f, d: vec3f, from_: f32, wide: f32) -> f32 {
  var t = from_;
  for (var i = 0; i < 90; i++) {
    let h = map(o + d * t) * STEP - wide;
    if (h < .0006) { break; }
    t += h;
    if (t > 4.) { break; }
  }
  return t;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.02);
  let o0 = to_local(vec3f(q, 2.)); let d0 = to_local(vec3f(0, 0, -1));
  // The sway and the squash bend the rays instead of the sack.
  let o = rested(o0); let d = rested(o0 + d0) - o;
  return look_(o, d, o0, d0, px);
}
fn look_(o: vec3f, d: vec3f, o0: vec3f, d0: vec3f, px: f32) -> vec4f {
  let t = go(o, d, .55, 0.);
  var col = vec3f(0); var a = 0.;
  if (t < 4.) {
    let p = o + d * t; var n = vec3f(0); var ao = 0.; var k = 1.;
    // One loop feels for the slope and for what stands close by.
    for (var i = 0; i < 4 + min(i32(m.res), 0); i++) {
      let e = vec3f(f32(((i + 3) >> 1) & 1), f32((i >> 1) & 1), f32(i & 1)) * 2. - 1.;
      n += e * map(p + e * .0010);
    }
    n = normalize(n);
    for (var i = 1; i < 5 + min(i32(m.res), 0); i++) {
      let s = .014 * f32(i * i) + .01; ao += max(s - map(p + n * s), 0.) * k; k *= .65;
    }
    col = shade(p, n, dot(to_world(n), normalize(KEY)), sat(1. - 3.0 * ao), px); a = 1.;
  }
  if (m.flip < 1.) { let c = coins(o0, d0); if (c.t < t && c.t < 4.) { col = c.col; a = 1.; } }
  return vec4f(pow(clamp(col, vec3f(0), vec3f(1)), vec3f(1. / 2.2)) * a, a);
}
