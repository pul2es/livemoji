//! name: Dolphin
//! char: 🐬
//! kind: free
//! zoom: 1.02
//! turn: 0.34
//! poke: flip=2.1

// It leaps to the left. Its body is built straight and laid over a circle: s runs from
// the beak (below 0) to the tail, n up its back, z towards the viewer.
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// The leap: nose up, over the top, a short dive, and back.
fn lean() -> f32 { let f = m.flip; return -.30 * sm(.0, .16, f) + .86 * sm(.18, .56, f) - .56 * sm(.62, 1., f); }
fn pose() -> mat3x3f { return rz(lean()) * rz(.035 * m.warm * sin(m.time * 1.7)) * rx(.10) * ry(.30) * rz(-.44); }

var<private> bend: f32;      // radius of the circle
var<private> place: vec4f;   // shift, size
var<private> shoulder: mat2x2f;   // how the flippers lie, and where
var<private> reach: vec2f;
fn ready() {
  let f = m.flip;
  bend = .54 - .12 * hold(.10, .30, .42, .72) + .10 * hold(.0, .06, .08, .20);
  let big = bend * WIDER; let a = (-.420 - FROM) / big;
  shoulder = mat2x2f(cos(a), -sin(a), sin(a), cos(a)); reach = (TOP - vec2f(0, big)) * shoulder + vec2f(0, big - .075);
  place = vec4f(-.080, -.050 + .16 * hold(.04, .26, .32, .56) - .13 * hold(.44, .66, .70, .96), 0., 1.14 - .27 * hold(.0, .14, .72, 1.));
}
const TOP = vec2f(.0, .56);  // where both circles meet
const FROM = -.13;             // and how far along the body that is
const WIDER = 2.17;            // the circle of the front half against that of the tail
const STRAIGHT = .80;          // from here on the tail runs straight, so both flukes are alike
const SMALLEST = .36;

struct Body { at: vec3f, k: f32 }
fn lay(p: vec3f) -> Body {
  // The front half is bent less than the tail.
  let big = select(bend, bend * WIDER, p.x < TOP.x);
  let v = p.xy - TOP + vec2f(0, big); let r = length(v);
  let over = turn2(p.xy - TOP + vec2f(0, bend), (STRAIGHT - FROM) / bend); let tail = p.x > -.22 && over.x > 0.;
  let s = select(atan2(v.x, v.y) * big + FROM, STRAIGHT + over.x, tail);
  // It swims with its whole body, the tail most.
  let far = sm(-.9, 1.1, s);
  let n = select(r - big, over.y - bend, tail) - (.012 + .085 * far * far) * m.warm * sin(s * 2.6 - m.time * 5.);
  // Towards the tail it rolls a little, so that the flukes are seen from above.
  let a = -1.02 * sm(.10, .95, s);
  return Body(vec3f(s, turn2(vec2f(n, p.z), -a)), select(clamp(r / big, SMALLEST, 1.), select(.8, 1., p.x > .0 || p.y < -.1), tail));
}

// What `map` found last: body, fins; and where on the body.
var<private> part: vec2f;
var<private> here: vec3f;
var<private> squeeze: f32;
// A blade between two lines, thin at its edges and smooth over its back.
fn blade(lead: f32, trail: f32, off: f32, thick: f32) -> f32 {
  let a = max(-lead, 0.); let b = max(-trail, 0.); let w = a * b / (a + b + .001);
  return smax(max(lead, trail), abs(off) - thick * (.10 + .90 * w / (w + .022)), .012);
}
fn map(p: vec3f) -> f32 {
  let b = lay(p); let q = b.at; here = q; let z = abs(q.z);
  // Trunk: an egg in front, behind it one even fall to the stalk. Melon, beak.
  let h = clamp((q.x + .12) / .96, 0., 1.); let o = 1. - h * h;
  let round = length(vec3f(max(q.x - .90, 0.), q.y + .010 * o, q.z * mix(1.104, 1., h))) - .062 * sm(1.00, .76, q.x) - .208 * o * sqrt(o);
  var d = select(round * (1. - .10 * sm(.0, .4, h)), ellipsoid(q - vec3f(-.120, -.010, 0), vec3f(.860, .270, .2446)), q.x < -.12);
  d = smin(d, ellipsoid(q - vec3f(-.700, .010, 0), vec3f(.215, .185, .180)), .12);
  let j = clamp((q.x + 1.13) / .36, 0., 1.);
  d = smin(d, length(vec3f(q.x + 1.13 - .36 * j, q.y + .070 - .014 * j, q.z * .80)) - mix(.048, .088, j), .050);
  // Flukes: they grow out of the stalk in one wide sweep.
  let g = q.x - .92;
  d = smin(d, blade((-.10 - .16 * exp(-z / .045) + .10 * z + 1.5 * z * z - g) * .74, (g - .095 + .10 * z - .68 * z * z + .075 * exp(-sqrt(z * z + .0002) / .042)) * .85, q.y, .030), .10);
  // Dorsal fin.
  let u = q.y - .20; let w = q.x + .06;
  var f = blade((-.19 - .15 * exp(-max(u, 0.) / .05) + .45 * u + 2.1 * u * u - w) * .80, (w - .165 + .42 * u - 1.75 * u * u) * .90, q.z, .034);
  f = max(f, -.05 - u);
  // Flippers: down, out and back.
  let v = vec3f(p.xy * shoulder - reach, z - .120); let t = vec2f(.50 * v.x - .866 * v.y, .866 * v.x + .50 * v.y);
  let paddle = blade(max(-.092 + .08 * t.x + .80 * t.x * t.x - t.y, -.20 - t.x) * .85, (t.y - .092 + .26 * t.x - .62 * t.x * t.x) * .90, v.z - .52 * t.x, .036);
  part = vec2f(d, min(f, paddle));
  squeeze = b.k; return smin(smin(d, f, .045), paddle, .014) - .014 * m.small;
}

