//! name: Birthday cake
//! char: 🎂
//! kind: free
//! zoom: 1.075
//! turn: 0.36
//! poke: squash=-.8 hop=.4 flip=2.4

const KEY = vec3f(-.40, .76, .51);
const MID = vec2f(0., -.065);
const WIDE = .835;    // the cake
const TOP = .0;
const FOOT = -.64;
const PIPED = 14.;    // swirls round the edge, a berry on every second one
const ROW = .630;     // how far out they sit
const GAP = .40;      // between the candles
const WAX = .62;      // their height
fn pose() -> mat3x3f { return rx(.42 - .55 * m.look.y); }

var<private> going: bool = true;
struct Parts { cream: f32, berry: f32, wax: f32, plate: f32, ball: vec3f }
fn parts(p: vec3f) -> Parts {
  let r = length(p.xz); let a = atan2(p.x, p.z);
  // The body, spread smooth by hand.
  let e = vec2f(r - WIDE - .004 * sin(a * 5. + p.y * 6.), abs(p.y - (TOP + FOOT) * .5) - (TOP - FOOT) * .5) + .06;
  var cream = length(max(e, vec2f(0))) + min(max(e.x, e.y), 0.) - .06;
  // One swirl stands for all: a rope of cream laid in a rising coil.
  let c = TAU / PIPED; let id = round(a / c); let b = a - id * c; let even = abs(fract(id * .5)) < .25;
  let q = vec3f(r * sin(b), p.y - TOP, r * cos(b) - ROW);
  let high = select(.245, .125, even); let k = sat((q.y + .01) / high); let turn = atan2(q.x, q.z);
  let coil = fract(q.y / .078 + turn / TAU + .30) * 2. - 1.; let rope = sqrt(max(1. - coil * coil, 0.)) - .55;
  let swirl = (length(q.xz) - select(.129, .131, even) * pow(1. - k * .995, .75) - .030 * rope * (1. - .5 * k)) * .62;
  cream = smin(cream, max(smax(swirl, q.y - high + .02, .03), -.04 - q.y), .012);
  // Small shells close the joint at the foot.
  let cb = TAU / 30.; let bb = a - round(a / cb) * cb; let g = vec3f(r * sin(bb), p.y - FOOT - .035, r * cos(bb) - WIDE - .005);
  cream = min(cream, length(g * vec3f(.90, 1., 1.)) - .068);
  // A strawberry, tip up.
  let s = (q - vec3f(0., .140, .012)) / (1. + .22 * m.small); let up = select(.075, .175, s.y > 0.);
  let l = vec3f(s.x / .108, s.y / up, s.z / .108); let v = sat(l.y); let slim = 1. - .20 * v * v - .10 * v;
  let n = length(vec2f(length(l.xz) / slim, l.y));
  var berry = (n - 1.) * .078 * (1. + .22 * m.small);
  // Beside a swirl without one: on the way no farther than the next.
  if (!even) { berry = 9.; }
  if (!even && going) { berry = max(r * (c * .5 - abs(b)) + .02, q.y - .34); }
  // Three candles.
  let w = vec3f(p.x - GAP * clamp(round(p.x / GAP), -1., 1.), p.y - TOP - WAX * .5, p.z);
  let thick = .058 + .022 * m.small;
  let d2 = vec2f(length(w.xz) - thick, abs(w.y) - WAX * .5) + .018;
  var wax = length(max(d2, vec2f(0))) + min(max(d2.x, d2.y), 0.) - .018;
  wax = min(wax, max(length(w.xz) - .011, abs(w.y - WAX * .5 - .03) - .04));
  // The plate.
  let f = vec2f(r - .955, abs(p.y - FOOT + .028 - .035 * sm(.86, .97, r)) - .014);
  let plate = (length(max(f, vec2f(0))) + min(max(f.x, f.y), 0.) - .016) * .9;
  return Parts(cream, berry, wax, plate, vec3f(turn, s.y, k));
}
fn near(t: Parts) -> f32 { return min(min(t.cream, t.berry), min(t.wax, t.plate)); }

// How strong each flame burns: a click blows them out, and they catch again in turn.
fn burn(i: f32) -> f32 {
  let f = m.flip; if (f >= 1.) { return 1.; }
  let b = f - .50 - .13 * i; let back = sat(b / .07);
  return max(sm(.10 + .025 * i, .06 + .025 * i, f), back * (1. + .45 * exp(-b * 26.) * sin(b * 60.)));
}
fn wick(i: f32) -> vec3f { return vec3f((i - 1.) * GAP, TOP + WAX + .045, 0.); }

