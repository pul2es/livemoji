//! name: Fried egg
//! char: 🍳
//! kind: free
//! zoom: 1.065
//! turn: 0.23
//! idle: 1.0
//! poke: act=5 flip=1.5

// The pan lies in the xy plane and opens towards the viewer.
const KEY = vec3f(-.40, .76, .51);
const STEP = .80;
const MID = vec2f(-.225, .165);
const OUT = vec2f(.7193, -.6947);  // where the grip points
const LAND = .60;                  // when the egg is back in the pan

// The jerk of the hand: down, up, and a dip as the egg lands.
fn jerk() -> f32 { let f = m.flip; return .10 * bump(f - .07, .05) - .20 * bump(f - .19, .07) + .10 * bump(f - LAND - .03, .05); }
fn pose() -> mat3x3f {
  let a = select(0., jerk(), m.flip < 1.) + .012 * m.warm * sin(m.time * 2.1);
  return rx(-.44) * rz(-.768) * ry(a) * rz(.768);
}
// The way through the air: height above the pan, turn.
fn fly() -> vec2f {
  let u = sat((m.flip - .16) / (LAND - .16));
  return select(vec2f(0), vec2f(3.7 * u * (1. - u), TAU * (.45 * u + .55 * sm(0., 1., u))), m.flip < 1. && u > 0. && u < 1.);
}
// Shaking of the soft egg after it has landed.
fn shake() -> f32 { let t = m.flip - LAND; return select(0., exp(-t * 9.) * sin(t * 50.) * sm(1., .85, m.flip), t > 0. && m.flip < 1.); }

struct Parts { pan: f32, grip: f32, white: f32, yolk: f32, e: f32, r: f32, g: vec3f, q: vec3f }
fn rim_of(a: f32) -> f32 {
  return .450 + .030 * sin(a + .29) + .036 * sin(2. * a + 3.93) + .036 * sin(3. * a + 1.76) + .034 * sin(4. * a + 3.36) + .016 * sin(5. * a + 2.96) + .012 * sin(7. * a + 6.26);
}
fn parts(p: vec3f, f: vec2f, s: f32) -> Parts {
  let r = length(p.xy);
  // Pan: a floor, a sloped wall and a lip, bent out of one sheet.
  let c = vec2f(r, p.z);
  var pan = smin(max(abs(c.y) - .018, r - .60), seg(c, vec2f(.605, .012), vec2f(.752, .185)) - .022, .060);
  pan = smin(pan, length(c - vec2f(.760, .190)) - .026, .020);
  // Grip.
  let g = vec3f(dot(p.xy, OUT), dot(p.xy, vec2f(-OUT.y, OUT.x)), p.z - .165 - .10 * (r - .76));
  let k = g.x - .93;
  let w = mix(.046, .084, sm(-.02, .46, k)) + .012 * bump(k - .02, .05) + .016 * m.small;
  let gx = max(abs(g.x - 1.235) - .310 + w * .8, 0.);
  let body = smax((length(vec2f(gx, g.y)) - w) * .95, abs(g.z) - .050, .092);
  let hole = seg(g.xy, vec2f(1.425, 0), vec2f(1.475, 0)) - .024;
  let neck = box3(vec3f(g.x - .855, g.yz), vec3f(.105, .034 + .03 * sm(.86, .77, g.x), .018), .014);
  let grip = min(smax(body, -hole, .020), neck);
  // Egg.
  var q = p - vec3f(-.012, .006, .022 + f.x);
  let v = turn2(q.yz, f.y); q = vec3f(q.x, v);
  let away = sin(f.y * .5);
  q.z += .30 * away * away * dot(q.xy, q.xy);
  let l = length(q.xy); let a = atan2(q.y, q.x);
  let e = (l - rim_of(a) * (1. + .05 * s)) * .86;
  // Thick around the yolk, then a shallow trough, thin and wavy outside.
  let hill = .034 + .050 * sm(.33, .17, l) + .014 * bump(e + .060, .040) + .009 * sin(q.x * 12. + 2. * sin(q.y * 7.)) * sin(q.y * 11. + .6) * sm(.2, .34, l) + .012 * s * cos(l * 14.);
  let white = smax(smax(e, q.z - hill, .050), -q.z, .012);
  let lean = vec2f(.030 * m.warm * sin(m.time * 7.), .024 * m.warm * sin(m.time * 8.3 + 1.)) + vec2f(.09, .06) * m.act * sin(m.time * 24.);
  let y = q - vec3f(.010, .010, .070); let up = max(y.z, 0.);
  let yolk = max(.012 - q.z, ellipsoid(vec3f(y.xy - lean * up * 5., y.z), vec3f(vec2f(.198 + .02 * m.small) * (1. - .10 * s), .140 * (1. + .22 * s))));
  return Parts(pan, grip, white, yolk, e, r, g, q);
}
fn near(t: Parts) -> f32 { return min(min(t.pan, t.grip), min(t.white, t.yolk)); }

