//! name: Bubble tea
//! char: 🧋
//! kind: free
//! zoom: 1.07
//! turn: 0.34
//! idle: 1.0
//! poke: hop=.7 squash=-1.0 act=5 flip=2.1

// The clear shell (cup, lid, straw) is marched; what is inside is reckoned as simple
// bodies along the ray, seen through milky tea.
const KEY = vec3f(-.40, .76, .51);
const FOOT = -1.00;
const LID = .435;
const FLOOR = -.945;
const BALL = .093;
const S0 = vec3f(.02, -.88, .02);
const S1 = vec3f(.205, .97, -.02);
fn pose() -> mat3x3f { return rx(.27) * rz(.035 * m.act * sin(m.time * 9.) + .012 * m.warm * sin(m.time * 2.2)); }
fn outer(y: f32) -> f32 { return .532 + .115 * y + .018 * sm(.235, .265, y); }
fn inner(y: f32) -> f32 { return .494 + .115 * y; }

// ---- The click. The four topmost pearls go up one after the other and sink back later.
fn going() -> bool { return m.flip < 1.; }
fn suck(k: vec4f) -> vec4f {
  let f = vec4f(m.flip);
  return select(vec4f(0), smoothstep(.02 + .085 * k, .30 + .085 * k, f) * (1. - smoothstep(.62 - .05 * k, .92 - .05 * k, f)), going());
}
fn lift() -> f32 { return select(0., .10 * sm(.02, .45, m.flip) * sm(.95, .60, m.flip), going()); }
// Height of the tea at a place.
fn level(p: vec3f) -> f32 {
  let s = m.warm * .055 * sin(m.time * 3.1) + .16 * m.act * cos(m.time * 11.);
  return .185 - lift() + s * p.x + .02 * m.warm * cos(m.time * 2.3) * p.z + .012 * lift() * 8. * sin(m.time * 26. + p.x * 9.);
}
// Three layers along the wall, the front half of each ring; the first four lie on top.
fn pearl(i: i32) -> vec4f {
  let k = f32(i); let h = hash(vec2f(k, 3.7)); let g = hash(vec2f(k, 11.3));
  var a = (k - 1.) * .62 + .06; var y = FLOOR + BALL + .300; var r = .334;
  if (i == 3) { a = -.24; y += .148; r = .350; }
  if (i >= 11) { a = (k - 14.) * .62 + .08; y = FLOOR + BALL; r = .305; }
  else if (i >= 4) { a = (k - 7.) * .62 - .23; y = FLOOR + BALL + .150; r = .320; }
  a += .16 * (g - .5) + .05 * m.warm * sin(m.time * 1.7 + k * 2.) + .10 * m.act * sin(m.time * 6. + k);
  y += .030 * (h - .5) + (.024 * m.warm + .05 * abs(m.act)) * (1. + sin(m.time * 2.3 + k * 1.9)) * (.25 + .4 * step(k, 10.) + .5 * step(k, 3.));
  let from_ = vec3f(r * sin(a), y, r * cos(a));
  if (i > 3) { return vec4f(from_, BALL); }
  let s = suck(vec4f(3. - k)).x;
  return vec4f(mix(mix(from_, S0, sm(.0, .25, s)), S1 + (S1 - S0) * .12, sm(.18, 1., s)), mix(BALL, .070, sm(.05, .25, s)));
}

// ---- The shell. x: plastic, y: straw.
fn straw(p: vec3f) -> f32 {
  let ax = normalize(S1 - S0); let q = p - S1; let v = dot(q, ax); let r = length(q - ax * v);
  return smax(abs(r - .089 - .012 * m.small) - .010, max(v, LID - p.y), .008);
}
fn shell(p: vec3f) -> vec2f {
  let r = length(p.xz); let R0 = outer(p.y);
  var cup = smax(r - R0, FOOT - p.y, .085); cup = max(cup, p.y - LID);
  let rim = cyl(p - vec3f(0, LID, 0), .632, .046, .034);
  let top = cyl(p - vec3f(0, LID + .050, 0), .520, .030, .022);
  return vec2f(min(cup, smin(rim, top, .018)), straw(p));
}
fn map(p: vec3f) -> f32 { let s = shell(p); return min(s.x, s.y); }

fn over(a: vec4f, b: vec4f) -> vec4f { return a + b * (1. - a.a); }
fn coat(c: vec3f, a: f32) -> vec4f { return vec4f(c * a, a); }

