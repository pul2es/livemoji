//! name: Trophy
//! char: 🏆
//! kind: march
//! zoom: 1.06
//! turn: 0.40
//! poke: flip=1.25 squash=-.8

const STEP = .85;
fn ease() -> f32 { let f = m.flip; return f * f * f * (f * (f * 6. - 15.) + 10.); }
fn pose() -> mat3x3f { return rx(.17) * ry(-.16 + .20 * m.warm * sin(m.time * 1.3) + ease() * TAU); }
const RIM = .86;
// The cup, turned on a lathe: q is the way from the axis and the height. A long egg
// that opens a little towards the rim.
fn egg(q: vec2f) -> f32 {
  let y = q.y - RIM; let t = sat(1. + y / .42);
  return ellipse(vec2f(q.x - .040 * t * t, y), vec2f(.430, 1.)) * .97;
}
fn stem(q: vec2f) -> f32 {
  let t = max(-.24 - q.y, 0.);
  let foot = (q.x - .050 - 3.43 * t * t * t) * .8;
  let d = smax(foot, abs(q.y + .36) - .25, .01);
  // The knob, its two thin rings, and the round plate it stands on.
  let k = length(vec2f(max(q.x - .035, 0.), q.y + .215)) - .052;
  let r = length(vec2f(q.x - .050, abs(q.y + .215) - .066)) - .020;
  let p = length(max(vec2f(q.x - .205, abs(q.y + .595) - .010), vec2f(0))) - .016;
  return min(min(smin(d, k, .02), r), min(p, length(vec2f(q.x - .165, q.y + .568)) - .020));
}
// A handle: a small arc over the shoulder runs into a long one, back to the foot of the cup.
fn ear(p: vec3f) -> f32 {
  let q = vec2f(abs(p.x), p.y); let c = q - vec2f(.660, .575);
  let d = select(length(q - vec2f(.2512, .7238)) - .620, length(c) - .185, dot(c, vec2f(.342, .940)) > 0.);
  let tube = length(vec2f(d, p.z * .80)) - clamp(.022 + .045 * p.y, .028, .040) - .014 * m.small;
  // Its upper end curls into a bud that rests on the wall.
  return smin(tube, length(vec3f(q - vec2f(.507, .652), p.z)) - .054, .02);
}
fn cup(p: vec3f, q: vec2f) -> f32 {
  let e = egg(q); let y = q.y - RIM;
  // Hollowed out after the handles are on, so that nothing of them shows inside.
  let d = smax(smin(smax(e, y, .01), ear(p), .035), -.036 - e, .012);
  return smin(d, length(vec2f(q.x - .463, y)) - .027 - .010 * m.small, .015);
}
fn metal(p: vec3f, q: vec2f) -> f32 {
  let plate = box3(vec3f(p.x, p.y + .735, abs(p.z) - .300), vec3f(.195, .066, .012), .008);
  return min(min(cup(p, q), stem(q)), plate);
}
fn base(p: vec3f) -> f32 {
  return min(box3(p + vec3f(0, .735, 0), vec3f(.300, .125, .300), .012), box3(p + vec3f(0, .895, 0), vec3f(.375, .045, .375), .016));
}
fn map(p: vec3f) -> f32 { return min(metal(p, vec2f(length(p.xz), p.y)), base(p)); }

// Gold by brightness: olive brown, ochre, gold, pale light.
// The room in the metal: tall lamps with dark between, by the direction around the axis.
fn turned(h: Hit) -> f32 {
  let up = h.n.y; let u = h.n.x / max(length(h.n.xz), .05); let on = sm(1., .45, abs(up));
  var c = .56 + on * (.44 * sm(-.72, -.54, u) * sm(-.33, -.45, u) + .14 * bump(u + .55, .36) - .44 * sm(-.06, .16, u) * sm(.62, .22, u) + .30 * sm(.58, .70, u) * sm(.88, .78, u));
  c -= .36 * sm(.84, 1., abs(u)) * on;
  return c + .26 * sm(.2, .8, up) * sm(-.9, .5, h.key) - .26 * sm(-.15, -.9, up);
}
fn bent(h: Hit) -> f32 {
  return .14 + .74 * sm(-.30, .90, h.key) + .34 * bump(h.edge - .72, .20) * sm(.15, -.35, h.key) - .16 * sm(.75, 1., h.edge) * sm(-.4, .2, h.key)
    - .26 * bump(h.r.y - .3 * h.r.x + .12, .26) + .40 * lamp(h.r, normalize(vec3f(-.45, .62, .64)), vec2f(.4, .10), .20);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = vec2f(length(p.xz), p.y); let s = to_world(p);
  let glint = bump(dot(s.xy, vec2f(.90, -.43)) - mix(-1.6, 1.6, sat(m.flip * 1.15)), .11) * step(m.flip, .9999);
  if (base(p) < metal(p, q)) {
    // Lacquered walnut: the grain runs around it, light lies along the upper edges.
    let a = select(p.x, p.z, abs(h.nl.x) > .7); let g = noise(vec2f(a * 3.5 + 4., p.y * 30. + 1.4 * sin(a * 5. + p.y * 9.) + p.z * 9.)) * (1. - m.small);
    var c = mix(lin(0x1E0A05u), lin(0x7E3316u), sm(-.25, .95, h.key + .5 * (p.y + .72)) * .85 + .15 * g);
    c = mix(c, c * .42, sm(.50, .85, g) * .60);
    // The lacquer mirrors a soft lamp along the upper part of every face.
    let up = select(p.y + .665, p.y + .872, p.y < -.85);
    c = mix(c, lin(0xC86A34u), exp(-sq(up / .034)) * sm(.6, .2, abs(h.n.y)) * sm(.65, -.45, h.n.x) * .55);
    c *= mix(.62, 1., sm(-.93, -.88, p.y)) * mix(1., mix(.66, 1., sm(-.85, -.72, p.y)), step(-.85, p.y));
    c = mix(c, lin(0xF0A468u), sm(.45, .9, h.n.y) * .42);
    c += vec3f(.9, .42, .22) * sm(.10, -.10, p.x + .5 * p.y + .42 - .6 * h.n.x) * sm(.6, .3, h.n.y) * .10;
    return c * (1. + .9 * glint) * mix(.35, 1., h.ao);
  }
  var v = turned(h);
  if (p.y < -.62) {
    // The plate is flat: one slanting sheen.
    v = .46 + .30 * bump(p.x * .8 + p.y + .66 - .8 * h.n.x, .10) + .14 * bump(p.x * .8 + p.y + .90 - .8 * h.n.x, .04) + .2 * sm(.2, .8, h.n.y) - .5 * sm(-.2, -.8, h.n.y);
  } else {
    v = mix(v, bent(h), sm(.02, -.01, ear(p) - max(egg(q), 0.)));
  }
  // The glint is a lamp that runs over the metal: it lifts the tone, it does not cover it.
  var c = gold((v + glint * (.62 - .35 * v)) * mix(.40, 1., h.ao));
  // Inside the gold sees only itself.
  let into = sm(-.015, -.030, egg(q)) * sm(RIM + .02, RIM - .01, p.y) * step(.1, p.y);
  let x = s.x / .43;
  c = mix(c, gold(.10 + .30 * sm(.3, .85, p.y) * (.4 + .6 * bump(x - .35, .5)) + .2 * bump(x + .55, .16)) * vec3f(1., .88, .68), into);
  return c * (1. + .8 * glint * into);
}
