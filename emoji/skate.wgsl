//! name: Skateboard
//! char: 🛹
//! kind: march
//! zoom: 1.07
//! turn: 0.45
//! idle: 5
//! poke: hop=6.5 spin=18 flip=0.62

const STEP = .8;
const WHEEL = vec3f(.60, -.205, .235);
fn pose() -> mat3x3f {
  let f = m.flip; let s = f * f * (3. - 2. * f);
  return rz(.10 + .02 * m.warm * sin(m.time)) * rx(.60) * ry(.55) * rx(s * TAU);
}
// At the size of text the board is thicker and its wheels are larger.
fn big() -> f32 { return 1. + .55 * m.small; }
fn bend(p: vec3f) -> f32 { let k = max(abs(p.x) - .62, 0.); return .62 * k * k + .35 * p.z * p.z; }
fn deck(p: vec3f) -> f32 {
  let d = length(vec2f(max(abs(p.x) - .76, 0.), p.z)) - .305;
  let w = vec2f(d, abs(p.y - bend(p)) - .030 * big()) + .014;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .014;
}
fn at_wheel(p: vec3f) -> vec3f { return vec3f(abs(p.x) - WHEEL.x, p.y - WHEEL.y, abs(p.z) - WHEEL.z); }
fn wheel(at: vec3f) -> f32 {
  let q = at / big();
  let c = vec2f(length(q.xy), abs(q.z)) - vec2f(.112, .078) + .036;
  let d = length(max(c, vec2f(0))) + min(max(c.x, c.y), 0.) - .036;
  return smax(d, -(length(vec3f(q.xy, (abs(q.z) - .105) * 1.5)) - .062), .012) * big();
}
fn bolts(p: vec3f) -> f32 {
  let b = vec3f(abs(abs(p.x) - .60) - .075, p.y - bend(p) - .030, abs(p.z) - .052);
  return length(b * vec3f(1, 1.8, 1)) / 1.8 - .0105 + m.small;
}
fn metal(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x) - WHEEL.x, p.y, p.z); let drop = q.y - WHEEL.y;
  var d = box3(q - vec3f(0, -.045, 0), vec3f(.125, .022, .075), .012);
  d = smin(d, length(vec2f(length(q.xz * vec2f(1., .8)), max(abs(q.y + .115) - .055, 0.))) - .052, .05);
  d = smin(d, length(vec2f(length(vec2f(q.x, drop)), max(abs(q.z) - .150, 0.))) - .040, .05);
  return min(d, max(length(vec2f(q.x, drop)) - .020, abs(q.z) - .322));
}
fn map(p: vec3f) -> f32 { return min(min(deck(p), metal(p)), min(wheel(at_wheel(p)), bolts(p))); }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let w = sm(-.6, 1., h.key);
  let dk = deck(p); let wh = wheel(at_wheel(p)); let lo = min(min(dk, metal(p)), min(wh, bolts(p)));
  var c = vec3f(0);
  // What hangs under the board lies in its shade.
  let under = bend(p) - p.y - .03;
  if (lo == dk) {
    let y = p.y - bend(p);
    if (y > .019 && h.nl.y > .3) {
      let g = noise(p.xz * 250.) * .6 + noise(turn2(p.xz, .8) * 170. + 7.) * .4;
      c = mix(lin(0x2C2C2Fu), lin(0x5A5A5Eu), mix(sm(.15, .9, g), .6, m.small)) * mix(.50, 1.16, w) * (1. + .45 * m.small);
      // The raised ends catch a dull light, and the skin darkens at its border.
      c *= 1. + .45 * sm(.66, 1.0, abs(p.x)) * sm(-.1, .8, h.key);
      c *= mix(.62, 1., sm(-.012, -.055, length(vec2f(max(abs(p.x) - .76, 0.), p.z)) - .305));
      c += vec3f(.9, .95, 1.) * lamp(h.r, normalize(vec3f(-.2, .75, .65)), vec2f(.8, .3), .7) * .035;
    } else {
      // Maple plies along the edge, one of them dyed.
      c = mix(lin(0x7A4826u), lin(0xC98E56u), w);
      if (abs(y) < .0285 * big() && abs(h.nl.y) < .8) { c = mix(c, lin(0xA8432Cu), sm(.22, .16, abs(y / .030 - .05))); }
      c *= mix(.68, 1.12, sm(-.03, .026, y));
      if (h.nl.y < -.6) { c = mix(lin(0x5E2E14u), lin(0xC47A3Eu), w); }
      c += lamp(h.r, normalize(vec3f(-.3, .5, .8)), vec2f(.6, .2), .3) * .10;
    }
  } else if (lo == wh) {
    let q = at_wheel(p); let r = length(q.xy);
    c = mix(lin(0x688400u), lin(0xC2EC00u), sm(.0, .50, w)); c = mix(c, lin(0xE4FD18u), sm(.42, .78, w));
    c = mix(c, lin(0xEDFF38u), sm(.80, 1., w) * .6);
    c *= mix(vec3f(.50, .62, .08), vec3f(1.), sm(.02, .16, under));
    c *= mix(vec3f(.45, .52, .2), vec3f(1.), sm(.0, .014, r - .062));
    if (r < .058 && abs(q.z) > .03) {
      // Bearing: steel ring, dark gap, balls that roll past.
      let a = atan2(q.y, q.x) * sign(p.x) + m.phase; let gap = sm(.006, .003, abs(r - .036) - .006);
      c = mix(vec3f(.16), vec3f(.80), w);
      c = mix(c, vec3f(.03), gap * .9);
      c = mix(c, vec3f(.75), gap * sm(.55, .85, cos(a * 7.)));
    }
  } else {
    let s = lamp(h.r, normalize(vec3f(-.3, .8, .5)), vec2f(.7, .22), .25) + .5 * lamp(h.r, normalize(vec3f(.8, -.1, .5)), vec2f(.2, .6), .25);
    c = mix(vec3f(.07, .073, .08), vec3f(.46, .47, .49), w) + s * .55;
    if (p.y < bend(p)) { c *= mix(vec3f(.16, .14, .13), vec3f(1.), sm(.02, .26, under)); }
  }
  return c * mix(.28, 1., h.ao);
}
