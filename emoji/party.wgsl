//! name: Party
//! char: 🥳
//! kind: free
//! turn: 0.34
//! zoom: 1.06
//! poke: squash=-1.6 hop=1.2 act=6 flip=1.5

// The head is a ball of radius BALL around MID; all that sits on it is measured in its radius.
const BALL = .735;
const MID = vec2f(-.085, -.270);
fn pose() -> mat3x3f { return rz(.045 * m.warm * sin(m.time * 2.6) + .10 * m.act); }
// How far the blower is unrolled.
fn blown() -> f32 { return sm(.02, .24, m.flip) * sm(.78, .46, m.flip) + .10 * m.warm * (.5 - .5 * cos(m.time * 3.1)); }

const LIPS = vec2f(.020, -.420);
fn feat(p: vec2f) -> f32 {
  let j = blown(); let q = vec2f(abs(p.x - .02), p.y);
  if (p.y < -.19) { return ellipse(p - LIPS, vec2f(.092, .104) * (1. + .12 * j)); }
  let low = p.y < .225 + .10 * j || m.small > .5;
  let c = select(vec2f(.400, .105 + .10 * j), vec2f(.375, -.125 + .02 * j), low);
  let k = select(vec4f(.300, .62, .16, .041), vec4f(.215, 1.0, .02, .053), low);
  return arc(q, c, k.x, k.y, k.z, k.w, select(.014 + .012 * m.small, .034, low)) - .022 * m.small;
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; this loop is not unrolled either.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * .015;
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7)) * (1. - .24 * m.small);
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The hat, along its own axis: y from the brim up.
const AXIS = vec3f(-.3714, .9057, .2045);
const SIDE = vec3f(.9252, .3794, 0.);
const FRONT = vec3f(.0776, -.1892, .9789);
const BRIM = .872;    // how high it sits
const TALL = .820;
const WIDE = .490;
fn in_hat(v: vec3f) -> vec3f {
  return vec3f(dot(v, SIDE), dot(v, AXIS), dot(v, FRONT));
}
fn pompom(p: vec3f) -> f32 { return length(p - vec3f(0, TALL + .035, 0)) - .155 - .02 * m.small; }
fn cone(p: vec3f) -> f32 {
  let r = length(p.xz);
  // Paper, a little hollow in the flank.
  let side = (r - WIDE * (1. - p.y / (TALL + .06)) + .14 * sat(p.y / TALL) * (1. - sat(p.y / TALL))) * .90;
  return max(side, -p.y);
}
fn brim(p: vec3f) -> f32 { return length(vec2f(length(p.xz) - WIDE + .005, p.y - .01)) - .036; }
fn hat(p: vec3f) -> f32 { return min(min(cone(p), brim(p)), pompom(p)); }
fn hat_colour(p: vec3f, n: vec3f, px: f32) -> vec3f {
  let key = dot(n, normalize(KEY)); let edge = 1. - sat(n.z);
  let c0 = cone(p); let b = brim(p); let t = pompom(p);
  if (t < min(c0, b)) {
    var c = mix(hex(0xA80848u), hex(0xFF4F9Au), sm(-.75, .45, key)); c = mix(c, hex(0xFF9CC6u), sm(.35, 1., key) * .8);
    c = mix(c, hex(0xB00C5Cu), sm(.35, .75, edge) * .30);
    // Soft wool: small round tufts, and a down that catches the light at the edge.
    let l = sin((p - vec3f(0, TALL + .035, 0)) * 58.);
    c *= 1. + .05 * (l.x * l.y + l.y * l.z + l.z * l.x) * (1. - m.small);
    return mix(c, hex(0xFFA9CFu), sm(.60, 1., edge) * mix(.15, .60, sm(-.6, .6, key)));
  }
  if (b < c0) {
    var c = mix(hex(0xA85A04u), hex(0xE89A0Cu), sm(-.7, -.1, key)); c = mix(c, hex(0xFFCE22u), sm(-.2, .45, key));
    c = mix(c, hex(0xFFF08Au), sm(.60, .95, key) * .85);
    return c;
  }
  // Stripes wind up around it.
  let turn = atan2(p.x, p.z) / TAU; let y = p.y / TALL;
  let s = abs(fract(y * 2.6 + turn) - .5) - .25;
  let k = sat(.5 + s * .30 / px);
  let far = dot(n, vec3f(.86, -.42, .10));
  let deep = mix(hex(0x36109Eu), hex(0x006AA8u), k);
  var c = mix(mix(hex(0x5A28DCu), hex(0x0A9EDCu), k), mix(hex(0x8A4DFFu), hex(0x35D6FFu), k), sm(-.2, .65, key));
  c = mix(c, deep, max(sm(-.15, .75, far) * .92, sm(.70, 1., edge) * .5));
  c = mix(c, deep * .69, sm(.55, 1., far) * .85);
  // Glossed paper: one streak down the flank, in a tint of each stripe.
  c = mix(c, mix(hex(0xC9A8FFu), hex(0xC4F8FFu), k), bump(dot(n, vec3f(.93, .36, .10)) + .37, .11) * .62);
  return mix(c, c * vec3f(.52, .46, .70), max(sm(.10, .0, t), sm(.095, .02, p.y)) * .75);
}
const KEY = vec3f(-.40, .76, .51);
struct Seen { col: vec3f, a: f32, z: f32 }
fn see_hat(q: vec2f, px: f32) -> Seen {
  let o = in_hat(to_local(vec3f(q, 2.2))) - vec3f(0, BRIM, 0); let d = in_hat(to_local(vec3f(0, 0, -1)));
  // Skip what passes it by.
  let mid = o - vec3f(0, .45, 0); let along = -dot(mid, d);
  let miss = mid + d * along;
  if (dot(miss, miss) > .50) { return Seen(vec3f(0), 0., -9.); }
  let steps = 34 + min(i32(m.res), 0);
  var t = along - .75; var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    p = o + d * t; let h = hat(p); near = min(near, h);
    if (h < .0008) { break; }
    t += h;
  }
  let a = sat(1. - (near - .0008) / px);
  if (a <= 0.) { return Seen(vec3f(0), 0., -9.); }
  // Its slope; a loop that is not unrolled compiles faster.
  var g = vec3f(0); let corners = 4 + min(i32(m.res), 0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * hat(p + e * .0015);
  }
  g = normalize(g);
  let n = to_world(SIDE * g.x + AXIS * g.y + FRONT * g.z);
  return Seen(hat_colour(p, n, px), a, 2.2 - t);
}

