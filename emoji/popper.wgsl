//! name: Party popper
//! char: 🎉
//! kind: free
//! zoom: 1.075
//! turn: 0.27
//! poke: flip=1.7 squash=-.6

const KEY = vec3f(-.40, .76, .51);
// The cone stands on its point; y runs along its axis.
const POINT = -1.57;     // where its sides would meet
const MOUTH = .235;
const WIDE = .600;       // radius of the mouth
const SHIFT = vec2f(-.065, .0);
fn pose() -> mat3x3f { return rz(-.700 + .035 * m.warm * sin(m.time * 2.3) - .06 * kick()) * rx(.60); }
// First everything is drawn in, then it goes off.
fn kick() -> f32 { let f = m.flip; return sm(.0, .09, f) * sm(.30, .10, f) - .35 * sm(.12, .26, f) * sm(.46, .28, f); }
fn shot() -> f32 { let f = m.flip; return select(1., sm(.085, .0, f) + sm(.10, .30, f) * (1. + .10 * sm(.16, .34, f) * sm(.75, .38, f)), f < 1.); }

struct Seen { col: vec3f, wall: f32, mouth: f32 }
fn violet(v: f32) -> vec3f {
  var c = mix(lin(0x2A0A5Cu), lin(0x5B21B4u), sm(.0, .40, v)); c = mix(c, lin(0x8A45E6u), sm(.35, .68, v));
  return mix(c, lin(0xD2B0FFu), sm(.68, 1.02, v));
}
fn cone(q: vec2f, px: f32) -> Seen {
  let k = 1. - .11 * kick(); let sx = 1. + .05 * kick();
  var o = to_local(vec3f(q - SHIFT, 2.)); var d = to_local(vec3f(0, 0, -1));
  o = vec3f(o.x / sx, (o.y - POINT) / k, o.z / sx); d = vec3f(d.x / sx, d.y / k, d.z / sx);
  let tall = MOUTH - POINT; let s2 = sq(WIDE / tall);
  // The card edge of the mouth.
  let tm = (tall - o.y) / d.y; let pm = o + d * tm; let rm = length(pm.xz);
  let lip = abs(rm - WIDE) - .017 - .012 * m.small;
  let lipped = sat(.5 - lip / px * .8);
  let a = dot(d.xz, d.xz) - s2 * d.y * d.y; let b = dot(o.xz, d.xz) - s2 * o.y * d.y; let c = dot(o.xz, o.xz) - s2 * o.y * o.y;
  let disc = b * b - a * c;
  var out = Seen(vec3f(0), 0., 0.);
  // Its point is a small ball.
  let ball = vec3f(0, .200, 0); let rb = .200 * WIDE / tall * .955;
  var p = o; var n = o; let ob = o - ball; let bb = dot(ob, d) / dot(d, d); let db = length(ob - d * bb);
  if (disc > 0.) {
    let t0 = (-b - sqrt(disc)) / a; let t1 = (-b + sqrt(disc)) / a;
    let p0 = o + d * t0; let p1 = o + d * t1;
    if (rm < WIDE) {
      // Into the mouth: gold that sees only itself, dark at the bottom.
      let deep = tall - p1.y; let far = to_world(normalize(vec3f(-p1.x, 0., -p1.z)));
      var v = .60 * exp(-deep * 2.6) + .26 * sm(-.3, 1., dot(far, normalize(KEY))) * exp(-deep * 1.5);
      v = v * mix(.55, 1., sm(.0, .10, deep)) + .02;
      // The shot lights it up from the bottom.
      let f = m.flip; let fire = sm(.06, .11, f) * sm(.34, .12, f);
      var c2 = gold(v + fire * (.25 + .55 * sm(.1, 1.0, deep))) * mix(vec3f(.42, .26, .20), vec3f(1), max(exp(-deep * 1.7), fire));
      out = Seen(c2, 0., 1.);
    } else if (p0.y > .235 && p0.y < tall) {
      p = p0; n = vec3f(p0.x, -s2 * p0.y, p0.z); out.wall = 1.;
    }
  }
  if (out.wall + out.mouth < .5 && db < rb && (o + d * bb).y < .30) {
    p = o + d * (bb - sqrt(rb * rb - db * db)); n = p - ball; out.wall = 1.;
  }
  if (out.wall > 0.) { out.col = paper(p, to_world(normalize(n)), tall, px); }
  if (lipped > 0.) {
    let n = dot(normalize(pm.xz), normalize(to_local(vec3f(-.5, .75, .3)).xz));
    out.col = mix(out.col, gold(.66 + .34 * n), lipped); 
    // Its near half stands before all that comes out.
    out.wall = max(out.wall, lipped * step(0., to_world(vec3f(pm.x, 0., pm.z)).z));
    out.mouth = max(out.mouth, lipped);
  }
  return out;
}
// Metal foil over card: one long light on the flank towards the lamp, a long fall, a weak return.
fn paper(p: vec3f, n: vec3f, tall: f32, px: f32) -> vec3f {
  let u = dot(n.xy, vec2f(-.765, .644)) ; let y = p.y / tall;
  var v = .34 + .27 * sm(-.75, .35, u) + .34 * bump(u - .46, .20) - .18 * sm(.72, 1., u) + .14 * bump(u + .80, .12) + .08 * (y - .6);
  v *= mix(.70, 1., sm(tall - .006, tall - .060, p.y));
  let s = abs(fract(y * 3.05 + .10) - .5) - .215;
  let stripe = sat(.5 - s * tall / 3.05 / px);
  return mix(gold(v), violet(v * 1.02), stripe);
}