// Small bubbles that rise and burst: the bend of the surface, and how much there is.
fn fizz(p: vec2f) -> vec3f {
  let c = floor(p); let h = hash(c); let t = m.time * (1.3 + h) + h * 9.;
  let k = fract(t); let v = p - c - .3 - .4 * vec2f(hash(c + 5.3 + floor(t)), hash(c + 9.1 + floor(t)));
  let r = .10 + .22 * k * (.5 + h); let d = length(v) / r;
  return vec3f(v / r, 1.) * sm(1., .8, d) * sm(1., .9, k) * step(.35, h);
}

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32, t: Parts }
fn shade(h: Hit, f: vec2f) -> vec3f {
  let t = h.t; let lo = near(t); let fine = 1. - m.small; let w = h.key;
  let bub = select(vec3f(0), fizz(h.p.xy * 17.) * sm(.085, .03, abs(t.e)), m.warm > .01 && f.x < .01) * m.warm * fine;
  if (lo == t.yolk) {
    var c = mix(lin(0xB84A02u), lin(0xEE8406u), sm(-.45, .30, w)); c = mix(c, lin(0xFFB012u), sm(.10, .62, w));
    c = mix(c, lin(0xFFCB2Cu), sm(.55, .95, w));
    c = mix(c, lin(0xD86A04u), pow(h.edge, 2.2) * .75);
    // Light that went through comes out at the foot.
    c = mix(c, lin(0xFFA61Cu), sm(.2, .9, dot(h.n, normalize(vec3f(.45, -.62, .55)))) * .45);
    // The window lies along the dome: crisp outside, fading inwards.
    let v = turn2(h.n.xy, -.66); let k = length(vec2f(v.x * 1.02, v.y));
    let win = sm(.735, .690, k) * sm(.34, .70, k) * sm(.40, .14, abs(v.x)) * step(0., v.y);
    c = mix(c, lin(0xFFF3B4u), win * .86);
    return c * mix(vec3f(.72, .46, .30), vec3f(1), h.ao);
  }
  if (lo == t.white) {
    let under = sm(-.2, -.6, sin(f.y) * h.nl.y + cos(f.y) * h.nl.z);
    var c = mix(lin(0x8E8F88u), lin(0xCFD0C9u), sm(-.20, .42, w)); c = mix(c, lin(0xECEBE4u), sm(.36, .68, w)); c = mix(c, lin(0xFDFCF8u), sm(.62, .90, w));
    // Crisp and golden at the very edge.
    let n = noise(t.q.xy * 16.); let n2 = noise(t.q.xy * 44. + 7.);
    c = mix(c, lin(0xE9CE94u), sm(-.050 - .03 * n, .0, t.e) * .75);
    c = mix(c, lin(0xB06A20u), sm(-.022 - .016 * n, .002, t.e + .010 * (n2 - .5) * fine) * (.45 + .5 * n));
    c = mix(c, mix(lin(0xF6ECD2u), lin(0xCF9548u), sm(.30, 1., noise(t.q.xy * 6.)) * .40 + .70 * sm(-.15, .0, t.e)) * mix(.70, 1.05, sm(-.4, .8, w)), under);
    let win = lamp(h.r, normalize(vec3f(-.42, .70, .58)), vec2f(.13, .07), .09);
    c = mix(c, vec3f(1), win * .75 * (1. - under));
    c += (dot(bub.xy, vec2f(-.5, .7)) * .30 - .06 * bub.z) * vec3f(1., .95, .85);
    return c * mix(vec3f(.62, .50, .36), vec3f(1), h.ao);
  }
  if (lo == t.grip) {
    if (t.g.x < .925) { let v = dot(h.n, normalize(vec3f(.45, .85, .30))); return mix(mix(lin(0x4A4846u), lin(0xA9A9ABu), sm(-.3, .35, v)), lin(0xD5D7DAu), sm(.3, .8, v)) * mix(.3, 1., h.ao); }
    var c = mix(lin(0x0E0E10u), lin(0x37373Au), sm(-.4, .75, w)); c = mix(c, lin(0x5C5C60u), sm(.6, 1., w));
    c += lin(0x9A9CA0u) * lamp(h.r, normalize(vec3f(.05, .86, .50)), vec2f(.6, .04), .22) * .5;
    return c * mix(.35, 1., h.ao);
  }
  // Seasoned iron: black, with one wide dull sheen.
  let inside = sm(.77, .74, t.r) * step(0., h.nl.z);
  var c = mix(lin(0x08080Au), lin(0x202022u), sm(-.4, .60, w)); c = mix(c, lin(0x3C3C40u), sm(.5, 1., w));
  c += lin(0x86888Eu) * lamp(h.r, normalize(vec3f(-.42, .62, .66)), vec2f(.10, .08), .55) * .55;
  // The lip catches a line of light.
  c = mix(c, lin(0xA2A5AAu), bump(t.r - .762, .020) * step(.18, h.p.z) * sm(-.45, .9, h.n.y - .5 * h.n.x) * mix(.85, 1., m.small));
  c += lin(0x6A6C70u) * pow(h.edge, 3.) * .25 * (1. - inside);
  c *= 1. + .10 * (noise(h.p.xy * 60.) - .5) * fine;
  // Shade of the egg while it is in the air.
  c *= 1. - .55 * inside * sm(.50 + .3 * f.x, .2, length(h.p.xy + vec2f(-.12, .16) * f.x)) * sm(.0, .1, f.x);
  c += (dot(bub.xy, vec2f(-.5, .7)) * .26 + .05 * bub.z) * vec3f(1., .82, .55);
  return c * mix(.30, 1., h.ao);
}

