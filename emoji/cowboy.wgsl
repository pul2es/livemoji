//! name: Cowboy
//! char: 🤠
//! kind: free
//! turn: 0.34
//! zoom: 1.06
//! poke: squash=-1.4 hop=.8 act=6 flip=1.7

// The head is a ball of radius BALL around MID; all that sits on it is measured in its radius.
const BALL = .775;
const MID = vec2f(.0, -.245);
// The throw: how high the hat is, 0 on the head.
fn flown() -> f32 { let t = sat((m.flip - .06) / .62); return 4. * t * (1. - t); }
fn landed() -> f32 { let t = (m.flip - .68) / .32; return select(0., exp(-5. * t) * sin(t * 15.) * (1. - t), t > 0.); }
fn pose() -> mat3x3f { return rz(.04 * m.warm * sin(m.time * 1.5) + .03 * m.act) * rx(-.16 * flown()); }

// ---- Eyes and mouth.
fn joy() -> f32 { return .25 * m.warm + .5 * flown() + .4 * m.act; }
const WIDE = .560;
const HIGH = -.130;
// A sickle between two circles that meet in the corners.
fn mouth(p: vec2f) -> f32 {
  let deep = .520 + .05 * joy(); let sag = .085;
  let r = (WIDE * WIDE + deep * deep) / (2. * deep); let s = (WIDE * WIDE + sag * sag) / (2. * sag);
  let q = vec2f(abs(p.x), p.y); let lo = vec2f(0, HIGH - deep + r); let hi = vec2f(0, HIGH - sag + s);
  let a = q - lo; let b = q - hi; let la = length(a); let lb = length(b);
  let low = la - r; let up = s - lb;
  let pa = lo + a / la * r; let pb = hi + b / lb * s;
  let past = select(pb.x > WIDE, pa.x > WIDE || pa.y > HIGH, low > up); let d = max(low, up);
  return select(d, length(q - vec2f(WIDE, HIGH)), d > 0. && past) - .016;
}
fn feat(p: vec2f) -> f32 {
  let j = joy(); let q = vec2f(abs(p.x), p.y);
  let eye = ellipse(q - vec2f(.290, .215 + .02 * j), vec2f(.114, .228) * (1. + .08 * j));
  return min(eye, mouth(p)) - .012 * m.small;
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let ch = (vec2f(abs(f.x), f.y) - vec2f(.680, -.16)) / vec2f(.28, .24);
  let skin_ = mix(col, hex(0xFF7A10u), exp(-dot(ch, ch) * 1.5) * .62);
  var g = vec2f(0); var d = 0.; var roof = 0.; let looks = 5 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + (par * .020 + up * .036) * f32(i == 4));
    g += o * x; d += x * f32(i == 3); roof -= x * f32(i == 4);
  }
  if (d > .16) { return skin_; }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let e = max(d, 0.); let deep = dot(g, par);
  var c = skin_ + vec3f(.0, .09, .07) * exp(-e * e / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + (d + deep * .020) / px * .7)) * (1. - .30 * m.small);
  if (f.y > .0) {
    // A small warm light in each eye.
    let o = vec2f(abs(f.x), f.y) - vec2f(.290, .225); let sx = select(1., -1., f.x < 0.);
    fl = mix(fl, hex(0xFFE9B8u), sat(.5 - ellipse(vec2f(o.x * sx, o.y) - vec2f(-.030, .085) - vec2f(m.look.x, -m.look.y) * .06, vec2f(.026, .036)) / px) * .85 * (1. - m.small));
    return mix(c, fl, sat(.5 - d / px));
  }
  c = mix(c, fl, sat(.5 - d / px));
  let t = f + par * .022; let inner = d + deep * .022;
  // Throat and tongue.
  var w = mix(hex(0x451005u), hex(0x8A3412u), sm(-.28, -.60, f.y));
  let tongue = ellipse(t - vec2f(0, -.660 - .03 * joy()), vec2f(.300, .190));
  w *= mix(.62, 1., sm(.0, .075, tongue));
  var tc = mix(hex(0xC92B3Cu), hex(0xFF6A70u), sm(-.64, -.49, t.y)); tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .045, .030) * sm(-.62, -.48, t.y) * .7);
  w = mix(w, tc, sat(.5 - tongue / px));
  // Teeth: one band under the upper lip, even in height and in width.
  let sag = .085; let s = (WIDE * WIDE + sag * sag) / (2. * sag);
  let down = length(t - vec2f(0, HIGH - sag + s)) - s;
  let te = max(down - .165 - .03 * m.small, inner + .018);
  w *= mix(1., .55, sm(.055, .0, te));
  var ec = mix(hex(0xB9BCC4u), hex(0xFCFCFBu), sm(-.005, .050, roof));
  ec = mix(ec, hex(0xCDD3DEu), sm(.110, .168, down) * .75);
  ec = mix(ec, hex(0xB4B7C2u), sm(.24, .50, abs(t.x)) * .60);
  let part = abs(fract(asin(clamp(t.x / .72, -1., 1.)) / .152 + .5) - .5);
  ec *= 1. - .12 * sm(.060, .0, part) * (1. - m.small);
  w = mix(w, ec, sat(.5 - te / px));
  return mix(c, w, sat(.5 - (d + .012) / px));
}