// ---- Paper ribbons. Each is a strip wound around an axis: `at` runs across and along it.
// tone: 0 dark .. 1 light
struct Strip { v: f32, a: f32 }
fn wound(at: vec2f, R0: f32, pitch: f32, half: f32, s0: f32, s1: f32, px: f32, front: f32) -> Strip {
  let c = clamp(at.x / R0, -1., 1.); let a = acos(c) * front;
  let s = a + TAU * round((at.y / pitch - a) / TAU);
  let steep = pitch / max(R0 * sqrt(1. - c * c), .02);
  var cover = sat(.5 - (abs(at.y - pitch * s) - half) / (px * sqrt(1. + steep * steep)));
  cover *= sat(.5 + (R0 + px * .5 - abs(at.x)) / px);
  let run = R0 * sqrt(1. - c * c + .02);
  cover *= sat(.5 + (s1 - s) * run / px) * sat(.5 + (s - s0) * run / px);
  // Outside it is lit, inside it lies in its own shade.
  let z = sin(s);
  var v = .56 - .34 * c + .16 * abs(z);
  if (z < 0.) { v = .16 + .26 * c + .10 * abs(z); }
  return Strip(v, cover);
}
const DYE: array<vec4u, 5> = array<vec4u, 5>(
  vec4u(0x9C0A48u, 0xE8246Eu, 0xFF5A97u, 0xFFB6D0u), vec4u(0x0A3FA0u, 0x1C7BEAu, 0x46A8FFu, 0xB4DEFFu),
  vec4u(0x0B6B34u, 0x1FAF5Au, 0x4FD283u, 0xBDF3CFu), vec4u(0x45149Cu, 0x7B3BE4u, 0xA473FAu, 0xDCC7FFu), vec4u(0xA93F04u, 0xF27A14u, 0xFFA63Au, 0xFFDFA0u));
fn dye(i: i32, v: f32) -> vec3f {
  let c = DYE[i]; var o = mix(lin(c.x), lin(c.y), sm(.05, .45, v)); o = mix(o, lin(c.z), sm(.40, .75, v)); return mix(o, lin(c.w), sm(.72, 1.0, v));
}
// Where from the mouth or the middle, angle of the axis, bend; radius, pitch, half width, length in radians; colour, whether it hangs in the mouth.
const RIBBONS = array<array<vec4f, 3>, 4>(
  array<vec4f, 3>(vec4f(-.12, .02, .08, -.12), vec4f(.092, .070, .060, 12.6), vec4f(0., 1., 0., 0.)),
  array<vec4f, 3>(vec4f(.17, -.04, -1.02, .22), vec4f(.080, .066, .056, 12.0), vec4f(1., 1., 0., 0.)),
  array<vec4f, 3>(vec4f(.62, .66, -.62, .0), vec4f(.070, .040, .050, 10.6), vec4f(2., 0., 0., 0.)),
  array<vec4f, 3>(vec4f(-.735, .43, .30, .0), vec4f(.066, .040, .048, 12.4), vec4f(4., 0., 0., 0.)));
