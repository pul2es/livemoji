//! name: Rabbit
//! char: 🐰
//! kind: free
//! zoom: 1.07
//! turn: 0.36
//! poke: squash=-1.1 hop=1.6 act=7 flip=1.9

fn pose() -> mat3x3f { return rz(.05 * m.act + .018 * m.warm * sin(m.time * 1.7)); }
// A click: one ear folds down and springs up again, while the mouth munches fast.
fn drop_() -> f32 { let f = m.flip; let u = sat((f - .52) / .48); return sm(.02, .16, f) * select(1., exp(-5. * u) * cos(17. * u) * (1. - u), f > .52); }
fn munch() -> f32 { return sm(.04, .14, m.flip) * sm(.96, .82, m.flip) * (.5 - .5 * cos(m.flip * 75.4)); }
fn blink() -> f32 { return m.warm * pow(max(sin(m.time * 1.7 - .9), 0.), 60.); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
const LOW = vec3f(0, -.26, 0);
var<private> chew: f32;
var<private> sniff: f32;
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .115, 0) - LOW, vec3f(.560, .510, .47));
  let cheek = ellipsoid(q - vec3f(.270, -.205 - .012 * chew, .03) - LOW, vec3f(.445, .355, .43));
  let pad = ellipsoid(q - vec3f(.115, -.330 + .5 * sniff, .43) - LOW, vec3f(.170, .125, .12));
  let chin = ellipsoid(q - vec3f(0, -.500 - .030 * chew, .27) - LOW, vec3f(.175, .110, .20));
  return smin(smin(smin(skull, cheek, .11), chin, .09), pad, .09);
}
// Ears: x across, y from the root up to the tip, z to the front. Tilt and fold of the
// left and the right one are worked out once a sample.
var<private> tilt: vec4f;
var<private> bent: vec2f;
fn sway(side: f32) -> f32 {
  return .165 + m.warm * .055 * sin(m.time * 2.6 + side * 1.1) + m.warm * .05 * pow(max(sin(m.time * 1.9 + side * .9), 0.), 10.) * sin(m.time * 24.) + .08 * m.act - side * .10 * m.look.x;
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let v = q - vec3f(.285, .10, -.11); let t = select(tilt.xy, tilt.zw, side > 0.); let k = select(bent.x, bent.y, side > 0.);
  var u = vec3f(t.x * v.x - t.y * v.y, t.y * v.x + t.x * v.y, v.z);
  // The upper part folds outwards around a hinge.
  if (k != 0.) {
    let hinge = vec2f(.17, .40); let w = u.xy - hinge; let z = turn2(w, 2.35 * k);
    let far = select(vec2f(-length(w), 0.), z, z.y > 0. || (z.x > 0. && w.x > 0.));
    u = vec3f(hinge + select(far, w, w.y < 0. && w.x < 0.), u.z);
  }
  return vec3f(.955 * u.x + .296 * u.z, u.y, .955 * u.z - .296 * u.x);
}
// A long leaf, widest above its middle.
fn ear2(u: vec2f) -> f32 {
  let y = u.y - .425; let w = .158 * (1. + .20 * y - .30 * y * y);
  return ellipse(vec2f(u.x * .158 / w, y), vec2f(.158, .500));
}
fn ear(e: vec3f) -> f32 {
  let r = ear2(e.xy); let dish = .10 * sm(-.010, -.120, r);
  return smax(r, abs(e.z + .5 * dish) - .075 + .5 * dish, .10);
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(head(q), ear(in_ear(q, sign(p.x))));
}
// The slope at p, then in w how open it lies. One loop for both, not unrolled: it
// compiles in half the time.
fn feel(p: vec3f) -> vec4f {
  var n = vec3f(0); var o = 0.; var k = 1.;
  for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    let j = f32(i - 3); let far = .014 * j * j + .01;
    if (i == 4) { n = normalize(n); }
    let d = map(select(p + n * far, p + e * .0012, i < 4));
    if (i < 4) { n += e * d; } else { o += max(far - d, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 2.6 * o));
}