// ---- The hat, in its own space: y up from the brim, z to the front.
var<private> H: mat3x3f;
var<private> SEAT: vec3f;
fn to_hat(p: vec3f) -> vec3f { return (p - SEAT) * H; }
fn place_hat() {
  let u = flown(); let t = sm(.06, .68, m.flip); let l = landed();
  H = rz(-m.look.x * .22 * m.warm + .22 * u * sin(t * TAU) + .05 * l) * rx(-.20 + .10 * m.warm * m.look.y + .30 * u) * ry(select(0., TAU * t, m.flip < 1.));
  SEAT = vec3f(0, .660 + .84 * u + .05 * l, -.02);
}
const RIM = vec2f(1.205, 1.08);
// How high the brim runs: rolled up and over at the sides, a little down in front, more behind.
fn sheet(x: f32, z: f32) -> f32 {
  let u = abs(x) / RIM.x; let v = z / RIM.y; let t = sat((u - .05) / .85); let o = max(u - .66, 0.);
  return (.58 - .20 * v * v) * (t * t * (3. - 2. * t) - 2.6 * o * o) - select(.42, .10, z > 0.) * v * v;
}
fn brim(p: vec3f, h: f32) -> f32 {
  let e = abs(p.xz) / RIM; let e2 = e * e; let k = sqrt(sqrt(e2.x * e2.x + e2.y * e2.y + .5 * e2.x * e2.y)); let out = (k - 1.) * 1.0;
  let y = (p.y - h) * .72;
  return length(max(vec2f(out, abs(y) - .006), vec2f(0))) + min(max(out, abs(y) - .006), 0.) - .024;
}
fn crown(p: vec3f, h: f32) -> f32 {
  let y = p.y; let w = vec2f(.585 + .30 * (y - .42) * (y - .42), .740 - .17 * y) + .04 * sm(.16, .0, y);
  let side = (length(p.xz / w) - 1.) * .62;
  let x = sqrt(p.x * p.x + .002);
  // The top has a long valley between two ridges and falls a little to the back.
  let top = (y - (.940 - .210 * exp(-x * x / .034) - .70 * x * x + .05 * p.z)) * .72;
  var d = smax(side, top, .22);
  // Two dents where fingers take it.
  let q = vec3f(x, y, p.z) - vec3f(.420, .700, .600);
  d = smax(d, -(length(q / vec3f(.21, .40, .30)) - 1.) * .22, .22);
  return max(d, (h - y) * .7);
}
fn hat(p: vec3f) -> f32 { let h = sheet(p.x, p.z); return smin(crown(p, h), brim(p, h), .05); }
fn felt(p: vec3f, n: vec3f, nl: vec3f) -> vec3f {
  let key = dot(n, normalize(vec3f(-.30, .84, .45))); let edge = 1. - sat(n.z);
  let h = sheet(p.x, p.z); let c0 = crown(p, h); let b0 = brim(p, h);
  var c = mix(hex(0x3A1D0Eu), hex(0x744322u), sm(-.70, .20, key));
  c = mix(c, hex(0xA36A3Cu), sm(.05, .65, key)); c = mix(c, hex(0xCC9764u), sm(.55, 1., key) * .85);
  // The nap catches light where the felt turns away.
  c = mix(c, hex(0xB88A62u), pow(edge, 3.) * .30 * sm(-.5, .4, n.y));
  // Below the brim it is dark.
  let under = sm(.004, -.024, p.y - h) * step(nl.y, .7);
  c = mix(c, mix(hex(0x47260Fu), hex(0x7A4C2Au), .5 * m.small), under * .75);
  // Ribbon round the foot of the crown.
  let y = p.y - .02;
  if (c0 < b0 + .04) {
    let on = sm(.182, .174, y) * (1. - under);
    var r = mix(hex(0x1C0D08u), hex(0x3E2217u), sm(-.4, .5, key)); r = mix(r, hex(0x6E4630u), sm(.35, .9, key + .3 * n.z) * .6);
    c = mix(c * mix(.62, 1., sm(.176, .235, y)), r, on);
  }
  // Short shade in the corner between crown and brim.
  let corner = max(c0, b0);
  c *= mix(vec3f(.42, .36, .34), vec3f(1), sm(.0, .16, corner));
  // The hollow for the head.
  c = mix(c, mix(hex(0x1C0D06u), hex(0x3A2012u), sm(-.5, .6, p.z)), under * sm(1.03, .97, length(p.xz / vec2f(.62, .77))));
  c *= 1. + .05 * (noise(vec2f(p.x * 52. + p.z * 31., p.y * 52. - p.z * 40.)) - .5) * (1. - m.small);
  return c;
}
struct Seen { col: vec3f, a: f32, z: f32 }
fn see_hat(q: vec2f, px: f32) -> Seen {
  let o = to_hat(to_local(vec3f(q, 3.))); let d = to_local(vec3f(0, 0, -1)) * H;
  let mid = o - vec3f(0, .35, 0); let along = -dot(mid, d); let miss = mid + d * along;
  if (dot(miss, miss) > 1.75) { return Seen(vec3f(0), 0., -9.); }
  let steps = 90 + min(i32(m.res), 0);
  var t = along - 1.33; var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    p = o + d * t; let h = hat(p); near = min(near, h);
    if (h < .0008 || t > along + 1.33) { break; }
    // It must not crawl along the sheet.
    t += max(h, .002 + .0004 * f32(i));
  }
  let a = sat(1. - (near - .0008) / px);
  if (a <= 0.) { return Seen(vec3f(0), 0., -9.); }
  var g = vec3f(0); let corners = 4 + min(i32(m.res), 0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * hat(p + e * .0015);
  }
  g = normalize(g);
  return Seen(felt(p, to_world(H * g), g), a, 3. - t);
}

