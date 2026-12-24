//! name: Alien
//! char: 👽
//! kind: free
//! zoom: 1.07
//! turn: 0.40
//! poke: squash=-.7 hop=.6 act=5 flip=1.8

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn pose() -> mat3x3f { return rz(m.warm * (.055 * sin(m.time * 1.3) + .16 * m.look.x)); }
// The click: two pulses of green light, and a lid that slides over the eye from the nose outwards.
fn pulse() -> f32 { return hold(.02, .20, .26, .52) + .85 * hold(.46, .62, .68, .98); }
fn lid() -> f32 { return hold(.10, .22, .30, .44) + hold(.56, .63, .68, .78); }

// ---- The head: a ball that narrows to the chin, one formula from top to foot.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0002), p.yz); }
fn head(p: vec3f) -> f32 {
  let y = (p.y + .02) / .975; let t = max(.38 - y, 0.);
  let g = 1. - (.250 - .012 * t) * t * t; let w = vec2f(.905, .80) * g;
  let q = vec3f(p.x / w.x, y, p.z / w.y); let k = length(q);
  return k * (k - 1.) / max(length(vec3f(q.x / w.x, q.y / .975 + (q.x * q.x + q.z * q.z) * .60 * t / g, q.z / w.y)), 1e-3);
}
// Place in the eye: x along it, up and outwards; y across.
const EYE = vec2f(.435, .030);
fn in_eye(q: vec2f) -> vec2f { let v = turn2(q - EYE, -.82); return vec2f(v.x, v.y + .14 * v.x * v.x - .012); }
fn eye(e: vec2f) -> f32 {
  let big = .02 * m.small;
  // Fuller at the nose, finer at the temple.
  return ellipse(vec2f(e.x, e.y / (1. - .52 * clamp(e.x, -.6, .6))), vec2f(.418, .252) + big);
}
fn map(p: vec3f) -> f32 {
  let q = fold(p); let a = eye(in_eye(q.xy));
  // Shallow sockets, a thin nose bridge and round cheeks.
  let dip = .058 * (1. - tanh(a * 9.)) * .5 * sm(.0, .3, p.z);
  let lips = .030 * exp(-dot((p.xy - vec2f(0, -.60)) / vec2f(.24, .11), (p.xy - vec2f(0, -.60)) / vec2f(.24, .11)));
  return head(p) + dip - lips * step(0., p.z);
}
fn feel(p: vec3f) -> vec4f {
  var n = vec3f(0); var o = 0.; var k = 1.;
  for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    let j = f32(i - 3); let far = .014 * j * j + .01;
    if (i == 4) { n = normalize(n); }
    let d = map(select(p + n * far, p + e * .002, i < 4));
    if (i < 4) { n += e * d; } else { o += max(far - d, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 2.4 * o));
}