fn ball_shade(n: vec3f) -> vec3f {
  let w = dot(n, normalize(KEY));
  var c = mix(lin(0x150703u), lin(0x371A0Eu), sm(-.3, .5, w)); c = mix(c, lin(0x6A3E22u), sm(.45, 1., w));
  // Light from the tea glows at the foot; one soft gloss above.
  c = mix(c, lin(0x6E3F22u), pow(1. - sat(n.z), 2.5) * sm(.3, -.8, n.y) * .7);
  let v = turn2(n.xy, -.55); let k = length(v);
  return mix(c, lin(0xCFA47Eu), sm(.80, .72, k) * sm(.30, .74, k) * sm(.42, .12, abs(v.x)) * step(0., v.y) * .72);
}

// What lies behind the wall, from the point o on along d. The alpha is -1 where the
// straw stands in the air there, at the place in rgb.
fn inside(o: vec3f, d: vec3f) -> vec4f {
  let b = .115; let ri = inner(o.y);
  let A = dot(d.xz, d.xz) - b * b * d.y * d.y; let B = dot(o.xz, d.xz) - ri * b * d.y; let C = dot(o.xz, o.xz) - ri * ri;
  let D = B * B - A * C;
  var out = vec4f(0);
  if (D <= 0.) { return out; }
  let q = sqrt(D); var t0 = max((-B - q) / A, 0.); let t1 = (-B + q) / A;
  if (t1 <= 0.) { return out; }
  var p = o + d * t0; var h = p.y - level(p); var top = false;
  // The straw between the lid and the tea.
  let ax = normalize(S1 - S0); let u = d - ax * dot(d, ax); let w = o - S0 - ax * dot(o - S0, ax);
  let a2 = dot(u, u); let b2 = dot(u, w); let D2 = b2 * b2 - a2 * (dot(w, w) - .0098);
  let ts = select(9., (-b2 - sqrt(max(D2, 0.))) / a2, D2 > 0.); let sp = o + d * ts;
  if (h > 0.) {
    // Through the air down to the surface.
    let slope_ = level(p + d) - level(p) - d.y; let tl = t0 + h / max(slope_, 1e-3);
    if (ts > t0 - .01 && ts < min(tl, t1)) {
      return vec4f(sp, -1.);
    }
    if (tl > t1) { return out; }
    top = true; t0 = tl; p = o + d * t0;
  }
  if (p.y < FLOOR && !top) { return vec4f(0); }
  let n = to_world(normalize(vec3f(p.x, -.06, p.z))); let e = inner(p.y) - length(p.xz);
  if (top) {
    var c = mix(lin(0xC48F5Eu), lin(0xEFCDA0u), sm(.55, -.5, p.x)); 
    c = mix(c, lin(0xF6DFBCu), sm(.06, .0, e) * .8);
    c = mix(c, lin(0x8E5A32u), .55 * sm(.10, .0, length(p.xz - sp.xz) - .02) * step(D2, 1.));
    return vec4f(c, 1.);
  }
  // Milk tea: pale and creamy above, deeper towards the foot.
  let y = p.y; let l = n.x;
  var c = mix(lin(0x9A5F33u), lin(0xC68C57u), sm(FLOOR, -.45, y)); c = mix(c, lin(0xDDAE7Au), sm(-.60, .0, y)); c = mix(c, lin(0xEDCDA2u), sm(-.15, .22, y));
  c = mix(c, c * vec3f(.62, .47, .36), sm(.15, 1., l) * .85);
  c = mix(c, c * vec3f(.70, .56, .45), sm(-.70, -1., l) * .8);
  c = mix(c, lin(0xFBE6C6u), bump(l + .38, .26) * .22);
  // A paler line where the tea meets the wall.
  c = mix(c, lin(0xFCEBD0u), sm(.045, .0, level(p) - y) * .65);
  // Pearls, dimmed by the milk in front of them.
  var best = 9.; var bn = vec3f(0); var shut = 0.;
  for (var i = 0; i < 18 + min(i32(m.res) - 1, 0); i++) {
    let s = pearl(i);
    let v = o - s.xyz; let vb = dot(v, d); let vc = dot(v, v); let gap = sqrt(max(vc - vb * vb, 0.));
    let deep = -vb - t0;
    shut = max(shut, sm(s.w * 1.45, s.w * .85, gap) * exp(-max(deep - s.w * .3, 0.) * 9.));
    if (gap < s.w) { let t = -vb - sqrt(s.w * s.w - gap * gap); if (t < best && t > t0 - .06) { best = t; bn = (v + d * t) / s.w; } }
  }
  c = mix(c, c * vec3f(.52, .36, .26), shut * .75);
  if (best < 9.) { c = mix(c, ball_shade(to_world(bn)), exp(-max(best - t0 - .035, 0.) * 7.5)); }
  return vec4f(c, 1.);
}
// Coloured plastic, with a pearl on its way inside.
fn straw_shade(n: vec3f, p: vec3f) -> vec3f {
  let l = n.x;
  var c = mix(lin(0x0F7F7Cu), lin(0x2FB7ABu), sm(1., .1, l)); c = mix(c, lin(0x8FE3D4u), bump(l + .42, .22) * .85);
  c = mix(c, lin(0x138782u), sm(-.70, -1., l) * .8);
  if (going()) {
    let v = to_world(p - S0).xy; let ax = to_world(S1 - S0).xy * 1.12;
    let s = smoothstep(vec4f(.18), vec4f(1.), suck(vec4f(0., 1., 2., 3.))); let x = v.x - ax.x * s; let y = v.y - ax.y * s;
    let q = 1. - smoothstep(vec4f(.060), vec4f(.078), sqrt(x * x + y * y));
    c = mix(c, lin(0x1C2A28u), max(max(q.x, q.y), max(q.z, q.w)) * .86);
  }
  return c;
}

