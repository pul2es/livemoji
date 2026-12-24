//! name: Octopus
//! char: 🐙
//! kind: free
//! zoom: 1.07
//! turn: 0.40
//! poke: squash=.7 hop=.9 act=5 flip=2

fn glad() -> f32 { return sm(.02, .10, m.flip) * sm(.90, .72, m.flip); }
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn pose() -> mat3x3f { return rz(.035 * m.warm * sin(m.time * 1.7)); }

// ---- Four arms on each side, worked out at once. Each is three arcs that run into one
// another, and lies flat in a plane of its own. A ray meets each plane in one point, and
// near it an arm is a straight tube: so a ray looks up its arms only once.
const THICK = vec4f(.118, .128, .128, .105);
const DEPTH = vec4f(-.10, .06, .20, -.26);
struct Arms {
  px: vec4f, py: vec4f,   // where the ray meets the planes
  d: vec4f,               // from there to the middle line of the arm, below 0 inside its bend
  gx: vec4f, gy: vec4f,   // the way out
  r: vec4f, t: vec4f,     // thickness, place along (0..1)
  side: vec4f,            // 1 where `out` is the underside
  long: vec4f,
}
var<private> arm: Arms;
var<private> puff: f32; var<private> shut: f32; var<private> wide: f32;
fn find(o: vec3f, d: vec3f) {
  let depth = (DEPTH - o.z) / d.z; let px = o.x + d.x * depth; let py = o.y + d.y * depth;
  let x = sqrt(px * px + .0009); var best = vec4f(99.); var od = vec4f(0); var ogx = vec4f(0); var ogy = vec4f(0); var os = vec4f(0); var oside = vec4f(0);
  // Where the next arc begins, and its heading. The click closes the arms, then throws them open.

  let id = vec4f(0, 1, 2, 3); let w = m.warm * (1. - .6 * glad());
  var at = vec4f(.20, .18, .10, .06); var up = vec4f(-.22, -.27, -.30, -.27); var s = vec4f(0);
  var h = vec4f(.10, -.50, -1.10, .52) - shut * vec4f(1.00, .62, .16, 1.25) + wide * vec4f(.30, .26, .16, .22) + w * .07 * sin(m.time * 2.6 - id);
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let j = f32(i);
    let l = select(select(vec4f(.42, .38, .35, .36), vec4f(.36, .35, .26, .36), i == 1), vec4f(.27, .30, .28, .28), i == 0);
    var k = select(select(vec4f(7.2, 7.4, 7.6, 6.0), vec4f(2.1, 2.5, 2.7, 1.4), i == 1), vec4f(-2.1, -1.6, -1.2, -1.6), i == 0);
    k *= 1. + w * .24 * sign(j) * sin(m.time * 3.1 - id * 1.1 - j * .9) - j * (.20 * shut + .22 * wide * sin(m.flip * 34. - id));
    let turn = sign(k); let r = 1. / abs(k); let half = l * .5 / r;
    // Seen from the middle of the arc: a towards its own middle, b beside it.
    let c1 = sin(h); let c2 = -cos(h); let ch = cos(half); let sh = sin(half);
    let vx = x - at + c1 / k; let vy = py - up + c2 / k;
    let mx = turn * c1 * ch - c2 * sh; let my = turn * c2 * ch + c1 * sh;
    let a = vx * mx + vy * my; let b = vy * mx - vx * my; let far = max(sqrt(vx * vx + vy * vy), vec4f(1e-4));
    let inside = a * sh > abs(b) * ch; let v = b / max(far + a, vec4f(1e-3)); let q = min(v * v, vec4f(1.));
    let along = clamp(2. * v * (.995354 - q * (.288679 - .079331 * q)), -half, half);
    let ax = a - r * ch; let by = (abs(b) - r * sh) * sign(b);
    let u = select(max(sqrt(ax * ax + by * by), vec4f(1e-4)), far - r, inside);
    // The nearest arc counts, not the thickest, or a seam shows between two of them.
    let near = u * u < best; best = select(best, u * u, near); od = select(od, u, near);
    ogx = select(ogx, select((ax * mx - by * my) / u, vx / far, inside), near); ogy = select(ogy, select((ax * my + by * mx) / u, vy / far, inside), near);
    os = select(os, s + (half + along * turn) * r, near); oside = select(oside, select((far - r) / u, vec4f(1.), inside) * turn, near);
    h += k * l; s += l; at += (sin(h) - c1) / k; up -= (cos(h) + c2) / k;
  }
  let t = os / s; arm = Arms(px, py, od, ogx * px / x, ogy, THICK * (1. - .80 * t) + .022 * m.small, t, oside, s);
}
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
// The head: three balls that melt together. The way out of it stands in g.
fn ball(p: vec3f, r: vec3f) -> vec4f { let k = length(p / r); let g = p / (r * r); let l = max(length(g), 1e-4); return vec4f(g / l, k * (k - 1.) / l); }
fn melt(a: vec4f, b: vec4f, k: f32) -> vec4f {
  let h = max(k - abs(a.w - b.w), 0.) / k; let w = select(.5 * h, 1. - .5 * h, a.w < b.w);
  return vec4f(mix(b.xyz, a.xyz, w), min(a.w, b.w) - h * h * k * .25);
}
fn head(q: vec3f) -> vec4f {
  let k = 1. + .09 * puff;
  let dome = ball(q - vec3f(0, .400, -.02), vec3f(.560 * k, .545 / k, .52 * k));
  let low = ball(q - vec3f(0, -.090, .02), vec3f(.390, .300, .37));
  return melt(melt(dome, low, .30), ball(q - vec3f(.205, .010, .33), vec3f(.150, .175, .120)), .07);
}
// A place on the whole animal: the way out and the distance; which arm is nearest and
// how far; how far the head is.
struct Place { g: vec4f, one: vec4f, u: f32, arm: f32, head: f32 }
fn place(p: vec3f) -> Place {
  let q = fold(p); var h = head(q); h.x *= p.x / q.x;
  let u = arm.d + (p.x - arm.px) * arm.gx + (p.y - arm.py) * arm.gy; let z = p.z - DEPTH; let a = sqrt(u * u + z * z) - arm.r;
  let d = min(min(a.x, a.y), min(a.z, a.w)); let one = select(vec4f(0), vec4f(1), a <= vec4f(d));
  let k = dot(u, one); let g = vec4f(normalize(vec3f(dot(arm.gx, one) * k, dot(arm.gy, one) * k, dot(z, one))), d);
  return Place(melt(h, g, .13), one, k, d, h.w);
}
// How open a place lies; the samples of one pixel share it when they lie equally deep.
var<private> air: vec2f = vec2f(0, -9);

