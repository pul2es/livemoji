//! name: Halo
//! char: 😇
//! kind: free
//! turn: 0.40
//! idle: 2.2
//! zoom: 1.05
//! poke: squash=-2.2 hop=2.2 act=5 flip=1.7

// The ring's flight after a click; the head ducks a little under it.
fn fly() -> f32 { return select(0., sm(.04, .22, m.flip) * sm(.72, .40, m.flip), m.flip < 1.); }
// The radius of the head, which stands on one foot; all that sits on it is measured in it.
fn ball() -> f32 { return .935 * (1. - .06 * fly()); }
fn joy() -> f32 { return m.act + .35 * m.warm; }
fn pose() -> mat3x3f { return rz(.030 * m.warm * sin(m.time * .9)); }

fn feat(p: vec2f) -> f32 {
  let j = joy(); let q = vec2f(abs(p.x), p.y);
  let eye = arc(q, vec2f(.340, -.010 + .02 * j), .182, 1.18, 0., .065, .022) - .010 * m.small;
  // A calm smile: one stroke that swells in the middle.
  let s = arc(vec2f(p.x, -p.y), vec2f(0, .045), .480 + .01 * j, .93 + .05 * j, 0., .058 + .010 * j, .011) - .014 * m.small;
  return min(eye, s);
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * .016;
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7)) * (1. - .24 * m.small);
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The ring of glass: a flat band with round edges.
const WIDE = .800;                    // to the middle of the band
const BAND = vec2f(.166, .046);       // half its width and height
struct Ring { c: vec3f, up: vec3f, k: f32 }
// After a click it is pressed down, shoots up level, wobbles round like a coin and lands.
fn ring() -> Ring {
  let f = m.flip; let high = fly();
  let press_ = select(0., bump(f - .06, .05) * sm(0., .05, f) + .6 * bump(f - .72, .06), f < 1.);
  let coin = select(0., sm(.10, .30, f) * sm(1., .60, f), f < 1.);
  let bob = m.warm * sin(m.time * 2.1);
  let a = f * 26.;
  let lean = -.10 * m.look.x + .035 * m.warm * sin(m.time * 1.5 + 1.) + .10 * coin * cos(a);
  let open_ = .275 + .10 * m.look.y - .10 * high + .02 * bob + .09 * coin * sin(a);
  let up = normalize(vec3f(lean, 1., open_)); let k = 1. - .05 * max(coin, m.warm * abs(m.look.x));
  // It never leaves the picture, however it is held.
  let room = 2.035 / m.squash - 1. - k * ((WIDE + BAND.x) * sqrt(1. - up.y * up.y) + .035);
  let y = min(.742 + .020 * bob - .060 * press_ + .18 * high, room);
  return Ring(vec3f(.12 * m.look.x, y, .0), up, k);
}
fn band(p: vec3f, r: Ring) -> f32 {
  let y = dot(p, r.up); let d = length(p - r.up * y) - WIDE;
  return ellipse(vec2f(d, y), BAND + vec2f(.012, .02) * m.small);
}
struct Seen { col: vec3f, a: f32, z: f32 }
fn see_ring(q: vec2f, px: f32) -> Seen {
  let r = ring(); let o = vec3f(q - r.c.xy, 0.) / r.k;
  if (abs(o.y) > .55) { return Seen(vec3f(0), 0., -9.); }
  // Start where the ray meets the slab of the band.
  let mid = -dot(o, r.up) / r.up.z; let half = 1.6 * BAND.y / r.up.z + .02;
  var z = min(mid + half, 1.1); var near = 1e3; var p = o;
  let steps = 44 + min(i32(m.res), 0); let corners = 4 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    let e = vec3f(o.xy, z); let h = band(e, r);
    if (h < near) { near = h; p = e; }
    if (h < .0006 || z < mid - half) { break; }
    z -= max(h * .85, .003);
  }
  let a = sat(1. - (near - .0006) * r.k / px);
  if (a <= 0.) { return Seen(vec3f(0), 0., -9.); }
  var g = vec3f(0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * band(p + e * .0015, r);
  }
  let n = normalize(g); let edge = 1. - sat(n.z);
  let out = normalize(p - r.up * dot(p, r.up));
  let front = out.z; var across = (length(p) - WIDE) / BAND.x;
  // Its underside is all edge.
  if (dot(p, r.up) < 0. && across > 0.) { across = 1.; }
  // Deep blue behind, clear cyan where it comes forward and the light gathers in the lip.
  var c = mix(hex(0x2147EAu), hex(0x3D7CFFu), sm(-1., -.25, front));
  c = mix(c, hex(0x58A2FFu), sm(-.35, .30, front)); c = mix(c, hex(0x66BCFFu), sm(.30, 1., front));
  let lip = sm(.0, .85, front);
  c = mix(c, hex(0x7FDCFFu), sm(-.50, .30, across) * lip); c = mix(c, hex(0xB4FAFFu), sm(.10, .74, across) * lip);
  // Its edges are deeper: the glass is seen lengthwise there.
  c = mix(c, hex(0x2A6CFBu), sm(-.40, -.95, across) * mix(.45, 1., lip));
  c = mix(c, mix(hex(0x0C1FA8u), hex(0x1F5CF0u), sm(-.9, .2, front)), sm(mix(.45, .66, lip), mix(1., .96, lip), across));
  // Light comes through the glass: along the inner lip behind, and at the foot in front.
  c = mix(c, hex(0x74B4FFu), bump(across + .62, .34) * sm(.1, -.7, front) * .62);
  c = mix(c, hex(0x3F9BFFu), sm(-.45, -1., n.y) * sm(-.1, .7, front) * .75);
  let run = m.phase * 1.3 + m.flip * 12.5664; let l = dot(out.xz, vec2f(sin(run), cos(run)));
  c = mix(c, hex(0xE6FBFFu), sm(.86, 1., l) * sm(.9, .2, abs(across)) * m.warm * .85);
  return Seen(c, a, p.z * r.k);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let all = squashed(at); let big = ball(); let ps = px / big; var q = (all - vec2f(0., big - 1.03)) / big;
  var out = vec4f(0); var ground = -9.;
  let r = length(q); let a = sat((1. - r) / ps + .5);
  let h = see_ring(all, px);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.))); ground = w.z * big;
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let c = (vec2f(abs(p.x), p.y) - vec2f(.635, -.17)) / vec2f(.34, .28);
      var s = mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * (.55 + .3 * sat(joy())));
      s = face(s, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1);
      col = mix(col, s, sm(0., .12, p.z));
    }
    let k = ring(); let u = vec3f(all + vec2f(0, .075) - k.c.xy, ground + .06) / k.k;
    col = mix(col, hex(0xF0A012u), sm(.11, -.06, band(u, k)) * .52);
    out = vec4f(col, 1) * a;
  }
  // The far half passes behind the head.
  let seen = select(h.a, h.a * (1. - a), h.z < 0.);
  return mix(out, vec4f(h.col, 1), seen);
}
