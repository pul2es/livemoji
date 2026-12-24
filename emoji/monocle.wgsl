//! name: Monocle
//! char: 🧐
//! kind: free
//! turn: 0.34
//! zoom: 1.04
//! poke: squash=-1.1 hop=.8 act=6 flip=2.1

// The head; all that sits on it is measured in its radius.
const BALL = .950;
const MID = vec2f(-.012, .040);
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn pose() -> mat3x3f { return rz(.035 + .025 * m.warm * sin(m.time * .9) - .05 * m.act); }

// ---- The click: the lens falls, jerks on its chain, swings, and leaps back to the eye.
fn fallen() -> f32 {
  let f = m.flip; let t = sat((f - .10) / .15); let b = sat((f - .25) / .12);
  return (t * t - .16 * 4. * b * (1. - b)) * sm(.76, .62, f) - .055 * bump(f - .79, .035);
}
fn swing() -> f32 { let t = sat((m.flip - .18) / .50); return sin(t * 13.) * (1. - t) * sm(0., .1, t); }
// How much the brow over the lens is raised.
fn lift() -> f32 { return max(m.act, -.25) + .8 * hold(.0, .10, .60, .78) + .12 * m.warm * sin(m.time * 1.4); }

fn eye(p: vec2f) -> vec2f { return p - select(vec2f(-.300, .115), vec2f(.352, .125), p.x > .02) + vec2f(.014, 0) * m.warm * sin(m.time * .9); }
fn eyes(p: vec2f) -> f32 {
  let k = select(vec2f(1., .94 - .10 * max(m.act, 0.)), vec2f(1.) + .16 * max(lift(), 0.), p.x > .02);
  return ellipse(eye(p), vec2f(.112, .150) * k) - .012 * m.small;
}
fn brows(p: vec2f) -> f32 {
  let j = lift(); let k = .010 * m.small;
  let up = arc(p, vec2f(.360, .333 + .085 * j), .265, .82, .06, .043 + k, .013 + k);
  let low = arc(p, vec2f(-.345, -.094 - .03 * j), .430, .42, .13, .043 + k, .014 + k);
  return min(up, low);
}
fn lips(p: vec2f) -> f32 {
  return arc(p, vec2f(-.110, -.945 + .02 * m.act), .560, .30, .20, .027 + .014 * m.small, .011 + .012 * m.small);
}
fn feat(p: vec2f) -> f32 { return min(min(eyes(p), brows(p)), lips(p)); }
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  // Strokes are shallow, the eyes are deep.
  let in_eye = sat(.5 - eyes(f) / px);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.014, .050, in_eye);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  fl *= 1. - .24 * m.small;
  let q = eye(at);
  fl = mix(fl, mix(hex(0x3A1902u), hex(0x945606u), sm(.10, -.18, q.y)), sm(.02, -.03, eyes(at)));
  fl = mix(fl, hex(0xFFF8E4u), sm(1.12, .80, length((q - vec2f(-.034, .060)) / vec2f(.033, .040))) * (.95 - .80 * m.small));
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The lens: its middle on the screen, and the way from the screen into its plane.
const RIM = .305;
struct Lens { c: vec2f, x: vec2f, y: vec2f, lug: vec2f, high: vec2f }
fn lens() -> Lens {
  let d = fallen(); let s = swing();
  let c = to_world(vec3f(.352 + .10 * s * d, .128 - .56 * d, .96 - .10 * d)).xy;
  // It turns until its eye points up to the chain.
  let a = 1.0 * d + .35 * s * d; let ca = cos(a); let sa = sin(a); let n = vec3f(.978, 0., -.208);
  let x = to_world(n * ca + vec3f(0., sa, 0.)).xy; let y = to_world(vec3f(0., ca, 0.) - n * sa).xy;
  return Lens(c, x, y, c + (x * .905 - y * .425) * (RIM + .052), to_world(vec3f(0, 0, 1)).xy * .03);
}
fn on_lens(q: vec2f, l: Lens) -> vec2f {
  let o = q - l.c; let k = l.x.x * l.y.y - l.x.y * l.y.x;
  return vec2f(o.x * l.y.y - o.y * l.y.x, o.y * l.x.x - o.x * l.x.y) / k;
}

// ---- The chain hangs from the lens to a hook behind the ear, and is always as long.
const LONG = 1.86;
struct Rope { low: vec2f, a: f32, s0: f32, s1: f32 }
fn rope(p0: vec2f, p1: vec2f) -> Rope {
  let h = p1.x - p0.x; let w = sqrt(h * h + .006) * select(-1., 1., h > 0.); let v = p1.y - p0.y;
  // The curve of a hanging chain: sinh(u) / u gives its slack.
  let k = sqrt(LONG * LONG - v * v) / abs(w);
  var u = log(2. * k) + log(log(2. * k) + .5);
  let steps = 4 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) { let e = exp(u); let sh = .5 * (e - 1. / e); u -= (sh - k * u) / (.5 * (e + 1. / e) - k); }
  let a = abs(w) / (2. * u); let r = v / LONG; let mid = a * .5 * log((1. + r) / (1. - r));
  let x0 = -abs(w) * .5 + mid; let s0 = a * sinh(x0 / a);
  return Rope(vec2f(p0.x - x0 * sign(w), p0.y - sqrt(a * a + s0 * s0) + a), a * sign(w), s0, s0 + LONG);
}
// Distance, the place along it, and the place across it.
fn chain(p: vec2f, r: Rope, top: f32) -> vec3f {
  let a = abs(r.a);
  // While it swings the lowest part goes farthest.
  let far = sat((top - p.y) / max(top - r.low.y, .1));
  var o = p - r.low - vec2f((.045 * m.warm * sin(m.time * 2.3) + .05 * swing()) * far * far, 0.); o.x *= sign(r.a);
  var s = sqrt(max(sq(o.y + a) - a * a, 0.)) * select(-1., 1., o.x > 0.);
  let steps = 3 + min(i32(m.res), 0); var e = vec2f(0);
  for (var i = 0; i < steps; i++) {
    let k = sqrt(a * a + s * s); e = o - vec2f(a * asinh(s / a), k - a);
    s = clamp(s + dot(e, vec2f(a, s) / k), r.s0, r.s1);
  }
  let k = sqrt(a * a + s * s); e = o - vec2f(a * asinh(s / a), k - a);
  // The side that faces the light is the positive one.
  let n = vec2f(-s, a) / k * select(1., -1., s > 0.);
  return vec3f(length(e), s, dot(e, n));
}
const STEP = LONG / 25.;
fn metal(v: f32) -> vec3f { return pow(gold(v), vec3f(.4545)); }

