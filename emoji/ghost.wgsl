//! name: Ghost
//! char: 👻
//! kind: march
//! zoom: 1.075
//! turn: 0.50
//! idle: 3.2
//! poke: squash=1.2 hop=1.6 act=9

const STEP = .8;
const DEEP = .86;    // depth against width
fn boo() -> f32 { return m.act; }
fn pose() -> mat3x3f { return rz(-.05 + .04 * m.warm * sin(m.phase * .5)); }
// Floats up and down, and stretches from its hem.
fn inner(p: vec3f) -> vec3f {
  let y = p.y - .045 * m.warm * sin(m.phase * .8);
  return vec3f(p.x, (y + .9) / (1. + .16 * boo()) - .9, p.z / DEEP);
}
fn hem(p: vec3f) -> f32 { return cos(atan2(p.x, p.z) * 6. + .9 * m.warm * sin(m.phase)); }
// A thick sheet: a dome that widens a little downwards, hollow from below.
fn body(p: vec3f) -> f32 {
  let r = length(p.xz); let t = max(.20 - p.y, 0.);
  let w = hem(p) * sm(.25, .55, r);
  let d = length(vec2f(r, max(p.y - .20, 0.))) - .665 - .055 * t * t - .026 * w * sm(.30, 1.0, t);
  // The back is shorter, so that it does not peep out below.
  let cut = smax(d, -.790 + .13 * sm(.1, -.5, p.z) - .085 * w - p.y, .10);
  return smax(cut, min(-d - .13, -.42 - p.y), .08);
}
// Short arms, that fly up.
fn arm(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x), p.yz); let k = clamp(boo() * 1.6, -.25, .8);
  let a = .22 + 1.15 * k; let from_y = -.10 + .10 * k;
  return capsule(q, vec3f(.55, from_y, .06), vec3f(.60 + (.22 + .16 * k) * cos(a), from_y + (.22 + .16 * k) * sin(a), .12), .125 + .01 * m.small);
}
fn map(at: vec3f) -> f32 { let p = inner(at); return smin(body(p), arm(p), .22) * DEEP; }
fn eye(p: vec2f) -> f32 { return ellipse(vec2f(abs(p.x) - .215, p.y - .265), vec2f(.098, .144) * (1. + .18 * boo() + .12 * m.small)); }
fn mouth(p: vec2f) -> f32 { return ellipse(p - vec2f(0, -.105 - .03 * boo()), vec2f(.135, .150) * (1. + 1.1 * boo() + .1 * m.small)); }
fn shade(h: Hit) -> vec3f {
  let p = inner(h.p); let w = sm(-.75, .85, h.key);
  var c = mix(lin(0x6F68B0u), lin(0xBDB9E4u), sm(0., .42, w));
  c = mix(c, lin(0xE9E8F8u), sm(.30, .70, w)); c = mix(c, lin(0xFFFFFFu), sm(.66, .92, w));
  // The sheet hangs into the shade, darker in the valleys of its folds.
  let fall = sm(.10, -.85, p.y);
  c *= mix(vec3f(1), vec3f(.85, .83, .96), fall);
  let bd = body(p); let ad = arm(p);
  c = mix(c, lin(0x8880CCu), exp(-sq((bd - ad) / .09)) * .28);
  c = mix(c, lin(0x857DD0u), sm(.7, -1., hem(p)) * sm(-.10, -.85, p.y) * (.36 - .26 * m.small));
  c = mix(c, vec3f(1), sm(.2, 1., hem(p)) * sm(-.15, -.80, p.y) * sm(.40, .8, w) * .55);
  c = mix(c, lin(0x7A72D0u), pow(h.edge, 2.) * mix(.90, .62 + .30 * m.small, w));
  c *= mix(vec3f(1), vec3f(.95, .94, 1.), m.small);
  // Deep violet inside the sheet.
  let into = sm(-.05, -.10, length(vec2f(length(p.xz), max(p.y - .20, 0.))) - .665) * step(p.y, -.35);
  c = mix(c, mix(lin(0x38306Eu), lin(0x6A62A8u), sm(-.45, -.85, p.y)), into);
  c *= mix(vec3f(.42, .37, .74), vec3f(1), h.ao);
  if (p.z > 0.) {
    let px = 2. * m.zoom / (m.res * m.grid);
    let v = to_local(vec3f(0, 0, 1)); let par = -v.xy / max(v.z, .3);
    let e = eye(p.xy);
    var ec = mix(lin(0x17142Eu), lin(0x4A4380u), sm(.10, .36, .265 - p.y + .1));
    let g = vec2f(abs(p.x) - .215 + .030 * sign(p.x), p.y - .320);
    ec = mix(ec, vec3f(1), sm(1.15, .85, length(g / vec2f(.030, .040))) * .95);
    c = mix(c, ec, sat(.5 - e / px));
    let d = mouth(p.xy); let f = p.xy + par * .06;
    var mc = mix(lin(0x1C0F2Au), lin(0x4A1D4Cu), sm(.0, -.3, p.y));
    let tongue = ellipse(f - vec2f(0, -.245 - .17 * boo()), vec2f(.105, .085) * (1. + .75 * boo()));
    mc = mix(mc, mix(lin(0xDA3468u), lin(0xFF8CB0u), sm(-.26, -.17, f.y)), sat(.5 - tongue / px));
    c = mix(c, mc, sat(.5 - d / px));
  }
  return c;
}
