//! name: Huffing with anger
//! char: 😤
//! kind: free
//! zoom: 1.04
//! turn: 0.34
//! idle: 2.2
//! poke: squash=-.9 act=5 flip=2

// The head; all that sits on it is measured in its radius.
const BALL = .915;
const MID = vec2f(.0, .082);
// ---- The click: a long breath in, a blast, and rest.
fn breath() -> f32 { return sm(.0, .24, m.flip) * sm(.36, .28, m.flip); }
fn blast() -> f32 { return sm(.28, .36, m.flip) * sm(.95, .46, m.flip); }
fn pose() -> mat3x3f {
  let b = blast();
  return rx(-.10 * breath() + .09 * b) * rz(.018 * b * sin(m.time * 50.) + .012 * m.warm * sin(m.time * 1.7));
}

fn feat(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y); let up = .035 * breath() - .030 * blast(); let k = .012 * m.small;
  let lid = arc(vec2f(q.x, -q.y), vec2f(.372, -.345), .300, .68, .07, .049, .018) - k;
  let brow = arc(q, vec2f(.480, .132 + up), .350, .60, -.64, .045, .015) - k;
  let lips = arc(q, vec2f(0, -.760 + .5 * up), .355, .68, 0., .036 + .010 * blast(), .017) - k;
  return min(min(lid, brow), lips);
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * .016;
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  return mix(c, fl * (1. - .22 * m.small), sat(.5 - d / px));
}

// ---- One of the two jets: where it leaves the nose, and where its cloud hangs.
struct Jet { a: vec2f, b: vec2f, size: f32 }
fn jet(side: f32) -> Jet {
  let k = blast(); let w = breath();
  let a = to_world(vec3f(.088 * side, -.165, .98)).xy;
  let out_ = 1. - .30 * w + .07 * k + .012 * m.warm * sin(m.phase * .9);
  let b = a + (to_world(vec3f(.625 * side, -.795, .42)).xy - a) * out_ + vec2f(0, .035 * k);
  return Jet(a, b, .272 * (1. - .42 * w + .17 * k + .10 * max(m.act, 0.)));
}
// ---- The steam is one body: a jet that widens and swells into billows, big ones and
// small ones, all melted together. Measured in the size of the cloud, around its middle.
// The billows: across, up, depth, size.
const X = array(vec4f(0.00, 0.10, 0.50, 0.80), vec4f(0.43, -0.16, -0.54, -0.80), vec4f(-0.32, 0.12, -0.26, -0.58));
const Y = array(vec4f(-0.04, 0.58, 0.32, -0.12), vec4f(-0.52, -0.68, -0.38, 0.02), vec4f(0.30, 0.00, -0.20, 0.26));
const Z = array(vec4f(-0.06, -0.02, 0.02, -0.02), vec4f(-0.08, 0.04, 0.04, -0.04), vec4f(0.05, 0.22, 0.22, 0.00));
const SIZE = array(vec4f(0.68, 0.24, 0.47, 0.33), vec4f(0.49, 0.32, 0.40, 0.21), vec4f(0.36, 0.52, 0.40, 0.22));
var<private> nose: vec2f;  // where the jet begins, seen from there
var<private> wide: vec2f;  // half its width at the nose, and what it gains
fn breathe(k: vec4f) -> vec4f { return 1. + m.warm * .05 * sin(m.phase + k * 2.4) + .07 * blast() * sin(m.flip * 40. + k * 1.7); }
// The jet is steam too: its edge swells and thins as it flows.
fn ripple(s: f32) -> f32 { return 1. + .06 * sin(s * 15. - .9 - m.phase * .8); }
struct Mist { d: f32, n: vec3f, many: f32 }
fn mist(p: vec3f, k: f32) -> Mist {
  let n = 3 + min(i32(m.res), 0);
  var sum = 0.; var g = vec3f(0); var near = 9.;
  for (var i = 0; i < n; i++) {
    let r = SIZE[i] * breathe(vec4f(0., 1., 2., 3.) + 4. * f32(i)) + .03 * m.small;
    let a = p.x - X[i]; let b = p.y - Y[i]; let c = p.z - Z[i];
    let l = sqrt(a * a + b * b + c * c); let d = l - r; let w = exp(-d / k); let v = w / l;
    near = min(near, min(min(d.x, d.y), min(d.z, d.w)));
    sum += dot(w, vec4f(1)); g += vec3f(dot(v, a), dot(v, b), dot(v, c));
  }
  let l = length(nose); let dir = -nose / l; let o = p.xy - nose; let t = dot(o, dir) / l; let s = sat(t);
  let y = dot(o, vec2f(-dir.y, dir.x)) - .14 * l * s * (1. - s);
  let e = vec3f(y, p.z, max(t - .92, 0.) * l + min(t, 0.) * l); let f = max(length(e), 1e-4);
  let d = f - wide.x - wide.y * pow(s, 1.4) * ripple(s); let w = exp(-d / k);
  near = min(near, d); sum += w; g += w / f * vec3f(e.x * vec2f(-dir.y, dir.x), e.y);
  return Mist(-k * log(max(sum, 1e-30)), g / max(length(g), 1e-20), sum * exp(max(near, -2.) / k));
}

