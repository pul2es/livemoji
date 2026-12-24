//! name: Credit card
//! char: 💳
//! kind: free
//! zoom: 1.075
//! turn: 0.36
//! poke: hop=1.0 flip=2.1

// A flat plate: a ray meets its face, or is followed in the plane down its edge.
const KEY = vec3f(-.40, .76, .51);
const HALF = vec2f(.985, .621);
const THICK = .046;
// Once round, with a rest while its back is seen.
fn turned() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  let a = sat(f / .30); let b = sat((f - .62) / .38);
  return 3.14159 * (sm(0., 1., a) + sm(0., 1., b)) + .16 * sin(sat((f - .27) / .35) * TAU) * (1. - sat((f - .27) / .35));
}
fn pose() -> mat3x3f { return rz(.080 + .012 * m.warm * sin(m.time * 2.)) * rx(.20) * ry(-.24 + turned()); }
fn plate(p: vec2f) -> f32 { return box2(p, HALF, .076); }
fn ink(d: f32, px: f32) -> f32 { return sat(.5 - d / px); }

// Lacquer from its deepest corner to the light.
fn lacquer(v: f32) -> vec3f {
  var c = mix(lin(0x0B1550u), lin(0x1D2F96u), sm(.0, .38, v)); c = mix(c, lin(0x4138B0u), sm(.30, .66, v));
  c = mix(c, lin(0x744CC0u), sm(.58, .90, v)); return mix(c, lin(0xA57FDCu), sm(.86, 1.15, v));
}
fn ground(p: vec2f, px: f32) -> vec3f {
  var v = .46 + .27 * p.x + .36 * p.y;
  // Wide curves printed into the lacquer.
  let c = p - vec2f(.95, -1.25);
  for (var i = 0; i < 3; i++) { v += .055 * ink(length(c) - 1.52 + .30 * f32(i), px) * (1. - .5 * m.small); }
  return lacquer(v);
}
// The colours of a thin film.
fn film(x: f32) -> vec3f { return .5 + .5 * cos(TAU * (x + vec3f(.0, .33, .67))); }
fn sheen(p: vec2f) -> f32 { return p.x * .86 + p.y * .50; }

