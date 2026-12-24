//! name: Door
//! char: 🚪
//! kind: free
//! zoom: 1.06
//! turn: 0.36
//! poke: squash=-.3 flip=2.4

const KEY = vec3f(-.40, .76, .51);
const EYE = 7.;                     // how far the viewer stands: this one is seen in perspective
const OPEN_ = vec2f(.500, .945);    // half of the doorway; its foot is the sill
const LOW = -.955;
const HINGE = vec2f(-.496, .046);   // x, z
const LEAF = vec3f(.494, .912, .030);
const LEAF_Y = -.036;
const KNOB = vec2f(.420, -.085);    // on the leaf, from its middle
fn pose() -> mat3x3f { return rx(.045) * ry(-.15); }

fn swing() -> f32 {
  let f = m.flip; let a = sm(.09, .40, f) * sm(.93, .56, f);
  return 1.12 * a;
}
fn knob_turn() -> f32 { let f = m.flip; return 1.05 * sm(.0, .09, f) * sm(.30, .18, f) + .12 * m.warm * sin(m.time * 2.6); }

fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }

// To the leaf: x from its middle, z from its front.
fn leaf_at(p: vec3f) -> vec3f {
  let a = swing(); let c = cos(a); let s = sin(a); let h = vec2f(p.x - HINGE.x, p.z - HINGE.y);
  return vec3f(h.x * c + h.y * s - LEAF.x - .002, p.y - LEAF_Y, h.y * c - h.x * s + .014);
}
// Four panels: two tall ones over two short ones. Outside is positive.
fn panel(q: vec2f) -> f32 {
  let x = abs(q.x) - .2055; let up = q.y > -.23;
  let b = select(vec2f(-.5325, .2075), vec2f(.3150, .4400), up);
  return max(abs(x) - .1435, abs(q.y - b.x) - b.y);
}
// How deep the wood is cut: a moulding down, a groove, and a bevel up to the raised field.
fn relief(d: f32) -> f32 {
  let k = -d; let down = sat(k / .026);
  let cove = 1. - sqrt(max(1. - down * down, 0.));
  return .012 * step(0., k) * sat(k / .002) + .022 * cove - .027 * sat((k - .036) / .042);
}
fn leaf(q: vec3f) -> f32 {
  let cut = relief(panel(q.xy)) * (1. - .3 * m.small);
  let d = vec2f(max(abs(q.x) - LEAF.x, abs(q.y) - LEAF.y), max(q.z + cut, -q.z - 2. * LEAF.z)) + .006;
  return (length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - .006) * .72;
}
// The surround: a flat board with a raised band outside, and a sill.
fn surround(p: vec3f) -> f32 {
  let e = max(abs(p.x) - OPEN_.x, p.y - OPEN_.y + .065);
  let foot = LOW - p.y;
  let board = slab(max(max(abs(e - .046) - .046, foot), -e), abs(p.z + .010) - .060, .006);
  let band = slab(max(abs(e - .080) - .020, foot), abs(p.z) - .074, .009);
  let bead = max(length(vec2f(e - .012, p.z - .050)) - .011, foot);
  let sill = box3(p - vec3f(0, LOW - .012, .012), vec3f(.612, .022, .088), .008);
  return min(min(min(board, band), bead), sill);
}
fn brass_d(q: vec3f) -> f32 {
  // A round plate, a neck, an oval knob, and a keyhole plate below.
  let k = q - vec3f(KNOB, 0.); let r = length(k.xy); let big = 1. + .75 * m.small;
  var d = smin(slab(r - .056 * big, abs(k.z) - .012, .006), slab(r - .020, abs(k.z - .04) - .05, .002), .022);
  let t = turn2(k.xy, knob_turn());
  d = min(d, ellipsoid(vec3f(t, k.z - .092), vec3f(.066, .050, .038) * big) * .9);
  let key_ = k - vec3f(0, -.150, 0);
  d = min(d, slab(ellipse(key_.xy, vec2f(.024, .040)), abs(key_.z) - .008, .004));
  // Three hinges: a plate on the leaf and a rolled knuckle with small caps.
  let y = q.y - clamp(round(q.y / .640), -1., 1.) * .640;
  let h = vec3f(q.x + LEAF.x + .002, y, q.z - .014);
  let pin = max(length(h.xz) - .0165, abs(h.y) - .072) + .1 * m.small;
  let caps = length(vec3f(h.x, abs(h.y) - .076, h.z)) - .0125 + .1 * m.small;
  let plate = slab(max(abs(h.x - .032) - .032, abs(h.y) - .066), abs(h.z + .012) - .005, .003) + .1 * m.small;
  return min(d, min(min(pin, caps), plate));
}
// The light of the room behind, a sheet in the doorway.
fn beyond(p: vec3f) -> f32 { return box3(p - vec3f(0, -.036, -.066), vec3f(.505, .920, .004), .001); }

