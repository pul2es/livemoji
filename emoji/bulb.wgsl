//! name: Light bulb
//! char: 💡
//! kind: free
//! zoom: 1.06
//! turn: 0.42
//! poke: squash=-1.2 hop=2.5 flip=1.5

fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.1)); }

// How strongly it shines: soft at rest, more under the hand; a click flickers, then blazes.
fn power() -> f32 {
  let rest = .50 + m.warm * (.28 + .04 * sin(m.time * 5.));
  let f = m.flip; let start = sm(.0, .04, f) * sm(.36, .30, f);
  let flicker = .5 - .5 * cos(f * TAU * 11.);
  return mix(mix(rest, flicker * .8, start), 1.25, sm(.30, .40, f) * sm(1., .62, f));
}

// Everything is turned on a lathe: x is the distance from the axis.
const MID = .285;
fn glass(c: vec2f) -> f32 {
  let ball = length(c - vec2f(0, MID)) - .675;
  let neck = length(vec2f(c.x, max(abs(c.y + .36) - .20, 0.))) - .262;
  return smax(smin(ball, neck, .34), -(c.y + .52), .02);
}
fn screw(p: vec3f, c: vec2f) -> f32 {
  // Collar, threads that really climb, a dark cone and the contact.
  var d = length(max(vec2f(c.x - .300, abs(c.y + .485) - .012), vec2f(0))) - .022;
  let a = atan2(p.z, p.x) / TAU; let t = (c.y / .098 + a) * TAU;
  let body = smax(c.x - .278 - .026 * sin(t) * sm(-.83, -.79, c.y) * sm(-.51, -.55, c.y), abs(c.y + .66) - .165, .05);
  d = min(d, body * .8);
  d = min(d, smax(c.x - .235 - .95 * (c.y + .84), abs(c.y + .86) - .075, .03) * .7);
  return min(d, length(vec2f(c.x, max(abs(c.y + .925) - .01, 0.)) * vec2f(.45, 1.)) - .055);
}
fn whole(p: vec3f) -> f32 { let c = vec2f(length(p.xz), p.y); return min(glass(c), screw(p, c)); }
fn normal(p: vec3f) -> vec3f {
  let e = vec2f(1, -1) * .0008;
  return normalize(e.xyy * whole(p + e.xyy) + e.yyx * whole(p + e.yyx) + e.yxy * whole(p + e.yxy) + e.xxx * whole(p + e.xxx));
}

