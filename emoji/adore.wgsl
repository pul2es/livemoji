//! name: Smile with hearts
//! char: 🥰
//! kind: free
//! turn: 0.40
//! zoom: 1.06
//! poke: squash=-1.8 hop=1.4 act=7 flip=1.8

// The head; all that sits on it is measured in its radius.
const BALL = .950;
const MID = vec2f(.0, .055);
fn joy() -> f32 { return m.act + .35 * m.warm; }
fn pose() -> mat3x3f { return rz(.035 * m.warm * sin(m.time * 1.1) + .06 * m.act); }

fn mouth(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y); let j = joy();
  // Two circles cut it out. Past its corners the way to them is what counts.
  let lo = -.216 - .03 * j; let hi = .182 + .03 * j; let r = .284 + .03 * j; let r2 = .542;
  let up = (r * r - r2 * r2 + (hi - lo) * (hi - lo)) / (2. * (hi - lo));
  let low = length(p - vec2f(0, lo)) - r; let top = r2 - length(p - vec2f(0, hi));
  let tip = length(q - vec2f(sqrt(r * r - up * up), lo + up));
  return max(smax(low, top, .022), mix(-1., tip - .008, step(0., min(low, top)))) - .012 - .012 * m.small;
}
fn feat(p: vec2f) -> f32 {
  let j = joy(); let q = vec2f(abs(p.x), p.y);
  let eye = arc(q, vec2f(.345, -.105 + .02 * j), .215, .90, .06, .048, .027);
  let brow = arc(q, vec2f(.410, .105 + .06 * j + .05 * m.small), .310, .66, .10, .040, .013 + .010 * m.small);
  return min(min(eye, brow) - .012 * m.small, mouth(p));
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let deep = step(f.y, -.20);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.015, .045, deep);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7)) * (1. - .24 * m.small);
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The hearts: place, size, tilt.
const HEARTS = array<vec4f, 3>(vec4f(.722, .716, .285, -.18), vec4f(-.747, -.330, .262, .21), vec4f(.560, -.715, .275, -.13));
// After a click each in its turn draws breath, swells and swings out.
fn pop(i: i32) -> f32 {
  let t = m.flip * 1.8 - .13 * f32(i);
  if (t <= 0. || m.flip >= 1.) { return 0.; }
  return (1.15 * exp(-3.4 * t) * sin(9.5 * t - .75) + .784 * exp(-14. * t)) * sm(1., .7, m.flip);
}
struct Held { c: vec2f, s: f32, tilt: f32, lift: f32 }
fn held(i: i32) -> Held {
  let h = HEARTS[i]; let x = f32(i); let k = pop(i); let t = m.time;
  let s = h.z * (1. + .34 * k + .035 * m.warm * sin(t * 2.3 + x * 2.1)) * (1. + .10 * m.small);
  let at = to_world(vec3f(h.xy - MID, .34)).xy + MID + normalize(h.xy) * .13 * k
    + m.warm * vec2f(.014 * sin(t * 1.3 + x * 1.9), .034 * sin(t * (1.7 + .35 * x) + x * 2.4));
  // It never leaves the picture.
  let e = s * (1.09 + .10 * sat(abs(k) * 2.) + .03 * m.warm); let wide = 1.035 * sqrt(m.squash) - e;
  return Held(clamp(at, vec2f(-wide, -.035 / m.squash - 1. + e), vec2f(wide, 2.03 / m.squash - 1. - e)), s, h.w + m.warm * .07 * sin(t * (1.4 + .3 * x) + x) - .22 * k * sign(h.x), k);
}
fn gloss(base: vec4f, q: vec2f, h: Held, px: f32) -> vec4f {
  let w = (q - h.c) / h.s;
  if (dot(w, w) > 1.7) { return base; }
  let o0 = to_local(vec3f(w, 1.3)); let d0 = to_local(vec3f(0, 0, -1));
  let o = vec3f(turn2(o0.xy, -h.tilt), o0.z); let dir = vec3f(turn2(d0.xy, -h.tilt), d0.z);
  let steps = 40 + min(i32(m.res), 0); let corners = 4 + min(i32(m.res), 0);
  var t = 0.; var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    p = o + dir * t; let d = heart3(p, .60); near = min(near, d);
    if (d < .002 || t > 2.6) { break; }
    t += d * .62;
  }
  let a = sat(1. - (near - .002) * h.s / px);
  if (a <= 0.) { return base; }
  var g = vec3f(0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * heart3(p + e * .006, .60);
  }
  g = normalize(g);
  let n = to_world(vec3f(turn2(g.xy, h.tilt), g.z));
  let edge = 1. - sat(n.z);
  // The red heart of the set, lit in linear light like it.
  let up = n.y - .10 * n.x; let lobe = sm(.03, .30, abs(p.x)); let low = p.xy + vec2f(0, .30);
  var c = mix(lin(0xFF3527u), lin(0xFF5040u), exp(-dot(low, low) / .16) * .60);
  c = mix(c, lin(0xE01208u), sm(.03, .30, edge) * sm(.10, -.35, up));
  c = mix(c, lin(0x980500u), sm(.16, .85, edge) * sm(.0, -.45, up));
  c = mix(c, lin(0xFF8A80u), sm(.12, .66, up) * mix(.35, 1., lobe) * .90);
  c = mix(c, lin(0xFFEAE7u), sm(.40, .76, up) * lobe * .92);
  c = mix(c, mix(lin(0xC40D03u), lin(0xDE2A1Cu), sm(.55, .95, edge)), sm(.345, .455, edge) * sm(-.62, -.05, up));
  c = pow(c, vec3f(1. / 2.2));
  return mix(base, vec4f(c, 1), a);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let all = squashed(at); let q0 = (all - MID) / BALL; let ps = px / BALL; var q = q0;
  // The nearest heart is the only one this pixel can see.
  var h = held(0); var best = 1e3; let count = 3 + min(i32(m.res), 0);
  for (var i = 0; i < count; i++) {
    let e = held(i); let d = length((all + vec2f(0, .02) - e.c) / e.s);
    if (d < best) { best = d; h = e; }
  }
  var out = vec4f(0);
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let c = (vec2f(abs(p.x), p.y) - vec2f(.610, -.175)) / vec2f(.36, .30);
      var s = mix(col, hex(0xFF7012u), exp(-dot(c, c) * 1.5) * (.80 + .14 * sat(joy())));
      s = face(s, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1);
      col = mix(col, s, sm(0., .12, p.z));
    }
    let u = turn2(all + vec2f(0, .060 + .05 * h.lift) - h.c, -h.tilt) / h.s;
    col = mix(col, hex(0xC85E08u), sm(.105, -.05, heart3(vec3f(u, 1.3), 5.) * h.s) * .62);
    out = vec4f(col, 1) * a;
  }
  return gloss(out, all, h, px);
}