const CHIP = vec2f(-.660, .115);
fn chip(p: vec2f, px: f32, under: vec3f) -> vec3f {
  let big = m.small; let b = vec2f(.158, .122) + .035 * big; let q = p - CHIP - vec2f(.03, .06) * big; let d = box2(q, b, .040);
  var c = under * mix(vec3f(1), vec3f(.42, .40, .55), exp(-sq(max(box2(q + vec2f(-.004, .012), b, .04), 0.) / .020)));
  if (d > px) { return c; }
  let t = dot(q, vec2f(-.5, .8)) / .16;
  var v = .60 + .17 * t + .16 * bump(t - .25, .28) + .12 * m.warm * sin(m.time * 1.7) + .5 * R[2].x * .3;
  // Contacts, parted by fine grooves.
  let a = abs(q); let core = abs(box2(q, vec2f(.056, .066), .022)) - .0042;
  let legs = max(min(abs(a.y - .040), 9.) - .0042, .056 - a.x);
  let spine = max(abs(q.x) - .0042, .066 - a.y);
  let g = min(core, min(legs, spine));
  let a2 = abs(q + vec2f(0, .007)); let g2 = min(abs(box2(q + vec2f(0, .007), vec2f(.056, .066), .022)) - .0042, min(max(abs(a2.y - .040) - .0042, .056 - a2.x), max(abs(q.x + .004) - .0042, .066 - a2.y)));
  var k = gold(sat(v));
  k = mix(k, gold(sat(v + .24)), ink(g2, px) * (1. - big));
  k = mix(k, gold(.17), ink(g, px) * .88 * (1. - big));
  k = mix(k, gold(1.), sm(-.013, -.007, d) * sm(-.02, .10, q.y) * .7);
  k = mix(k, gold(.20), sm(-.010, .0, d) * mix(.85, .35, sm(-.1, .1, q.y)));
  return mix(c, k, ink(d, px));
}
// Raised grains of silver, four and four.
fn grains(p: vec2f, px: f32, under: vec3f) -> vec3f {
  var c = under; let x = p.x + .795; let y = p.y + .205;
  let g = clamp(floor(x / .4125 + .19), 0., 3.); let u = x - g * .4125;
  if (m.small > .5) { let d = box2(vec2f(u - .125, y + .085), vec2f(.140, .068), .02); return mix(c, lin(0xEEEEFAu), ink(d, px)); }
  let i = clamp(floor(u / .0845 + .5), 0., 3.); let q = vec2f(u - i * .0845, y); let r = .0275; let l = length(q);
  c *= mix(vec3f(1), vec3f(.38, .36, .52), exp(-sq(max(length(q + vec2f(-.004, .012)) - r, 0.) / .014)));
  // Pressed out of the plastic: flat on top, with a lit and a shaded shoulder.
  let e = dot(q, vec2f(-.47, .88)) / max(l, 1e-3); let edge = sm(.50, .95, l / r);
  var k = mix(lin(0xA4A8C6u), lin(0xCFD2E4u), sm(-1., 1., q.y / r));
  k = mix(k, mix(lin(0x5A5B86u), lin(0xFAFAFFu), sm(-.55, .55, e)), edge);
  return mix(c, k, ink(l - r, px));
}
fn raised(p: vec2f, at: vec2f, b: vec2f, px: f32, under: vec3f) -> vec3f {
  let q = p - at; let c = under * mix(vec3f(1), vec3f(.45, .42, .58), ink(box2(q + vec2f(-.002, .008), b, b.y), .012));
  return mix(c, mix(lin(0x9297BEu), lin(0xDCDEEEu), sm(-1., .8, q.y / b.y)), ink(box2(q, b, b.y), px));
}
fn front(p: vec2f, px: f32) -> vec3f {
  var c = ground(p, px);
  // Satin: one wide weak light that wanders as the card turns.
  let s = sheen(p); let n = R[2];
  c = mix(c, lin(0x9C90F4u), .24 * bump(s - (-.22 + 1.8 * (n.x + .24)), .34) * sm(-.75, .75, p.y));
  c = chip(p, px, c);
  // The sign for paying without touch: four arcs.
  if (m.small < .5) {
    let q = p - CHIP - vec2f(.225, 0); let r = length(q); let k = clamp(round((r - .010) / .042), 1., 4.); let ra = .010 + k * .042;
    let h = .74; let a = clamp(atan2(q.y, q.x), -h, h);
    c = mix(c, lin(0xDADCF8u), ink(length(q - ra * vec2f(cos(a), sin(a))) - .0085, px) * .9);
  }
  c = grains(p, px, c);
  if (m.small < .5) {
    c = raised(p, vec2f(-.565, -.432), vec2f(.260, .0165), px, c);
    c = raised(p, vec2f(.070, -.432), vec2f(.105, .0165), px, c);
    // A stamp of foil.
    let q = p - vec2f(.705, .375); let d = box2(q, vec2f(.150, .105), .030);
    let w = .5 * sin(q.x * 21. + 3. * sin(q.y * 16.)) ; let x = q.x * 2.1 + q.y * 2.9 + 1.5 * n.x + .35 * w;
    var f = mix(lin(0xB9BFD6u), film(x), .30); f *= .72 + .42 * sm(-.12, .12, q.y - .4 * q.x) + .10 * w;
    f = mix(f, vec3f(1), sm(-.010, -.004, d) * sm(-.02, .1, q.y) * .7);
    c = mix(c * mix(1., .6, ink(box2(q + vec2f(-.002, .007), vec2f(.150, .105), .03), .012)), min(f, vec3f(.93)), ink(d, px));
  }
  // Touched, a rainbow slides over it.
  let run = s - mix(-2.2, 2.2, fract(m.time * .32 + .32)) ; let on = m.warm * bump(run, .36);
  return c + on * film(run * 1.5 + .1) * .26 * (vec3f(.35) + c) ;
}
fn pen(s: f32) -> vec2f {
  let t = s * TAU * 5.25; let tall = mix(.082, .022, sm(.02, .24, s)) + .030 * bump(s - .58, .07);
  let tail = sm(.86, 1., s);
  return vec2f(-.56 + .78 * s + .030 * sin(t) * (1. - tail) + .16 * tail, tall * cos(t + .6) * (1. - tail) + .016 * s - .010);
}
fn back(p: vec2f, px: f32) -> vec3f {
  var c = lacquer(.42 + .16 * p.x + .28 * p.y) * (1. + m.warm * .5 * (film(sheen(p) + m.time * .2) - .3));
  let s = max(abs(p.y - .345) - .125, -9.);
  let k = mix(lin(0x0E0E12u), lin(0x4A4A54u), .8 * bump(sheen(p) - .1, .45) + .1);
  c = mix(c, k, ink(s, px));
  let q = p - vec2f(-.170, -.065); let d = box2(q, vec2f(.660, .125), .012);
  var f = mix(lin(0xD9DBE2u), lin(0xF4F4F3u), sm(-.12, .12, q.y));
  f = mix(f, lin(0xB9C3E2u), ink(abs(fract((q.x + q.y * .8) / .052) - .5) * .052 * .78 - .0035, px) * .7 * (1. - m.small));
  // A name written by nobody.
  if (d < 0. && m.small < .5) {
    var near = 9.; var a = pen(0.);
    for (var i = 1; i < 44 + min(i32(m.res), 0); i++) { let b = pen(f32(i) / 43.); near = min(near, seg(q, a, b)); a = b; }
    f = mix(f, lin(0x1D2F86u), ink(near - .0062, px));
  }
  c = mix(c * mix(1., .62, ink(box2(q + vec2f(0, .008), vec2f(.660, .125), .012), .016)), f, ink(d, px));
  let u = p - vec2f(.690, -.065); let e = box2(u, vec2f(.130, .078), .012);
  c = mix(c, lin(0xECECEEu), ink(e, px));
  let i = clamp(round(u.x / .062), -1., 1.); c = mix(c, lin(0x33363Fu), ink(length(u - vec2f(i * .062, 0)) - .019, px));
  for (var j = 0; j < 2; j++) { let w = .62 - .22 * f32(j); c = mix(c, lin(0x9DA0DAu), ink(box2(p - vec2f(-.83 + w, -.330 - .085 * f32(j)), vec2f(w, .0125), .0125), px) * .6); }
  return c;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let k = m.squash; let o = to_local(vec3f(at.x * sqrt(k), (at.y + 1.) / k - 1., 0.)); let d = to_local(vec3f(0, 0, -1));
  // Never quite on edge, where the way through the plate would have no end.
  let side = select(1., -1., d.z > 0.); let dz = max(abs(d.z), .004); let kd = normalize(KEY);
  let v = d.xy / dz; let q = o.xy + v * (o.z * side - THICK * .5); let slant = max(length(v), .02);
  let e = plate(q); let up = to_world(vec3f(0, 0, side)); let lit = dot(up, kd);
  var c = vec3f(0);
  if (e < 0.) {
    if (side > 0.) { c = front(q, px / dz); } else { c = back(vec2f(-q.x, q.y), px / dz); }
    c *= mix(.62, 1.04, sm(-.2, .62, lit));
    // The cut edge: light above, dark below.
    let g = normalize(vec2f(plate(q + vec2f(.004, 0.)) - plate(q - vec2f(.004, 0.)), plate(q + vec2f(0., .004)) - plate(q - vec2f(0., .004))) + 1e-5);
    let l = dot(to_world(vec3f(g, 0.)), kd); let rim = sm(-.013, -.004, e);
    c = mix(c, mix(c, lin(0xD8CCFFu), .62), rim * sm(.28, .75, l)); c = mix(c, c * .45, rim * sm(.0, -.6, l));
    return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  }
  var z = 0.; var w = e;
  for (var i = 0; i < 14; i++) { z += max(w, .0012) / slant; if (z > THICK) { break; } w = plate(q + v * z); if (w < .0004) { break; } }
  // Just past the outline the edge fades within a pixel.
  z = min(z, THICK); w = plate(q + v * z); if (e < w) { w = e; z = 0.; }
  let cover = sat(1. - (w - .0004) / px); if (cover <= 0.) { return vec4f(0); }
  let p = q + v * z; let g = normalize(vec2f(plate(p + vec2f(.004, 0.)) - plate(p - vec2f(.004, 0.)), plate(p + vec2f(0., .004)) - plate(p - vec2f(0., .004))) + 1e-5);
  let l = dot(to_world(vec3f(g, 0.)), kd);
  c = mix(lin(0x14164Au), lin(0x8C86D6u), sm(-.5, .9, l)) * mix(1., .72, z / THICK);
  return vec4f(pow(c, vec3f(1. / 2.2)), 1) * cover;
}
