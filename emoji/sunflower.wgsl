//! name: Sunflower
//! char: 🌻
//! kind: free
//! zoom: 1.06
//! turn: 0.62
//! poke: squash=-.7 hop=.6 act=5 flip=1.9

const KEY = vec3f(-.40, .76, .51);
const HEAD = vec2f(.0, .245);
const DISC = .335;
fn pose() -> mat3x3f { return rx(.20 + .05 * m.act) * ry(-.10); }
fn sway() -> f32 { return m.warm * .022 * sin(m.time * 1.6) + .03 * clamp(m.act, -1., 1.); }

// The place on a round surface of the head that is seen at q. Its height is a + b r^2 + c r.
fn on_head(q: vec2f, a: f32, b: f32, c: f32) -> vec2f {
  let u = R[0].xy; let v = R[1].xy; let k = 1. / (u.x * v.y - v.x * u.y); var p = q;
  for (var i = 0; i < 7 + min(i32(m.res), 0); i++) {
    let o = q - R[2].xy * (a + b * dot(p, p) + c * length(p)); p = vec2f(o.x * v.y - v.x * o.y, u.x * o.y - o.x * u.y) * k;
  }
  return p;
}

// ---- Petals.
const COUNT = 15.;
// How much the wave of a click lifts a petal, by its angle.
fn wave(a: f32) -> f32 {
  let f = m.flip; let at = f * 1.75 * TAU; let w = a - TAU * floor(a / TAU);
  return (bump(at - w - .6, .55) + bump(at - w - .6 - TAU, .55)) * step(f, .9999);
}
struct Petal { d: f32, t: f32, v: f32, w: f32, lift: f32, a: f32, id: f32 }
fn petal(p: vec2f, k: f32, back: f32) -> Petal {
  let part = TAU / COUNT; let n = k - COUNT * floor(k / COUNT);
  let h = vec2f(fract(n * .618 + back * .37), fract(n * .754 + .2 + back * .71)) - .5;
  let a = (k + .5 * back + .22 * h.x) * part; let u = vec2f(sin(a), cos(a));
  let up = wave(a); let y0 = dot(p, vec2f(u.y, -u.x)); let x = dot(p, u) - .27;
  let L = (.475 + .030 * back + .045 * h.y) * (1. + .10 * up + .012 * m.warm * sin(m.time * 2.6 + a * 2.));
  let t = x / L; let s = sat(t);
  // A blade that is broadest before the middle, leans a little and ends in a point.
  let y = y0 - .16 * h.y * x * x - .10 * h.x * x * x;
  let W = .101 + .010 * back + .016 * m.small;
  let w = W * (.62 + .38 * sm(.0, .46, t)) * (1. - s * s * s) ;
  let slope = W * 3. * s * s / L;
  let d = max((abs(y) - w) / sqrt(1. + slope * slope), max(x - L, -x));
  return Petal(d, t, y / max(w, .004), w, up, a, n);
}
fn petal_colour(l: Petal, back: f32, shade: f32, px: f32) -> vec3f {
  let t = sat(l.t); let v = clamp(l.v, -1., 1.); let fine = 1. - m.small;
  // Hollow along the middle, arched along its length, turned up by the wave.
  let u = vec2f(sin(l.a), cos(l.a)); let side = vec2f(u.y, -u.x);
  let fold = .30 * v + .16 * sin(v * 9.) * sm(1., .5, t) * fine; let arch = .85 * (t - .50) - .55 * l.lift;
  let n = to_world(normalize(vec3f(u * arch - side * fold, 1.)));
  var w = dot(n, normalize(KEY + vec3f(0, 0, .75)));
  w = mix(w, .94, .40) + .10 * dot(u, vec2f(-.30, .75)) - .07 * back;
  var c = mix(hex(0xB85A00u), hex(0xEC9A02u), sm(.30, .62, w)); c = mix(c, hex(0xFFC808u), sm(.52, .80, w));
  c = mix(c, hex(0xFFE12Cu), sm(.76, 1.0, w));
  // Warmer at the foot; fine nerves run to the point.
  c = mix(c, hex(0xE58200u), sm(.46, .05, t) * .55);
  let nerve = sm(.32, .5, abs(fract(v * 3.2 * (1. - .25 * t) + .5) - .5)) * sm(1., .78, abs(v)) * sm(.02, .2, t) * sm(1., .7, t) * fine;
  c = mix(c, c * vec3f(.95, .80, .50), nerve * .40);
  c = mix(c, hex(0xD98200u), bump(v, .07) * sm(.95, .3, t) * .45 * fine);
  c = mix(c, hex(0xE58A00u), sm(-.020, .0, l.d) * .55);
  c = mix(c, hex(0xFFF08Au), sm(.92, 1.10, w) * .5 + .25 * l.lift * sm(.2, .8, t));
  return mix(c, hex(0x8A3C00u), shade * .72);
}
// One round of petals over what lies below. Each covers the next one.
fn ring(under: vec4f, p: vec2f, back: f32, px: f32) -> vec4f {
  var out = under; let part = TAU / COUNT; let a = atan2(p.x, p.y); let k = round(a / part - .5 * back);
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let l = petal(p, k + 1. - f32(i), back);
    out = vec4f(mix(out.rgb, out.rgb * vec3f(.60, .36, .16), .75 * exp(-max(l.d, 0.) / .022) * step(-.02, l.t)), out.a);
    let c = petal_colour(l, back, exp(-max(length(p) - DISC, 0.) / .045) * .8, px);
    out = mix(out, vec4f(c, 1.), sat(.5 - l.d / px));
  }
  return out;
}

