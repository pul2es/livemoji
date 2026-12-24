//! name: Clipboard
//! char: 📋
//! kind: free
//! zoom: 1.045
//! turn: 0.34
//! poke: squash=-.5 hop=.5 flip=2.1

const STEP = .85;
const DECK = .045;                     // the face of the board
const AXLE = vec2f(.735, .110);        // y and z of the pin the jaw turns on
// The jaw opens, holds a moment, and snaps shut with a short tremble.
fn gape() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  let t = max(f - .235, 0.);
  return .80 * sm(.0, .11, f) * sm(.235, .175, f) + .07 * exp(-t * 26.) * abs(sin(t * 60.)) * step(.235, f);
}
fn pose() -> mat3x3f { return rz(.016 * m.warm * sin(m.time * 2.)) * rx(.10 - .34 * gape()) * ry(-.13); }

fn board(p: vec3f) -> f32 {
  let w = vec2f(box2(p.xy - vec2f(0, -.075), vec2f(.775, .905), .105), abs(p.z) - DECK) + .012;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .012;
}
// How high the sheet stands over the board: its foot lifts and breathes.
fn curl(y: f32) -> f32 {
  let s = max(.36 - y, 0.);
  return s * s * (.028 + .10 * m.warm * (.62 - .38 * cos(m.time * 2.6)) + .16 * gape());
}
fn paper(p: vec3f) -> f32 {
  let z = abs(p.z - DECK - .010 - curl(p.y)) - .008;
  let w = vec2f(box2(p.xy - vec2f(0, -.115), vec2f(.635, .725), .008), z);
  return (length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.)) * .92;
}
fn jaw(p: vec3f) -> vec3f { return vec3f(p.x, turn2(p.yz - AXLE, gape()) + AXLE); }
// The outline of the pressed sheet: a broad mouth and a tongue for the thumb.
fn cut(q: vec2f) -> f32 {
  let x = abs(q.x);
  let mouth = max(box2(vec2f(x, q.y - .560), vec2f(.500, .205), .150), box2(vec2f(x, q.y - .72), vec2f(.500, .250), .02));
  let tongue = min(length(vec2f(x, q.y - .868)) - .130, box2(vec2f(x, q.y - .77), vec2f(.112, .10), .01));
  return smin(mouth, tongue, .125);
}
fn clip(q: vec3f) -> f32 {
  let o = cut(q.xy);
  // Its folds from the lip to the tongue.
  let steep = DECK + .050 + (q.y - .500) * 1.55; let back = DECK + .165 - .10 * sq((q.y - .60) / .14);
  let front = smax(smin(steep, back, .035), .125, .05);
  let w = vec2f(o, max((q.z - front) * .72, .075 - q.z)) + .016;
  let d = length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .016;
  return smax(d, .050 - length(q.xy - vec2f(0, .874)), .014);
}
// The rolled edge that holds the paper.
fn lip(q: vec3f) -> f32 {
  let e = vec2f(max(abs(q.x) - .478, 0.), length(q.yz - vec2f(.487, DECK + .046)));
  return length(vec2f(e.x, max(e.y - .010, 0.))) - .020;
}
fn rivet(p: vec3f) -> f32 { return ellipsoid(vec3f(abs(p.x) - .232, p.y - .803, p.z - DECK - .022), vec3f(.030, .030, .020)); }
fn plate(p: vec3f) -> f32 {
  let o = box2(vec2f(p.x, p.y - .74), vec2f(.300, .100), .07);
  let w = vec2f(o, abs(p.z - DECK - .012) - .014) + .010;
  return min(length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .010, rivet(p));
}
fn map(p: vec3f) -> f32 {
  let q = jaw(p);
  return min(min(board(p), paper(p)), min(plate(p), min(clip(q), lip(q))));
}