fn render(at: vec2f, px0: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let px = px0 / BALL; var q = q0;
  var out = vec4f(0); let l = lens(); let u = on_lens(q0, l); let ru = length(u);
  let ro = rope(l.lug, to_world(vec3f(.885, .10, -.36)).xy);
  let r = length(q); let a = sat((1. - r) / px + .5);
  let glass = sat(.5 - (ru - RIM) / px);
  let far_ = max(m.small, sm(260., 150., m.res)); let thick = .0125 + .0025 * far_ + .018 * m.small;
  var c = vec3f(0); var cs = vec3f(0); let two = 2 + min(i32(m.res), 0);
  for (var i = 0; i < two; i++) { cs = c; c = chain(q0 + select(vec2f(0), vec2f(-.016, .020), i == 0), ro, l.lug.y); }
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    var col = skin(q);
    // Behind the glass everything is a little larger.
    var g = q; if (ru < RIM) { g = l.c + (q - l.c) / 1.16; g *= min(1., .999 / length(g)); }
    let wg = vec3f(g, sqrt(max(1. - dot(g, g), 0.)));
    let p = to_local(wg); let v = to_local(vec3f(0, 0, 1));
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * wg.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, p.z)); }
    // The rim and the chain shade the skin below them.
    let us = on_lens(q0 + vec2f(-.012, .040), l);
    var sh = sm(.045, -.012, abs(length(us) - RIM) - .022) * mix(.62, .22, glass);
    sh = max(sh, sm(.030, -.002, cs.x - thick) * .55 * sm(.05, -.05, cs.y));
    col = mix(col, hex(0xAE4E04u), sh);
    out = vec4f(col, 1) * a;
  }

  // The chain: an open link, then one seen from its edge.
  if (c.x < .05) {
    let t = (fract((c.y - ro.s0) / STEP) - .5) * STEP; let far = STEP * .5 - abs(t);
    let e = length(vec2f(c.x, max(abs(t) - .0125, 0.))) - .0125; let link = abs(e) - .0056;
    let bar = length(vec2f(c.x, max(far - .0190, 0.))) - .0068;
    let d = mix(min(link, bar), c.x - thick, far_);
    let side = clamp(select(e * sign(c.z) / .0056, c.z / .0068, bar < link), -1., 1.);
    let v = mix(.46 + .36 * side + select(.0, -.06, bar < link), .52 + .20 * side - .20 * m.small, far_);
    // Beyond its lowest point it runs up behind the head.
    out = mix(out, vec4f(metal(v), 1), sat(.5 - d / px) * (1. - step(0., c.y) * a));
  }

  if (ru < RIM + .10) {
    // Clear glass: a breath of white above and one soft sheet of light.
    let slide = .10 * m.warm * sin(m.time * 1.6) + .30 * m.act + m.look.x * .35;
    let e = u.x * .62 - u.y * .78 + .150 + slide;
    var sheen = .05 + .29 * sm(-.12, .29, u.y);
    sheen += .27 * sm(-.075, -.066, e) * sm(.075, .066, e) * sm(-.24, .12, u.y);
    sheen += .34 * sm(.055, .0, RIM - .024 - ru) * sm(.02, .26, -u.y + .5 * u.x);
    out = mix(out, vec4f(mix(out.rgb / max(out.a, 1e-3), hex(0xFFFFF4u), sheen), 1), glass * mix(.30, 1., out.a));
    // The rim, a polished tube, with its thickness below it when it turns, and the eye
    // that holds the chain.
    let half = .0245 + .014 * m.small;
    let wall = sat(.5 - (abs(length(on_lens(q0 + l.high, l)) - RIM) - half) / px);
    let tube = sat(.5 - (abs(ru - RIM) - half) / px); let o = q0 - l.lug;
    let lug = sat(.5 - (abs(length(o) - .021) - .0080 - .006 * m.small) / px) * (1. - tube);
    let x = clamp((ru - RIM) / half, -1., 1.); let dir = (l.x * u.x + l.y * u.y) / max(ru, 1e-3);
    let n = vec3f(dir * x, sqrt(max(1. - x * x, 0.)));
    let k = dot(n, vec3f(-.36, .80, .48)); let whole = dot(dir, vec2f(-.41, .91));
    var v = .40 + .16 * whole + .30 * sm(.0, .8, k) + .36 * sm(.80, .97, k) - .20 * bump(k - .22, .20);
    v += .30 * bump(dot(n, vec3f(.36, -.80, .48)) - .95, .07) - .30 * sm(.55, 1., abs(x));
    v = mix(.22, v - .16 * m.small, tube); v = mix(v, .50 + 10. * (o.y - .5 * o.x), lug);
    out = mix(out, vec4f(metal(v), 1), max(max(wall, tube), lug));
  }
  return out;
}
