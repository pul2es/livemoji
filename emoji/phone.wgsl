//! name: Phone
//! char: 📱
//! kind: march
//! zoom: 1.06
//! turn: 0.42
//! poke: squash=-.5 flip=1.9

const STEP = .97;
const SIZE = vec2f(.490, .985);     // half of the body
const ROUND = .150;                 // its corners
const THIN = .056;                  // half its depth
const FRAME = .020;                 // metal seen from the front
const BLACK = .034;                 // black glass around the picture
fn black() -> f32 { return BLACK + .035 * m.small; }

fn buzz() -> f32 { let f = m.flip; return sm(0., .02, f) * sm(.24, .15, f); }
fn pose() -> mat3x3f {
  return rz(-.115 * (1. - m.small) + .018 * m.warm * sin(m.time * 2.) + .035 * buzz() * sin(m.flip * 190.)) * rx(.12 * (1. - .6 * m.small)) * ry(-.38 + .10 * m.small);
}
fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn body(p: vec3f) -> f32 { return slab(box2(p.xy, SIZE, ROUND), abs(p.z) - THIN, .016); }
// One long key on the right, two on the left.
fn side_keys(p: vec3f) -> f32 {
  let left = p.x < 0.;
  let y = select(p.y - .30, abs(p.y - .33) - .115, left); let half = select(.135, .088, left);
  let q = vec3f(abs(p.x) - SIZE.x, y, p.z);
  let d = box2(q.yz, vec2f(half, .021), .020);
  return slab(d, abs(q.x) - .015, .005);
}
fn map(p: vec3f) -> f32 { return min(body(p), side_keys(p)); }

