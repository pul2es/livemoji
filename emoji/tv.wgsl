//! name: Television
//! char: 📺
//! kind: free
//! zoom: 1.075
//! turn: 0.36
//! poke: squash=-.7 flip=2.3

const STEP = .92;
const KEY = vec3f(-.40, .76, .51);
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const MID = vec2f(0, -.255);        // middle of the case
const SIZE = vec2f(.965, .590);
const DEEP = .300;                  // half its depth
const WALL = .062;                  // thickness of the wood in front
const TUBE = vec2f(-.255, -.255);   // middle of the screen
const VIEW = vec2f(.560, .430);     // half of the glass
const PANEL = .655;                 // x of the middle of the right side
fn pose() -> mat3x3f { return rz(.012 * m.warm * sin(m.time * 2.)) * rx(.17) * ry(-.27); }
fn round_(q: vec2f, e: f32) -> f32 { let w = q + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn case_(p: vec3f) -> f32 {
  let b = box2(p.xy - MID, SIZE, .085);
  let shell = round_(vec2f(b, abs(p.z) - DEEP), .022);
  // The front lies in a frame of wood.
  return smax(shell, -max(b + WALL, DEEP - .045 - p.z), .010);
}
// The glass, a pillow whose sides bow outwards.
fn view(q: vec2f) -> f32 {
  let u = q / VIEW; let v = abs(u); let k = pow(v.x * v.x * v.x + v.y * v.y * v.y, 1. / 3.);
  return (k - 1.) * mix(VIEW.x, VIEW.y, v.y / max(v.x + v.y, 1e-3));
}
fn glass(p: vec3f, d: f32) -> f32 {
  let u = (p.xy - TUBE) / VIEW;
  let z = p.z - (DEEP - .075) - .125 * (1. - .5 * dot(u, u));
  return max(max(d, z), DEEP - .16 - p.z) * .8;
}
// A bright frame holds it.
fn bezel(p: vec3f, d: f32) -> f32 {
  return length(vec2f(d - .012, (p.z - DEEP + .040) * .8)) - .026;
}
fn knob_at(p: vec3f) -> vec3f { let y = p.y + .255; return vec3f(p.x - PANEL, abs(y - .235) - .105, p.z - DEEP + .02); }
fn knobs(p: vec3f) -> f32 {
  let k = knob_at(p); let r = length(k.xy);
  return round_(vec2f(r - .072 - .05 * max(-k.z + .06, 0.), abs(k.z) - .068), .012);
}
fn feet(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x) - .70, p.y + .900, abs(p.z) - .17);
  let r = length(q.xz) - .050 - .25 * q.y; return max(r, abs(q.y) - .070) * .9;
}
fn rods(p: vec3f) -> f32 {
  let a = vec3f(-.10, .33, -.05); let q = vec3f(abs(p.x - a.x), p.y - a.y, p.z - a.z);
  let tip = vec3f(.42, .60, 0.); let t = sat(dot(q, tip) / dot(tip, tip));
  let rod = length(q - tip * t) - mix(.013, .0085, step(.52, t)) - .018 * m.small;
  let foot = max(length(vec3f(q.x, (q.y + .01) * 1.15, q.z)) - .105, -q.y);
  return min(min(rod, length(q - tip) - .021 - .012 * m.small), foot);
}
// How far each part is from the point asked last.
var<private> part: vec4f; var<private> more: vec2f;
fn map(p: vec3f) -> f32 {
  let v = view(p.xy - TUBE);
  part = vec4f(case_(p), glass(p, v), bezel(p, v), knobs(p)); more = vec2f(feet(p), rods(p));
  return min(min(min(part.x, part.y), min(part.z, part.w)), min(more.x, more.y));
}
fn three(w: f32, a: vec3f, b: vec3f, c: vec3f) -> vec3f { return mix(mix(a, b, sm(.0, .55, w)), c, sm(.50, 1., w)); }
// Oiled walnut; a runs along the grain, b across it.
fn walnut(a: f32, b: f32, w: f32) -> vec3f {
  let big = 1. - m.small;
  let bend = b + .030 * sin(a * 2.3 + 1.) + .05 * (noise(vec2f(a * 1.6, b * 3.)) - .5);
  let rings = noise(vec2f(a * .9, bend * 26.)); let fine_ = noise(vec2f(a * 5., bend * 120.));
  var c = three(w, lin(0x2A130Bu), lin(0x733C22u), lin(0xAC6C44u));
  c = mix(c, c * vec3f(.42, .34, .30), sm(.45, .85, rings) * .75 * big);
  return c * (1. + (fine_ - .5) * .34 * big);
}
fn metal(r: vec3f) -> vec3f {
  let y = r.y - .30 * r.x;
  var c = mix(lin(0x5A4C38u), lin(0xB7A588u), sm(-.25, -.95, y)); c = mix(c, lin(0x30281Eu), bump(y + .16, .17) * .8);
  c = mix(c, lin(0xF1E8D2u), sm(-.04, .30, y)); c = mix(c, lin(0xA59A86u), sm(.50, .95, y));
  return mix(c, lin(0xFFFCF2u), lamp(r, normalize(vec3f(-.55, .55, .62)), vec2f(.50, .10), .18) * .9);
}
// The picture: a line that opens to bars and closes to a dot.
fn picture(u: vec2f) -> vec3f {
  let f = m.flip; if (f >= 1.) { return vec3f(0); }
  let wide = sm(.03, .10, f) * mix(1., .012, sm(.78, .84, f)); let high = mix(.012, 1.2, sm(.11, .20, f)) * mix(1., .010, sm(.72, .79, f));
  let on = sm(.02, .04, f) * sm(.97, .84, f);

  // Seven bars, bright to dark: green, red and blue switch at their own pace.
  let i = 7. - clamp(floor((u.x * .5 + .5) * 7.), 0., 6.);
  let bits = step(vec3f(.5), fract(vec3f(i, i * .5, i * .25) * .5 + .001)).yzx;
  var c = mix(vec3f(.24, .25, .25), vec3f(.76, .70, .60), bits) * mix(.85, 1., i / 7.);
  if (u.y < -.52) { c = mix(lin(0x20242Eu), lin(0xE8E6E0u), sat(u.x * .5 + .5)); }
  let thin = 1. - sm(.05, .5, wide * high);
  let half = max(vec2f(wide, high) * VIEW, vec2f(.008)); let d = box2(u * VIEW, half, min(half.y, .02));
  c = mix(c, vec3f(.90, .97, 1.) * 1.4, thin) * sat(.5 - d / .006);
  return (c * (1. + .5 * bump(f - .15, .05)) + vec3f(.45, .62, .85) * exp(-max(d, 0.) / .045) * thin * .7) * on;
}
fn tube(p: vec3f, h: Hit) -> vec3f {
  let q = p.xy - TUBE; let u = q / VIEW; let d = view(q); let big = 1. - m.small;
  let n = normalize(vec3f(u.x * .42, u.y * .46, 1.));
  // Dark green grey; the bright room bends over its upper half and melts downwards.
  let v = u.y + .22 * u.x * u.x - .10 * u.x;
  var c = mix(lin(0x0B0F11u), lin(0x2E3A3Du), sm(-.95, .25, v)); c = mix(c, lin(0x72898Bu), sm(.0, .72, v));
  c = mix(c, lin(0xD3E8E5u), sm(.42, 1.02, v) * .92);
  // The far side takes a little light from the floor.
  c += lin(0x55676Bu) * exp(-sq((d + .055) / .030)) * sm(-.2, -.9, u.y) * .35;
  let line = .5 + .5 * sin(p.y * 260. - m.time * 5.);
  c += lin(0x6FA8B8u) * m.warm * (.10 + .10 * line * big) * sm(1.05, .1, length(u)) * (1. + .25 * sin(m.time * 7.));
  let s = picture(u) * mix(1., .86 + .14 * line, big);
  c = mix(c, s + c * .35, sat(max(s.x, max(s.y, s.z)) * 1.6)) ;
  c *= mix(.22, 1., sm(.004, -.060, d));
  return c;
}
fn cloth(q: vec2f) -> vec3f {
  let big = 1. - m.small; let g = q * vec2f(230., 74.); let row = floor(g.y);
  let w = sin(g.x + 3.1416 * (row % 2.)) * .5 + .5; let v = abs(fract(g.y) - .5) * 2.;
  var c = mix(lin(0x8F7850u), lin(0xD8C59Au), sat(.25 + .55 * w * (1. - v)));
  return mix(lin(0xB7A075u), c, big);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = p.xy - MID; let px = .005; let big = 1. - m.small;
  let gl = part.y; let bz = part.z; let kn = part.w; let ft = more.x; let rd = more.y;
  let lo = min(min(min(part.x, gl), min(bz, kn)), min(ft, rd));
  let ao = mix(vec3f(.36, .26, .22), vec3f(1), h.ao); let w = sm(-.65, 1., h.key);
  if (lo == gl) { return tube(p, h); }
  let shine = metal(h.r);
  if (lo == bz || lo == rd) { return shine * ao * (1. - .55 * m.small * f32(lo == rd)); }
  if (lo == ft) { return three(w, lin(0x1A0A05u), lin(0x4E2612u), lin(0x8A5230u)) * ao; }
  if (lo == kn) {
    let k = knob_at(p); let r = length(k.xy); let a = atan2(k.y, k.x); let upper = p.y > -.02;
    if (h.nl.z < .6) { return shine * mix(.45, 1.1, sm(-.5, .5, cos(a * 28.))) * ao; }
    // Turned face: light spreads in two fans.
    let t = select(.9, .3, upper) + 1.2 * sm(.0, .06, m.flip) * sm(.85, .76, m.flip);
    var c = mix(lin(0x8B7F6Cu), lin(0xF6F0E0u), pow(.5 + .5 * cos(2. * (a - 2.2)), 2.));
    c *= 1. - .30 * bump(r - .056, .004) * big;
    let v = turn2(k.xy, t); let mark = box2(v - vec2f(0, .032), vec2f(.0065 + .008 * m.small, .024), .004);
    return mix(c, lin(0x3A2414u), sat(.5 - mark / px)) * ao;
  }
  let b = box2(q, SIZE, .085);
  // Where the grain runs: along, across, and how much light falls.
  let side = abs(h.nl.x) > .7; let o = abs(q) - SIZE; let rail = o.y > o.x;
  let inside = b < -WALL + .004 && h.nl.z > .6 && p.z < DEEP - .02;
  var g = vec3f(p.x + 7., p.z * 1.4, w);
  if (side) { g = vec3f(p.z + 1., p.y, w * .9 + .06); }
  if (h.nl.z > .6) { g = select(vec3f(p.y + 5., p.x, w * .95), vec3f(p.x, p.y + 2., w * .95), rail); }
  if (inside) { g = vec3f(p.x + 3., p.y, .42 + .3 * q.y); }
  var wood = walnut(g.x, g.y, g.z);
  if (inside) {
    // The front: ivory paint around the tube, cloth on the right.
    var c = mix(lin(0xB3A88Cu), lin(0xE6DDC4u), sm(-.55, .55, q.y)) ;
    let s = box2(p.xy - vec2f(PANEL, -.505), vec2f(.200, .230), .022);
    let f = box2(p.xy - vec2f(PANEL, -.255), vec2f(.228, .508), .035);
    c = mix(c, wood, sat(.5 - f / px));
    c = mix(c, lin(0xD9C48Eu) * (.75 + .4 * sm(-.5, .3, q.y)), sat(.5 - (abs(f) - .005) / px));
    c = mix(c, cloth(p.xy - vec2f(PANEL, 0)), sat(.5 - s / px));
    c *= mix(1., .45, sm(-.05, .0, s) * step(s, 0.) * sm(-.3, .1, p.y + .40));
    c = mix(c, c * .45, bump(s - .012, .010) * step(.0, s) * sm(-.002, -.01, f));
    c = mix(c, lin(0xD9C48Eu) * (.75 + .4 * sm(-.5, .3, q.y)), sat(.5 - (abs(s) - .0055) / px));
    // Glow of the picture on the paint.
    c += vec3f(.8, .95, 1.) * .16 * sm(.12, .2, m.flip) * sm(.80, .72, m.flip) * exp(-max(view(p.xy - TUBE), 0.) / .10);
    return c * ao * mix(.55, 1., sm(.0, .05, -b - WALL));
  }
  // Wood: around the front it follows each rail, with mitred corners.
  var c = wood * (1. - .35 * bump(o.x - o.y, .004) * step(.6, h.nl.z) * big);
  // The lacquer: one light line along the upper edges.
  c += lin(0xE8A070u) * bump(h.r.y - .77, .13) * sm(-.1, .3, h.r.z) * .40;
  c = mix(c, lin(0x1E0A04u), pow(h.edge, 4.) * .35);
  return c * ao;
}
// A lean marcher: the field is written out once for the way and once for the looks.
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, 0.); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  let steps = 130 + none;
  for (var i = 0; i < steps; i++) {
    if (t > 4.) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * STEP;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    near = h; if (h < .0005) { break; }
    t += h;
  }
  if (near > .01) { return vec4f(0); }
  let p = o + d * t;
  // The slope from four looks around the point, then the open air above it from five.
  // The last look, at the point itself, leaves behind which part it is.
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let looks = 10 + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0007, i < 4) * f32(i < 9));
    if (i < 4) { g += c * h; } else if (i < 9) { ao += max(far - h, 0.) * k; k *= .65; }
  }
  let w = to_world(n);
  let h = Hit(p, n, w, reflect(vec3f(0, 0, -1), w), dot(w, normalize(KEY)), sat(1. - 3.2 * ao), 1. - sat(w.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