// ---- The heart: florets along the golden angle. The nearest one is found by the two
// Fibonacci steps that are shortest at this radius.
const GOLD = .61803399;
const GRAIN = .0178;
fn floret(p: vec2f) -> vec3f {
  let i = dot(p, p) / (GRAIN * GRAIN); let turn = atan2(p.y, p.x) / TAU;
  let k = max(2., floor(log(28.1 * max(i, .3)) / .9624237));
  let f = round(pow(1.61803399, k) * vec2f(.4472136, .7236068));
  let b = f * GOLD - round(f * GOLD); let det = b.x * f.y - b.y * f.x;
  let c = floor(vec2f(f.y * turn - b.y * i, b.x * i - f.x * turn) / det);
  var best = vec3f(9., 9., 0.); var far = 9.;
  for (var j = 0; j < 4 + min(i32(m.res), 0); j++) {
    let n = max(dot(f, c + vec2f(f32(j & 1), f32(j >> 1u))), 0.); let a = TAU * fract(n * GOLD);
    let o = p - GRAIN * sqrt(n + .5) * vec2f(cos(a), sin(a)); let l = length(o);
    if (l < far) { far = l; best = vec3f(o, n); }
  }
  return best;
}
fn disc(p: vec2f, px: f32) -> vec4f {
  let r = length(p); let k = r / DISC; let g = floret(p); let l = length(g.xy) / (GRAIN * 1.02);
  let d = r - DISC - .010 * sm(1.1, .2, l) * (1. - m.small);
  // A cushion, a little hollow in the middle.
  let bend = (1.15 * k * k * k - .55 * exp(-k * k * 14.) * k * 3.); let u = p / max(r, .01);
  let n0 = to_world(normalize(vec3f(u * bend, 1.))); let w = dot(n0, normalize(KEY));
  let n1 = to_world(normalize(vec3f(u * bend + g.xy / GRAIN * .95, .9))); let w1 = dot(n1, normalize(KEY));
  // Closed buds, greenish brown, in the middle; a dark ring; open florets outside.
  let outer = sm(.56, .90, k); let inner = sm(.50, .18, k);
  var low = mix(hex(0x1E0C04u), hex(0x47200Au), outer); low = mix(low, hex(0x2A1C08u), inner);
  var top = mix(hex(0x6E3A14u), hex(0xC2701Cu), outer); top = mix(top, hex(0x7A5A20u), inner);
  var c = mix(low, top, sm(.95, .15, l) * sm(-.1, .95, w1) * (.70 + .45 * sat(w)));
  c = mix(c, mix(hex(0xF0B040u), hex(0xC8A048u), inner), sm(.62, 1.0, w1) * sm(.75, .25, l) * mix(.50, .85, outer) * sat(.3 + w));
  let plain = mix(mix(hex(0x33190Au), hex(0x7A3F12u), outer * .8), hex(0x4C3110u), inner) * (.62 + .55 * w);
  c = mix(c, plain, .9 * m.small);
  c *= mix(1., .55, sm(.90, 1.02, k) * sm(.3, -.4, u.y));
  return vec4f(c, 1.) * sat(.5 - d / px);
}