// The screen goes dark for a moment and comes back.
fn lit() -> f32 { let f = m.flip; return 1. - sm(0., .03, f) * sm(.26, .14, f); }
// Size of the tile that is the i-th to appear.
fn pop(i: f32) -> f32 {
  if (m.flip < .10) { return 1.; }
  let t = sat((m.flip - .20 - i * .017) / .22); let u = 1. - t;
  return 1. - u * u * (1. - 3.2 * t);
}
fn paper(q: vec2f) -> vec3f {
  let w = q.y + .16 * sin(q.x * 3.2 + .6) + .20 * q.x;
  var c = mix(lin(0xF6B49Cu), lin(0xB983CFu), sm(-1.0, -.42, w));
  c = mix(c, lin(0x4F62C8u), sm(-.60, .15, w)); return mix(c, lin(0x1B2C78u), sm(.0, 1., w));
}
// White signs that belong to nobody.
fn sign_(k: i32, q: vec2f) -> f32 {
  let a = abs(q);
  switch k {
    case 0: { return length(q) - .46; }
    case 1: { return abs(length(q) - .38) - .10; }
    case 2: { return min(min(box2(q - vec2f(-.12, .32), vec2f(.36, .09), .08), box2(q, vec2f(.48, .09), .08)), box2(q - vec2f(-.2, -.32), vec2f(.28, .09), .08)); }
    case 3: { return smax(a.y * .866 + (q.x - .44) * .5, -.32 - q.x, .14); }
    case 4: { return min(box2(q - vec2f(-.34, -.20), vec2f(.10, .24), .06), min(box2(q - vec2f(0, -.08), vec2f(.10, .36), .06), box2(q - vec2f(.34, .02), vec2f(.10, .46), .06))); }
    case 5: { return max(length(q) - .47, .075 - min(seg(q, vec2f(0), vec2f(0, .29)), seg(q, vec2f(0), vec2f(.20, -.10)))); }
    case 6: { return max(length(q) - .46, .40 - length(q - vec2f(.24, .18))); }
    default: { return box2(turn2(q, .7854), vec2f(.30), .10); }
  }
}
fn hue(k: i32) -> vec2u {
  switch k {
    case 0: { return vec2u(0x7BE08Au, 0x2FAE55u); }
    case 1: { return vec2u(0xFFC766u, 0xF0913Au); }
    case 2: { return vec2u(0x7CCBFFu, 0x2F86E8u); }
    case 3: { return vec2u(0xFF9C98u, 0xE2505Cu); }
    case 4: { return vec2u(0xC8A2FFu, 0x8458E0u); }
    case 5: { return vec2u(0x7FE6E0u, 0x23A9B4u); }
    case 6: { return vec2u(0x59627Au, 0x262C3Eu); }
    default: { return vec2u(0xFFB3D4u, 0xE25F9Cu); }
  }
}
fn screen(q: vec2f, d: f32) -> vec3f {
  var c = paper(q);
  let few = m.small > .5;
  let cell = select(vec2f(.202, .232), vec2f(.270, .370), few); let n = select(vec2f(4., 5.), vec2f(3., 4.), few);
  let half = select(.074, .098, few); let top = select(.605, .560, few);
  let dock = !few && q.y < -.56;
  // The dock is a pane of frosted glass.
  if (!few) {
    let b = box2(q - vec2f(0, -.735), vec2f(.398, .120), .085);
    c = mix(c, mix(c, vec3f(1), .34), sat(.5 - b / .005));
    let o = vec2f(abs(q.x), q.y + .535); let dots = min(length(vec2f(o.x - .042, o.y)), length(o));
    c = mix(c, vec3f(1), sat(.5 - (dots - .0105) / .005) * select(.45, .95, abs(q.x) < .02));
  }
  let col = clamp(floor(q.x / cell.x + n.x * .5), 0., n.x - 1.);
  let row = select(clamp(round((top - q.y) / cell.y), 0., n.y - 1.), 5., dock);
  let mid = vec2f((col + .5 - n.x * .5) * cell.x, select(top - row * cell.y, -.735, dock));
  let k = i32(col * 3. + row * 2.) % 8;
  let s = max(pop(row * 4. + col), .01); let t = (q - mid) / s / half;
  let b = box2(t, vec2f(1), .46) * half * s;
  if (s > .05) {
    let two = hue(k); let y = sm(1., -1., t.y);
    let glow = m.warm * (.5 + .5 * sin(m.time * 3. - (col + row) * .8));
    c *= mix(1., .80, exp(-max(box2(t + vec2f(0, .16), vec2f(1), .46) * half, 0.) / .018) * f32(!few));
    c += lin(two.x) * glow * exp(-max(b, 0.) / .022) * .35;
    var a = mix(lin(two.x), lin(two.y), y) * (1. + .22 * glow);
    if (!few) { a = mix(a, vec3f(1), sat(.5 - sign_((k * 3 + i32(row) * 5 + 4) % 8, t) * half * s / .005) * .94); }
    c = mix(c, a, sat(.5 - b / .005));
  }
  return c;
}
fn metal(v: f32) -> vec3f {
  var c = mix(lin(0x33363Cu), lin(0x777B83u), sm(.0, .42, v)); c = mix(c, lin(0xB2B6BDu), sm(.35, .72, v));
  return mix(c, lin(0xF0F2F4u), sm(.70, 1.02, v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let e = box2(p.xy, SIZE, ROUND); let px = .005;
  if (side_keys(p) < body(p)) { return metal(.42 + .42 * h.key + .1 * p.y) * mix(vec3f(.30, .30, .34), vec3f(1), h.ao); }
  let front = h.nl.z > .5;
  // Satin metal: broad soft steps, fine lines along the frame.
  let along = p.y + p.x;
  let line = (noise(vec2f(along * 2., p.z * 420.)) - .5) * .07 * (1. - m.small);
  var v = .30 + .44 * h.key + .14 * p.y + .16 * bump(p.y - .50, .22) - .14 * bump(p.y + .15, .3) + line;
  v = smax(v, .34 + .06 * p.y, .16);
  var c = metal(v);
  // The polished bevel towards the glass takes a line of light.
  c = mix(c, metal(.70 + .30 * dot(h.n.xy, vec2f(-.4, .8))), sm(.25, .6, h.nl.z) * sm(.99, .8, h.nl.z));
  if (!front) {
    // Seams of the aerials, and on the lower edge the socket.
    c = mix(c, lin(0x4C5057u), sat(.5 - (abs(abs(p.y) - .74) - .010) / px) * step(.7, abs(h.nl.x)) * (1. - m.small));
    if (h.nl.y < -.7) { c = mix(c, lin(0x0A0B0Eu), sat(.5 - box2(p.xz, vec2f(.085, .020), .020) / px)); }
    return c * mix(vec3f(.4), vec3f(1), h.ao);
  }
  let rim = FRAME + .016 * m.small; let g = e + rim;

  var k = mix(lin(0x050608u), lin(0x101216u), sm(-.8, .9, p.y));
  let s = box2(p.xy, SIZE - rim - black(), max(ROUND - rim - black(), .03));
  k = mix(k, screen(p.xy, s) * (1. + .10 * m.warm), sat(.5 - s / px) * lit());
  // The eye of the front camera.
  let y = p.xy - vec2f(0, .845); let r = length(y);
  var eye = mix(lin(0x020306u), lin(0x24324Eu), bump(r - .0165, .004));
  eye = mix(eye, lin(0x6E9AE0u), sm(.0075, .003, length(y - vec2f(-.005, .007))));
  k = mix(k, eye, sat(.5 - (r - .027) / px) * (1. - m.small));
  // One sheet of light with a slanted edge; it slides when the thing is touched or turned.
  let x = p.x + .52 * p.y - .30 - m.look.x * .9 - .28 * m.warm * sin(m.time * 1.7);
  let sheet = sat(.5 + x / .008) * mix(.25, 1., sm(-.5, 1., p.y)) * sm(1.0, .0, x);
  k += (vec3f(1) - k) * lin(0x6E7480u) * sheet * mix(.62, .50, lit());
  // The glass ends in a fine rounded edge.
  k += lin(0x9AA2B0u) * bump(g + .009, .005) * sm(-.6, 1., p.y - p.x) * .7 * (1. - m.small);
  c = mix(c, metal(.12), pow(h.edge, 3.) * .35);
  return mix(c, k, sat(.5 - g / px));
}
