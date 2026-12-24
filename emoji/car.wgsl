//! name: Car
//! char: 🚗
//! kind: free
//! zoom: 1.09
//! turn: 0.42
//! idle: 5
//! poke: squash=-1.2 hop=1.5 act=3 flip=1.5

const STEP = .85;
const AXLE = vec2f(.605, -.335);
const TYRE = .222;
const LAMP = vec3f(-.86, -.08, .385);
fn pose() -> mat3x3f { return ry(0.); }

// The click: back a little, a leap forward (to the left), and it rolls home.
fn leap() -> f32 { let f = m.flip; return .030 * sm(0., .12, f) - .078 * sm(.12, .36, f) + .048 * sm(.5, .96, f); }
fn flash() -> f32 { let f = m.flip; return sm(.10, .15, f) * sm(.32, .26, f) + sm(.38, .42, f) * sm(.66, .54, f); }
var<private> ride: vec3f;
// The body rides on springs above the wheels.
fn sprung(p: vec3f) -> vec3f {
  if (ride.z == 0.) {
    ride = vec3f(.008 * m.warm * sin(m.time * 9.1), .012 * m.warm * sin(m.time * 6.3) - .03 * m.act, 1.);
  }
  let y = p.y + .3 - ride.x;
  return vec3f(p.x - ride.y * y, y + ride.y * p.x - .3, p.z);
}
// A line that swells by a large circle: through a, facing n.
fn bow(p: vec2f, a: vec2f, n: vec2f, r: f32) -> f32 { return length(p - a + n * r) - r; }
// From bumper to bumper; the bonnet falls towards the nose.
fn lower(p: vec2f) -> f32 {
  let f = max(-p.x - .3, 0.); let r = select(.30, .26, p.x < 0.);
  let e = vec2f(abs(p.x) - .99, p.y - .125 + .26 * f * f) + r;
  return smax(length(max(e, vec2f(0))) + min(max(e.x, e.y), 0.) - r, -.43 - p.y, .15);
}
fn cabin(p: vec2f) -> f32 {
  let front = bow(p, vec2f(-.315, .285), vec2f(-.731, .682), 2.2);
  let back = bow(p, vec2f(.80, .29), vec2f(.83, .558), .95);
  let top = bow(p, vec2f(.20, .53), vec2f(0., 1.), 2.6);
  return smax(smax(front, top, .16), back, .20);
}
fn side(p: vec2f, cab: f32) -> f32 { return smin(lower(p), smax(cab, .02 - p.y, .1), .11); }
// Out of the skin along the axis of the lamp: across it, up, and forward.
fn lamp_at(p: vec3f) -> vec3f {
  let l = vec3f(p.x, p.y, abs(p.z)) - LAMP;
  return vec3f(dot(l, vec3f(.792, 0., .610)), dot(l, vec3f(.110, .983, -.143)), dot(l, vec3f(-.600, .180, .779)));
}
fn lamp_dome(p: vec3f) -> f32 { return (length(lamp_at(p) * vec3f(1., 1., 2.4)) - .088) / 2.4; }
fn map(at: vec3f) -> f32 {
  let p = sprung(at); let z = abs(p.z);
  let w = vec2f(abs(at.x) - AXLE.x, at.y - AXLE.y); let r = length(w);
  let wide = .45 - .045 * sm(-.01, .11, p.y) - .16 * max(p.y - .1, 0.) - .22 * sq(min(p.y + .06, 0.)) - .05 * sq(p.x * p.x)
    + .026 * bump(r - .25, .042);
  let cab = cabin(p.xy); let d2 = side(p.xy, cab);
  var body = smax(d2, z - wide, .16);
  // The bumper is the skin once more, a little thicker.
  body = min(body, smax(body - .020, length(vec2f(max(.91 - abs(p.x), 0.), p.y + .265)) - .034, .03));
  body = min(body, lamp_dome(p));
  let hole = max(r - TYRE - .020, .15 - z);
  body = smax(body, -hole, .02);
  body = min(body, box3(vec3f(p.x + .395 - .25 * (p.y - .17), p.y - .17, z - .455), vec3f(.052, .042, .045), .034));
  let t = vec2f(r - TYRE, abs(z - .33) - .10 + .035 * sm(.150, .135, r)) + .045;
  return min(body, length(max(t, vec2f(0))) + min(max(t.x, t.y), 0.) - .045);
}