fn parts(p: vec3f) -> vec4f { let q = leaf_at(p); return vec4f(leaf(q), surround(p), brass_d(q), beyond(p)); }
fn near(c: vec4f) -> f32 { return min(min(c.x, c.y), min(c.z, c.w)); }

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32, t: vec4f }

// Grain: u along the board, v across it. Dark pores, and the slow lines of the years.
fn grain(u: f32, v: f32) -> f32 {
  let bend_ = noise(vec2f(u * 1.7, v * 5.)) + .5 * noise(vec2f(u * 4.3 + 7., v * 11.));
  let years = .5 + .5 * sin(v * 95. + bend_ * 9.);
  let fine = noise(vec2f(u * 7., v * 150.)) + noise(vec2f(u * 16., v * 310.)) - 1.;
  return .55 * (years * years - .4) + .55 * fine + .5 * (noise(vec2f(u * 1.3 + 3., v * 9.)) - .5);
}
fn wood(g: f32, w: f32) -> vec3f {
  let k = 1. - m.small; let v = w + .17 * g * k;
  var c = mix(lin(0x32130Au), lin(0x6C3219u), sm(-.35, .26, v)); c = mix(c, lin(0x99502Au), sm(.18, .58, v));
  return mix(c, lin(0xCB8450u), sm(.56, 1.05, v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let t = h.t; let far = near(t) + .0004; let a = swing(); let on = sm(.0, .25, a);
  if (t.w < far) {
    let q = (p.xy - vec2f(.05, -.10)) / vec2f(.62, 1.05); let r = length(q);
    var c = mix(lin(0xFFFBE8u), lin(0xFFE9A8u), sm(.10, .60, r)); c = mix(c, lin(0xFFC24Eu), sm(.50, 1.15, r));
    return c;
  }
  let q = leaf_at(p);
  if (t.z < far) {
    let y = h.r.y - .35 * h.r.x;
    var v = mix(.16, .46, sm(-.95, -.15, y)); v = mix(v, .30, bump(y + .02, .26) * .6); v = mix(v, .80, sm(.05, .62, y)); v = mix(v, .55, sm(.70, 1., y));
    v += .45 * lamp(h.r, normalize(vec3f(-.55, .60, .58)), vec2f(.12, .10), .34);
    let k = (q.xy - KNOB - vec2f(0, -.150)) / 1.; let hole = min(length(k - vec2f(0, .010)) - .0085, box2(k + vec2f(0, .008), vec2f(.004, .015), .001));
    var c = gold(clamp(v, .05, .96)) * mix(vec3f(.40, .30, .18), vec3f(1), h.ao);
    // Screws in the hinge plates.
    let sy = q.y - clamp(round(q.y / .640), -1., 1.) * .640; let s = length(vec2f(q.x + LEAF.x - .042, abs(sy) - .040)) - .0085;
    if (q.x < -.3) {
      c = mix(c, gold(.62 + .35 * h.key + 2. * sy), .6 * step(.8, h.nl.z * cos(a) - h.nl.x * sin(a))); c *= mix(.45, 1., sm(.0, .004, abs(s))); }
    return mix(c, lin(0x1A0E06u), sm(.002, -.001, hole) * (1. - m.small));
  }
  // Lacquered wood: a broad soft sheen that wanders over it.
  let sweep = .85 * m.warm * sin(m.time * 1.5) + 1.1 * h.n.x;
  let along = p.x * .55 + p.y * .75 - .42 - sweep;
  let sheen = exp(-sq(along / .50));
  var w = h.key; var at = vec2f(0); var seam = 1.; var lit = 0.;
  if (t.x < far) {
    let d = panel(q.xy);
    // Two stiles and the middle one stand, the rails lie between them.
    let stand = abs(q.x) > .349 || (abs(q.x) < .062 && abs(q.y + .225) > .100 && q.y < .755 && q.y > -.740)
      || (d < 0. && (d < -.034 || d < abs(abs(q.x) - .2055) - .1434));
    // In text the panels are told by their tone.
    w -= m.small * sm(.010, -.010, d) * (.42 + .25 * sm(-.13, -.06, d) - .10 * q.y);
    let id = select(floor(q.x / .349 + .5) + 2., 6. + step(0., q.x) + 5. * step(-.23, q.y), d < 0.);
    at = select(vec2f(q.x + 3.1, q.y), vec2f(q.y + id * 1.7, q.x), stand);
    if (d > 0.) {
      let s1 = abs(abs(q.x) - .349); let s2 = select(min(abs(abs(q.y + .225) - .100), abs(abs(q.y - .0075) - .7475)), 1., abs(q.x) > .062);
      seam = mix(.55, 1., sm(.0, .0045, min(s1, s2)));
    }
    // The edge of the open leaf stands in the light.
    lit = on * step(LEAF.x - .004, q.x) * .9;
    w += .05 * hash(vec2f(id, 3.)) * step(d, 0.);
  } else {
    let e = max(abs(p.x) - OPEN_.x, p.y - OPEN_.y + .065);
    let side = abs(p.x) - OPEN_.x > p.y - OPEN_.y + .065;
    let sill = p.y < LOW + .010;
    at = select(vec2f(p.x + 1.3, p.y + p.z), vec2f(p.y + 5. + step(0., p.x) * 3., p.x + p.z), side && !sill);
    if (e > 0. && !sill && p.y > .5) { seam = mix(.5, 1., sm(.0, .004, abs(abs(p.x) - OPEN_.x - p.y + OPEN_.y - .065))); }
    w -= .17 + .15 * m.small;
    // Warm light on the inner sides and on the sill.
    lit = on * sm(.012, -.004, e) * sm(.06, -.02, p.z) + on * .55 * f32(sill) * step(.5, h.nl.y) * sm(.55, .3, abs(p.x));
  }
  w = w * .92 + .05 + .13 * sheen + .06 * p.y;
  var c = wood(grain(at.x, at.y), w) * seam;
  c += lin(0xE8A878u) * (.10 * sheen * sat(h.n.z)) * mix(.4, 1., h.ao);
  c += lin(0xFFD9A8u) * lamp(h.r, normalize(vec3f(-.35, .72, .55)), vec2f(.8, .10), .25) * .10;
  c *= mix(vec3f(.30, .22, .20), vec3f(1), h.ao);
  return mix(c, lin(0xFFC868u), sat(lit) * .75);
}

fn render(at: vec2f, px: f32) -> vec4f {
  // It steps back a little while the leaf comes forward.
  let s = m.squash; let back = 1. + .125 * sm(.1, 1.1, swing());
  let o = to_local(vec3f(0, 0, EYE));
  let d = to_local(normalize(vec3f(at.x * sqrt(s) * back, ((at.y + 1.) / s - 1.) * back, -EYE)));
  let d0 = to_local(normalize(vec3f(spot.at.x * sqrt(s) * back, ((spot.at.y + 1.) / s - 1.) * back, -EYE)));
  let wide = spot.r * back * 1.15 * max(sqrt(s), 1. / s);
  let none = min(i32(m.res) - 1, 0);
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, EYE - 1.3); var hit = false; var last = 1.;
  for (var i = 0; i < 120 + none; i++) {
    if (t > EYE + 1.) { break; }
    let h = near(parts(o + select(d, d0, beam) * t)) - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0005) { hit = true; break; }
    t += h; last = h;
  }
  // Out of steps in a narrow groove is a hit all the same.
  hit = hit || (!beam && last < .003);
  if (beam) { spot.start = 99.; }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = vec4f(0);
  for (var i = 0; i < 10 + none; i++) {
    let j = f32(i - 3); let far = .0096 * j * j + .01;
    let c = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0008;
    own = parts(p + select(select(nl * far, c, i < 4), vec3f(0), i == 9)); let v = near(own);
    if (i < 4) { g += c * v; if (i == 3) { nl = normalize(g); } }
    else if (i < 9) { shut += max(far * .8 - v, 0.) * k; k *= .65; }
  }
  let n = to_world(nl); let see = to_world(d);
  let h = Hit(p, nl, n, reflect(see, n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(-dot(n, see)), own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