// The hot wire between two supports, in the plane through the axis.
fn wire(p: vec2f) -> f32 {
  let x = clamp(p.x, -.205, .205); let y = p.y - .280 - .050 * cos(x * 7.6);
  if (m.small > .5) { return length(vec2f(p.x - x, y)); }
  // A wave folded at every crest; four short pieces draw one half of it.
  let h = .05125; let u = abs(fract(x / (2. * h)) - .5) * 2. * h;
  var d = 1e3; var from_ = vec2f(0, .046);
  for (var i = 1; i <= 4; i++) {
    let k = f32(i) / 4.; let to = vec2f(h * k, .046 * cos(k * TAU * .5));
    d = min(d, seg(vec2f(u, y), from_, to)); from_ = to;
  }
  return length(vec2f(p.x - x, d));
}
fn lit(q: vec2f, n: vec3f, p: vec3f, px: f32) -> vec3f {
  let w = power(); let e = 1. - sat(n.z);
  // The light fills the glass: palest around the wire, honey towards the wall, and
  // the wall itself gathers amber where it turns away, deepest at the foot.
  let on = sat(w * 1.9); let low = sm(.55, -.75, p.y);
  var c = mix(hex(0xC9A968u), mix(hex(0xFFD83Au), hex(0xFFCB2Cu), low), on);
  let g = length((p.xy - vec2f(0, MID)) * vec2f(1., .86));
  c = mix(c, mix(hex(0xDCCB9Cu), hex(0xFFEE84u), on), sm(.66, .28, g));
  c = mix(c, mix(hex(0xEBDCB0u), hex(0xFFFDE6u), on), sm(.56, .04, g));
  c = mix(c, hex(0xFFFFF4u), sat(w - .5) * sm(.74, .10, g) * 1.1);
  c = mix(c, mix(hex(0x9A7838u), hex(0xFBAA0Eu), on), sm(.40, .90, e) * .72);
  c = mix(c, mix(hex(0x6E5020u), hex(0xDD7E04u), on), sm(.80, 1., e) * mix(.45, .85, low));
  // Inside: stem, supports, wire. The glass draws them a little larger.
  let k = q * .94;
  let stem = smax(abs(k.x) - .050 - .10 * sq(sat((-.10 - k.y) * 2.4)), k.y + .06, .05);
  c = mix(c, mix(c, hex(0xFFFFFFu), .45), sat(.5 - stem / px));
  c = mix(c, c * vec3f(.90, .78, .55), sat(.5 - (abs(stem) - .006) / px));
  let a = vec2f(abs(k.x), k.y);
  let post = min(seg(a, vec2f(.035, -.12), vec2f(.205, .235)), seg(a, vec2f(.205, .235), vec2f(.205, .245))) - .010;
  c = mix(c, hex(0x9A5E14u), sat(.5 - post / px) * .85 * (1. - m.small));
  let d = wire(k); let warmth = length(vec2f(max(abs(k.x) - .19, 0.), k.y - MID - .03));
  c = mix(c, mix(hex(0xD07A20u), hex(0xFFA41Cu), sat(w * 2.)), exp(-sq(warmth / .10)) * (.52 - .05 * m.small));
  c = mix(c, mix(mix(hex(0x7A3A10u), hex(0xFF8A1Cu), sat(w * 4.)), hex(0xFFFFFFu), sm(.22, .5, w)), sat(.5 - (d - .015 - .012 * m.small) / px));
  c = mix(c, hex(0xFFFFFFu), sat(w - .55) * exp(-sq(warmth / .20)) * .9);
  // Outside: light runs round inside the wall, and one window follows the glass,
  // crisp above, melting below.
  let r = reflect(vec3f(0, 0, -1), n);
  c = mix(c, hex(0xFFF2A8u), sm(.62, .78, e) * sm(.94, .82, e) * (.12 + .70 * sm(-.2, .8, n.x * .8 - n.y * .6) + .30 * sm(.5, 1., n.y * .75 - n.x * .66)));
  let up = normalize(vec2f(-.60, .80)); let v = p.xy - vec2f(0, MID); let rise = dot(v, up); let across = dot(v, vec2f(up.y, -up.x));
  let k2 = length(v); let win = sm(.588, .574, k2) * sm(.33, .54, k2) * sm(.42, .10, abs(across)) * sm(.1, .3, rise);
  c = mix(c, hex(0xFFFFF6u), win * .92);
  c = mix(c, hex(0xFFFBDCu), lamp(r, normalize(vec3f(.80, -.35, .10)), vec2f(.10, .35), .13) * .48 * sm(-.25, -.05, p.y));
  // The collar shades the foot of the glass.
  c *= mix(vec3f(1), vec3f(.86, .66, .42), exp(-max(p.y + .455, 0.) / .035) * .8);
  return c;
}
fn metal(p: vec3f, n: vec3f) -> vec3f {
  let r = reflect(vec3f(0, 0, -1), n);
  if (p.y < -.838) {
    var c = mix(hex(0x151417u), hex(0x6C6B70u), sm(-.1, .95, dot(n, normalize(vec3f(-.5, .5, .7)))));
    if (p.y < -.932) { c = mix(hex(0x55565Cu), hex(0xC9CBD2u), sm(-.6, .8, dot(n, normalize(vec3f(-.5, .3, .8))))); }
    return c;
  }
  // Rolled steel, warm from the light above it: one light, one dark band, a weak return.
  var c = mix(hex(0x716F70u), hex(0xCBCAC9u), sm(-.7, .8, dot(n, normalize(vec3f(-.45, .75, .5)))));
  c = mix(c, hex(0xFDFBF6u), lamp(r, normalize(vec3f(-.70, .25, .65)), vec2f(.22, .9), .30) * .88);
  c = mix(c, hex(0x4C4A4Eu), lamp(r, normalize(vec3f(.45, .0, .9)), vec2f(.16, 1.2), .40) * .62);
  c = mix(c, hex(0xDEDFE2u), lamp(r, normalize(vec3f(.95, .1, .10)), vec2f(.18, .9), .30) * .60);
  c *= 1. - .30 * pow(1. - sat(n.z), 4.);
  // Shadow in the grooves, a glint along the crests.
  let deep = length(p.xz);
  if (p.y < -.525) { c *= mix(vec3f(.52, .49, .49), vec3f(1), sm(.248, .288, deep)); c = mix(c, hex(0xFFFCF4u), sm(.292, .305, deep) * sm(.35, -.45, n.x) * .40); }
  c *= mix(1., .86, sm(-.62, -.82, p.y)) * mix(1., .55, exp(-max(-.507 - p.y, 0.) / .025) * step(p.y, -.500));
  c *= 1. + .05 * (noise(vec2f(p.y * 260., atan2(p.z, p.x) * 3.)) - .5) * (1. - m.small);
  return mix(c, hex(0xFFC040u), sm(-.66, -.46, p.y) * .34 * sat(power()));
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q = squashed(at);
  let o = to_local(vec3f(q, 1.5)); let d = to_local(vec3f(0, 0, -1));
  // Light in the air, only when it blazes.
  let far = sat(1. - (length(q - vec2f(0, .165)) - .65) / .23);
  let halo = sat(power() - .55) * .75 * sq(far);
  let air = vec4f(hex(0xFFD840u), 1.) * halo;
  if (abs(q.x) > .80) { return air; }
  var t = 0.; var near = false;
  for (var i = 0; i < 64; i++) {
    let h = whole(o + d * t);
    if (h < .0006) { near = true; break; }
    t += h * .92;
    if (t > 2.6) { break; }
  }
  if (!near) { return air; }
  let p = o + d * t; let n = to_world(normal(p)); let c = vec2f(length(p.xz), p.y);
  if (screw(p, c) < glass(c)) { return vec4f(metal(p, n), 1); }
  let inner = o - d * (o.z / d.z);
  return vec4f(lit(inner.xy, n, to_world(p), px), 1);
}
