//! name: Koala
//! char: 🐨
//! kind: free
//! zoom: 1.06
//! turn: 0.36
//! poke: squash=1.1 hop=1.3 act=8 flip=1.9

fn pose() -> mat3x3f { return rz(.05 * m.act + .024 * m.warm * sin(m.time * 1.2)); }
// A click: the lids sink sleepily, then the eyes open wide.
fn blink() -> f32 {
  let idle = m.warm * pow(max(sin(m.time * 1.3 - .9), 0.), 40.);
  return max(idle, sm(.0, .20, m.flip) * sm(.44, .36, m.flip));
}
fn wide() -> f32 { return sm(.38, .48, m.flip) * sm(.98, .80, m.flip); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .125, 0), vec3f(.690, .595, .54));
  let side = vec3f(sqrt(q.x * q.x + .025), q.yz);
  let cheek = ellipsoid(side - vec3f(.275, -.215, .04), vec3f(.500, .465, .46));
  let chin = ellipsoid(q - vec3f(0, -.420 - .05 * wide(), .10), vec3f(.480, .290, .38));
  return smin(smin(skull, cheek, .30), chin, .12);
}
// The large nose: a long smooth shield, narrower at the top, set into the face.
fn nose2(v: vec2f) -> f32 {
  let k = 1. - .24 * v.y - .30 * v.y * v.y;
  let a = abs(vec2f(v.x / k, v.y)) / vec2f(.186, .250);
  let l = sqrt(sqrt(dot(a * a, a * a)) * .5 + dot(a, a) * .5);
  return (l - 1.) * .165;
}
fn nose(q: vec3f) -> f32 {
  let v = q - vec3f(0, -.190, .510 - .10 * (q.y + .190));
  let d = nose2(v.xy);
  return smax(d, abs(v.z) - .115 + .9 * v.x * v.x + .35 * v.y * v.y, .10);
}
// Round fluffy ears; how far the left and the right one turn is worked out once a sample.
var<private> ears: vec2f;
fn wobble() -> vec2f {
  let t = m.time * 6.5; return m.warm * .045 * vec2f(sin(t), sin(t + 1.3)) - .20 * m.act + .05 * wide();
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let k = select(ears.x, ears.y, side > 0.);
  let v = q - vec3f(.50, .27, -.14); let a = k;
  let u = vec2f(cos(a) * v.x - sin(a) * v.y, sin(a) * v.x + cos(a) * v.y) - vec2f(.175, .155);
  return vec3f(.97 * u.x + .243 * v.z, u.y, .97 * v.z - .243 * u.x);
}
// The edge is soft fur: two layers of locks that lean a little, no two of them alike.
fn ear2(e: vec2f) -> f32 {
  let r = length(e); let a = atan2(e.y, e.x) + 2.6 * (r - .34);
  let w = vec2f(a * 3.1 + .22 * sin(a * 4. + 2.), a * 6.7 + .30 * sin(a * 7. + 1.) + .45) + 40.; let u = fract(w);
  let one = vec2f(hash(vec2f(floor(w.x), 3.)), hash(vec2f(floor(w.y), 8.)));
  let lock = pow(max(4. * u * (1. - u), vec2f(1e-4)), vec2f(.8, 1.)) * (vec2f(.032, .016) + vec2f(.012, .020) * one);
  return r - .324 - smax(smax(lock.x, lock.y, .016), .016, .016) * (1. - .5 * m.small);
}
fn ear(e: vec3f) -> f32 {
  let r = length(e.xy); let dish = .08 * sm(.30, .10, r);
  return smax(r - .385, abs(e.z + .5 * dish) - .105 + .5 * dish, .14);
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

const EYE = vec2f(.390, -.070);

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn fur(v: f32) -> vec3f {
  var c = mix(hex(0x453E3Du), hex(0x6B625Fu), sm(.0, .30, v)); c = mix(c, hex(0x908682u), sm(.22, .56, v));
  c = mix(c, hex(0xB1A7A2u), sm(.48, .80, v)); return mix(c, hex(0xD8CFC9u), sm(.74, 1.04, v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let edge = 1. - sat(n.z); let dh = head(q); let e = in_ear(q, sign(p.x)); let on_ear = ear(e) < dh;
  if (nose(q) < min(dh, ear(e))) {
    var c = mix(hex(0x0D0C0Fu), hex(0x37353Bu), sm(-.5, .95, n.y));
    c = mix(c, hex(0x66666Fu), sm(.50, .95, edge) * sm(.0, .6, n.y) * .6);
    c = mix(c, hex(0xA9ADB8u), .62 * lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.06, .62, .78)), vec2f(.20, .22), .50));
    let hole = ellipse(turn2(q.xy - vec2f(.080, -.360), -.45), vec2f(.036, .022));
    return mix(c * mix(.55, 1., ao), hex(0x020203u), sm(.014, -.008, hole));
  }
  var v = .46 * n.z + .30 * n.y + .24 + .10 * p.y;
  // Short hair, seen only close by.
  let ray = select(p.xy - vec2f(0, -.30), e.xy, on_ear);
  let hair = (noise(vec2f(atan2(ray.x, ray.y) * 46., length(ray) * 9.)) - .5) * (1. - m.small);
  v += .034 * hair;
  if (on_ear) {
    let r = length(e.xy) + .05 * hair;
    var c = fur(v + .02 + .07 * hair);
    // Long pale hair grows out of the ear from its inner corner.
    let b = e.xy - vec2f(-.24, -.17); let w = atan2(b.y, b.x);
    let reach = .43 + .035 * sin(w * 21. + 1.5 * sin(w * 7.)) + .020 * sin(w * 37.) * (1. - m.small);
    let strand = .5 + .5 * sin(w * 37. + 9. * length(b) * sin(w * 11.));
    let pale = mix(hex(0xB9A8A4u), hex(0xF4ECE7u), sat(sm(-.26, .16, e.y) - .15 * strand * sm(-.2, .1, e.y) * (1. - m.small)));
    c = mix(c, pale, .92 * sm(.05, -.11, length(b) - reach) * sm(.31, .20, r) * step(0., nl.z));
    return mix(c * vec3f(.50, .47, .50), c, min(ao, sm(-.03, .12, dh)));
  }
  v += .15 * exp(-dot(p.xy - vec2f(0, .36), p.xy - vec2f(0, .36)) * 6.);
  v += .06 * exp(-dot(q.xy - vec2f(.46, -.28), q.xy - vec2f(.46, -.28)) * 14.);
  var c = fur(v);
  if (p.z < -.16) { return mix(c * vec3f(.56, .54, .57), c, ao); }
  // The chin is pale, soft at the edge.
  let m0 = ellipse(q.xy - vec2f(0, -.70), vec2f(.40, .290)) + .012 * hair;
  c = mix(c, mix(hex(0xB0A6A3u), hex(0xF8F3EEu), sm(.0, .66, v)), .88 * sm(.10, -.14, m0));
  c = mix(c * vec3f(.56, .53, .56), c, ao);
  // A small mouth under the nose.
  let o = vec2f(p.x, -p.y); let l = arc(o, vec2f(0, .455), .072, 1.05, 0., .0100 + .008 * m.small, .004);
  let oh = ellipse(p.xy - vec2f(0, -.545), vec2f(.040, .048) * (.05 + wide()));
  c = mix(c, hex(0x4A3A38u), sat(.5 - mix(l, oh, sm(.2, .7, wide())) / px) * .88);
  // Eyes: small, dark and wet.
  let shut = blink(); let big = 1. + .24 * wide() + .24 * m.small;
  let side = sign(p.x); let u = turn2(vec2f(q.x, p.y) - EYE, .06);
  let oval = vec2f(.088, .110) * big;
  // The lid comes down over the eye and leaves a bow.
  let half = smax(ellipse(u, oval), u.y - mix(.15, -.030, sat(shut * 1.4)) + 3. * u.x * u.x, .012);
  let d = mix(half, arc(vec2f(u.x, -u.y), vec2f(0, -.045), .108, 1.0, 0., .018, .006), sm(.55, 1., shut));
  c = mix(c, c * vec3f(.55, .52, .54), .75 * exp(-max(d, 0.) / .020) * sm(.12, -.05, -u.y));
  let look = vec2f(m.look.x, -m.look.y) * .06 + m.warm * vec2f(.012 * sin(m.time * 1.1), .005 * sin(m.time * 1.7));
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x0B0708u), hex(0x6B4026u), sm(.04, -.10, i.y) * sm(-.004, -.046, d));
  ec = mix(ec, hex(0x050405u), sm(1.15, .65, length(i / vec2f(.052, .064))));
  let g = p.xy - vec2f(EYE.x * side - .024, EYE.y + .043) - look * .4;
  ec = mix(ec, hex(0xFFFFFFu), sm(1.12, .88, length(g / vec2f(.028, .034))) * (1. - sm(.1, .5, shut)) * (1. - .3 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  ears = wobble();
  // The rays of a pixel share most of their way.
  if (spot.start < 0.) {
    spot.start = .65; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(m.squash), (spot.at.y + 1.) / m.squash - 1., 1.4));
    for (var i = 0; i < 50; i++) { let h = map(c + d * spot.start) * .85 - r; if (h < .003 || spot.start > 2.15) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.15) {
    for (var i = 0; i < 80; i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.15) { break; } hit = h < .01; t += max(h * .85, .0025); }
  }
  if (hit) {
    let p = o + d * t; c = vec4f(paint(p, px), 1.);
    // The tufts are cut out of the rim of the ear; its back half would leave specks.
    let w = fold(p); let e = in_ear(w, sign(p.x));
    if (ear(e) < min(head(w), nose(w))) { c *= sat(.5 - (ear2(e.xy) + 2. * max(-e.z, 0.)) / (px * 1.4 + .006)); }
  }
  return c;
}