// Satin skin, silver with a breath of green; the shade turns to deep sea green.
fn satin(v: f32) -> vec3f {
  var c = mix(hex(0x3A5250u), hex(0x657F7Bu), sm(.0, .30, v)); c = mix(c, hex(0x98AEA9u), sm(.18, .54, v));
  c = mix(c, hex(0xBFD0CAu), sm(.42, .78, v)); return mix(c, hex(0xE2EFEAu), sm(.70, 1.02, v));
}
fn paint(p: vec3f, px: f32, glow: f32) -> vec3f {
  let f = feel(p); let n = to_world(f.xyz); let q = fold(p); let side = sign(p.x);
  let edge = 1. - sat(n.z);
  var v = .30 * n.z + .34 * n.y + .33 + .06 * p.y - .05 * n.x;
  v += .26 * exp(-dot((n.xy - vec2f(-.06, .42)) / vec2f(.46, .34), (n.xy - vec2f(-.06, .42)) / vec2f(.46, .34)));
  var c = satin(v);
  c = mix(c, satin(v - .34), pow(edge, 2.6) * mix(.85, .45, sm(-.4, .7, n.y)));
  c = mix(c * vec3f(.50, .62, .60), c, f.w);
  c = mix(c, hex(0x86FF9Au), glow * .75 * pow(edge, 1.6));
  if (p.z < 0.) { return c; }
  let e = in_eye(q.xy); let a = eye(e);
  // Nostrils and the smile, both sunk into the skin.
  let no = ellipse(turn2(q.xy - vec2f(.044, -.375), -.35), vec2f(.013, .025) + .006 * m.small);
  c = mix(c, hex(0x2C4440u), sat(.5 - no / px) * (1. - m.small));
  let s = vec2f(p.x, p.y + .545); let up = -.085 + 1.15 * s.x * s.x; let lo = -.135 + 2.30 * s.x * s.x + .5 * s.x * s.x * s.x * s.x;
  let wide = .5 * (up - lo) + .022 * m.small; let mo = abs(s.y - .5 * (up + lo)) - wide;
  c = mix(c, satin(.95), .55 * bump(s.y - lo + .012, .012) * sm(.20, .10, abs(s.x)));
  let mc = mix(hex(0x152522u), hex(0x3A5550u), sm(.0, -.040, s.y - up));
  c = mix(c, mc, sat(.5 - mo / px) * step(abs(s.x), .23));
  // The eye: a dome of black glass.
  c = mix(c, satin(v - .36), .75 * exp(-max(a, 0.) / .030));
  let u = e / vec2f(.42, .30); let ax = turn2(vec2f(u.x, u.y) * .74, .82);
  let g = normalize(vec3f(ax.x * side, ax.y, sqrt(max(1. - dot(ax, ax), .02))) + vec3f(.12, .2, .35) * vec3f(f.x, f.y, 0.));
  let r = reflect(vec3f(0, 0, -1), to_world(g));
  var ec = mix(hex(0x050807u), hex(0x18211Fu), sm(.5, -1.1, r.y));
  ec = mix(ec, hex(0x3E524Du), .75 * sm(-.05, .0, a) * sm(-.2, .9, g.y));
  let sl = normalize(vec3f(-.26, .60, .72));
  let lx = normalize(cross(vec3f(.35, 1., 0.), sl)); let ly = cross(sl, lx);
  let w = vec2f(dot(r, lx) / .50, dot(r, ly) / .34);
  ec = mix(ec, hex(0xD5E2DDu), .92 * exp(-pow(dot(w, w), 1.35)) * step(0., dot(r, sl)));
  ec = mix(ec, hex(0x59F07Au), glow * .5 * sm(-.12, .0, a));
  // The lid comes from the nose side.
  let k = lid();
  if (k > 0.) {
    let ed = e.x + .52 - 1.20 * k + .55 * e.y * e.y; let lv = .30 + .30 * g.z + .22 * g.y;
    var lc = satin(lv - .10); lc = mix(lc, satin(lv + .22), bump(ed + .018, .014));
    ec = mix(ec, vec3f(.01, .02, .02), .7 * exp(-max(ed, 0.) / .035));
    ec = mix(ec, lc, sat(.5 - ed / px));
  }
  return mix(c, ec, sat(.5 - a / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let glow = pulse(); let s = 1. + .075 * min(glow, 1.);
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.) * s;
  let o = to_local(vec3f(q, 1.2)); let d = to_local(vec3f(0, 0, -1));
  var t = 0.; var hit = false; var low = 9.;
  for (var i = 0; i < 60; i++) {
    let h = map(o + d * t); low = min(low, h);
    hit = h < .0008; if (hit || t > 2.3) { break; }
    hit = h < .006; t += h * .85;
  }
  if (hit) { return vec4f(paint(o + d * t, px * s, glow), 1.); }
  if (glow <= 0.) { return vec4f(0); }
  let b = max(abs(at.x), abs(at.y)) / m.zoom;
  let a = glow * (.80 * exp(-low / .045) + .22 * exp(-low / .08)) * sm(.995, .86, b);
  return vec4f(mix(hex(0x39E06Au), hex(0xB6FFB0u), exp(-low / .03)), 1.) * sat(a);
}