fn slate(v: f32) -> vec3f {
  var c = mix(hex(0x0E1E33u), hex(0x1E4166u), sm(.0, .30, v)); c = mix(c, hex(0x336A96u), sm(.22, .55, v));
  c = mix(c, hex(0x619DC6u), sm(.48, .82, v)); return mix(c, hex(0xB4DCF2u), sm(.78, 1.08, v));
}
fn pale(v: f32) -> vec3f {
  var c = mix(hex(0x5E7086u), hex(0x94A5B6u), sm(.0, .30, v)); c = mix(c, hex(0xC9D4DDu), sm(.22, .58, v));
  return mix(c, hex(0xF5F7F8u), sm(.52, .95, v));
}
fn paint(nl: vec3f, ao: f32, px: f32) -> vec3f {
  let n = to_world(nl); let q = here; let edge = 1. - sat(n.z); let fine = 1. - m.small;
  let v = .52 * n.y + .30 * n.z - .16 * n.x + .20;
  // Wet satin: one long soft window along the back.
  let shine = lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.28, .84, .46)), vec2f(.26, .02), .42) * sm(-1.14, -.98, q.x);
  var c = slate(v); c = mix(c, hex(0xD6ECF8u), .62 * shine);
  c = mix(c, hex(0x0E1E33u), .55 * pow(edge, 3.) * sm(.8, -.2, n.y));
  c = mix(c * vec3f(.42, .50, .62), c, ao);
  let on_fin = sm(-.010, .014, part.x - part.y);
  if (on_fin < 1.) {
    let fin = c; c = slate(v); c = mix(c, hex(0xD6ECF8u), .62 * shine); c = mix(c, hex(0x0E1E33u), .55 * pow(edge, 3.) * sm(.8, -.2, n.y));
    // The pale side: from the lower jaw under the eye to the belly, narrow at the tail.
    let line = -.075 - .055 * bump(q.x + .58, .16) + .030 * sm(-.4, -.1, q.x) - .045 * sm(-.05, .45, q.x);
    // Behind, it runs out to a point under the stalk.
    let below = mix(q.y - line, max(abs(q.z) - .46 * (.78 - q.x), q.y + .03), sm(.22, .55, q.x));
    var b = pale(v + .38); b = mix(b, hex(0x66788Eu), .60 * pow(edge, 2.6));
    c = mix(c, b, sm(.019, -.019, below));
    // The smile.
    let x = q.x + 1.17; let y = -.078 - .05 * x + 1.5 * sq(max(x - .25, 0.));
    let l = max(abs(q.y - y) - (.0095 + .005 * m.small) * sm(.50, .34, x) - .0015, x - .44);
    c = mix(c, hex(0x14263Cu), sat(.5 - l / px) * .92);
    c = mix(c * vec3f(.42, .50, .62), c, ao);
    // The eye.
    let e = q.xy - vec2f(-.655, -.030); let d = ellipse(e, vec2f(.041, .040) + .026 * m.small);
    c = mix(c, hex(0x0E1E33u), .7 * exp(-max(d, 0.) / .018));
    var ec = mix(hex(0x07080Cu), hex(0x33404Eu), sm(.0, -.032, e.y) * sm(.0, -.016, d));
    ec = mix(ec, vec3f(1), sm(1.15, .80, length((e - vec2f(-.010, .016)) / vec2f(.013, .013))));
    return mix(mix(c, ec, sat(.5 - d / px)), fin, on_fin);
  }
  return c;
}