fn over(under: vec4f, c: vec3f, a: f32) -> vec4f { return vec4f(mix(under.rgb, c, a), mix(under.a, 1., a)); }
fn ribbons(base: vec4f, q: vec2f, mid: vec2f, hidden: f32, px: f32) -> vec4f {
  var out = base; let go = shot(); if (go < .04) { return out; }
  let n = 4 - i32(m.small);
  for (var i = 0; i < n; i++) {
    let r = RIBBONS[i]; let x = f32(i); let rooted = r[2].y > .5; let long = r[1].w;
    var o = mid + r[0].xy; let wave = m.warm * sin(m.time * 2.1 + x * 1.7) + .8 * sin(m.flip * 24. + x) * sm(.12, .25, m.flip) * sm(.9, .4, m.flip);
    if (!rooted) { o = mix(mid, r[0].xy, go) + vec2f(m.look.x, -m.look.y) * .10; }
    var p = turn2(q - o, -(r[0].z + .05 * wave - .25 * m.look.x));
    let size = select(clamp(go, .02, 1.), 1., rooted); p /= size;
    let y0 = p.y;
    p.x -= (r[0].w + .07 * wave) * y0 * y0 * sign(y0);
    if (rooted) { p.y += (1. - go) * long * r[1].y + .20; } else { p.y += long * r[1].y * .5; }
    if (abs(p.x) > r[1].x + .02) { continue; }
    let root = select(1., sm(-.17, .03, y0), rooted);
    if (root <= 0.) { continue; }
    let grow = select(1., .45 + .55 * sm(-.15, .40, y0), rooted);
    let big = r[1].z + .014 * m.small;
    for (var j = 0; j < 2 + min(i32(m.res), 0); j++) {
      let w = wound(p, r[1].x * grow, r[1].y, big, .4, long - .3, px / size, f32(j) * 2. - 1.);
      let lit = select(1., sm(-.16, .28, y0), rooted);
      out = over(out, dye(i32(r[2].x), w.v * mix(.40, 1., lit)) * mix(vec3f(.42, .25, .16), vec3f(1), lit), w.a * root * select(1., 1. - hidden, rooted));
    }
  }
  return out;
}
// Confetti: place, turn, kind.
fn confetti(base: vec4f, q: vec2f, mid: vec2f, px: f32) -> vec4f {
  var P = array<vec4f, 13>(
    vec4f(.40, .50, .5, 0.), vec4f(.36, .86, -.5, 1.), vec4f(.90, .37, .9, 3.), vec4f(-.40, .80, .3, 3.), vec4f(.90, -.26, .4, 0.), vec4f(-.90, .80, -.5, 1.),
    vec4f(-.86, .02, .3, 0.), vec4f(.74, -.06, -.3, 4.), vec4f(.90, .90, 1.0, 4.), vec4f(-.64, .90, .7, 2.), vec4f(.66, -.40, .2, 1.), vec4f(.13, .68, -.6, 2.), vec4f(.90, .62, .2, 1.));
  let n = 13 - i32(m.small * 6.); let f = m.flip; let go = shot(); var out = base; if (go < .04) { return out; }
  for (var i = 0; i < n; i++) {
    let c = P[i]; let x = f32(i); let kind = i32(c.w);
    var o = mix(mid, c.xy, go) + vec2f(m.look.x, -m.look.y) * .12 * (.5 + .5 * sin(x * 2.4));
    o += m.warm * .024 * vec2f(sin(m.time * 1.3 + x), cos(m.time * 1.7 + x * 2.));
    o.y += .10 * sm(.20, .36, f) * sm(1., .45, f);
    o = clamp(o, vec2f(-.945), vec2f(.945));
    let p = turn2(q - o, -c.z - TAU * sm(.1, 1., f) * sign(c.x) * step(f, .9999) - .25 * m.warm * sin(m.time * 1.9 + x));
    if (dot(p, p) > .02) { continue; }
    let flat_ = mix(1., abs(cos(f * 17. + x)), sm(.0, .2, f) * sm(1., .8, f)); let big = (1. + .75 * m.small) * sm(.02, .20, go);
    // A small sheet, turned in the air: a skewed square with sharp corners.
    let e = vec2f(p.x + p.y * .25 * sin(x * 3.1), p.y);
    let b = vec2f(.056, (.040 + .012 * sin(x * 1.9)) * max(flat_, .2)) * big;
    let d = box2(e, b, .006);
    let w = dot(q - o, vec2f(-.5, .8)); let lit = .5 + .5 * sin(x * 2.7 + 1.);
    let rim = sm(-.012, -.003, d) * (1. - m.small) * clamp(w * 40., -1., 1.);
    out = over(out, dye(kind, .44 + .28 * lit + w * 2.2 + .16 * rim), sat(.5 - d / px));
  }
  return out;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q = squashed(at); let mid = to_world(vec3f(0, MOUTH - .13 * kick(), 0)).xy + SHIFT;
  let c = cone(q, px);
  var out = vec4f(c.col, max(c.wall, c.mouth));
  out = confetti(out, q, mid, px);
  // The front wall stays before what is still inside.
  let early = sm(.75, .35, shot()); 
  out = mix(out, vec4f(c.col, 1.), c.wall * early);
  out = ribbons(out, q, mid, c.wall, px);
  return vec4f(pow(clamp(out.rgb, vec3f(0), vec3f(1)), vec3f(1. / 2.2)) * out.a, out.a);
}
