//! name: Gold medal
//! char: 🥇
//! kind: free
//! zoom: 1.06
//! turn: 0.40
//! poke: flip=1.9

// Two sheets of silk cross in front of each other and hold a gold loop; the disc
// turns in it on a small ball.
fn beat() -> f32 { return select(m.flip, 1., m.flip >= 1.); }
fn swing() -> f32 { let f = beat(); return .065 * m.warm * sin(m.time * 2.1) + .035 * sin(f * TAU * 2.) * (1. - f); }
fn pose() -> mat3x3f { return rz(swing()); }
const TOP = vec3f(0, .99, 0);
const DISC = vec3f(0, -.395, 0);
const BIG = .635;
const FOOT = .305;

// ---- The one, with a flag and a foot.
const N = 11;
const ONE = array<vec2f, 11>(vec2f(-.180, -.315), vec2f(.220, -.315), vec2f(.220, -.205), vec2f(.112, -.205), vec2f(.112, .325), vec2f(-.030, .325),
  vec2f(-.205, .205), vec2f(-.205, .065), vec2f(-.072, .130), vec2f(-.072, -.205), vec2f(-.180, -.205));
fn one(p: vec2f) -> f32 {
  var pts = ONE; var d = 9.; var s = 1.; var b = pts[N - 1]; let n = N + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) {
    let a = pts[i]; let e = b - a; let w = p - a; let g = w - e * sat(dot(w, e) / dot(e, e)); d = min(d, dot(g, g));
    let up = p.y >= a.y; let low = p.y < b.y; let left = e.x * w.y > e.y * w.x;
    if ((up && low && left) || (!up && !low && !left)) { s = -s; }
    b = a;
  }
  return s * sqrt(d);
}
fn coin(p: vec3f) -> f32 {
  let r = length(p.xy); let z = abs(p.z);
  let plate = max(r - .60, z - .045);
  let rim = box2(vec2f(r - BIG + .050, p.z), vec2f(.050, .082), .034);
  let ring = length(vec2f(r - .515, z - .042)) - .012;
  var d = min(min(plate, rim), ring);
  if (r < .45) {
    let high = z - .090;
    if (high > .03) { return min(d, high); }
    let k = one(vec2f(p.x * sign(p.z), p.y)) - .030 * m.small; d = min(d, max(max(k, (k + z - .072) * .7071), high));
  }
  return d;
}

fn over(a: vec4f, b: vec4f) -> vec4f { return b + a * (1. - b.a); }
// ---- Silk. side: 1 rises to the right. Gives the place across it (-1..1), and its half width.
fn strap(p: vec2f, side: f32) -> vec3f {
  let s = (p.y - FOOT) / (TOP.y - FOOT); let w = mix(.122, .228, 1. - (1. - sat(s)) * (1. - sat(s)) * (1. - .55 * sat(s)));
  let x = side * p.x - .402 * s * (.80 + .20 * s); return vec3f(x / w, w, s);
}
fn silk(k: vec3f, light: f32) -> vec3f {
  // Gathered at the loop, the folds run out upwards; one wide sheen lies across.
  let u = k.x; let s = k.z; let deep = sm(.95, .0, s);
  let fold = cos(u * 5.2 + .9) * .55 * deep + cos(u * 11. - .4) * .24 * deep * deep;
  var t = .60 + .32 * bump(s - .58 + .10 * u, .26) - .42 * sm(.32, -.02, s) + .34 * fold - .12 * sm(.8, 1.05, s) + light;
  let px = .02;
  let ink = vec3f(sm(-.36 + px, -.36 - px, u), 0., sm(.36 - px, .36 + px, u));
  let red = mix(mix(hex(0x7A0A1Cu), hex(0xD61C2Eu), sm(.0, .55, t)), hex(0xFF6468u), sm(.55, 1.1, t));
  let white = mix(mix(hex(0x8F94A6u), hex(0xE4E5EAu), sm(.0, .52, t)), hex(0xFCFCFDu), sm(.5, .95, t));
  let blue = mix(mix(hex(0x0B1A56u), hex(0x1B3DA6u), sm(.0, .55, t)), hex(0x5580E6u), sm(.55, 1.1, t));
  return mix(mix(white, red, ink.x), blue, ink.z);
}

fn shine(c: vec3f) -> vec3f { return pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)); }

