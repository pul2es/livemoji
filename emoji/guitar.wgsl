//! name: Electric guitar
//! char: 🎸
//! kind: free
//! zoom: 1.095
//! turn: 0.32
//! poke: squash=-.6 flip=1.9

// Local space: the neck runs along y, the front looks along z, the top of the body lies at z = 0.
fn kick() -> f32 { let f = m.flip; return sin(f * 30.) * exp(-f * 5.5) * sm(0., .03, f) * step(f, .999); }
fn pose() -> mat3x3f { return rz(-.785 + .035 * m.warm * sin(m.time * 2.3) + .16 * kick()) * rx(-.12) * ry(-.16); }
const KEY = vec3f(-.40, .76, .51);

// The outline is one smooth curve, given by the corners around it.
const N = 30;
const RIM = array<vec2f, 30>(vec2f(0.000, -1.262), vec2f(-0.243, -1.214), vec2f(-0.410, -1.075), vec2f(-0.481, -0.913), vec2f(-0.438, -0.712), vec2f(-0.302, -0.455), vec2f(-0.345, -0.260), vec2f(-0.418, -0.040), vec2f(-0.404, 0.075), vec2f(-0.340, 0.146), vec2f(-0.246, 0.176), vec2f(-0.186, 0.132), vec2f(-0.216, 0.076), vec2f(-0.272, 0.030), vec2f(-0.268, -0.060), vec2f(-0.205, -0.160), vec2f(-0.090, -0.210), vec2f(0.100, -0.235), vec2f(0.195, -0.215), vec2f(0.238, -0.135), vec2f(0.214, -0.040), vec2f(0.226, 0.026), vec2f(0.290, 0.024), vec2f(0.370, -0.060), vec2f(0.398, -0.200), vec2f(0.305, -0.470), vec2f(0.426, -0.729), vec2f(0.481, -0.929), vec2f(0.416, -1.070), vec2f(0.243, -1.214));
// How far from it, and the way out. All pieces are searched once; what lies close to
// that point needs only the piece found and its two neighbours, or nothing far from the edge.
var<private> found: vec4f = vec4f(9., 9., 0., 0.);
var<private> out2: vec2f;
fn around(i: i32) -> i32 { return i + select(0, N, i < 0) - select(0, N, i >= N); }
fn body(p: vec2f) -> f32 {
  let gone = distance(p, found.xy); let near = gone < .06;
  if (near && abs(found.w) > .17) { return found.w - sign(found.w) * gone; }
  let first = select(0, i32(found.z) - 1, near);
  var best = 9.; var way = vec2f(1, 0); var foot = vec2f(0); var which = 0; let n = select(N, 3, near);
  for (var j = 0; j < n; j++) {
    let i = around(first + j);
    let b = RIM[i]; let a = (RIM[around(i - 1)] + b) * .5; let c = (b + RIM[around(i + 1)]) * .5;
    if (near || distance(p, b) - max(distance(a, b), distance(b, c)) < best) {
      let u = 2. * (b - a); let v = a - 2. * b + c; let q = a - p; let s = c - a;
      var t = sat(-dot(q, s) / dot(s, s)); var e = q + t * (u + t * v); var de = u + 2. * t * v; let turns = select(3, 2, near);
      for (var k = 0; k < turns; k++) {
        let g = dot(de, de); t = sat(t - dot(e, de) / max(g + 2. * dot(e, v), .4 * g));
        e = q + t * (u + t * v); de = u + 2. * t * v;
      }
      let l = length(e); if (l < best) { best = l; way = de; foot = e; which = i; }
    }
  }
  out2 = normalize(vec2f(-way.y, way.x));
  let d = best * sign(-dot(foot, out2));
  if (!near) { found = vec4f(p, f32(which), d); }
  return d;
}

