//! name: Cat
//! char: 🐱
//! kind: free
//! zoom: 1.09
//! turn: 0.36
//! poke: squash=-1.2 hop=1.5 act=8 flip=1.5

fn pose() -> mat3x3f { return rz(.06 * m.act + .018 * m.warm * sin(m.time * 1.7)); }
// A click shuts the eyes in delight, and the mouth says something short.
fn glad() -> f32 { return sm(.02, .12, m.flip) * sm(.84, .66, m.flip); }
fn meow() -> f32 { return sm(.12, .24, m.flip) * sm(.62, .46, m.flip); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .00, 0), vec3f(.74, .64, .60));
  let cheek = ellipsoid(q - vec3f(.38, -.33, .05), vec3f(.49, .41, .48));
  let pad = ellipsoid(q - vec3f(.125, -.455, .46), vec3f(.19, .135, .12));
  let chin = ellipsoid(q - vec3f(0, -.64 - .05 * meow(), .30), vec3f(.23, .17, .24));
  return smin(smin(smin(skull, cheek, .36), chin, .10), pad, .11);
}
// Ears: x across, y up to the tip, z to the front. Their tilt is worked out once a
// sample: cosine and sine for the left and the right one.
var<private> tilt: vec4f;
fn prick(side: f32) -> vec2f {
  let twitch = m.warm * .13 * pow(max(sin(m.time * 2.1 + side * .9), 0.), 12.) * sin(m.time * 26.);
  let a = .36 + twitch + .34 * m.act + .10 * glad();
  return vec2f(cos(a), sin(a));
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let v = q - vec3f(.450, .42, -.02); let t = select(tilt.xy, tilt.zw, side > 0.);
  let u = vec2f(t.x * v.x - t.y * v.y, t.y * v.x + t.x * v.y);
  return vec3f(.98 * u.x + .199 * v.z, u.y, .98 * v.z - .199 * u.x);
}
// Two long arcs that meet in the tip.
fn ear2(u: vec2f) -> f32 {
  let v = vec2f(sqrt(u.x * u.x + .0022 * sm(.52, .30, u.y)), u.y + .84);
  return length(v - vec2f(-2.123, 0)) - 2.543;
}
fn ear(e: vec3f) -> f32 {
  let s = ear2(e.xy);
  let dish = .115 * sm(.035, .150, -s);
  return smax(max(s, -.12 - e.y), abs(e.z + .5 * dish + .02) - .085 + .5 * dish, .07);
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return smin(head(q), ear(in_ear(q, sign(p.x))), .05);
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
const EYE = vec2f(.330, -.085);
// An almond with soft corners; when glad it turns into the bow of a shut lid.
fn eye(at: vec2f) -> f32 {
  let p = turn2(vec2f(abs(at.x), at.y) - EYE, -.16); let big = .026 * m.small;
  let a = smax(length(p - vec2f(0, .044)), length(p + vec2f(0, .044)), .026) - .188 - big;
  return mix(a, arc(p, vec2f(0, -.125), .160, .98, 0., .021 + big, .007 + big), sm(.2, 1., glad()));
}
fn nose(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y + .385);
  return smax(smax(q.y - .040, dot(q - vec2f(.088, .02), vec2f(.76, -.65)), .06), length(p + vec2f(0., .37)) - .12, .03) ;
}
fn lips(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), -p.y);
  return min(arc(q, vec2f(.098, .452), .098, 1.30, .12, .0125 + .010 * m.small, .0055), seg(p, vec2f(0, -.42), vec2f(0, -.485)) - .0065 - .004 * m.small);
}
fn gape(p: vec2f) -> f32 {
  let k = meow(); let q = vec2f(abs(p.x), p.y);
  return max(ellipse(p - vec2f(0, -.525 - .03 * k), vec2f(.085, .105) * k + .002), .098 - length(q - vec2f(.098, -.452)));
}
// A tapering stroke from a to b, w wide.
fn stroke(p: vec2f, a: vec2f, b: vec2f, w: f32) -> f32 {
  let d = b - a; let u = sat(dot(p - a, d) / dot(d, d));
  return length(p - a - d * u) - w * sqrt(max(u * (1.02 - u), 0.)) * (1.5 - u);
}
fn tabby(at: vec3f) -> f32 {
  let p = vec2f(abs(at.x), at.y);
  let brow = min(stroke(p, vec2f(0, .16), vec2f(0, .60), .055), stroke(p, vec2f(.13, .22), vec2f(.20, .58), .048));
  let side = min(stroke(p, vec2f(.60, -.10), vec2f(.98, .02), .045), stroke(p, vec2f(.63, -.26), vec2f(.99, -.19), .042));
  return min(brow, side);
}

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn fur(v: f32) -> vec3f {
  var c = mix(hex(0xB86E04u), hex(0xE09C10u), sm(.0, .30, v)); c = mix(c, hex(0xF6BA22u), sm(.22, .55, v));
  c = mix(c, hex(0xFFD04Au), sm(.48, .80, v)); return mix(c, hex(0xFFEB9Au), sm(.74, 1.02, v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let e = in_ear(q, sign(p.x)); let s = ear2(e.xy); let on_ear = ear(e) < head(q);
  var v = .46 * n.z + .30 * n.y + .23 + .10 * p.y;
   v += .16 * exp(-dot(p.xy - vec2f(0, .20), p.xy - vec2f(0, .20)) * 6.);
  // Short hair, seen only close by.
  let ray = p.xy - vec2f(0, -.30); let hair = noise(vec2f(atan2(ray.x, ray.y) * 46., length(ray) * 9.)) - .5;
  v += .035 * hair * (1. - m.small);
  if (!on_ear) { v -= .25 * sm(.030, -.015, tabby(p)) * step(0., p.z); }
  var c = fur(v);
  if (on_ear && e.z > -.12 && nl.z > 0.) {
    let k = sm(.050, .085, -s);
    let deep = mix(hex(0xB85A4Eu), hex(0xFBB2A4u), sm(-.15, .45, e.y) * .7 + .3 * sm(-.12, .12, e.x));
    c = mix(c, deep, k);
  }
  c = mix(c * vec3f(.80, .60, .36), c, ao);
  if (p.z < 0. || on_ear) { return c; }
  // The muzzle is paler.
  let m0 = (vec2f(q.x, p.y + .50) - vec2f(.10, 0)) / vec2f(.26, .20);
  c = mix(c, c * .45 + hex(0xFFF0BCu) * .55, .62 * exp(-dot(m0, m0) * 1.3) * sm(.3, .9, v));
  // Eyes.
  let d = eye(p.xy);
  c = mix(c, hex(0xFFE9A0u), .35 * exp(-sq(max(d, 0.) / .030)) * (1. - glad()));
  let side = sign(p.x); let look = vec2f(m.look.x, -m.look.y) * .085;
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x120A06u), hex(0x7A4410u), sm(.06, -.13, i.y) * sm(.15, .05, length(i)));
  ec = mix(ec, hex(0x0A0605u), sm(1.05, .85, length(i / vec2f(.060, .108))));
  ec = mix(ec, hex(0x0C0604u), sm(-.026, -.004, d));
  let g = p.xy - vec2f(EYE.x * side - .040, EYE.y + .045) - look * .4;
  ec = mix(ec, hex(0xFFFDF6u), sm(1.12, .88, length(g / (vec2f(.034, .040) - .004 * m.small))) * (1. - glad()) * (1. - .4 * m.small));
  ec = mix(ec, hex(0x4A2403u), glad());
  c = mix(c, ec, sat(.5 - d / px));
  // Mouth, then the nose over it.
  let l = lips(p.xy);
  c = mix(c, hex(0x7A3E08u), sat(.5 - l / px) * .92);
  let o = gape(p.xy);
  if (meow() > .02) {
    var mc = mix(hex(0x4A1210u), hex(0x7A221Cu), sm(-.50, -.62, p.y));
    mc = mix(mc, hex(0xF07F86u), sat(.5 - ellipse(p.xy - vec2f(0, -.655), vec2f(.060, .060)) / px));
    c = mix(c, mc, sat(.5 - o / px));
  }
  let a = nose(p.xy);
  c = mix(c, c * vec3f(.80, .62, .42), .8 * exp(-max(nose(p.xy + vec2f(0, .016)), 0.) / .020));
  var nc = mix(hex(0xA8443Fu), hex(0xE98A80u), sm(-.45, -.35, p.y)); nc = mix(nc, hex(0xFFC4B4u), .8 * sm(1., .2, length((p.xy - vec2f(-.01, -.362)) / vec2f(.055, .016))));
  return mix(c, nc, sat(.5 - a / px));
}