// ---- The blower: a round paper tube that ends in a coil. It lies in a plane in front of the face.
const HALF = .066;
const DIR = vec3f(.9563, -.1500, .2510);
const FROM = vec3f(.020, -.420, .860);
struct Tube { off: f32, s: f32, n: vec2f }     // to its middle line, along it, slope across
fn tube(p: vec2f, len: f32) -> Tube {
  let b = PITCH / TAU;
  let ro = coil(len);
  var best = Tube(length(p - vec2f(clamp(p.x, 0., len), 0.)), p.x, vec2f(0, sign(p.y)));
  let q = p - vec2f(len, ro); let r = length(q); let out = q / max(r, 1e-4); let end = (ro - INNER) / b;
  let ph = atan2(q.x, -q.y); 
  let turns = i32(end / TAU) + 2;
  for (var i = 0; i < turns; i++) {
    let a = ph + TAU * f32(i);
    if (a > 0. && a < end) {
      let w = r - ro + b * a;
      if (abs(w) < best.off) { best = Tube(abs(w), len + ro * a - .5 * b * a * a, out * sign(w)); }
    }
  }
  let tip = q - INNER * vec2f(sin(end), -cos(end)); let l = length(tip);
  if (l < best.off) { best = Tube(l, WHOLE, tip / max(l, 1e-4)); }
  return best;
}
const WHOLE = 1.40;
const PITCH = .122;
const INNER = .028;
fn coil(len: f32) -> f32 { return sqrt(INNER * INNER + (WHOLE - len) * PITCH / 3.14159); }
// It stops short of the border when the head is turned that way.
fn reach() -> f32 { return mix(.60, 1.36 - 1.05 * max(m.look.x, 0.), min(blown(), 1.)); }
const UP = vec3f(.12815, .98656, .10132);
const OUT = vec3f(-.26283, -.06473, .96268);
// Where the ray meets that plane.
fn in_plane(q: vec2f) -> vec2f {
  let o = to_local(vec3f(q, 0)) - FROM; let v = to_local(vec3f(0, 0, 1));
  let at = o - v * dot(o, OUT) / dot(v, OUT); return vec2f(dot(at, DIR), dot(at, UP));
}
fn see_blower(q: vec2f, px: f32) -> Seen {
  let p = in_plane(q);
  let t = tube(p, reach());
  // The mouthpiece is a short horn.
  let horn = sm(.26, .20, t.s) * step(p.y, .2); let w = mix(HALF + .024 * m.small, .050 + .16 * max(p.x, 0.), horn);
  let d = max(t.off - w, -p.x);
  let a = sat(.5 - d / px);
  if (a <= 0.) { return Seen(vec3f(0), 0., d); }
  let k = min(t.off / w, 1.); let n = to_world(DIR * t.n.x * k + UP * t.n.y * k + OUT * sqrt(1. - k * k));
  let key = dot(n, normalize(KEY)); let edge = 1. - sat(n.z);
  let s = sat(.5 + (abs(fract(t.s / .17 + .15) - .5) - .25) * .17 / px) * (1. - .75 * m.small);
  var c = mix(mix(hex(0xC20A52u), hex(0xFF3D86u), sm(-.6, .5, key)), mix(hex(0xB996BCu), hex(0xFFFAFCu), sm(-.5, .4, key)), s);
  if (horn > .5) { c = mix(hex(0xB86204u), hex(0xFFC824u), sm(-.5, .4, key)); }
  c = mix(c, mix(vec3f(1), hex(0xFFF3A0u), horn), sm(.80, .97, dot(n, normalize(vec3f(-.35, .80, .75)))) * .65);
  c *= mix(1., .62, sm(.55, 1., k));
  return Seen(c, a, d);
}

