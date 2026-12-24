//! name: Panda
//! char: 🐼
//! kind: free
//! zoom: 1.03
//! turn: 0.36
//! poke: squash=1.1 hop=1.5 act=8 flip=1.7

fn pose() -> mat3x3f { return rz(.05 * m.act + .022 * m.warm * sin(m.time * 1.5)); }
// A click: a quick blink, then wide eyes, and full cheeks that chew.
fn blink() -> f32 {
  let idle = m.warm * pow(max(sin(m.time * 1.7 - .9), 0.), 60.);
  return max(idle, sm(.02, .07, m.flip) * sm(.17, .11, m.flip));
}
fn wide() -> f32 { return sm(.12, .20, m.flip) * sm(.62, .44, m.flip); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
var<private> puff: f32;
fn munch() -> f32 { return sm(.20, .32, m.flip) * sm(.98, .84, m.flip) * (.55 + .45 * sin(m.flip * 30.)); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .08, 0), vec3f(.745, .640, .58));
  let cheek = ellipsoid(q - vec3f(.36, -.30, .05), vec3f(.52, .43, .46) + puff * vec3f(.075, .050, .06));
  let muzzle = ellipsoid(q - vec3f(0, -.43 + .015 * puff, .47), vec3f(.275, .205, .22));
  let chin = ellipsoid(q - vec3f(0, -.63 + .02 * puff, .24), vec3f(.26, .155, .26));
  return smin(smin(smin(skull, cheek, .34), chin, .12), muzzle, .09);
}
fn nose(q: vec3f) -> f32 {
  let v = q - vec3f(0, -.325 + .015 * puff, .650);
  return ellipsoid(vec3f(v.x * (1. - 2.8 * v.y), v.yz), vec3f(.122, .080, .065));
}
// Round ears; how high the left and the right one stand is worked out once a sample.
var<private> ears: vec2f;
fn perk() -> vec2f {
  let t = m.time * 2.3; let w = vec2f(pow(max(sin(t), 0.), 6.), pow(max(sin(t + 2.6), 0.), 6.));
  return .030 * m.warm * w * sin(m.time * 19.) + .22 * m.act;
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let k = select(ears.x, ears.y, side > 0.);
  let v = (q - vec3f(.590, .515, -.10)) - vec3f(.40, .80, 0.) * k;
  // Turned a little outwards.
  return vec3f(.94 * v.x + .34 * v.z, v.y, .94 * v.z - .34 * v.x);
}
fn ear(e: vec3f) -> f32 {
  let r = length(e.xy);
  return smax(r - .285, abs(e.z + .05 * sm(.23, .10, r)) - .095 + .03 * sm(.23, .10, r), .13);
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(min(head(q), ear(in_ear(q, sign(p.x)))), nose(q));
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

// ---- What is painted on it.
const EYE = vec2f(.285, .005);
fn patch_(at: vec2f) -> f32 {
  let q = turn2(vec2f(abs(at.x), at.y) - vec2f(.318, -.022), -.50);
  return ellipse(vec2f(q.x * (1. + .55 * q.y), q.y), vec2f(.190, .250) + .008 * m.small);
}

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn white(v: f32) -> vec3f {
  var c = mix(hex(0x81868Fu), hex(0xAEB3BCu), sm(.0, .28, v)); c = mix(c, hex(0xDADDE2u), sm(.20, .52, v));
  c = mix(c, hex(0xF1F3F7u), sm(.44, .74, v)); return mix(c, hex(0xFDFDFCu), sm(.70, .95, v));
}
fn black(v: f32) -> vec3f {
  var c = mix(hex(0x0E0E12u), hex(0x232328u), sm(.0, .35, v)); c = mix(c, hex(0x3A3A42u), sm(.28, .68, v));
  return mix(c, hex(0x5C5E68u), sm(.62, 1.05, v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let edge = 1. - sat(n.z); let dh = head(q); let e = in_ear(q, sign(p.x)); let de = ear(e);
  if (nose(q) < min(dh, de)) {
    var c = mix(hex(0x0C0C0Fu), hex(0x3C3B42u), sm(-.3, .95, n.y));
    c = mix(c, hex(0x6A6A74u), sm(.55, .95, edge) * sm(.0, .6, n.y) * .6);
    return mix(c, hex(0xD9DEE8u), .60 * lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.10, .80, .60)), vec2f(.46, .20), .32));
  }
  var v = .46 * n.z + .30 * n.y + .24 + .10 * p.y;
  // Short hair, seen only close by.
  let on_ear = de < dh; let ray = select(p.xy - vec2f(0, -.30), e.xy, on_ear);
  let hair = (noise(vec2f(atan2(ray.x, ray.y) * 46., length(ray) * 9.)) - .5) * (1. - m.small);
  v += .020 * hair;
  if (on_ear) {
    let r = length(e.xy);
    var c = black(v - .22 + .34 * m.small);
    c = mix(c, mix(hex(0x55565Cu), hex(0x909299u), sm(-.18, .18, e.y)), sm(.215, .165, r) * step(0., nl.z));
    c = mix(c, hex(0x8A8D98u), pow(edge, 3.) * (.30 + .7 * sat(n.y)));
    return mix(c * vec3f(.42, .42, .48), c, ao);
  }
  v += .10 * exp(-dot(p.xy - vec2f(0, .28), p.xy - vec2f(0, .28)) * 5.);
  var c = mix(white(v) * vec3f(.66, .67, .72), white(v), ao);
  if (p.z < 0.) { return c; }
  // The patches, soft at the edge as hair is.
  let pd = patch_(p.xy) + .003 * hair;
  c = mix(c, black(.62 * v - .02 + .35 * sm(-.05, .0, pd)), sm(.012 + px, -.012 - px, pd));
  // The mouth goes down from the nose and a little out.
  let my = -p.y + .015 * puff;
  let l = min(arc(vec2f(q.x, my), vec2f(.072, .468), .072, 1.15, .08, .0115 + .010 * m.small, .005), seg(vec2f(p.x, my), vec2f(0, .39), vec2f(0, .506)) - .0070 - .006 * m.small);
  c = mix(c, hex(0x2C2A32u), sat(.5 - l / px) * .9);
  // Eyes: warm and wet, told from the patch by a thin light rim.
  let shut = blink(); let big = 1. + .20 * wide() + .24 * m.small;
  let side = sign(p.x); let u = turn2(vec2f(q.x, p.y) - EYE, .10);
  let d = ellipse(u, vec2f(.094, .114 * (1. - .90 * shut)) * big);
  let look = vec2f(m.look.x, -m.look.y) * .06 + m.warm * vec2f(.016 * sin(m.time * 1.3), .006 * sin(m.time * 1.9));
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  c = mix(c, hex(0x8D909Cu), .60 * exp(-sq(max(d, 0.) / .010)) * mix(.55, 1., sm(.10, -.12, u.y)));
  var ec = mix(hex(0x0A0708u), hex(0x74441Eu), sm(.06, -.11, i.y) * sm(-.004, -.055, d));
  ec = mix(ec, hex(0x050406u), sm(1.15, .65, length(i / vec2f(.052, .064))));
  let g = p.xy - vec2f(EYE.x * side - .024, EYE.y + .044) - look * .4;
  ec = mix(ec, hex(0xFFFFFFu), sm(1.12, .88, length(g / vec2f(.029, .034))) * (1. - shut));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  puff = munch(); ears = perk();
  // The rays of a pixel share most of their way.
  if (spot.start < 0.) {
    spot.start = 0.; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(m.squash), (spot.at.y + 1.) / m.squash - 1., 1.4));
    for (var i = 0; i < 50; i++) { let h = map(c + d * spot.start) * .85 - r; if (h < .003 || spot.start > 2.6) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.6) {
    for (var i = 0; i < 80; i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .85; }
  }
  if (hit) { let p = o + d * t; c = vec4f(paint(p, px), 1.); }
  return c;
}