// ---- What is painted on it. Here y counts from the middle of the head.
const EYE = vec2f(.255, -.035);
// The blaze: narrow on the forehead, wide over the muzzle.
fn blaze(q: vec2f) -> f32 {
  let w = .050 + .036 * sm(.28, -.08, q.y) + .55 * sq(sat((-.02 - q.y) / .34));
  return smax((q.x - w) * mix(1., .5, sm(.02, -.22, q.y)), q.y - .33, .10);
}
fn nose(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y + .255 - sniff);
  return smax(smax(q.y - .040, dot(q - vec2f(.080, .02), vec2f(.76, -.65)), .06), length(q - vec2f(0, .015)) - .105, .03) - .016 * m.small;
}
fn lips(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), -p.y + .5 * sniff);
  return min(arc(q, vec2f(.088, .345), .088, 1.25, .12, .0105 + .010 * m.small, .0045), seg(vec2f(p.x, q.y), vec2f(0, .30), vec2f(0, .375)) - .0062 - .004 * m.small);
}
// Two front teeth, one band with a fine line between them.
fn teeth(q: vec2f) -> f32 { return box2(q - vec2f(0, -.440 + .020 * chew), vec2f(.066, .090), .022); }

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn fur(v: f32) -> vec3f {
  var c = mix(hex(0x635B5Fu), hex(0x8C8286u), sm(.0, .30, v)); c = mix(c, hex(0xB0A6A9u), sm(.22, .56, v));
  c = mix(c, hex(0xD0C8C9u), sm(.48, .80, v)); return mix(c, hex(0xEFE9E8u), sm(.74, 1.04, v));
}
fn white(v: f32) -> vec3f {
  var c = mix(hex(0x8A8487u), hex(0xB5AFB2u), sm(.0, .28, v)); c = mix(c, hex(0xDEDADCu), sm(.20, .52, v));
  c = mix(c, hex(0xF4F1F1u), sm(.44, .74, v)); return mix(c, hex(0xFEFCFAu), sm(.70, .95, v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let e = in_ear(q, sign(p.x)); let r = ear2(e.xy); let dh = head(q); let on_ear = ear(e) < dh;
  let s = vec2f(q.x, p.y - LOW.y); let c0 = vec2f(p.x, s.y);
  var v = .46 * n.z + .30 * n.y + .25 + .10 * s.y;
  // Short hair, seen only close by.
  let ray = c0 - vec2f(0, -.25);
  let hair = (noise(select(vec2f(atan2(ray.x, ray.y) * 46., length(ray) * 9.), e.xy * vec2f(60., 8.), on_ear)) - .5) * (1. - m.small);
  v += .030 * hair;
  if (on_ear) {
    var c = fur(v + .04);
    let inner = mix(hex(0xB87A88u), hex(0xF5CDCFu), sm(.05, .72, e.y - .5 * e.x));
    c = mix(c, inner, sm(-.040, -.070, r + .006 * hair) * step(0., nl.z));
    return mix(c * vec3f(.56, .48, .52), c, min(mix(1., ao, .30), sm(-.05, .12, dh)));
  }
  v += .13 * exp(-dot(c0 - vec2f(0, .28), c0 - vec2f(0, .28)) * 7.);
  var c = fur(v);
  if (p.z < 0.) { return mix(c * vec3f(.62, .58, .62), c, ao); }
  let bd = blaze(s) + .010 * hair;
  c = mix(c, white(v + .02), sm(.012 + px, -.012 - px, bd));
  c = mix(c * vec3f(.66, .60, .64), c, ao);
  // Mouth, teeth, nose.
  let l = lips(c0); let td = teeth(c0);
  let under = max(td, .094 - length(vec2f(s.x - .088, s.y + .345 - .5 * sniff)));
  var tc = mix(hex(0xC9C2BEu), hex(0xF7F5F1u), sm(-.395, -.445, s.y)); tc = mix(tc, hex(0xDAD4CEu), sm(-.49, -.54, s.y));
  tc = mix(tc, hex(0x9A9090u), .85 * sat(.5 - (abs(p.x) - .0045) / px) * (1. - m.small));
  c = mix(c, c * vec3f(.62, .52, .55), .7 * exp(-max(under, 0.) / .014));
  c = mix(c, tc, sat(.5 - under / px));
  c = mix(c, hex(0x6A474Fu), sat(.5 - l / px) * .9);
  let a = nose(c0);
  c = mix(c, c * vec3f(.80, .66, .70), .7 * exp(-max(a, 0.) / .016));
  var nc = mix(hex(0xB04E66u), hex(0xE88A9Cu), sm(-.32, -.225, s.y)); nc = mix(nc, hex(0xFFC6CCu), .7 * sm(1., .2, length((c0 - vec2f(-.01, -.232 + sniff)) / vec2f(.052, .015))));
  c = mix(c, nc, sat(.5 - a / px));
  // Eyes: dark and lively.
  let shut = blink(); let big = 1. + .24 * m.small; let side = sign(p.x); let u = turn2(s - EYE, .10);
  let d = ellipse(u, vec2f(.084, .114 * (1. - .90 * shut)) * big);
  c = mix(c, c * vec3f(.62, .54, .56), .75 * exp(-max(d, 0.) / .020) * sm(.12, -.05, -u.y));
  let look = vec2f(m.look.x, -m.look.y) * .07 + m.warm * vec2f(.014 * sin(m.time * 1.4), .005 * sin(m.time * 2.1));
  let i = c0 - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x0C0808u), hex(0x6E3E2Cu), sm(.05, -.11, i.y) * sm(-.004, -.050, d));
  ec = mix(ec, hex(0x060405u), sm(1.15, .65, length(i / vec2f(.050, .066))));
  let g = c0 - vec2f(EYE.x * side - .024, EYE.y + .046) - look * .4;
  ec = mix(ec, hex(0xFFFFFFu), sm(1.12, .88, length(g / vec2f(.028, .034))) * (1. - shut) * (1. - .3 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

// ---- Whiskers, three a side, thin hairs that bend down to their tips.
fn whiskers(at: vec2f, base: vec4f, px: f32) -> vec4f {
  var c = base;
  for (var i = 0; i < 6 + min(i32(m.res), 0); i++) {
    let side = f32(i % 2) * 2. - 1.; let k = f32(i / 2) - 1.;
    if (m.small > .5 && i > 1) { break; }
    let sw = .04 * m.warm * sin(m.time * 5. + k) + .06 * m.act + 1.6 * sniff;
    let a = R * vec3f(side * (.225 + .015 * k * k), -.575 - .040 * k, .50);
    let b = R * vec3f(side * (.84 - .03 * k * k), -.655 - .125 * k + sw, .38);
    let d = b.xy - a.xy; let u = sat(dot(at - a.xy, d) / dot(d, d));
    let bend = vec2f(-d.y, d.x) * side * .26 * u * (1. - u);
    let w = (mix(.0085, .0010, u) + .010 * m.small) * sm(-.06, .16, u);
    let f = length(at - a.xy - d * u - bend) - w;
    let cover = sat(.5 - f / px) * mix(.95, .6, m.small);
    c = mix(c, vec4f(mix(hex(0x6B5F63u), hex(0x9A9296u), 1. - base.a), 1.), cover);
  }
  return c;
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  let tl = sway(-1.); let tr = sway(1.);
  tilt = vec4f(cos(tl), sin(tl), cos(tr), sin(tr)); bent = vec2f(0., max(drop_(), 0.)); chew = munch();
  sniff = .011 * sin(m.time * 17.) * m.warm * sm(-.2, .5, sin(m.time * 2.3 + .6)) + .008 * sin(m.flip * 75.4) * sm(1., .9, m.flip);
  // The rays of a pixel share most of their way.
  if (spot.start < 0.) {
    spot.start = 0.; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(m.squash), (spot.at.y + 1.) / m.squash - 1., 1.4));
    for (var i = 0; i < 50; i++) { let h = map(c + d * spot.start) * .85 - r; if (h < .003 || spot.start > 2.6) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.6) {
    for (var i = 0; i < 80; i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += max(h * .85, .0025); }
  }
  if (hit) { let p = o + d * t; c = vec4f(paint(p, px), 1.); }
  return whiskers(q, c, px);
}