// ---- Green.
fn stem_x(y: f32) -> f32 { let k = HEAD.y - y; return HEAD.x + .05 * k * k - .10 * k * (1.24 - k) + sway() * (y + 1.); }
fn green(t: f32) -> vec3f {
  var c = mix(hex(0x16430Au), hex(0x2F6E12u), sm(-.1, .35, t)); c = mix(c, hex(0x5C9A1Eu), sm(.28, .68, t));
  return mix(c, hex(0x97CB3Cu), sm(.62, 1.05, t));
}
fn leaf(under: vec4f, q: vec2f, side: f32, px: f32) -> vec4f {
  let y0 = select(-.71, -.80, side > 0.); let root = vec2f(stem_x(y0), y0);
  let a = select(.30, .42, side > 0.) + .035 * m.warm * sin(m.time * 1.9 + side) + .10 * clamp(m.act, -1., 1.);
  let o = vec2f((q.x - root.x) * side, q.y - root.y); var p = turn2(o, -a); let L = select(.84, .80, side > 0.) * cos(m.look.x * .5);
  let t = p.x / L; let s = sat(t); p.y += .30 * p.x * p.x * L - .07 * p.x;
  let j = sat((t - .15) / .85); let W = .205 + .02 * m.small;
  let w = W * 2.30 * pow(j + .00001, .52) * (1. - j) * (1. - .10 * j) * (1. + .05 * (1. - m.small) * sin(t * 44.) * sm(.0, .3, j) * (1. - j)) + .016 * sm(1., .1, t);
  let d = max((abs(p.y) - w) * .82, max(-p.x, p.x - L)); let v = clamp(p.y / max(w, .01), -1., 1.);
  // The two halves meet in a valley; the skin swells between the veins.
  let f = t * 7. - abs(v) * 1.9 * sqrt(j); let e = abs(fract(f) - .5); let on = sm(.15, .28, t) * sm(.98, .75, t) * (1. - m.small) * sm(1.04, .7, abs(v));
  var g = .52 + .22 * sm(-.12, .12, v) - .20 * sq(max(v, 0.)) + .10 * v * sm(0., -1., v) - .22 * (t - .4) + (fract(f) - .5) * -.26 * on * sm(.5, .40, e);
  var c = green(g); c = mix(c, hex(0xB5DB62u), sm(.445, .5, e) * on * .40);
  c = mix(c, hex(0xC9E77Eu), exp(-sq(p.y / .0095)) * sm(1., .5, t) * .85);
  c = mix(c, hex(0x1B4C0Au), sm(-.020, .002, d) * .45);
  // Shade of the head above, and where it leaves the stem.
  c *= mix(vec3f(.42, .50, .38), vec3f(1), sm(.66, .90, length((q - HEAD) * vec2f(.92, 1.))) );
  c *= mix(.62, 1., sm(.05, .22, t));
  return mix(under, vec4f(c, 1.), sat(.5 - d / px));
}
fn stem(under: vec4f, q: vec2f, px: f32) -> vec4f {
  let x = (q.x - stem_x(q.y)) * .98; let wide = .047 + .016 * m.small + .010 * sm(-.75, -1., q.y);
  let d = max(abs(x) - wide, max(-1.0 - q.y, q.y - HEAD.y)); let u = x / wide;
  var c = green(.62 - .52 * u - .25 * u * u); c = mix(c, hex(0xB9DE5Eu), bump(u + .38, .20) * .45);
  c *= mix(vec3f(.36, .44, .30), vec3f(1), sm(.62, .90, HEAD.y - q.y));
  return mix(under, vec4f(c, 1.), sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = squashed(at); var out = vec4f(0.);
  let h = q - HEAD - vec2f(sway() * 1.2, 0.);
  if (q.y < -.30) { out = leaf(out, q, -1., px); out = leaf(out, q, 1., px); }
  out = stem(out, q, px);
  if (length(h) < .95) {
    let p = on_head(h, .105, -.62, .0);
    if (length(p) > DISC * .5) {
      out = ring(out, on_head(h, -.05, .10, -.05), 1., px);
      out = ring(out, on_head(h, -.02, -.06, .10), 0., px);
    }
    let o = disc(p, px);
    // It shades the petals round it, most below.
    let below = length(p - vec2f(.012, -.030)) - DISC;
    out = vec4f(mix(out.rgb, out.rgb * vec3f(.45, .24, .10), .80 * exp(-max(below, 0.) / .030)), out.a);
    out = out * (1. - o.a) + o;
  }
  // Pollen flies up and glints.
  if (m.flip < .9999) {
    for (var i = 0; i < 9 + min(i32(m.res), 0); i++) {
      let n = f32(i); let go = sat((m.flip - .06 - .045 * n) / .50); if (go <= 0. || go >= 1.) { continue; }
      let a = n * 2.4; let c = HEAD + vec2f(sin(a), cos(a) * .8) * (.12 + .34 * sqrt(go) + .02 * n) + vec2f(.03 * sin(go * 9. + n), .16 * go - .10 * go * go);
      let d = length(q - c); let s = .017 * sm(.0, .15, go) * sm(1., .6, go) * (1. + .3 * sin(n * 5.));
      out = mix(out, vec4f(mix(hex(0xE88A00u), hex(0xFFF3A0u), sm(s * 1.2, .0, length(q - c + vec2f(.004, -.005)))), 1.), sat(.5 - (d - s) / px));
    }
  }
  return out;
}