fn four(v: f32, a: vec4f, b: vec4f) -> vec4f { let t = clamp((v - a) / (b - a), vec4f(0), vec4f(1)); return t * t * (3. - 2. * t); }
// Red lacquer from its deep foot (0) to its light (1).
fn lacquer(v: f32) -> vec3f {
  let k = four(v, vec4f(.0, .20, .48, .74), vec4f(.28, .52, .76, 1.02));
  return mix(mix(mix(mix(lin(0x5E0210u), lin(0xA80617u), k.x), lin(0xDE1420u), k.y), lin(0xF4352Eu), k.z), lin(0xFF8576u), k.w);
}
// All the steel of the car: dark below (-1), a white light, sky above (1).
fn bright(u: f32) -> vec3f {
  let k = four(u, vec4f(-1.1, -.35, .55, 0.), vec4f(-.1, .45, 1.1, 1.));
  return mix(mix(mix(lin(0x5A6068u), lin(0xB9C0C8u), k.x), lin(0xF8FAFBu), k.y), lin(0xC3CBD4u), k.z);
}
fn shade(at: vec3f, nl: vec3f, n: vec3f, ao: f32, e: f32) -> vec3f {
  let p = sprung(at); let z = abs(p.z); let fine = 1. - m.small;
  let w = vec2f(abs(at.x) - AXLE.x, at.y - AXLE.y); let r = length(w); let wheel = r < TYRE + .004;
  var c = lacquer(.44 + .52 * n.y - .16 * n.x + .20 * (p.y + .05) - .2 * pow(1. - sat(n.z), 3.) - .6 * (1. - ao));
  // One clean light along the shoulder.
  let along = p.y - .072 + .05 * p.x * p.x;
  c += lin(0xFF9C8Cu) * .55 * exp(-sq(along / select(.022, .010, along > 0.))) * sm(-.86, -.45, p.x) * sm(.92, .5, p.x) * step(.3, z);
  // The door, its handle, and a little shade below that.
  let door = box2(p.xy - vec2f(-.03, -.09), vec2f(.31, .27), .08);
  let grip = vec2f(p.x - clamp(p.x, .15, .22), p.y - .012);
  let pane = smax(smax(cabin(p.xy) + .070, .135 + .02 * p.x - p.y, .06), .022 - abs(p.x - .30 - .22 * (p.y - .2)), .03);
  let ends = smax(smax(z - .24, .18 - p.y, .06), p.y - .43, .06);
  let g = select(pane, ends, z < .285);
  let tail = length((p.xy - vec2f(.965, -.06)) * vec2f(1.6, 1.)) - .058 + 2. * max(.20 - z, 0.);
  let paint = fine * step(.3, z) * step(.02, g);
  c *= 1. - .62 * paint * bump(door, .0055) - .4 * paint * sm(.020, .008, length(grip + vec2f(0., .010)));
  c += lin(0xFF6A5Au) * .12 * paint * bump(door + .010, .005);
  c = mix(c, lin(0x1A0A0Eu), max(sm(-.5, -.8, nl.y), step(r, TYRE + .018)));
  // Glass in a dark seal, with one sheet of light.
  let y = four(p.y, vec4f(.10, .30, 0., -.12), vec4f(.36, .52, 1., 0.));
  let on = clamp(.5 - vec4f(g - .016, g, abs(p.x - .75 * p.y + .22) - .07, tail - .010) / e, vec4f(0), vec4f(1));
  var glass = mix(mix(lin(0x1B566Au), lin(0x55AEBCu), y.x), lin(0xB4E8E8u), y.y);
  glass = mix(glass, lin(0xD4F4F3u), .30 * on.z);
  c = mix(mix(c, lin(0x15181Cu), on.x), glass, on.y);
  c = mix(mix(c, lin(0x3A040Au), on.w), mix(lin(0x8A0612u), lin(0xFF7048u), y.w), sat(.5 - tail / e));
  // Tyres.
  let lit = dot(vec2f(at.x - AXLE.x * sign(at.x), w.y), vec2f(-.47, .88));
  let rubber = mix(lin(0x17181Au), lin(0x3E4044u), sm(-.11, .22, w.y)) + lin(0x7A7E84u) * .8 * sm(.04, .19, lit) * bump(r - .196, .012);
  c = select(c, rubber * mix(.45, 1., sm(TYRE, TYRE - .028, r)), wheel);
  // Steel: bumper, handle, ring of the lamp, discs.
  let l = lamp_at(p); let lr = length(l.xy);
  let bar = length(vec2f(max(.91 - abs(p.x), 0.), p.y + .265)) < .033;
  let lamp_on = lamp_dome(p) < .0015;
  let grips = paint * sat(.5 - (length(grip) - .012) / e);
  let disc = sat(.5 - (r - .134 + .014 * m.small) / e) * step(.36, abs(at.z));
  let cap = sat(.5 - (r - .044) / e);
  var u = mix(-lit * 10. - .1, lit * 9., sm(.108, .116, r)); u = mix(u, lit * 18., cap);
  u = select(u, (l.y - .4 * l.x) * 13., lamp_on); u = select(u, (p.y + .265) / .033, bar); u = select(u, grip.y * 80., grips > 0.);
  let metal = select(max(grips, max(f32(bar), f32(lamp_on))), disc, wheel);
  c = mix(c, bright(u), metal);
  // Holes of the disc, folded to one.
  let a = turn2(vec2f(at.x - AXLE.x * sign(at.x), w.y), leap() / TYRE - m.phase);
  var q = abs(a); q -= 2. * max(dot(q, vec2f(-.5, .866)), 0.) * vec2f(-.5, .866);
  let hole = sat(.5 - (length(q - vec2f(.078, 0.)) - .0165) / e) * fine;
  c = select(c, mix(c, lin(0x2A2D31u), hole) * (1. - .45 * disc * bump(r - .047, .006)), wheel);
  // The lens.
  var lens = mix(lin(0x8FA6B4u), lin(0xE2ECF0u), sm(-.06, .05, l.y - .3 * l.x));
  lens = mix(lens, lin(0xFBFDFDu), sm(.004, -.004, length(l.xy - vec2f(-.016, .020)) - .022));
  lens = mix(lens, mix(lin(0xFFC93Cu), lin(0xFFF6C0u), sm(.07, .0, lr)), sat(flash()));
  return mix(c, lens, sat(.5 - (lr - .066) / e) * f32(lamp_on)) * (1. - .35 * f32(lamp_on) * bump(lr - .067, .005));
}