fn corner(i: i32) -> vec3f { return vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; }
fn render(on: vec2f, px: f32) -> vec4f {
  let at = on - MID; let mid = spot.at - MID; let f = fly(); let s = shake();
  let d = to_local(vec3f(0, 0, -1)); let o = to_local(vec3f(at, 2.)); let o0 = to_local(vec3f(mid, 2.));
  // One loop goes the way of the whole pixel, then that of the ray, then takes the slope,
  // the shade and the point itself: so the field is compiled only once.
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var j = -1;
  if (t > 3.4) { return vec4f(0); }
  var x = select(o, o0, beam) + d * t; var p = x;
  var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var own = Parts(); var far = 0.;
  for (var i = 0; i < 160; i++) {
    own = parts(x, f, s); var v = near(own);
    if (j < 0) {
      v = v * STEP - select(0., spot.r, beam);
      if (beam && v < .002) { beam = false; spot.start = t; x = o + d * t; continue; }
      if (v >= .0005) { t += v; if (t > 3.4) { break; } x = select(o, o0, beam) + d * t; continue; }
      p = x;
    } else if (j < 4) { g += corner(j) * v; if (j == 3) { nl = normalize(g); } }
    else if (j < 9) { shut += max(far - v, 0.) * pow(.65, f32(j - 4)); }
    else { break; }
    j++; far = .0085 * f32((j - 3) * (j - 3)) + .008;
    x = p + select(select(nl * far, corner(j) * .0007, j < 4), vec3f(0), j == 9);
  }
  if (beam) { spot.start = 9.; }
  if (j < 9) { return vec4f(0); }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z), own);
  return vec4f(pow(clamp(shade(h, f), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