// ---- Confetti: place, turn, kind. It is drawn in behind the head and bursts out again.
const DYE: array<u32, 5> = array<u32, 5>(0xFF2F7Eu, 0x1FA9F5u, 0x7B3FF2u, 0x1DBE62u, 0xFF7A12u);
const PALE: array<u32, 5> = array<u32, 5>(0xFF7FB2u, 0x7ADCFFu, 0xB694FFu, 0x7FEBA0u, 0xFFC04Au);
fn confetti(at: vec2f, px: f32) -> vec4f {
  // Text gets the first eight only.
  var P = array<vec4f, 13>(
    vec4f(.30, .74, .5, 0.), vec4f(.63, .86, -.5, 1.), vec4f(.86, .62, .9, 2.), vec4f(.90, .22, .3, 0.),
    vec4f(-.88, .42, .7, 1.), vec4f(-.93, .02, -.4, 3.), vec4f(.86, -.62, .6, 2.), vec4f(-.93, -.74, .5, 0.),
    vec4f(.52, .52, -.2, 3.), vec4f(.73, .36, 1.2, 4.), vec4f(.10, .93, 1.0, 2.), vec4f(-.80, .78, -.7, 4.), vec4f(.72, -.86, -.4, 1.));
  let n = 13 - i32(m.small * 5.);
  let f = m.flip; let go = select(1., mix(1., .50, sm(0., .13, f)) + .58 * sm(.10, .30, f) - .08 * sm(.35, .9, f), f < 1.);
  var out = vec4f(0);
  for (var i = 0; i < n; i++) {
    let c = P[i]; let x = f32(i); let kind = i32(c.w);
    var o = (c.xy - vec2f(0, -.1)) * go + vec2f(0, -.1);
    o += vec2f(m.look.x, -m.look.y) * .10 * (.5 + .5 * sin(x * 2.4));
    o += m.warm * .022 * vec2f(sin(m.time * 1.3 + x), cos(m.time * 1.7 + x * 2.));
    o = clamp(o, vec2f(-.935), vec2f(.935));
    let q = turn2(at - o, -c.z - 9. * sm(.1, 1., f) * sign(c.x) * step(f, .9999) - .25 * m.warm * sin(m.time * 1.9 + x));
    // It tumbles: seen thinner while it turns over.
    let flat_ = mix(1., abs(cos(f * 19. + x)), sm(.0, .2, f) * sm(1., .8, f)); let big = 1. + .50 * m.small;
    var d = 0.;
    if (kind == 2) { d = length(vec2f(q.x, q.y / max(flat_, .3))) - .052 * big; d *= max(flat_, .3); }
    else if (kind == 4) { d = abs(q.y - .024 * sin(q.x * 38.)) * .78 - .017 * big; d = smax(d, abs(q.x) - .105, .02); }
    else { d = box2(q, vec2f(.072, .042 * max(flat_, .25)) * big, .013); }
    let a = hex(DYE[kind]); let b = hex(PALE[kind]);
    let w = dot(at - o, vec2f(-.5, .8));
    // Card: a flat fall of light with a thin lit upper edge and a dark lower one.
    let rim = sm(-.013, -.003, d) * (1. - m.small) * clamp(w * 30., -1., 1.);
    let dye = mix(mix(a, a * a, .30), b, sm(-.060, .060, w)) * (1. + .13 * rim) + .08 * max(rim, 0.);
    out = mix(out, vec4f(dye, 1), sat(.5 - d / px));
  }
  return out;
}

fn render(at: vec2f, px: f32) -> vec4f {
  let all = squashed(at); let q0 = (all - MID) / BALL; let ps = px / BALL; var q = q0;
  var out = confetti(at, px);
  let r = length(q); let a = sat((1. - r) / ps + .5); var ground = -9.;
  let h = see_hat(q0, ps); let tube = see_blower(q0, ps);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.))); ground = w.z;
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let c = (vec2f(abs(p.x), p.y) - vec2f(.635, -.17)) / vec2f(.34, .28);
      var s = mix(col, hex(0xFF6A12u), exp(-dot(c, c) * 1.6) * (.72 + .28 * blown()));
      s = face(s, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1);
      col = mix(col, s, sm(0., .12, p.z));
    }
    // The hat and the blower shade the skin.
    let under = in_hat(p + to_local(vec3f(-.04, .09, .03))) - vec3f(0, BRIM, 0);
    let sh = min(cone(under), brim(under));
    col = mix(col, hex(0xC8680Au), sm(.14, -.02, sh) * .64);
    let b = in_plane(q + vec2f(-.012, .060)); let len = reach(); let ro = coil(len);
    let bs = min(seg(b, vec2f(.06, 0), vec2f(len, 0)), length(b - vec2f(len, ro)) - ro) - HALF;
    col = mix(col, hex(0xC45A06u), sm(.085, -.04, bs) * .48);
    out = mix(out, vec4f(col, 1), a);
  }
  out = mix(out, vec4f(h.col, 1), h.a * sat(.5 + (h.z - ground) / .004));
  return mix(out, vec4f(tube.col, 1), tube.a);
}