// Ink: x is the lines, y the boxes, z the ticks, all as distances.
fn ink(q: vec2f) -> vec3f {
  let gap = .265; let row = clamp(round((.235 - q.y) / gap), 0., 3.); let o = vec2f(q.x, q.y - .235 + row * gap);
  let fat = m.small;
  let long = vec4f(.385, .300, .400, .235); let lon2 = vec4f(.255, .345, .180, .300);
  let i = i32(row); let y = .030 + .5 * fat * -.03;
  let a = box2(o - vec2f(-.235 + long[i], y), vec2f(long[i], .0125 + .022 * fat), .010);
  let b = box2(o - vec2f(-.235 + lon2[i], -.038), vec2f(lon2[i], .0085), .0085) + fat;
  let r = o - vec2f(-.425, 0);
  let box = abs(box2(r, vec2f(.066 + .012 * fat), .014)) - .0075 - .008 * fat;
  // Ticks are written in one after another; the last two fade again.
  let f = m.flip;
  let start = .30 + .105 * row;
  let s = sm(start, start + .085, f); let have = sm(.02, .10, f);
  var tick = 1.;
  let g = select(s, 1., f >= 1.);
  let k0 = vec2f(-.052, .012); let k1 = vec2f(-.010, -.042); let k2 = vec2f(.082, .088);
  let g1 = sat(g / .35); let g2 = sat((g - .35) / .65);
  if (g > 0.) { tick = seg(r, k0, mix(k0, k1, g1)); if (g2 > 0.) { tick = min(tick, seg(r, k1, mix(k1, k2, g2))); } }
  return vec3f(min(a, b), box, tick - .0155 - .012 * fat);
}
fn tick_here(q: vec2f) -> f32 {
  let row = clamp(round((.235 - q.y) / .265), 0., 3.); let f = m.flip;
  let stays = step(row, 1.5);
  if (f >= 1.) { return stays; }
  let before = stays * sm(.14, .02, f);
  return max(before * step(f, .25), step(.25, f) * max(stays, sm(1., .82, f)));
}

fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = jaw(p); let c0 = clip(q); let c1 = lip(q); let c2 = plate(p); let d = min(c0, min(c1, c2));
  let b = board(p); let s = paper(p);
  if (d < min(b, s)) {
    var c = vec3f(0);
    if (c1 <= min(c0, c2)) {
      let u = h.n.y * .8 + h.n.z * .35;
      c = mix(lin(0x55524Fu), lin(0xA9ADB2u), sm(-.55, .35, u)); c = mix(c, lin(0xF4F6F8u), sm(.35, .85, u));
    } else {
      // Each fold is one tone, cool above and warm below.
      let u = h.n.y;
      c = mix(lin(0x5E5752u), lin(0x8E8C8Cu), sm(-.95, -.55, u)); c = mix(c, lin(0xC3C8CEu), sm(-.55, .0, u));
      c = mix(c, lin(0xE6EAEEu), sm(.0, .35, u)); c = mix(c, vec3f(1), sm(.4, .85, u));
      // The tongue is flat: light runs down it to the fold; the mouth dims towards its far end.
      let flat_ = sm(.775, .790, q.y) * sm(.6, .95, h.nl.z);
      c = mix(c, mix(lin(0x9AA0A8u), lin(0xDDE1E6u), sm(.775, .99, q.y - .25 * q.x)), flat_);
      c *= mix(.80, 1.04, sm(.55, -.25, p.x));
      if (c2 < c0) { c *= mix(lin(0xB4C0CEu), lin(0xE8E2D8u), step(rivet(p), .002)); }
    }
    return c * mix(vec3f(.30, .28, .28), vec3f(1), h.ao);
  }
  // The clip stands over the sheet and shades it.
  let under = max(.462 - p.y, 0.); let wide = sm(.56, .44, abs(p.x));
  let g = gape();
  let thrown = mix(vec3f(.42, .40, .42), vec3f(1), 1. - exp(-under / (.040 + .10 * g)) * wide * (1. - .5 * g));
  if (s < b) {
    var c = mix(lin(0xB9BCC4u), lin(0xF7F7F6u), sm(-.2, .75, h.key)); 
    c = mix(c, c * lin(0xE3E4E8u), sm(-.1, .45, p.y));
    if (h.nl.z > .5) {
      let i = ink(p.xy); let e = .006;
      c = mix(c, lin(0x9A9FA8u), sat(.5 - i.x / e));
      c = mix(c, lin(0x646A75u), sat(.5 - i.y / e));
      c = mix(c, lin(0x2B63C4u), sat(.5 - i.z / e) * tick_here(p.xy));
    }
    return c * thrown * mix(vec3f(.55, .52, .52), vec3f(1), h.ao);
  }
  // Pressed fibre: short flecks, no direction.
  let face = sm(.6, .9, h.nl.z);
  var c = mix(lin(0x74492Au), lin(0xB78550u), sm(-.45, .45, h.key)); c = mix(c, lin(0xDDB47Cu), sm(.40, .95, h.key));
  c = mix(c * vec3f(.80, .74, .66), c, sm(-1., .55, p.y));
  let grain = noise(turn2(p.xy, .6) * vec2f(48., 90.)) * .45 + noise(turn2(p.xy, -.7) * vec2f(70., 150.)) * .55 - .5;
  c *= 1. - .16 * sm(.70, .95, noise(turn2(p.xy, .3) * vec2f(110., 62.))) * face * (1. - m.small);
  c *= 1. + .20 * grain * face * (1. - m.small);
  // The turned edge catches the light above and is dark below.
  c = mix(c, lin(0xF0CB92u), (1. - face) * sm(.35, .8, h.n.y) * .7);
  // Below the sheet lies its shade.
  let e = box2(p.xy - vec2f(.012, -.140), vec2f(.635, .725), .03);
  c = mix(c, c * vec3f(.42, .34, .28), exp(-max(e, 0.) / mix(.028, .050, sm(.3, -.9, p.y))) * face * sm(.75, .2, p.y) * .85);
  return c * mix(vec3f(.45, .34, .26), vec3f(1), h.ao);
}

