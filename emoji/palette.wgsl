//! name: Artist palette
//! char: 🎨
//! kind: march
//! zoom: 1.06
//! turn: 0.40
//! idle: 1
//! poke: act=6 flip=1.5

const STEP = .8;
const THIN = .040;      // half the thickness of the wood
fn pose() -> mat3x3f {
  let sway = m.warm * vec2f(sin(m.time * 1.7), sin(m.time * 1.3 + 1.) - .84);
  return rz(-.10 + .03 * sway.x + .25 * m.act) * rx(-.50 + .05 * sway.y - .5 * m.act) * ry(.16 + .06 * sway.x) * rz(-.42);
}
// The dabs lie on an oval, from green over blue, violet, red and orange to yellow.
const RING = vec2f(.75, .565);
const DEEP = array<u32, 6>(0x0B6B1Cu, 0x0A3FA8u, 0x3B1287u, 0x9C0B1Eu, 0xC04A00u, 0xC98300u);
const BODY = array<u32, 6>(0x35C23Cu, 0x1A86F0u, 0x7A35D6u, 0xEE2B32u, 0xFF8412u, 0xFFCB14u);
const PALE = array<u32, 6>(0xA6F29Au, 0x7CCBFFu, 0xBE8CFBu, 0xFF8D86u, 0xFFBE6Au, 0xFFEE80u);

// The board from above: an oval with a bay cut into its lower side.
fn outline(p: vec2f) -> f32 {
  let q = vec2f(p.x, p.y + .10 * p.x * p.x - .04);
  var d = ellipse(q, vec2f(1.03, .82));
  // The bay runs in slantwise, like the one a hand has worn.
  d = smax(d, -(seg(p, vec2f(.14, -.60), vec2f(.05, -1.1)) - .150 - .25 * sq(min(p.y + .60, 0.))), .17);
  return d;
}
fn hole(p: vec2f) -> f32 { return length(turn2(p - vec2f(.43, -.26), .35) * vec2f(.76, 1.)) - .125 - .02 * m.small; }
fn board(p: vec3f) -> f32 {
  let w = vec2f(smax(outline(p.xy), -hole(p.xy), .02), abs(p.z) - THIN - .012 * m.small) + .018;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .018;
}
// How high a dab is in its jump, and how much it is drawn out.
fn jump(i: f32) -> vec2f {
  let t = clamp((m.flip * 1.5 - .07 * i) / .55, 0., 2.); let u = fract(t); let hump = u * (1. - u);
  return select(vec2f(0., 1. - 2.2 * hump * (1. - 2. * u)), vec2f(1.36 * hump, 1. + 3.2 * hump * (1. - 2. * u)), t < 1.);
}
// Which dab is near, and how far the ground of the next one is at least.
fn nearest(p: vec3f) -> vec2f {
  let q = (p.xy - vec2f(.02, -.02)) / RING;
  let a = atan2(q.x * .848 + q.y * .530, q.y * .848 - q.x * .530) / .817 + 2.5;
  let k = clamp(round(a), 0., 5.);
  return vec2f(k, length(q) * .46 * max(.5 - abs(a - k), 0.) + select(.10, 9., m.flip >= 1.));
}
fn dab(at: vec3f, i: f32) -> f32 {
  // Not quite evenly laid.
  let odd = sin((i - 1.) * 1.57); let place = 2.129 - (i - 2.5) * .817 - .10 * odd;
  let u = vec2f(cos(place), sin(place)); let v = at.xy - vec2f(.02, -.02) - RING * u;
  let j = jump(i); let size = (1. - .03 * odd) * (1. + .18 * m.small);
  let wide = 1. / sqrt(j.y);
  var q = vec3f(vec2f(dot(v, u.yx * vec2f(1., -1.)), dot(v, u)) / wide, (at.z - THIN - j.x) / j.y) / size;
  let s = q.xy * 13. + (i * 1.9 + 2.5) * vec2f(3., 5.);
  q = vec3f(q.x + (i - 2.2) * .55 * q.y * q.y + .013 * sin(s.y), q.y + .017 * sin(s.x + 1.), q.z);
  var d = ellipsoid(q - vec3f(0, 0, .015), vec3f(.205, .165, .075));
  // A fold laid over it, that ends in a drawn peak.
  d = smin(d, length(vec3f(turn2(q.xy - vec2f(-.02, .015), .5), q.z - .07) * vec3f(.58, 1., 1.17)) - .070, .045);
  let a = vec3f(.02, .0, .10); let b = vec3f(.085, .045, .165); let e = b - a; let f = sat(dot(q - a, e) / dot(e, e));
  d = smin(d, length(q - a - e * f) - mix(.042, .010, f), .05);
  d -= .005 * sin(dot(q.xy, vec2f(38., 22.)) + 1.5 * s.x) * sm(.02, .07, q.z);
  return d * size * min(j.y, wide);
}
fn map(p: vec3f) -> f32 { let k = nearest(p); return min(board(p), min(dab(p, k.x), k.y)); }

fn shade(h: Hit) -> vec3f {
  let p = h.p; let wood = board(p) < .001;
  if (!wood) {
    let i = i32(nearest(p).x);
    let deep = lin(DEEP[i]); let pale = lin(PALE[i]);
    var c = mix(deep, lin(BODY[i]), sm(-.55, .45, h.key)); c = mix(c, pale, sm(.50, 1., h.key) * .55);
    c = mix(c, deep, pow(h.edge, 3.) * .5);
    c = mix(c, mix(pale, vec3f(1), .45), lamp(h.r, normalize(vec3f(-.45, .75, .55)), vec2f(.30, .16), .20) * .8);
    return c * mix(deep / max(lin(BODY[i]), vec3f(.02)) * .6 + .2, vec3f(1), h.ao);
  }
  let face = sm(.6, .9, h.nl.z);
  // Grain: long lines that swing around a heart, and fine pores along them.
  let g = p.xy; let y = g.y + .10 * sin(g.x * 2.2 + .6) + .025 * sin(g.x * 5.1 + g.y * 7.);
  let grain = (.6 * noise(vec2f(g.x * 1.1, y * 15.)) + .4 * noise(vec2f(g.x * 6., y * 75.)) - .5) * (1. - m.small);
  let far = .5 + .5 * clamp(dot(h.p.xy, to_local(vec3f(-.4, .8, 0.)).xy), -1., 1.);
  var top = mix(lin(0xB56E22u), lin(0xD9963Au), sm(.05, .55, far)); top = mix(top, lin(0xEDB85Eu), sm(.45, 1., far));
  top *= 1. + .40 * grain;
  var side = mix(lin(0x5B2C0Cu), lin(0x9C5A20u), sm(-.7, .5, h.key)) * (1. + .25 * grain);
  var c = mix(side, top, face);
  // The lacquer gathers light on the edge that looks up.
  c = mix(c, lin(0xF9DA9Au), bump(h.nl.z - .72, .22) * sm(.35, .95, h.key) * .75);
  // Paint lies on the wood and shades it.
  let above = p + to_local(vec3f(-.10, .42, .22)) * .14; let sh = dab(above, nearest(above).x);
  c *= mix(lin(0xB07A50u), vec3f(1), sm(-.03, .06, sh) * face + 1. - face);
  return c * mix(vec3f(.42, .28, .20), vec3f(1), sat(h.ao * 1.25));
}