fn start_at(q: vec2f) -> vec3f { return to_local(vec3f(q.x * sqrt(m.squash), (q.y + 1.) / m.squash - 1., 1.6)) - vec3f(leap(), 0., 0.); }
// `map` stands here twice only, and in loops whose count is not a constant: that keeps compiling short.
fn render(at: vec2f, px: f32) -> vec4f {
  let d = to_local(vec3f(0, 0, -1)); let n = i32(m.grid);
  var t = spot.start; var q = 1.;
  // The rays of one pixel share most of their way: the first goes it once as a beam (0), then each its own (1).
  for (var k = select(1, 0, t < 0.); k < 2; k++) {
    let beam = k == 0; let o = start_at(select(at, spot.at, beam)); let r = select(0., spot.r * 1.1, beam);
    t = max(t, .55);
    for (var i = 0; i < 90 + n; i++) {
      q = map(o + d * t) - r;
      if (q < .0006 || t > 3.) { break; }
      t += max(q * STEP, .0025);
    }
    if (beam) { spot.start = t; }
  }
  if (t > 3. || q > .008) { return vec4f(0); }
  let p = start_at(at) + d * t;
  // Four looks around for the slope, then four outwards for the shade of corners.
  var g = vec3f(0); var nl = g; var ao = 0.;
  for (var i = 0; i < 7 + min(n, 1); i++) {
    if (i == 4) { nl = normalize(g); }
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    let l = .013 * sq(f32(i) - 3.) + .01;
    let h = map(p + select(nl * l, c * .0007, i < 4));
    g += c * h * f32(i < 4); ao += max(l - h, 0.) * f32(i > 3) * (1.35 - .27 * f32(i - 3));
  }
  let c = shade(p, nl, to_world(nl), sat(1. - 3.4 * ao), px * f32(n));
  return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