struct Hit { p: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let t = h.t; let lo = near(t); let fine = 1. - m.small; let edge = 1. - sat(h.n.z); let w = sm(-.60, .98, h.key); let r = length(h.p.xz);
  // The warm light of the flames on what stands near.
  var fire = 0.;
  for (var i = 0; i < 3; i++) { let v = wick(f32(i)) - h.p; fire += burn(f32(i)) * exp(-dot(v, v) * 5.); }
  let shine = lamp(h.r, normalize(vec3f(-.42, .74, .52)), vec2f(.16, .10), .22);
  if (lo == t.berry) {
    var c = mix(lin(0x5E0410u), lin(0xB00E1Cu), sm(.0, .40, w)); c = mix(c, lin(0xDE2A2Au), sm(.32, .72, w)); c = mix(c, lin(0xF5594Au), sm(.70, 1., w));
    let u = vec2f(t.ball.x * 1.4324, t.ball.y * 24.); let row = floor(u.y); let v = vec2f(fract(u.x + .5 * (row - 2. * floor(row * .5))) - .5, fract(u.y) - .5);
    let seed = length(v * vec2f(2.1, 1.15)); c *= 1. - .35 * sm(.42, .22, seed) * fine; c = mix(c, lin(0xF2C060u) * (.35 + .75 * w), sm(.26, .16, seed) * fine);
    c += lin(0xFFC8B8u) * shine * .62;
    return c * mix(vec3f(.42, .16, .18), vec3f(1), h.ao);
  }
  if (lo == t.wax) {
    let y = h.p.y - TOP; let a = atan2(h.p.x - GAP * round(h.p.x / GAP), h.p.z);
    if (y > WAX + .004) { return mix(lin(0x3A2418u), lin(0xF08020u), sm(.05, .08, y - WAX) * .7); }
    var c = mix(lin(0x2C6EA8u), lin(0x5FB2E6u), sm(.05, .50, w)); c = mix(c, lin(0xA8DCF8u), sm(.45, .95, w));
    var e = mix(lin(0xA09CA6u), lin(0xEFEDEEu), sm(.05, .50, w)); e = mix(e, vec3f(1.), sm(.5, .95, w));
    c = mix(c, e, sm(.05, -.05, abs(fract(y * 5.2 + a / TAU) - .5) - .22) * fine);
    c = mix(c, lin(0xFFEFCCu) * (.6 + .4 * w), sm(.17, .0, WAX - y) * .9 * min(burn(1.), 1.));
    return c * mix(vec3f(.45, .42, .50), vec3f(1), h.ao);
  }
  if (lo == t.plate) {
    var c = mix(lin(0x6E7486u), lin(0xB4BAC6u), sm(.0, .45, w)); c = mix(c, lin(0xE4E8EEu), sm(.4, .85, w));
    c = mix(c, lin(0xD9A94Au) * (.5 + .7 * w), sm(.930, .940, r) * sm(.968, .958, r) * step(.2, h.n.y));
    return c * mix(vec3f(.46, .42, .44), vec3f(1), h.ao);
  }
  var c = mix(lin(0xAC9E94u), lin(0xD9D0C7u), sm(.02, .34, w)); c = mix(c, lin(0xF1EDE7u), sm(.26, .56, w)); c = mix(c, lin(0xFFFDF8u), sm(.50, .84, w));
  c = mix(c, lin(0xA69C97u), pow(edge, 3.) * mix(.5, .2, sm(-.2, .7, h.n.y)));
  c = mix(c, c * vec3f(1., .90, .66), min(fire, 1.) * .55);
  return c * mix(vec3f(.58, .47, .42), vec3f(1), h.ao);
}