const EYE = vec2f(.200, .010);
fn eye(at: vec2f) -> f32 {
  let p = vec2f(abs(at.x), at.y) - EYE; let big = .022 * m.small;
  // Shut, it is a bow that thins out to its ends.
  let bend = 5.2 * p.x; let k = min(abs(p.x) / .092, 1.);
  let bow = length(vec2f(max(abs(p.x) - .092, 0.), (p.y - .022 + bend * p.x) / sqrt(1. + 4. * bend * bend))) - mix(.020, .007, k * k) - big;
  return mix(ellipse(p, vec2f(.076, .108) + big), bow, sm(.2, 1., glad()));
}
fn coral(v: f32) -> vec3f {
  var c = mix(hex(0x7E1230u), hex(0xBE2F4Cu), sm(.0, .32, v)); c = mix(c, hex(0xE95A68u), sm(.24, .58, v));
  c = mix(c, hex(0xFA8583u), sm(.50, .82, v)); return mix(c, hex(0xFFB3A8u), sm(.76, 1.05, v));
}
fn paint(p: vec3f, w: Place, ao: f32, px: f32) -> vec3f {
  let one = w.one; let u = w.u; let dh = w.head; let da = w.arm; let q = fold(p);
  let r = dot(arm.r, one); let t = dot(arm.t, one); let z = p.z - dot(DEPTH, one);
  let n = to_world(normalize(w.g.xyz)); let edge = 1. - sat(n.z);
  let on = sm(-.02, .03, dh - da);
  var v = .40 * n.y + .34 * n.z + .20 - .07 * n.x + .13 * p.y;
  var c = coral(v);
  // The underside is paler and carries the suckers.
  let w1 = u * dot(arm.side, one); let turn = 1.5708 * (1. - w1 / max(abs(w1) + abs(z), 1e-4));
  let pale = sm(1.25, .75, turn) * on * sm(.10, .24, t);
  let light = mix(hex(0xC24A5Cu), hex(0xFFC2AEu), sm(-.1, .75, v + .22));
  c = mix(c, light, pale * .85);
  let cell = log(max(1. - .80 * t, .1)) * -dot(arm.long / THICK, one) / .80 / .92; let k = fract(cell) - .5;
  let g = length(vec2f(k * .92, turn - .62)) * r;
  let size = r * .34 * sat(on * 2. - 1.) * sm(.14, .26, t);
  if (size > .004 && m.small < .5) {
    var sc = mix(hex(0xE9A192u), hex(0xFFEBDCu), sm(.0, .7, v + .15));
    sc = mix(sc, hex(0xB4475Au), sm(.50, .30, g / size) * .85);
    c = mix(c, hex(0xA22C48u), .5 * sm(1.5, 1., g / size));
    c = mix(c, sc, sat(.5 - (g - size) / px));
  }
  c = mix(c, hex(0x8E1838u), pow(edge, 3.) * mix(.65, .25, sm(-.4, .7, n.y)));
  // Wet: one soft window on the head, a narrow light along each arm.
  let back = reflect(vec3f(0, 0, -1), n);
  let wet = lamp(back, normalize(vec3f(-.18, .88, .56)), mix(vec2f(.40, .12), vec2f(.30, .10), on), mix(.60, .22, on));
  c = mix(c, hex(0xFFCEC6u), mix(.62, .50 - .40 * pale, on) * wet);
  c = mix(c * vec3f(.50, .26, .36), c, ao);
  if (p.z < 0. || on > .5) { return c; }
  let d = eye(p.xy); let side = sign(p.x); let look = vec2f(m.look.x, -m.look.y) * .06;
  let ring = ellipse(q.xy - EYE, vec2f(.122, .155));
  c = mix(c, mix(hex(0xE8606Cu), hex(0xFFAAA2u), sm(-.10, .16, p.y)), .60 * sm(.012, -.012, ring) );
  c = mix(c, hex(0xA82244u), .45 * bump(ring - .012, .016) * sm(.12, -.10, p.y));
  let l = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x12070Du), hex(0x6E2436u), sm(.03, -.11, l.y) * sm(-.002, -.036, d));
  ec = mix(ec, hex(0x090407u), sm(1.15, .60, length(l / vec2f(.046, .062))));
  let h = p.xy - vec2f(EYE.x * side - .021, EYE.y + .045) - look * .4;
  ec = mix(ec, vec3f(1), sm(1.12, .88, length(h / vec2f(.025, .032))) * (1. - glad()) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.); let none = min(i32(m.res), 0);
  let o = to_local(vec3f(q, .8)); let d = to_local(vec3f(0, 0, -1));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var beam = spot.start < 0.; shut = hold(.0, .13, .16, .30); wide = hold(.20, .36, .42, .80); puff = 1.6 * wide - 1.5 * shut + .5 * clamp(m.act, -1., 1.);
  let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., .8));
  var t = max(spot.start, 0.); var steps = 0; var w: Place; var p = o; var look = -1.; var dark = 0.; var k = 1.;
  for (var i = select(1, 0, beam); i < 2 + none; i++) {
    beam = i == 0; let eye_ = select(o, mid, beam); let thick = select(0., spot.r * 1.1, beam);
    find(eye_, d);
    for (; steps < 110 + none; steps++) {
      // After the hit four looks outwards tell how open the place lies.
      if (look > 4.) { break; }
      let far = .014 * look * look + .01; let v = place(select(eye_ + d * t, p + w.g.xyz * far, look > 0.));
      if (look > 0.) { dark += max(far - v.g.w, 0.) * k; k *= .62; look += 1.; continue; }
      let h = v.g.w * .9 - thick;
      if (t > 1.5) { break; }
      if (h < select(.0008, .003, beam) || (steps > 100 && h < .01)) {
        if (beam) { break; }
        w = v; w.g = vec4f(normalize(v.g.xyz), v.g.w); p = eye_ + d * t; look = select(9., 1., abs(t - air.y) > .02); continue;
      }
      t += h;
    }
    if (beam) { spot.start = t; }
  }
  var c = vec4f(0);
  if (look >= 0. && look < 9.) { air = vec2f(sat(1. - 2.6 * dark), t); }
  if (look >= 0.) { c = vec4f(clamp(paint(p, w, air.x, px), vec3f(0), vec3f(1)), 1.); }
  // Behind it four bubbles go up from under the arms, swaying.
  let e = clamp((vec4f(m.flip) - vec4f(.22, .27, .34, .40)) / .50, vec4f(0), vec4f(1));
  let bx = at.x - vec4f(-.82, .76, -.64, .90) - .035 * sin(e * 11. + vec4f(0, 2, 4, 6)); let by = at.y + .72 - e * vec4f(1.50, 1.22, 1.62, 1.05);
  let l = sqrt(bx * bx + by * by); let size = vec4f(.105, .092, .070, .074) * smoothstep(vec4f(0), vec4f(.25), e) + 1e-4;
  let on = clamp(.5 - (l - size) / px, vec4f(0), vec4f(1)) * step(vec4f(.01), e) * (1. - smoothstep(vec4f(.86), vec4f(1), e));
  let k4 = vec4f(1); let rim = dot(on, smoothstep(vec4f(.50), vec4f(1), l / size));
  let sx = bx / size + .36; let sy = by / size - .40; let spark = dot(on, k4 - smoothstep(vec4f(.04), vec4f(.12), sx * sx + sy * sy));
  let k5 = max(sat(dot(on, k4)) * mix(.40, .95, sat(rim)), sat(spark));
  c += vec4f(mix(mix(hex(0xBDEBFFu), hex(0x35A9E8u), sat(rim)), vec3f(1), sat(spark)), 1.) * k5 * (1. - c.a);
  return c;
}