const NUT = .965; const FOOT = -.345;
fn thick() -> f32 { return .030 * m.small; }
// Half of the board, wider towards the body.
fn board(y: f32) -> f32 { return mix(.050, .066, sat((NUT - y) / (NUT - FOOT))) + thick(); }
fn neck(p: vec3f) -> f32 {
  let y = p.y - (NUT + FOOT) * .5; let l = (NUT - FOOT) * .5;
  let q = vec3f(abs(p.x) - board(p.y), abs(y) - l, abs(p.z + .010) - .050) + .012;
  return length(max(q, vec3f(0))) + min(max(q.x, max(q.y, q.z)), 0.) - .012;
}
// The head: it opens from the neck, and its end is a shallow wave.
fn head2(p: vec2f) -> f32 {
  let y = p.y - NUT; let x = abs(p.x);
  let w = .052 + .068 * sm(.0, .085, y) - .034 * sat((y - .07) / .27) + thick();
  let end = y - .302 - .24 * sqrt(x * x + .0006);
  return max(smax((x - w) * .92, end * .96, .022), -y - .01);
}
fn head(p: vec3f) -> f32 {
  let q = vec2f(head2(p.xy), abs(p.z + .030) - .034) + .012;
  return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - .012;
}
// Six posts on the head and their wings beside it.
fn pegs(p: vec3f) -> f32 {
  let y = p.y - NUT - .170; let c = y - .085 * clamp(round(y / .085), -1., 1.); let x = abs(p.x);
  let post = max(length(vec2f(x - .072 + .016 * (y / .085), c)) - .0165, abs(p.z - .012) - .020);
  let wing = ellipsoid(vec3f(x - .172 + .012 * (y / .085), c, p.z + .030), vec3f(.032, .024, .018));
  let axle = max(length(vec2f(c, p.z + .030)) - .007, x - .17);
  return min(post, min(wing, axle));
}
fn pickups(p: vec3f) -> f32 {
  let y = abs(p.y + .585) - .110;
  return box3(vec3f(p.x, y, p.z - .012), vec3f(.100, .042, .024), .016);
}
fn bridge(p: vec3f) -> f32 {
  let plate = box3(p - vec3f(0, -.912, .010), vec3f(.112, .058, .014), .010);
  let c = clamp(round(p.x / .0272 - .5) + .5, -2.5, 2.5) * .0272;
  return min(plate, box3(p - vec3f(c, -.905, .024), vec3f(.0112, .036, .018), .007));
}
fn knobs(p: vec3f) -> f32 {
  let a = length(p.xy - vec2f(.322, -.915)); let b = length(p.xy - vec2f(.222, -1.045));
  let q = vec2f(min(a, b) - .036 + .10 * p.z, abs(p.z - .020) - .026) + .008;
  return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - .008;
}
const DEEP = .085;
fn slab(d: f32, z: f32) -> f32 {
  let q = vec2f(d, abs(z + DEEP) - DEEP) + .030;
  return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - .030;
}
// Everything but the body.
struct Parts { ne: f32, he: f32, pe: f32, pi: f32, br: f32, kn: f32, lo: f32 }
fn parts(p: vec3f) -> Parts {
  var o = Parts(neck(p), 9., 9., 9., 9., 9., 0.);
  if (p.y > .30) { o.he = head(p); o.pe = pegs(p); } else { o.pi = pickups(p); o.br = bridge(p); o.kn = knobs(p); }
  o.lo = min(min(min(o.ne, o.he), o.pe), min(o.pi, min(o.br, o.kn)));
  return o;
}
// The white plate: the body drawn in, cut off by a long bow on the bass side.
fn plate(p: vec2f, d: f32) -> f32 {
  let bow = ellipse(p - vec2f(.105, -.555), vec2f(.300, .370));
  return smax(d + .050, bow, .06);
}
// Polished: sky, horizon, floor. u is how far it looks up to the light.
fn chrome(u: f32) -> vec3f {
  var c = mix(lin(0x6B6663u), lin(0xB9B6B4u), sm(-.9, -.35, u)); c = mix(c, lin(0x3A3D43u), bump(u + .12, .17) * .9);
  c = mix(c, lin(0xD9DEE6u), sm(.0, .35, u)); c = mix(c, lin(0xFAFBFCu), sm(.35, .62, u));
  return mix(c, lin(0xA9B8CCu), sm(.72, 1., u));
}
const AWAY = vec3f(-.018, .026, 0);     // against the way the shade falls
fn shade(p: vec3f, nl: vec3f, P: Parts, S: Parts, d: f32, px: f32) -> vec3f {
  let n = to_world(nl); let key = dot(n, normalize(KEY)); let u = dot(n.xy, vec2f(-.55, .83));
  let ne = P.ne; let he = P.he; let pi = P.pi; let br = P.br; let kn = P.kn; let lo = P.lo;
  let on = lo < .0025; var c = vec3f(0);
  // One grain for both woods.
  let grain = noise(p.xy * select(vec2f(70., 7.), vec2f(130., 9.), lo == ne)) - .5;
  if (on && lo == ne) {
      // Rosewood with steel frets, closer and closer towards the body.
      c = mix(lin(0x2A1A16u), lin(0x4A332Bu), sm(-.35, .95, p.y)) * (1. + 1.8 * m.small); let y = (NUT - p.y) / 1.72;
      c *= 1. + .16 * grain;
      let k = -log2(max(1. - y, .01)) * 12.; let j = max(round(k), 1.); let fy = NUT - 1.72 * (1. - exp2(-j / 12.));
      let fret = (p.y - fy);
      if (m.small < .5 && j < 22.) {
        // Inlays in the middle of some fields.
        let f = floor(k) + 1.; let my = NUT - 1.72 * (1. - exp2(-(f - .5) / 12.));
        let odd = ((688808u >> u32(f)) & 1u) == 1u;
        let q = vec2f(select(9., p.x, odd), p.y - my); let two = vec2f(select(9., abs(p.x) - .026, f == 12.), p.y - my);
        c = mix(c, lin(0xE9E4D8u), sat(.5 - (min(length(q), length(two)) - .0095) / px));
        c = mix(c, c * .45, sm(.012, .0, -fret - .004) * step(fret, 0.));
        let round_ = clamp(fret / .0055, -1., 1.);
        c = mix(c, mix(lin(0x70737Au), lin(0xF2F4F6u), sm(-.6, .6, round_)), sat(.5 - (abs(fret) - .0050) / px));
      }
      c = mix(c, lin(0xF1EBDCu), sat(.5 + (p.y - NUT + .014) / px));
      c *= mix(.62, 1., sm(.0, .012, board(p.y) - abs(p.x)));
      c = mix(mix(lin(0x5A3216u), lin(0xC98A4Au), sm(-.5, .8, key)), c, step(.5, nl.z));
  } else if (on && lo == he) {
      c = mix(lin(0x9A5A22u), lin(0xD9964Au), sm(-.3, .5, key)); c = mix(c, lin(0xF0BC78u), sm(.35, .95, key + .25 * (p.y - NUT - .15)));
      c *= 1. + .13 * grain * (1. - m.small);
      c *= mix(vec3f(.62, .46, .32), vec3f(1), sm(-.010, .012, S.pe + .004));
      // The strings run on to their posts.
      if (m.small < .5) {
        let a3 = vec3f(.0413, .0248, .0083); let b3 = vec3f(.076, .060, .044) - a3; let y3 = vec3f(.085, .170, .255);
        let e = abs(p.x) - a3; let t3 = saturate((e * b3 + (p.y - NUT) * y3) / (b3 * b3 + y3 * y3));
        let g3 = (e - b3 * t3) * (e - b3 * t3) + (p.y - NUT - y3 * t3) * (p.y - NUT - y3 * t3); let g = sqrt(min(g3.x, min(g3.y, g3.z)));
        c = mix(c, lin(0xF4F2EEu), sat(.5 - (g - .0024) / px) * .85);
      }
      c *= mix(.6, 1., sm(-.004, .03, p.y - NUT));
  } else if (on) {
    c = chrome(u * 1.15 + .12 * (p.y + p.x) + .12 * m.warm * sin(m.time * 2.1));
    if (lo == pi && nl.z > .9) {
      // A flat cover: one sheet of sky, darker towards its foot.
      let y = abs(p.y + .585) - .110; let w = p.x * -.6 + (p.y + .585 - sign(p.y + .585) * .110);
      c = mix(lin(0x6E727Au), lin(0xB9BEC6u), sm(-.100, -.030, w)); c = mix(c, lin(0xFCFDFEu), sm(-.030, .015, w)); c = mix(c, lin(0x8C96A4u), sm(.030, .075, w));
      let hole = length(vec2f(p.x - clamp(round(p.x / .0272 - .5) + .5, -2.5, 2.5) * .0272, y - .012)) - .0062;
      c = mix(c, lin(0x4B4E54u), sat(.5 - hole / px) * (1. - m.small));
    }
    if (lo == br) { let w = p.x * -.8 + p.y + .912; let flat_ = mix(mix(lin(0x7A7F87u), lin(0xF4F6F8u), sm(-.10, .02, w)), lin(0x98A1ADu), sm(.03, .11, w)); c = mix(c, flat_, sm(.9, .98, nl.z)) * mix(1., .40, sm(.034, .028, p.z) * step(abs(p.x), .080) * step(abs(p.y + .905), .036)); }
    if (lo == P.pe) { c = mix(c, lin(0x4E525Au), bump(dot(n.xy, vec2f(-.55, .83)) + .30, .22) * .7 * step(.118, abs(p.x))); }
    if (lo == kn) { c = mix(c, mix(lin(0x8A8E95u), lin(0xF0F2F4u), sm(-.7, .8, n.x * -2. + (p.y + p.x * -1. + 1.17) * 6.)), sm(.9, .98, nl.z) * .7); }
  } else {
  let w = to_world(p);
  // Lacquer: the lid swells towards its rim, so the light rolls round it.
  let roll = sm(-.048, .0, d); let big = normalize(vec3f(out2 * roll * .60, 1.) + nl * vec3f(1., 1., .2));
  let bn = to_world(big); let bk = dot(bn, normalize(KEY)); let bu = dot(bn.xy, vec2f(-.55, .83));
  let fall = dot(w.xy, vec2f(-.35, .60)) + .42;
  c = mix(lin(0x43020Au), lin(0x850512u), sm(-.45, .30, bk)); c = mix(c, lin(0xB40B1Au), sm(.10, .66, bk + .30 * fall));
  c = mix(c, lin(0xD61F2Au), sm(.58, .98, bk + .26 * fall) * .85);
  c = mix(c, lin(0x6E0510u), sm(.10, -.42, fall) * .60);
  // A sheet of light with one crisp edge lies on the lid and bends down at the rim.
  let sheet = dot(w.xy, vec2f(-.80, .60)) - .155 - .10 * roll * dot(bn.xy, vec2f(-.8, .6)) + (n.x - .1) * .35 + .05 * m.warm * sin(m.time * 2.1);
  c = mix(c, lin(0xFF5A60u), sat(.5 + sheet / max(px, .006)) * mix(.36, .08, sm(.0, .55, sheet)) * sm(.80, .97, nl.z));
  c = mix(c, lin(0xFFA9AAu), bump(bu - .52, .10) * sm(.35, .8, roll) * .85);
  c = mix(c, lin(0x3E0209u), sm(.25, -.9, nl.z) * .6);
  let top = sm(.80, .97, nl.z);
  let g = plate(p.xy, d);
  let q = p.xy + to_local(AWAY).xy * .35; let sg = plate(q, d + dot(q - p.xy, out2));
  c *= mix(1., .62, sm(.02, -.012, sg) * top);
  var white = mix(lin(0xC9CBD0u), lin(0xF7F7F5u), sm(-.28, .22, fall));
  // Its cut edge: a dark ply, then a light bevel.
  white = mix(white, lin(0xFFFFFFu), bump(g + .010, .005) * .6);
  white = mix(white, lin(0x55565Cu), sat(.5 - (-g - .0055) / px) * .75);
  if (m.small < .5) {
    // Screws with slotted heads.
    let x4 = p.x - vec4f(.262, -.165, .245, -.090); let y4 = p.y - vec4f(-.268, -.555, -.50, -.320); let l4 = x4 * x4 + y4 * y4;
    let e5 = p.xy - vec2f(.235, -.840); let h = sqrt(min(min(min(l4.x, l4.y), min(l4.z, l4.w)), dot(e5, e5)));
    let v = dot(select(vec4f(0), x4 - y4, l4 < vec4f(.0002)), vec4f(1)) + select(0., e5.x - e5.y, dot(e5, e5) < .0002);
    let head_ = mix(mix(lin(0x8D9199u), lin(0xF6F7F8u), sm(.010, -.008, v)), lin(0x3E4147u), sat(.5 - (abs(v + .001) - .0022) / px));
    white = mix(white, white * .55, sm(.016, .009, h)); white = mix(white, head_, sat(.5 - (h - .0105) / px));
  }
  c = mix(c, white, sat(.5 - g / px) * top);
  c *= mix(vec3f(.40, .32, .34), vec3f(1), max(sm(-.010, .020, S.lo), 1. - top));
  let tight = min(min(pi, br), min(kn, ne));
  c *= mix(.6, 1., sm(.0, .016, tight));
  }
  return c;
}
// Six strings over all of it, as a sheet of their own: how much, and how bright.
fn strings(p: vec2f, px: f32) -> vec3f {
  let s = (NUT - p.y) / (NUT + .895);
  let gap = mix(.0165, .0230, s); let i = clamp(round(p.x / gap - .5), -3., 2.);
  let f = m.flip - .015 * (i + 3.); let on = step(0., f) * step(m.flip, .999);
  let ring = exp(-f * 3.6) * sm(1., .7, f) * on;
  let wave = (sin(s * 9.4248 - f * 95.) * .6 + sin(s * 3.1416) * sin(f * 120. + i) * .5) * sm(0., .08, s) * sm(1., .92, s);
  let x = p.x - (i + .5) * gap - wave * ring * .016;
  let w = mix(.0036, .0020, (i + 3.) / 5.) + .0014 * ring;
  let run = bump(fract(m.time * .55 + i * .06) * 1.5 - .25 - s, .10) * m.warm;
  let shade = sat(.5 - (abs(x - w * 1.7) - w * .9) / px);
  return step(abs(s - .5), .5) * vec3f(sat(.5 - (abs(x) - w) / px), .60 + .30 * sin(s * 7. + i * .2) + run * 1.2 + ring * .3, shade);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let kicked = kick() * vec2f(.020, .030);
  let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.) - kicked - vec2f(.0, .018);
  let o = to_local(vec3f(q, 1.)); let d = to_local(vec3f(0, 0, -1));
  let ax = to_world(vec3f(0, 1, 0)).xy; let along = dot(q, ax) / dot(ax, ax); let side = length(q - ax * along);
  let far = side > select(select(.60, .13, along > .26), .26, along > .98);
  // From the plane above everything to the one below; then four looks around the point for
  // its slope, one at the point itself and one where its light comes from.
  var t = (o.z - .055) / -d.z; let last = (o.z + .24) / -d.z; var step_ = select(select(0, -1, along < .28), 9, far); let n = 38 + min(i32(m.res), 0);
  var p = vec3f(0); var nl = vec3f(0); var P: Parts; var S: Parts; var rim = 9.;
  for (var i = 0; i < n && step_ < 7; i++) {
    var x = o + d * t; var e = vec3f(0);
    // First the outline, searched for in the middle of the pixel and of the body.
    if (step_ < 0) { let c = o + to_local(vec3f((spot.at - at) * vec2f(sqrt(s), 1. / s), 0.)); x = c + d * ((c.z + .03) / -d.z); }
    if (step_ > 0) {
      e = vec3f(f32(((step_ + 2) >> 1u) & 1), f32(((step_ - 1) >> 1u) & 1), f32((step_ - 1) & 1)) * 2. - 1.;
      x = p + e * .0008;
      if (step_ == 5) { x = p; } else if (step_ == 6) { x = p + to_local(AWAY) + vec3f(0, 0, .022); }
    }
    let Q = parts(x); var h = Q.lo; var b = 9.;
    if (step_ == 0 && x.z > .003) { h = min(h, x.z); }
    else if (step_ < 0 || (x.y < .30 && step_ < 6)) { b = body(x.xy); h = min(h, slab(b, x.z)); }
    if (step_ < 0) {
      step_ = 0; if (b > .16 && side > .13) { break; }
    } else if (step_ == 0) {
      p = x; if (h < .0006) { step_ = 1; } else { t += max(h * .95, .0010 + .0003 * f32(i)); }
      if (t > last || (i > 28 && step_ == 0)) { break; }
    } else {
      if (step_ < 5) { nl += e * h; } else if (step_ == 5) { P = Q; rim = b; } else { S = Q; }
      step_ += 1;
    }
  }
  var c = vec4f(0);
  if (step_ == 7) {
    c = vec4f(shade(p, normalize(nl), P, S, rim, px), 1);
    let g = strings((o + d * ((o.z - .048) / -d.z)).xy, px) * (1. - m.small) * step(-.02, p.z);
    c = vec4f(mix(c.rgb * (1. - .4 * g.z), mix(lin(0x8F9298u), lin(0xFFFFFFu), sat(g.y)), g.x * .92), 1);
    c = vec4f(pow(clamp(c.rgb, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  }
  return c;
}
