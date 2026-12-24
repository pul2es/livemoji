//! name: Gem
//! char: 💎
//! kind: free
//! zoom: 1.065
//! turn: 0.40
//! idle: 1
//! poke: flip=1.1 hop=1.2

fn ease() -> f32 { let f = m.flip; return f * f * f * (f * (f * 6. - 15.) + 10.); }
fn burst() -> f32 { return sq(sin(m.flip * TAU * .5)) * step(m.flip, .9999); }
fn pose() -> mat3x3f { return rx(.24) * ry(.20 + .22 * m.warm * sin(m.time * 1.6) + ease() * TAU); }

// A brilliant cut as the space between planes. Each kind of facet goes around
// the axis: how far its normal leans out, how far it points up, its distance.
const TABLE = .44;
const BEZEL = vec3f(.7071, .7071, .7071);
const STAR = vec3f(.42, .9075, .6240);
const UPPER = vec3f(.785, .6195, .7699);
const GIRDLE = vec3f(1., 0., .9808);
const LOWER = vec3f(.800, -.600, .8086);
const PAVILION = vec3f(.757, -.6534, .7831);
struct Ray { in: f32, out: f32, nin: vec3f, nout: vec3f }
fn cut(k: ptr<function, Ray>, o: vec3f, d: vec3f, n: vec3f, w: f32) {
  let v = dot(n, d); let t = (w - dot(n, o)) / v;
  if (v < 0.) { if (t > (*k).in) { (*k).in = t; (*k).nin = n; } }
  else if (t < (*k).out) { (*k).out = t; (*k).nout = n; }
}
fn around(c: vec2f, f: vec3f) -> vec3f { return vec3f(c.x * f.x, f.y, c.y * f.x); }
const STEP16 = vec2f(.9238795, .3826834);
const HALF16 = vec2f(.9807853, .1950903);
fn spun(c: vec2f, s: vec2f) -> vec2f { return vec2f(c.x * s.x - c.y * s.y, c.x * s.y + c.y * s.x); }
fn cross_gem(o: vec3f, d: vec3f) -> Ray {
  var k = Ray(-1e3, 1e3, vec3f(0, 1, 0), vec3f(0, 1, 0));
  cut(&k, o, d, vec3f(0, 1, 0), TABLE);
  var c = vec2f(1, 0);
  for (var i = 0; i < 16; i++) {
    let h = spun(c, HALF16);
    cut(&k, o, d, around(h, UPPER), UPPER.z);
    cut(&k, o, d, around(h, GIRDLE), GIRDLE.z);
    cut(&k, o, d, around(h, LOWER), LOWER.z);
    if ((i & 1) == 0) { cut(&k, o, d, around(c, BEZEL), BEZEL.z); cut(&k, o, d, around(c, PAVILION), PAVILION.z); }
    else { cut(&k, o, d, around(c, STAR), STAR.z); }
    c = spun(c, STEP16);
  }
  return k;
}
// How far the point p of facet n is from the next edge.
fn rim(p: vec3f, n: vec3f) -> f32 {
  var e = 1e3; var c = vec2f(1, 0);
  for (var i = 0; i < 17; i++) {
    let h = spun(c, HALF16);
    let odd = (i & 1) == 1;
    for (var j = 0; j < 5; j++) {
      var q = around(h, UPPER); var w = UPPER.z;
      if (j == 1) { q = around(h, GIRDLE); w = GIRDLE.z; }
      if (j == 2) { q = around(h, LOWER); w = LOWER.z; }
      if (j == 3) { q = around(c, select(BEZEL, STAR, odd)); w = select(BEZEL.z, STAR.z, odd); }
      if (j == 4) { q = around(c, PAVILION); w = PAVILION.z; if (odd) { q = vec3f(0, 1, 0); w = TABLE; } }
      let a = dot(q, n);
      if (a < .9999) { e = min(e, (w - dot(q, p)) / sqrt(1. - a * a)); }
    }
    c = spun(c, STEP16);
  }
  return e;
}
// The room, seen through the stone or on it.
fn room(r: vec3f) -> f32 {
  let u = dot(r, normalize(vec3f(-.45, .75, .48)));
  return .30 + .28 * r.y + .75 * sm(.55, .85, u) + .45 * sm(.70, .90, dot(r, normalize(vec3f(.80, .10, .55)))) + .35 * sm(.80, .95, dot(r, normalize(vec3f(-.7, -.6, .2))));
}
// Deep blue to cyan to nearly white: the light turns greener as it grows.
fn ice(v: f32) -> vec3f {
  var c = mix(hex(0x0C5CC0u), hex(0x2490F0u), sm(.0, .26, v)); c = mix(c, hex(0x4CBEFFu), sm(.20, .46, v));
  c = mix(c, hex(0x92E0FFu), sm(.42, .70, v));
  return mix(c, hex(0xF0FDFFu), sm(.66, 1.0, v));
}
fn render(at: vec2f, px: f32) -> vec4f {
  let mid = vec3f(0, -.36, 0);
  let o = to_local(vec3f(at, 2.)) + mid; let d = to_local(vec3f(0, 0, -1));
  let k = cross_gem(o, d);
  if (k.in >= k.out) { return vec4f(0); }
  let p = o + d * k.in; let n = k.nin;
  // Into the stone, and from wall to wall.
  var q = p; var v = refract(d, n, 1. / 1.75); var sum = 0.; var left = 1.;
  for (var i = 0; i < 3; i++) {
    let s = cross_gem(q, v); q += v * s.out;
    let e = refract(v, -s.nout, 1.75);
    if (dot(e, e) > .1) { let f = select(.65, 1., i == 2); sum += left * f * room(to_world(e)); left *= 1. - f; }
    v = reflect(v, -s.nout);
  }
  sum += left * room(to_world(v)) * .8;
  let nw = to_world(n); let r = reflect(vec3f(0, 0, -1), nw);
  let key = dot(nw, normalize(vec3f(-.40, .76, .51)));
  let side = sm(.35, 1., dot(nw, normalize(vec3f(-.80, -.12, .58)))) * sm(.2, -.3, n.y);
  let flat_top = step(.99, n.y);
  let crown = sm(-.1, .1, n.y); let bezel = crown * (1. - flat_top);
  // Mostly the light of the facet itself, one tone each, so that the cut stays clear;
  // the fire of the depth plays over it. The table is a window into the blue.
  let shine = sat(room(r) - .42);
  // Neighbours in the crown differ by their turn and by their kind: stars dark, bezels light.
  let kind = .10 * bump(n.y - .707, .03) - .16 * bump(n.y - .9075, .04) - .05 * bump(n.y - .6195, .03);
  let own = .08 + .50 * sm(-.70, .95, key) + .24 * side - .20 * flat_top + kind - .22 * bezel * (max(nw.x, -.45) + .10)
    - .34 * sm(.50, .05, nw.z) * (1. - flat_top);   // facets that turn away hold the outline
  let play = mix(.30, .13, crown) * (1. + .5 * flat_top) * (1. - .4 * m.small);
  var c = ice(own + play * (sum - .30) + .12 * (at.y - .35 * at.x));
  // A breath of the rainbow where the light comes out strongest.
  let fire = sm(.62, 1.1, sum) * sm(0., -.35, at.y);
  c = mix(c, mix(hex(0xDFD6FFu), hex(0xC4FFF6u), sm(-.4, .4, at.x + v.x * .5)), fire * .42);
  // The lamp slides over the upper facets, and lies as one soft sheet on the table.
  let band = sm(.34, .0, abs(dot(at, vec2f(.86, .51)) + .14 + 1.1 * nw.x)) * sat(nw.y * 1.6) * bezel;
  let sheet = sm(.30, -.45, at.x + (at.y - .55) * .8) * flat_top;
  c = mix(c, hex(0xF8FFFFu), sat(shine * .55 * bezel + band * .85 + sheet * .85 + burst() * .5 * sm(.1, .5, sum)));
  // Ground edges: a fine line of light, white above, blue below.
  let e = rim(p, n) - .0045 + .004 * m.small; let lit = sm(-.1, .7, key);
  let line = sat(.5 - e / px);
  c = mix(c, mix(hex(0x7CCDFFu), hex(0xF0FDFFu), lit), line * mix(.42, .85, lit) + sm(.028, .0, e) * .16);
  // The girdle is one dark line.
  c = mix(c, hex(0x1C78DCu), sm(.08, .02, abs(n.y)) * .80);
  return vec4f(c, 1);
}
