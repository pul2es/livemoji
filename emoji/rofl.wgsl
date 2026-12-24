//! name: Rolling with laughter
//! char: 🤣
//! kind: free
//! turn: 0.36
//! zoom: 1.05
//! poke: squash=-1.8 act=8 flip=1.35

// The head; all that sits on it is measured in its radius.
const BALL = .965;
const TILT = .68;
fn laugh() -> f32 { return m.warm * (.62 + .38 * sin(m.time * 1.9)) + 1.1 * abs(m.act); }
fn shake() -> f32 { return laugh() * sin(m.time * 17.); }
// One turn over the floor: it leans back first and runs a little too far.
fn rolled() -> f32 {
  let f = m.flip;
  return select(1., sm(0., 1., f) - .30 * f * (1. - f) * sin(TAU * f), f < 1.);
}
fn pose() -> mat3x3f {
  return rz(TILT - TAU * rolled() + .10 * m.warm * sin(m.time * 5.2) + .026 * shake()) * rx(.024 * laugh() * sin(m.time * 17. + 1.3));
}

// Squeezed shut: two folds that meet in a point beside the nose and run out thin.
const BIG = 1.20;
fn eyes(p: vec2f) -> f32 {
  let j = min(laugh(), 1.4); let x = (abs(p.x) - .145 + .012 * j) / BIG;
  let y0 = (p.y - .262 - .02 * j) / BIG + .10 * x;
  let y = sqrt(y0 * y0 + .00030); let up = step(0., y0);
  let bow = .55 * x * (x - .36);
  let slope = mix(.47, .61, up) - .06 * j;
  let outer = (y - slope * x + bow - .010) * .86;
  let inner = (y - (slope + .39) * (x - .137) + bow * .8) * .78;
  return smax(smax(outer, -inner, .012), x - .400, .012) * BIG;
}
const TOP = -.112;
fn lip(p: vec2f) -> f32 { return p.y - (TOP + .20 * p.x * p.x); }
fn mouth(p: vec2f) -> f32 {
  let j = min(laugh(), 1.4);
  let o = ellipse(p - vec2f(0, -.130), vec2f(.660, .618 + .025 * j));
  return smax(o, lip(p), .045);
}
fn feat(p: vec2f) -> f32 { return min(eyes(p) - .016 * m.small, mouth(p)); }

fn face(col0: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let c = (vec2f(abs(f.x), f.y) - vec2f(.72, -.08)) / vec2f(.28, .24);
  var col = mix(col0, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * .34);
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let deep = sm(.04, -.10, f.y); let at = f + par * mix(.012, .045, deep);
  // The light under a fold ends before its point.
  col += vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1) * max(sm(.57, .47, abs(f.x)), step(mouth(f), d));
  var fl = mix(hex(0x5E2901u), hex(0x9C5C06u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  fl *= 1. - .24 * m.small;
  let me = mouth(f);
  if (me < .0) {
    // A warm dark throat; the tongue rises out of it, round.
    var t = mix(hex(0x451005u), hex(0x8A3412u), sm(-.30, -.72, f.y));
    let tongue = ellipse(at - vec2f(0, -.740), vec2f(.380, .285));
    t *= mix(.62, 1., sm(.0, .075, tongue));
    var tc = mix(hex(0xD02F3Eu), hex(0xFF6A70u), sm(-.74, -.50, at.y));
    tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .055, .036) * sm(-.72, -.50, at.y) * .75);
    tc = mix(tc, hex(0xB81F38u), sm(-.030, .004, tongue) * .55 + bump(at.x, .022) * sm(-.49, -.62, at.y) * .30);
    t = mix(t, tc, sat(.5 - tongue / px));
    // One even band of teeth along the upper lip.
    let tf = f + par * .020; let ml = mouth(tf);
    let teeth = smax(ml + .020, -lip(tf) - .185, .022);
    t = mix(t, t * .50, sm(.060, 0., teeth));
    var wc = mix(hex(0xC3C8CEu), hex(0xFBFBFAu), sm(.0, .070, -mouth(tf + up * .026) - .010));
    wc = mix(hex(0xC9CED4u), wc, sat(sm(.0, .030, -teeth) * .75 + .25 + .5 * m.small));
    t = mix(t, wc, sat(.5 - teeth / px));
    fl = mix(fl, t, sat(.5 - (me + .010) / px));
  }
  return mix(col, fl, sat(.5 - d / px));
}