// ---- Whiskers, three a side, thin hairs that bend down to their tips.
fn whiskers(at: vec2f, base: vec4f, px: f32) -> vec4f {
  var c = base;
  for (var i = 0; i < 6 + min(i32(m.res), 0); i++) {
    let side = f32(i % 2) * 2. - 1.; let k = f32(i / 2) - 1.;
    if (m.small > .5 && i > 3) { break; }
    let sway = .05 * m.warm * sin(m.time * 5. + k) + .10 * m.act;
    let a = R * vec3f(side * (.27 + .02 * k * k), -.455 - .045 * k, .56);
    let b = R * vec3f(side * (.985 - .04 * k * k), -.50 - .155 * k + sway, .42);
    let d = b.xy - a.xy; let u = sat(dot(at - a.xy, d) / dot(d, d));
    let bend = vec2f(-d.y, d.x) * side * .26 * u * (1. - u);
    let w = (mix(.0100, .0010, u) + .010 * m.small) * sm(-.06, .16, u);
    let f = length(at - a.xy - d * u - bend) - w;
    let cover = sat(.5 - f / px) * mix(1., .75, m.small);
    let tone = mix(hex(0x6E3A08u), hex(0x9C9288u), 1. - base.a);
    c = mix(c, vec4f(tone, 1.), cover);
  }
  return c;
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  tilt = vec4f(prick(-1.), prick(1.));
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
  c = whiskers(q, c, px);
  return c;
}