// Laid over: pre-multiplied. Halo, flame and smoke of one candle; p from its wick.
fn flame(base: vec4f, p: vec2f, i: f32, px: f32) -> vec4f {
  var c = base; let b = burn(i); let f = m.flip; let life = m.warm;
  let sway = life * (.018 * sin(m.time * 5.3 + i * 2.1) + .010 * sin(m.time * 11.7 + i * 4.)) + select(0., .16 * sm(.0, .06, f) * step(f, .2), f < 1.);
  let tall = (.270 + .03 * m.small) * b * (1. + life * .07 * sin(m.time * 8.1 + i * 2.7)); let fat = (.062 + .016 * m.small) * mix(.6, 1., min(b, 1.));
  if (b > .02) {
    // Air that glows.
    let v = p - vec2f(0., tall * .42); let halo = .40 * exp(-dot(v, v) / .020) * min(b, 1.);
    c = vec4f(c.rgb * (1. - halo) + hex(0xFFD25Au) * halo, c.a + halo * (1. - c.a));
    let k = p.y / max(tall, .001) + .10; let u = sat(k); let x = p.x - sway * u * u;
    // Round below, drawn out to a point above.
    let half = fat * 2.02 * sqrt(u) * pow(1. - u, .86) ;
    let e = max((abs(x) - half) * .85, max(p.y - tall * .9, -p.y - tall * .10));
    var y = mix(hex(0xF58A12u), hex(0xFFC026u), sm(.0, .012, -e)); y = mix(y, hex(0xFFE765u), sm(.006, .026, -e)); y = mix(y, hex(0xFFFBDCu), sm(.018, .046, -e) * sm(.95, .45, k));
    y = mix(y, hex(0xF7A62Eu), sm(.22, .02, k) * .55);
    let a = sat(.5 - e / px); c = vec4f(c.rgb * (1. - a) + y * a, c.a + a * (1. - c.a));
  }
  if (f < 1. && b < .5) {
    // A thin thread of smoke that curls more the higher it is.
    let t = f - .09 - .025 * i; let h = p.y / .36; let rise = sat(t / .14);
    if (h > 0. && t > 0.) {
      let bend = .055 * h * sin(h * 7. - f * 26. + i * 1.7) + .02 * h; let thick = .007 + .022 * h;
      let a = sm(thick, thick * .2, abs(p.x - bend)) * sm(rise, rise - .35, h) * sm(1., .55, h) * sm(.50, .30, t) * .62;
      c = vec4f(c.rgb * (1. - a) + hex(0x9BA1ABu) * a, c.a + a * (1. - c.a));
    }
  }
  return c;
}

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
// Like kind `march`. The way, the slope and the shade share one loop, so that the
// long formula stands in the shader only once.
fn solid(at: vec2f, px: f32) -> vec4f {
  let mid = spot.at + MID;
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .8); let fine = clamp(px * .35, .0006, .0025);
  var on = -1; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; var own = Parts(); var looks = 9;
  for (var i = 0; i < 130 + min(i32(m.res) - 1, 0); i++) {
    var q = select(o, o0, beam) + d * t;
    // Four looks for the slope, five for the shade, the last at the point itself.
    let e = (vec3f(f32(((on + 3) >> 1u) & 1), f32((on >> 1u) & 1), f32(on & 1)) * 2. - 1.) * .0007;
    let far = .0096 * f32((on - 3) * (on - 3)) + .01;
    if (on >= 0 && on < 4) { q += e; } else if (on >= 4 && on < looks) { q += nl * far; }
    going = on < 0; own = parts(q); let v = near(own);
    if (on < 0) {
      let h = v * .92 - select(0., wide, beam);
      if (beam && h < .002) { beam = false; spot.start = t; continue; }
      if (h < fine || (i > 112 && h < .01)) { on = 0; if (abs(t - air.y) < .005) { looks = 4; } continue; }
      t += h; if (t > 3.2 || i > 112) { break; }
    } else {
      if (on < 4) { g += e * v; if (on == 3) { nl = normalize(g); } }
      else if (on < looks) { shut += max(far - v, 0.) * k; k *= .65; }
      else { break; }
      on++;
    }
  }
  if (beam) { spot.start = 4.; }
  if (on < 0) { return vec4f(0); }
  if (looks == 9) { air = vec2f(sat(1. - 3.9 * shut), t); }
  let n = to_world(nl);
  let h = Hit(o + d * t, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), air.x, own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
fn render(on_screen: vec2f, px: f32) -> vec4f {
  let at = on_screen + MID; var c = solid(at, px);
  for (var i = 0; i < 3 + min(i32(m.res) - 1, 0); i++) {
    let w = to_world(wick(f32(i))).xy; let s = m.squash;
    c = flame(c, at - vec2f(w.x / sqrt(s), (w.y + 1.) * s - 1.), f32(i), px);
  }
  return c;
}
