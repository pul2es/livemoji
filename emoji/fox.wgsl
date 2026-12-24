//! name: Fox
//! char: 🦊
//! kind: free
//! zoom: 1.13
//! turn: 0.36
//! poke: squash=-.7 hop=.5 act=5 flip=1.7

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// A click: a sly squint, the ears flick, the head tilts and comes back.
fn sly() -> f32 { return hold(.02, .14, .66, .84); }
fn pose() -> mat3x3f { return rz(.13 * hold(.10, .30, .58, .92) + .016 * m.warm * sin(m.time * 1.5)); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
// From a to b, thick at a and thin at b.
fn cone(p: vec3f, a: vec3f, b: vec3f, r0: f32, r1: f32) -> f32 {
  let d = b - a; let t = dot(p - a, d) / dot(d, d);
  // No kink where the thick end begins.
  let u = min(.5 * (t + sqrt(t * t + .03)), 1.); return length(p - a - d * u) - mix(r0, r1, u);
}
fn muzzle(q: vec3f) -> f32 { return cone(q, vec3f(0, -.36, .30), vec3f(0, -.565, .74), .330, .168); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .06, 0), vec3f(.625, .60, .55));
  let bend = vec3f(q.x, q.y + .14 * sq(max(q.x - .35, 0.)) * 2., q.z);
  let cheek = cone(bend, vec3f(.0, -.140, .06), vec3f(.950, -.337, -.06), .580, -.012);
  let jowl = cone(bend, vec3f(.0, -.300, .06), vec3f(.840, -.553, .0), .400, -.012);
  return smin(smin(smin(skull, cheek, .24), jowl, .06), muzzle(q), .24);
}
fn nose(q: vec3f) -> f32 {
  let v = q - vec3f(0, -.475, .865);
  return ellipsoid(vec3f(v.x * (1. - 3.8 * v.y), v.yz), vec3f(.132, .088, .078) + .022 * m.small);
}
// Ears: x across, y up to the tip, z to the front. Their tilt is worked out once a
// sample: cosine and sine for the left and the right one.
var<private> tilt: vec4f;
fn prick(side: f32) -> vec2f {
  let turn = m.warm * (.05 * sin(m.time * 1.9 + side * 1.2) - side * .22 * m.look.x);
  let flick = .11 * hold(.12, .20, .60, .80) * sin(m.flip * 46. + side);
  let a = .41 + turn + flick + .05 * sly();
  return vec2f(cos(a), sin(a));
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let v = q - vec3f(.405, .40, -.04); let t = select(tilt.xy, tilt.zw, side > 0.);
  let u = vec2f(t.x * v.x - t.y * v.y, t.y * v.x + t.x * v.y);
  return vec3f(.98 * u.x + .199 * v.z, u.y, .98 * v.z - .199 * u.x);
}
// Two long arcs that meet in the tip.
fn ear2(u: vec2f) -> f32 {
  let v = vec2f(sqrt(u.x * u.x + .0010 * sm(.62, .40, u.y)), u.y + .33);
  return length(v - vec2f(-1.50, 0)) - 1.805;
}
fn ear(e: vec3f) -> f32 {
  let s = ear2(e.xy); let dish = .115 * sm(.025, .140, -s);
  return smax(max(s, -.26 - e.y), abs(e.z + .5 * dish + .02) - .075 + .5 * dish, .06);
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(smin(head(q), ear(in_ear(q, sign(p.x))), .12), nose(q));
}
// The slope at p, then in w how open it lies. One loop for both, not unrolled.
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
const EYE = vec2f(.300, -.035);
// Below 0 where the coat is cream: under a line from the tip of the cheek, below the
// eye, to the side of the nose.
fn cream(q: vec2f) -> f32 {
  let x = q.x; let line = mix(-.475 + .235 * sm(.05, .36, x), -.330, sm(.55, .98, x));
  return (q.y - line) * .8;
}
// The eye, and in y how high its lid is.
fn in_eye(at: vec2f) -> vec2f { return turn2(vec2f(abs(at.x), at.y) - EYE, -.30); }
fn eye(e: vec2f) -> f32 {
  let k = sly(); let big = .022 * m.small;
  let v = vec2f(e.x, e.y + .9 * k * e.x * e.x + .02 * k);
  let h = mix(.047, .115, k);
  return smax(length(v - vec2f(0, h)), length(v + vec2f(0, h)), .022) - mix(.150, .150, k) - big;
}

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn rust(v: f32) -> vec3f {
  var c = mix(hex(0x7E2602u), hex(0xBC4804u), sm(.0, .30, v)); c = mix(c, hex(0xE56A0Au), sm(.20, .55, v));
  c = mix(c, hex(0xF98B22u), sm(.46, .80, v)); return mix(c, hex(0xFFB256u), sm(.74, 1.02, v));
}
fn milk(v: f32) -> vec3f {
  var c = mix(hex(0x8A6448u), hex(0xBF9C7Cu), sm(.0, .30, v)); c = mix(c, hex(0xE4D0B6u), sm(.20, .55, v));
  c = mix(c, hex(0xF6EBDAu), sm(.46, .78, v)); return mix(c, hex(0xFDF8EFu), sm(.74, 1., v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let e = in_ear(q, sign(p.x)); let s = ear2(e.xy); let dh = head(q); let on_ear = ear(e) < dh;
  if (nose(q) < dh) {
    var c = mix(hex(0x0D0A0Bu), hex(0x3B3536u), sm(-.3, .95, n.y));
    c = mix(c, hex(0xCFCBCBu), .62 * lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.10, .80, .60)), vec2f(.42, .16), .32));
    return mix(c, hex(0x030202u), sm(.010, -.006, ellipse(vec2f(q.x - .050, p.y + .500), vec2f(.022, .014))) * (1. - m.small));
  }
  var v = .50 * n.z + .34 * n.y + .12 + .12 * p.y;
  v += .20 * exp(-dot(p.xy - vec2f(0, .28), p.xy - vec2f(0, .28)) * 6.);
  // Short hair, seen only close by.
  let ray = p.xy - vec2f(0, -.36); var hair = noise(vec2f(atan2(ray.x, ray.y) * 80., length(ray) * 8.)) - .5;
  if (on_ear) { hair = noise(vec2f(e.x * 60., e.y * 8.)) - .5; }
  v += .024 * hair * (1. - m.small);
  // Lighter down the bridge of the nose, deeper towards the cheeks.
  if (!on_ear) { v += .09 * bump(p.x, .20) * sm(-.52, -.30, p.y) * sm(.35, .0, p.y) - .12 * sm(.35, .80, q.x) * sm(.25, -.2, p.y); }
  var c = rust(v);
  if (on_ear) {
    let dark = mix(hex(0x1C1311u), hex(0x54403Au), sm(.1, .9, v)) + .07 * m.small;
    if (nl.z > 0. && e.z > -.12) {
      let deep = mix(mix(hex(0xA8683Eu), hex(0xF3D9BAu), sm(-.10, .34, e.y)), hex(0xF8E9D4u), .5 * sm(-.05, .15, e.x));
      c = mix(c, deep, sm(.040, .080, -s));
    }
    c = mix(c, dark, sm(.325, .365, e.y + .9 * (.05 - min(-s, .10)) + .015 * hair));
    return mix(c * vec3f(.62, .42, .30), c, ao);
  }
  let cr = cream(q.xy) + .004 * hair;
  if (p.z > -.3) { c = mix(c, milk(v + .20 + .10 * sm(.35, .80, q.x)), sm(.012, -.012, cr)); }
  c = mix(c * vec3f(.68, .47, .36), c, ao);
  if (p.z < 0.) { return c; }
  // Mouth.
  let k = sly(); let up = .030 * k * sm(-.1, .15, p.x);
  let l = min(arc(vec2f(q.x, -p.y + up), vec2f(.076, .567), .078, 1.02, .16, .0100 + .008 * m.small, .003), seg(p.xy, vec2f(0, -.52), vec2f(0, -.622)) - .0070 - .004 * m.small);
  c = mix(c, hex(0x3E241Au), sat(.5 - l / px) * .9 * sm(.0, .35, nl.z));
  // Eyes.
  let i0 = in_eye(p.xy); let d = eye(i0); let side = sign(p.x);
  c = mix(c, rust(v - .40), .60 * exp(-max(d, 0.) / .020));
  let look = vec2f(m.look.x, -m.look.y) * .075;
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x120A07u), hex(0x7A3F12u), sm(.05, -.10, i.y) * sm(-.004, -.030, d));
  ec = mix(ec, hex(0x080505u), sm(1.10, .80, length(i / vec2f(.050, .070))));
  let g = p.xy - vec2f(EYE.x * side - .030, EYE.y + .036 - .030 * k) - look * .4;
  ec = mix(ec, hex(0xFFFDF8u), sm(1.12, .86, length(g / vec2f(.024, .029 - .012 * k))) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  tilt = vec4f(prick(-1.), prick(1.));
  // The rays of a pixel share most of their way.
  if (spot.start < 0.) {
    spot.start = 0.; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(m.squash), (spot.at.y + 1.) / m.squash - 1., 1.4));
    for (var i = 0; i < 50; i++) { let h = map(c + d * spot.start) * .8 - r; if (h < .003 || spot.start > 2.6) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.6) {
    for (var i = 0; i < 80; i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .8; }
  }
  if (hit) { let p = o + d * t; c = vec4f(paint(p, px), 1.); }
  return c;
}