fn render(at: vec2f, px: f32) -> vec4f {
  let o = to_local(vec3f(at, 1.5) - TOP) + TOP; let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  let key = normalize(vec3f(-.42, .72, .55)); var out = vec4f(0);
  // ---- The loop.
  let l = (o - d * (o.z / d.z)).xy;
  if (l.y > .15 && l.y < .5) {
    let q = l - vec2f(0, .325); let e = box2(q, vec2f(.172, .062), .055); let w = .026 + .010 * m.small;
    let h = .002; let g = normalize(vec2f(box2(q + vec2f(h, 0), vec2f(.172, .062), .055) - e, box2(q + vec2f(0, h), vec2f(.172, .062), .055) - e) + 1e-6);
    let k = clamp(e / w, -1., 1.); let n = vec3f(g * k, sqrt(1. - k * k));
    let v = .52 + .50 * dot(n, key) - .35 * sm(.45, 1., abs(k));
    out = vec4f(shine(gold(v)), 1.) * sat(.5 - (abs(e) - w) / px);
  }
  // ---- The two straps, the left one behind.
  if (l.y > FOOT - .1) {
    let q1 = (o + d * ((-.02 - o.z) / d.z)).xy; let q2 = (o + d * ((.03 - o.z) / d.z)).xy;
    let a = strap(q1, -1.); let b = strap(q2, 1.);
    let ends = vec2f(sat(.5 + (TOP.y - q1.y) / px) * sat(.5 + (q1.y - FOOT) / px), sat(.5 + (TOP.y - q2.y) / px) * sat(.5 + (q2.y - FOOT) / px));
    var c = silk(a, -.10);
    // Shade of the front sheet on the back one.
    let gap = (abs(b.x) - 1.) * b.y; c = mix(c, c * vec3f(.42, .38, .50), exp(-max(gap, 0.) / .035) * .9);
    out = over(out, vec4f(c, 1.) * sat(.5 - (abs(a.x) - 1.) * a.y / px) * ends.x);
    c = silk(b, .04); c = mix(c, c * vec3f(.40, .38, .48), sm(.05, .0, q2.y - FOOT) * .8);
    out = over(out, vec4f(c, 1.) * sat(.5 - gap / px) * ends.y);
  }
  // ---- The ball the disc turns on.
  { let q = (l - vec2f(0, .243)) / .036; let r = length(q); let n = vec3f(q, sqrt(max(1. - r * r, 0.)));
    out = over(out, vec4f(shine(gold(.45 + .55 * dot(n, key) - .3 * sm(.6, 1., r))), 1.) * sat(.5 - (r - 1.) * .036 / px)); }

  // ---- The disc.
  let f = beat(); let turn = TAU * 2. * (1. - pow(1. - f, 2.6)); let S = ry(turn);
  let oc = (o - DISC) * S; let dc = d * S;
  let near_axis = length(cross(oc, dc)); if (near_axis > BIG + .03) { return out; }
  var t = .7; var hit = false; var last = 9.;
  for (var i = 0; i < 60 + none; i++) {
    let h = coin(oc + dc * t); if (h < .0006) { hit = true; break; }
    last = h; t += h * .95; if (t > 2.4) { break; }
  }
  // Out of steps along a face seen from the side.
  hit = hit || (t < 2.4 && last < .02);
  if (!hit) { return out; }
  let p = oc + dc * t; var g = vec3f(0);
  for (var i = 0; i < 4 + none; i++) { let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; g += e * coin(p + e * .0012); }
  var nl = normalize(g); let r = length(p.xy); let a = atan2(p.y, p.x); let z = abs(p.z);
  // The milled edge: fine ribs on the outer shoulder.
  let mill = sm(BIG - .036, BIG - .020, r) * (1. - m.small);
  nl = normalize(nl + vec3f(-p.y, p.x, 0.) / r * cos(a * 110.) * .32 * mill);
  let n = to_world(S * nl); let flat_ = sm(.90, .99, abs(nl.z)); let face = to_world(S * vec3f(0, 0, sign(p.z)));
  let w = to_world(S * p);
  let kd = one(vec2f(p.x * sign(p.z), p.y)) - .030 * m.small;
  // Turned metal: light lies on it in two wide fans, which move as it tilts.
  let ang = atan2(w.y, w.x) - .80 + 2.2 * face.x - 1.6 * face.y;
  var v = .61 + .17 * cos(2. * ang) + .07 * w.y;
  let bent = .46 + .56 * dot(n, key);
  v = mix(bent, v, flat_);
  // The face of the number is polished, paler, and even.
  let top = sm(-.016, -.019, kd) * sm(.080, .087, z);
  v = mix(v, .80 + .16 * (w.y + .4 * w.x) + .22 * face.x, top);
  // Shade beside what stands out.
  let on = step(z, .05) * step(r, .56);
  let kd2 = one(vec2f((p.x - .018) * sign(p.z), p.y + .022));
  v -= on * (.24 * exp(-max(kd, 0.) / .022) + .16 * exp(-max(kd2, 0.) / .030) * step(.0, kd));
  v -= on * .22 * exp(-(.535 - r) / .022) * step(.525, r);
  let glint = bump(w.x * .9 - w.y * .45 - mix(-1.3, 1.3, fract(f * 2.)), .13) * step(f, .9999);
  // In text the number stands on a darker ground.
  v = mix(v, select(v - .16, 1., kd < 0.), m.small * step(r, .52));
  v += glint * .45;
  return over(out, vec4f(shine(gold(v)), 1.));
}