fn render(at: vec2f, px0: f32) -> vec4f {
  // While the hat flies all of it steps back, so that there is room for it.
  let u = flown(); let far = 1. + .42 * u; let all = squashed(at);
  let q0 = (vec2f(all.x, all.y + 1.02) * far - vec2f(0, 1.02) - MID) / BALL; var q = q0; let px = px0 * far / BALL;
  place_hat();
  let h = see_hat(q0, px); var out = vec4f(0); var ground = -9.;
  let r = length(q); var a = sat((1. - r) / px + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.))); ground = w.z;
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1)); let up = to_local(vec3f(0, 1, 0));
    var col = skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, up.xy, px * 1.1), sm(0., .12, p.z)); }
    // The hat shades the brow.
    let i = to_hat(p); let gap = sheet(i.x, i.z) - i.y; let near = 1. - sm(.0, .30, u);
    col = mix(col, hex(0xC96F0Au), sm(.44, .08, gap) * .74 * near);
    col = mix(col, hex(0x6E3404u), sq(sat(1. - gap / .20)) * .75 * near);
    // What is inside the hat does not show.
    a *= sat(.5 + gap / px);
    if (a <= 0.) { ground = -9.; }
    out = vec4f(col, 1) * a;
  }
  return mix(out, vec4f(h.col, 1), h.a * sat(.5 + (h.z - ground) / .006));
}