fn slope(p: vec3f) -> vec3f {
  var g = vec3f(0);
  for (var i = 0; i < 4 + min(i32(m.res) - 1, 0); i++) {
    let e = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0007;
    g += e * map(p + e);
  }
  return normalize(g);
}
fn render(on: vec2f, px: f32) -> vec4f {
  let at = on - vec2f(0, .005);
  let o = to_local(vec3f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1., 2.)); let d = to_local(vec3f(0, 0, -1));
  var t = .8; var hit = false;
  for (var i = 0; i < 70; i++) {
    let h = map(o + d * t);
    if (h < .0006) { hit = true; break; }
    t += h * .95; if (t > 3.2) { break; }
  }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; let nl = slope(p); let n = to_world(nl); let s = shell(p);
  let r = reflect(vec3f(0, 0, -1), n); let edge = 1. - sat(n.z);
  let on_straw = s.y < s.x;
  var c = select(vec4f(0), vec4f(p, -1.), on_straw);
  if (!on_straw) { c = inside(p, d); }
  if (c.a < 0.) {
    let ax = normalize(S1 - S0); let v = c.xyz - S0;
    c = vec4f(straw_shade(to_world(normalize(v - ax * dot(v, ax))), c.xyz), 1.);
  }
  if (on_straw) {
    let ax = normalize(S1 - S0); let q = p - S1; let v = dot(q, ax); let rr = length(q - ax * v);
    var k = c.rgb;
    if (rr < .086) { k = mix(lin(0x0A5F5Eu), lin(0x1E8F88u), sm(-.2, .1, q.x)); }
    else if (v > -.006) { k = lin(0xA8EDE1u); }
    k *= mix(vec3f(.45, .55, .55), vec3f(1), sm(LID + .07, LID + .17, p.y));
    c = vec4f(k, 1.);
  } else {
    let lid = p.y > LID - .05;
    // Clear plastic: nothing in the middle, a grey rim, two long lights.
    let l = n.x;
    if (!lid) {
      let rimd = pow(edge, 2.6);
      c = over(coat(lin(0x8D979Fu), .10 + .62 * rimd), c);
      let win = sm(.045, .015, abs(l + .57) - .040) * sm(-.86, -.70, p.y) * sm(.24, .10, p.y);
      let back = sm(.05, .0, abs(l - .80) - .015) * sm(-.90, -.70, p.y) * sm(.24, .0, p.y);
      c = over(coat(lin(0xFFF6E8u), win * .60 + back * .28), c);
      // The step in the wall, and the thick foot.
      c = over(coat(lin(0xFFFFFFu), sm(.35, .8, n.y) * .5), c);
      c = over(coat(lin(0x6E625Au), sm(FLOOR + .02, FOOT + .01, p.y) * .45), c);
      c = over(coat(lin(0x5E5348u), sm(LID - .13, LID - .04, p.y) * .38), c);
    } else {
      let w = dot(n, normalize(KEY));
      var k = mix(lin(0x6F7982u), lin(0xB4BDC5u), sm(-.3, .55, w)); k = mix(k, lin(0xE4EAEEu), sm(.50, .95, w));
      k = mix(k, lin(0x7D8790u), pow(edge, 3.) * .75);
      let flat_ = sm(.90, .98, nl.y);
      let g = p.xz - S1.xz * .8; let hole = length(g - vec2f(-.035, 0)) - .10;
      c = over(coat(k, mix(.66, .32, flat_) + .15 * m.small), c);
      c = over(coat(vec3f(1), flat_ * sm(.10, -.10, dot(p.xz, vec2f(.75, -.35)) + .16) * .42), c);
      c = over(coat(lin(0x3D4A4Eu), flat_ * sm(.055, .0, hole) * .55), c);
    }
  }
  let a = max(c.a, 1e-4);
  return vec4f(pow(clamp(c.rgb / a, vec3f(0), vec3f(1)), vec3f(1. / 2.2)) * c.a, c.a);
}