// A marcher like that of `march`, which asks `map` in fewer places and compiles faster.
var<private> air: vec2f = vec2f(0, -9);   // open air found by the first sample, and its depth
struct Hit { p: vec3f, nl: vec3f, n: vec3f, key: f32, ao: f32, edge: f32 }
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let k0 = vec2f(sqrt(s), 1. / s); let none = min(i32(m.res), 0);
  let o = to_local(vec3f(at.x * k0.x, (at.y + 1.) * k0.y - 1., 2.)); let mid = to_local(vec3f(spot.at.x * k0.x, (spot.at.y + 1.) * k0.y - 1., 2.));
  let d = to_local(vec3f(0, 0, -1)); let r = spot.r * max(k0.x, k0.y);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, .4); var beam = spot.start < 0. && m.grid > 1.;
  if (t > 4.) { return vec4f(0); }
  var h = 1.; let steps = 150 + none;
  for (var i = 0; i < steps; i++) {
    if (t > 3.7) { if (beam) { spot.start = 9.; } return vec4f(0); }
    h = map(select(o, mid, beam) + d * t);
    if (beam) {
      let free = h * STEP - r;
      if (free < .002) { beam = false; spot.start = t; } else { t += free; }
      continue;
    }
    if (h < .0005) { break; }
    t += h * STEP;
  }
  if (h > .01) { return vec4f(0); }
  let p = o + d * t;
  var g = vec3f(0); var nl = vec3f(0); var ao = 0.; var k = 1.;
  let known = abs(t - air.y) < .008; let looks = select(9, 4, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { nl = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let v = map(p + select(nl * far, c * .0007, i < 4));
    if (i < 4) { g += c * v; } else { ao += max(far - v, 0.) * k; k *= .65; }
  }
  nl = normalize(g);
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  let n = to_world(nl);
  return vec4f(pow(clamp(shade(Hit(p, nl, n, dot(n, normalize(vec3f(-.40, .76, .51))), air.x, 1. - sat(n.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