fn dolphin(at: vec2f, px: f32) -> vec4f {
  ready();
  let o = to_local(vec3f((at - place.xy) / place.w, 1.6)); let c = to_local(vec3f((spot.at - place.xy) / place.w, 1.6)); let d = to_local(vec3f(0, 0, -1));
  // One loop, for a single call of `map` compiles faster: first a beam as wide as the
  // pixel (stage 0), its samples start where that ends (1); then the slope from four
  // looks, how open the point lies from four more, and the point itself (2).
  // It lies between two planes, .44 to either side of its middle.
  let near = (.44 - c.z) / d.z; let past = (-.44 - c.z) / d.z;
  var t = max(spot.start, near); var stage = select(1, 0, spot.start < 0.); var j = 0;
  var p = vec3f(0); var n = vec3f(0); var shut = 0.; var k = 1.;
  for (var i = 0; i < 130 + min(i32(m.res), 0); i++) {
    if (stage < 2 && t > past) { if (stage == 0) { spot.start = 9.; } return vec4f(0); }
    let e = vec3f(vec3i(((j + 3) >> 1u) & 1, (j >> 1u) & 1, j & 1)) * 2. - 1.; let far = .014 * f32((j - 3) * (j - 3)) + .01;
    var look = select(o, c, stage == 0) + d * t;
    if (stage == 2) { look = p + select(select(n * far, vec3f(0), j == 8), e * .0015, j < 4); }
    let h = map(look);
    if (stage == 0) { let g = h * squeeze * .95 - spot.r * 1.2; if (g < .003) { stage = 1; spot.start = t; } else { t += g; } }
    else if (stage == 1) { if (h < clamp(px * .15, .0006, .002)) { stage = 2; p = look; } else { t += h * squeeze * .95; } }
    else {
      if (j < 4) { n += e * h; if (j == 3) { n = normalize(n); } }
      else if (j < 8) { shut += max(far - h, 0.) * k; k *= .62; } else { break; }
      j++;
    }
  }
  if (j < 8) { return vec4f(0); }
  return vec4f(clamp(paint(n, sat(1. - 2.2 * shut), px / place.w), vec3f(0), vec3f(1)), 1.);
}

// Drops fly off its tail and its back, and fall.
const DROPS = 6;
fn render(at: vec2f, px: f32) -> vec4f {
  var o = dolphin(at, px);
  if (m.flip >= 1.) { return o; }
  for (var i = 0; i < DROPS + min(i32(m.res), 0); i++) {
    let h = vec2f(hash(vec2f(f32(i), 3.)), hash(vec2f(f32(i), 8.))); let late = .08 + .030 * f32(i);
    let t = (m.flip - late) / .50; if (t <= 0. || t >= 1.) { continue; }
    let go = vec2f(mix(-.85, .30, fract(f32(i) * .382 + .3)), 1.05 + .50 * h.x);
    let v = go - vec2f(0, 2.9) * t; let c = vec2f(.34 + .20 * go.x, -.62 + .10 * h.y) + (go - vec2f(0, 1.45) * t) * t;
    // Pointed at the back of its flight.
    let u = normalize(v); let e = at - c; let w = vec2f(dot(e, u), e.x * u.y - e.y * u.x);
    let size = (.040 + .022 * h.y) * sm(.0, .12, t) * sm(1., .74, t) * (1. + .5 * m.small) + 1e-4;
    let q = w / size; let k = sat(-q.x / 1.9); let wide = sqrt(max(1. - k, 0.));
    let d = (length(vec2f(q.x + 1.9 * k, q.y)) - wide * (1. - .75 * k)) * size;
    let y = e.y / size;
    var b = mix(hex(0x129BE8u), hex(0x59D7FFu), sm(-.9, .2, y)); b = mix(b, hex(0xD4FAFFu), sm(.0, .9, y));
    b = mix(b, hex(0x8FE6FFu), .8 * sm(-.5, -.85, y)); b = mix(b, hex(0x0F92DAu), .65 * sm(-.30, .0, d / size));
    let a = sat(.5 - d / px); o = vec4f(b, 1.) * a + o * (1. - a);
  }
  return o;
}