// ---- The tears: solid drops that fly off at the outer ends of the eyes.
struct Tear { tip: vec2f, axis: vec2f, z: f32, s: f32 }
fn tear_at(side: f32) -> Tear {
  let burst = select(0., sm(.0, .25, m.flip) * sm(1., .72, m.flip), m.flip < 1.);
  let k = 1. + .05 * laugh() + .02 * shake() * side + .30 * bump(m.flip - .86, .07) - .30 * burst + .08 * m.small;
  let a = to_world(vec3f(side * .690, .110, .660)); let dir = to_world(vec3f(side * .930, -.270, .150));
  var tip = a.xy; let axis = normalize(dir.xy);
  // It stays inside the picture on its way round.
  let belly = tip + axis * .300 * k; let room = 1.050 - .165 * k - abs(sway());
  tip += clamp(belly, vec2f(-room), vec2f(room)) - belly;
  return Tear(tip, axis, a.z * .25, k);
}
fn in_tear(q: vec2f, t: Tear) -> vec2f {
  // Along the drop, the belly at 0 and the tip above it.
  let v = (q - t.tip) / t.s; return vec2f(v.x * t.axis.y - v.y * t.axis.x, .300 - dot(v, t.axis));
}
fn drop(q: vec2f) -> f32 {
  // Two circles and their common tangents, the flanks drawn in a little.
  let p = vec2f(abs(q.x), q.y); let r1 = .158; let r2 = .012; let h = .288;
  let b = (r1 - r2) / h; let a = sqrt(1. - b * b); let k = dot(p, vec2f(-b, a));
  if (k < 0.) { return length(p) - r1; }
  if (k > a * h) { return length(p - vec2f(0, h)) - r2; }
  let x = k / (a * h); let y = x * (1. - x);
  return dot(p, vec2f(a, b)) - r1 + .16 * y * y;
}
fn water(q: vec2f, t: Tear, px: f32) -> vec4f {
  let p = in_tear(q, t); let d = drop(p);
  if (d > px) { return vec4f(0); }
  let e = vec2f(.003, 0); let g0 = vec2f(drop(p + e.xy) - d, drop(p + e.yx) - d); let g1 = g0 / max(length(g0), 1e-5);
  // The slope of the solid drop, on the screen.
  let wide = mix(.158, .030, sm(-.02, .26, p.y)); let k = 1. - sat(-d / wide);
  let side = vec2f(t.axis.y, -t.axis.x); let n2 = (side * g1.x - t.axis * g1.y) * k; let edge = 1. - sqrt(max(1. - k * k, 0.));
  let y = p.y;
  // Water: light gathers in the thin tip and comes back at the foot of the belly.
  var c = mix(hex(0x1590F2u), hex(0x2CA8FFu), sm(-.10, .06, y));
  c = mix(c, hex(0x74DAFFu), sm(.0, .17, y)); c = mix(c, hex(0xCDF8FFu), sm(.13, .28, y) * (1. - .7 * m.small));
  let low = (q - t.tip - t.axis * .300 * t.s) / t.s + vec2f(0, .070);
  c = mix(c, hex(0x6FE0FFu), exp(-dot(low, low) / .0060) * .85);
  c = mix(c, hex(0x0A6CD6u), sm(.30, .95, edge) * mix(.95, .70, sm(-.02, .20, y)));
  c = mix(c, hex(0xB4F4FFu), sm(-.35, -.85, n2.y) * sm(.12, .40, edge) * sm(.85, .55, edge) * .60);
  // The window in it, clear above and melting downwards.
  let w = turn2(low - vec2f(-.030, .125), -.62);
  c = mix(c, hex(0xF4FEFFu), sm(1.12, .62, length(w / vec2f(.062, .036))) * mix(.45, .97, sm(-.040, .022, w.y)));
  return vec4f(c, sat(.5 - d * t.s / px));
}

fn sway() -> f32 { return select(0., .055 * sin(TAU * m.flip), m.flip < 1.); }
// Beads that spring off while it rolls.
fn beads(under: vec4f, q: vec2f, px: f32) -> vec4f {
  var out = under; let count = 6 + min(i32(m.res), 0);
  for (var i = 0; i < count; i++) {
    let s = f32(i % 2) * 2. - 1.; let n = f32(i / 2);
    let t = (m.flip - .42 - .13 * n) / .32;
    if (t > 0. && t < 1.) {
      let c = vec2f(s * (.55 + (.42 + .04 * n) * t), .30 + .16 * n + 1.9 * t * (1. - .95 * t)); let r = .062 * sm(0., .2, t) * sm(1., .6, t) + 1e-3;
      let v = (q - min(c, vec2f(.97))) / r; let l = length(v);
      var w = mix(hex(0x1E97F0u), hex(0xA9EBFFu), sm(-.9, .8, v.y)); w = mix(w, hex(0x0F74D8u), sm(.6, 1., l) * .6);
      out = mix(out, vec4f(w, 1), sat(.5 - (l - 1.) * r / px));
    }
  }
  return out;
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = squashed(at) / BALL - vec2f(sway(), 0.); let ps = px / BALL; var q = q0;
  var out = vec4f(0); var z = -1.;
  let left = tear_at(-1.); let right = tear_at(1.);
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.))); z = w.z;
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z)); }
    let sh = min(drop(in_tear(q0 + vec2f(0, .045), left)), drop(in_tear(q0 + vec2f(0, .045), right)));
    col = mix(col, hex(0xC45C08u), sm(.070, -.05, sh) * .55);
    out = vec4f(col, 1) * a;
  }
  let l = water(q0, left, ps); out = mix(out, vec4f(l.rgb, 1), l.a);
  let g = water(q0, right, ps); out = mix(out, vec4f(g.rgb, 1), g.a);
  if (m.flip < 1.) { return beads(out, q0, ps); }
  return out;
}