fn render(at: vec2f, px0: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let px = px0 / BALL; var q = q0 / (1. + .016 * breath() - .010 * blast());
  var out = vec4f(0);
  let r = length(q); let a = sat((1. - r) / px + .5);
  let mid = to_world(vec3f(0., -.5, .7)).x; let side = select(-1., 1., q0.x > mid);
  let j = jet(side); let p = (q0 - j.b) / j.size; let u = vec2f(p.x * side, p.y);
  // Along the jet and across it.
  let way = j.b - j.a; let l = length(way); let dir = way / l; let o = q0 - j.a;
  let t = dot(o, dir) / l; let y = dot(o, vec2f(-dir.y, dir.x)) * side - .14 * t * (1. - t);
  let swell = (1. - .45 * breath() + .65 * blast()); let thick = (.012 + .012 * m.small + .125 * pow(sat(t), 1.4)) * swell;
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let pl = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (pl.z > 0.) {
      let ch = (vec2f(abs(pl.x), pl.y) - vec2f(.62, -.16)) / vec2f(.34, .27);
      let hot = mix(col, hex(0xFF7A10u), exp(-dot(ch, ch) * 1.5) * (.30 + .38 * breath()));
      col = mix(col, face(hot, pl.xy, pl.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, pl.z));
    }
    // The steam shades the skin below it.
    let s1 = (length(p + vec2f(.0, .20)) - .94) * j.size; let s2 = abs(y + .025) - thick;
    let sh = max(sm(.10, -.06, s1) * .60, sm(.045, -.01, s2) * sm(.0, .30, t) * sm(1.1, .9, t) * .45);
    col = mix(col, hex(0xC4640Au), sh);
    out = vec4f(col, 1) * a;
  }

  // The steam.
  nose = vec2f((j.a.x - j.b.x) * side, j.a.y - j.b.y) / j.size; wide = vec2f(.012 + .012 * m.small, .125) * swell / j.size;
  if (dot(p, p) < 2.0 || (t > -.1 && t < 1. && abs(y) < thick + .06)) {
    var z = 1.05; var best = 9.; var bz = 0.; let steps = 16 + min(i32(m.res), 0); let fine = px / j.size;
    for (var i = 0; i < steps; i++) {
      let d = mist(vec3f(u, z), .035).d;
      if (d < best) { best = d; bz = z; }
      if (d < .004 || z < -.5) { break; }
      z -= d * .96;
    }
    let cover = sat(1. - (best - .004) / fine);
    if (cover > 0.) {
      let at3 = vec3f(u, bz); let s = mist(at3, .13); let f = mist(at3, .055);
      let nn = normalize(s.n + f.n);
      let lit = dot(nn, vec3f(-.14, .80, .58));
      var c = mix(hex(0x86A9DCu), hex(0xBBD2F1u), sm(-.75, -.20, lit));
      c = mix(c, hex(0xE9F2FDu), sm(-.30, .15, lit)); c = mix(c, hex(0xFFFFFFu), sm(.08, .60, lit));
      let body = sm(.70, .95, t);
      c = mix(c, c * hex(0xCFE0F7u), sm(.0, -1., u.y) * body);
      // Folds are only a breath of blue.
      c = mix(c, hex(0xA9C6EEu), sat(f.many - 1.) * sm(1., .3, lit) * .34 * body);
      c = mix(c, hex(0x8FB2E4u), pow(1. - sat(nn.z), 2.2) * mix(.80, .45, sm(-.4, .7, nn.y)));
      // Thin steam at the nose lets the skin through.
      let thin = sm(-.02, .14, t) * mix(mix(.30, .90, sm(.30, .85, nn.z)), 1., sm(.10, .62, t));
      out = mix(out, vec4f(c, 1), cover * thin);
    }
  }
  return out;
}
