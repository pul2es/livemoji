//! name: Lion
//! char: 🦁
//! kind: free
//! zoom: 1.12
//! turn: 0.32
//! idle: 2.4
//! poke: squash=-.7 hop=.5 flip=1.9

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn roar() -> f32 { return hold(.10, .26, .46, .64); }
var<private> gape: f32;   // the roar of this moment
fn pose() -> mat3x3f { return rx(.10 * hold(.0, .08, .10, .22) - .13 * roar()) * rz(.012 * m.warm * sin(m.time * 1.4) + .02 * roar() * sin(m.flip * 70.)); }

// ---- The mane, one half of it, from the back to the front and from the neck to the
// crown: root and tip of each lock; then half its width, its bow, how light it is, and
// the height of its layer.
const LOCKS = 24;
const EARS = 8;
const FACE = 16;
const ENDS = array<vec4f, LOCKS>(
  vec4f(0.12, -0.2, 0.26, -0.97), vec4f(0., -0.2, 0., -1.02), vec4f(0.22, -0.2, 0.52, -0.92), vec4f(0.3, -0.12, 0.78, -0.73),
  vec4f(0.35, -0.02, 0.92, -0.5), vec4f(0.38, 0.12, 0.99, -0.24), vec4f(0.36, 0.26, 1., 0.06), vec4f(0.32, 0.36, 0.96, 0.36),
  vec4f(0.06, -0.2, 0.12, -0.8), vec4f(0.18, -0.2, 0.39, -0.83), vec4f(0.28, -0.12, 0.65, -0.66), vec4f(0.34, 0., 0.8, -0.42),
  vec4f(0.36, 0.14, 0.87, -0.14), vec4f(0.34, 0.26, 0.89, 0.16), vec4f(0.2, 0.42, 0.5, 0.93), vec4f(0.1, 0.42, 0.25, 1.),
  vec4f(0.1, 0.56, 0.72, -0.24), vec4f(0.08, 0.62, 0.84, 0.), vec4f(0.07, 0.66, 0.88, 0.28), vec4f(0.05, 0.68, 0.79, 0.55),
  vec4f(0.03, 0.64, 0.36, 0.985), vec4f(0., 0.5, 0., 1.03), vec4f(0., 0.89, -0.18, 0.44), vec4f(-0.02, 0.94, 0.12, 0.35));
const FORM = array<vec4f, LOCKS>(
  vec4f(0.18, 0.11, 0.08, 0.), vec4f(0.16, 0., 0.16, 0.), vec4f(0.2, 0.15, 0.06, 0.), vec4f(0.2, 0.14, 0.14, 0.),
  vec4f(0.2, 0.16, 0.06, 0.), vec4f(0.2, 0.17, 0.16, 0.), vec4f(0.2, 0.17, 0.1, 0.), vec4f(0.19, 0.14, 0.18, 0.),
  vec4f(0.16, 0.1, 0.5, 0.1), vec4f(0.17, 0.16, 0.4, 0.1), vec4f(0.17, 0.15, 0.52, 0.1), vec4f(0.17, 0.17, 0.42, 0.1),
  vec4f(0.17, 0.18, 0.54, 0.1), vec4f(0.17, 0.16, 0.46, 0.1), vec4f(0.15, 0.05, 0.6, 0.1), vec4f(0.14, 0.02, 0.66, 0.1),
  vec4f(0.14, 0.27, 0.8, 0.3), vec4f(0.16, 0.25, 0.9, 0.3), vec4f(0.16, 0.21, 0.82, 0.3), vec4f(0.15, 0.16, 0.94, 0.3),
  vec4f(0.15, 0.12, 0.88, 0.3), vec4f(0.16, 0., 0.84, 0.3), vec4f(0.1, -0.1, 0.92, 0.3), vec4f(0.115, 0.13, 1., 0.3));

// Where the ray of this pixel meets the height z over the middle plane.
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
fn lay(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(c, 1.) * k + a * (1. - k); }

// From chestnut (0) over red orange to gold (1); v is the light on it.
fn hair(v: f32, k: f32) -> vec3f {
  var a = mix(hex(0x3E1204u), hex(0x722606u), sm(.0, .35, v)); a = mix(a, hex(0xA2420Eu), sm(.28, .68, v)); a = mix(a, hex(0xCB6A26u), sm(.64, 1., v));
  var b = mix(hex(0x7A2A04u), hex(0xB54C06u), sm(.0, .35, v)); b = mix(b, hex(0xE0750Eu), sm(.28, .68, v)); b = mix(b, hex(0xF7A03Au), sm(.64, 1., v));
  var c = mix(hex(0xA44E04u), hex(0xDC8208u), sm(.0, .35, v)); c = mix(c, hex(0xF8AB1Eu), sm(.28, .68, v)); c = mix(c, hex(0xFFD466u), sm(.64, 1., v));
  return mix(mix(a, b, sat(k * 2.)), c, sat(k * 2. - 1.));
}
fn strand(o: vec4f, at: vec2f, i: i32, px: f32) -> vec4f {
  let e = ENDS[i]; let f = FORM[i]; let w3 = under(at, f.w); let side = select(1., sign(w3.x), e.x > 0.);
  // A roar throws the locks out one after the other, from the crown down.
  let turn = f32(i % 8) * .018; let s = m.flip - turn;
  let puff = sm(.12, .28, s) * sm(.80, .46, s) + .22 * sm(.62, .70, s) * sm(.98, .76, s) * sin(s * 40.) * sm(1., .92, m.flip);
  let p = vec2f(w3.x * side, w3.y); let a = e.xy; let b = e.zw + normalize(e.zw) * .05 * puff;
  let d = b - a; let len = length(d); let u = d / len; let q = p - a;
  let t = dot(q, u) / len;
  let far = clamp(t, 0., 1.2);
  let sway = .032 * m.warm * sin(m.phase - far * 1.6 + f32(i) * .9 + side * .7) * side * far * far + .06 * m.look.x * m.warm * side * far * far;
  // The bow lies on the upper, outer side.
  let bow = f.y * (1. + .2 * puff) * len * 4. * t * (1. - t); let slope = f.y * 4. * (1. - 2. * t);
  let x = dot(q, vec2f(-u.y, u.x)) - bow - sway;
  let wide = f.x * (1. + .10 * puff) * 1.5 * pow(sat(1. - t), .78) * sm(select(-.35, -.06, i > 20), .45, t) * (1. - .15 * t);
  var g = (abs(x) - wide) / sqrt(1. + slope * slope);
  g = max(g, (-.05 - t) * len); if (t > 1.) { g = length(vec2f(x, (t - 1.) * len)); }
  if (g > .12) { return o; }
  let c = vec4f(mix(o.rgb, o.rgb * vec3f(.42, .26, .18), .75 * exp(-max(g, 0.) / .030)), o.a);
  // Round across, lit from above; fine grooves along it.
  let r = x / max(wide, 1e-3); let across = R * vec3f(-u.y * side, u.x, 0.);
  let n = clamp(r, -1., 1.) * (across.y * .85 - across.x * .25);
  var v = .50 + .34 * n + .10 * at.y - .10 * r * r;
  v += (.07 * sin(r * 7. + f32(i)) + .05 * sin(r * 13. + f32(i) * 2.)) * sm(.95, .5, t) * (1. - m.small);
  v += .10 * bump(t - .55, .22) - .22 * sm(.30, .0, t) * step(f.w, .2);
  return lay(c, hair(sat(v), f.z), sat(.5 - g / px));
}

// ---- The face: a solid head, met by a ray.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
fn head(p: vec3f) -> f32 {
  let q = fold(p); let k = gape;
  let skull = ellipsoid(q - vec3f(0, .05, 0), vec3f(.585, .56, .50));
  let cheek = ellipsoid(q - vec3f(.21, -.24, .08), vec3f(.365, .29, .40));
  let bridge = ellipsoid(q - vec3f(0, -.10, .36), vec3f(.19, .30, .24));
  let pad = ellipsoid(q - vec3f(.125, -.315, .47), vec3f(.190, .145, .17));
  let chin = ellipsoid(q - vec3f(0, -.49 - .10 * k, .32), vec3f(.20, .15 + .03 * k, .22));
  return smin(smin(smin(smin(skull, cheek, .20), bridge, .16), chin, .10), pad, .10);
}
fn nose(q: vec2f) -> f32 {
  let v = vec2f(abs(q.x), q.y + .155) / (1. + .25 * m.small);
  // A broad soft triangle with full wings.
  let tri = smax(v.y - .058, dot(v - vec2f(.135, .015), vec2f(.70, -.714)), .075);
  return tri;
}
fn feel(p: vec3f) -> vec4f {
  var n = vec3f(0); var o = 0.; var k = 1.;
  for (var i = 0; i < 7 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    let j = f32(i - 3); let far = .02 * j * j + .01;
    if (i == 4) { n = normalize(n); }
    let d = head(select(p + n * far, p + e * .0015, i < 4));
    if (i < 4) { n += e * d; } else { o += max(far - d, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 2.4 * o));
}
// Five tones each, from shade to light: the coat, then the pale chin.
const TONES = array<u32, 10>(0x93500Au, 0xD08A18u, 0xEFB233u, 0xFBCB55u, 0xFFE595u,
  0x957250u, 0xCBAF90u, 0xEBDCC6u, 0xF8F0E2u, 0xFEFBF4u);
fn tone(v: f32, row: i32) -> vec3f { let x = sat(v) * 4.; let i = min(i32(x), 3); return mix(hex(TONES[row + i]), hex(TONES[row + i + 1]), x - f32(i)); }
fn fur(v: f32) -> vec3f { return tone(v, 0); }
fn milk(v: f32) -> vec3f { return tone(v, 5); }
const EYE = vec2f(.232, .055);
fn face(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let n = to_world(f.xyz); let q = fold(p); let k = gape; let side = sign(p.x);
  var v = .48 * n.z + .32 * n.y + .18 + .10 * p.y;
  let ray = p.xy - vec2f(0, -.2); v += .024 * (noise(vec2f(atan2(ray.x, ray.y) * 70., length(ray) * 9.)) - .5) * (1. - m.small);
  // Pale chin and muzzle, a pale spot over each eye.
  let line = p.y + .235 - .13 * sm(.10, .34, q.x) + .10 * sm(.34, .62, q.x);
  var c = fur(v); c = mix(c, milk(v + .14), sm(.022, -.022, line));
  let sp = (q.xy - vec2f(.225, .200)) / vec2f(.105, .055); c = mix(c, milk(v + .1), .55 * exp(-dot(sp, sp) * 1.2));
  c = mix(c * vec3f(.66, .45, .32), c, f.w);
  // Mouth: from the nose down, then along both lips.
  let a = arc(vec2f(q.x, -p.y), vec2f(.118, .330), .118, 1.12, .08, .0115 + .009 * m.small, .004);
  let l = min(a, seg(p.xy, vec2f(0, -.21), vec2f(0, -.357)) - .0070 - .004 * m.small);
  if (k > .01) {
    let g = max(ellipse(p.xy - vec2f(0, -.405 - .085 * k), vec2f(.165, .150) * sqrt(k) + .001), .112 - length(q.xy - vec2f(.118, -.330)));
    var mc = mix(hex(0x3A0E0Au), hex(0x7C241Cu), sm(-.38, -.60, p.y));
    mc = mix(mc, mix(hex(0xC94A55u), hex(0xF58E90u), sm(-.62, -.50, p.y)), sat(.5 - ellipse(p.xy - vec2f(0, -.600), vec2f(.095, .075)) / px));
    let tq = vec2f(q.x - .098, -p.y - .430); let tooth = (abs(tq.x) - .027 * sqrt(max(1. - tq.y / .072, 0.))) * .8;
    mc = mix(mc, mix(hex(0xD9CDB8u), hex(0xFBF7EEu), sm(.0, .03, tq.y)), sat(.5 - max(tooth, tq.y - .072) / px));
    c = mix(c, hex(0x5A2A14u), .5 * exp(-max(g, 0.) / .014) * k);
    c = mix(c, mc, sat(.5 - g / px));
  }
  c = mix(c, hex(0x4A2614u), sat(.5 - l / px) * .92);
  // Roots of the whiskers.
  let wd = q.xy - vec2f(.165, -.285); let row = clamp(round(wd / vec2f(.046, .036)), vec2f(-.0), vec2f(1.));
  c = mix(c, hex(0x7A5436u), sat(.5 - (length(wd - row * vec2f(.046, .036) - vec2f(.012 * row.y, 0.)) - .0062) / px) * .8 * (1. - m.small));
  // Nose.
  let dn = nose(p.xy);
  c = mix(c, c * vec3f(.72, .52, .38), .8 * exp(-max(nose(p.xy + vec2f(0, .02)), 0.) / .025));
  var nc = mix(hex(0x2A120Eu), hex(0x6E3A2Eu), sm(-.24, -.11, p.y));
  let gl = (p.xy - vec2f(-.012, -.122)) / vec2f(.075, .016); nc = mix(nc, hex(0xC79384u), .75 * exp(-dot(gl, gl)));
  nc = mix(nc, hex(0x140605u), sm(.008, -.008, ellipse(turn2(q.xy - vec2f(.060, -.172), .5), vec2f(.026, .013))));
  c = mix(c, nc, sat(.5 - dn / px));
  // Calm eyes: the upper lid lies a little over them.
  let e = turn2(q.xy - EYE, .10); let big = .020 * m.small; let top = mix(.084, .014, k) - 2.5 * e.x * e.x;
  let d = smax(ellipse(e, vec2f(.076, .102) + big), e.y - top - big - .45 * k * e.x, .035);
  c = mix(c, fur(v - .45), .65 * exp(-max(d, 0.) / .020));
  let look = vec2f(m.look.x, -m.look.y) * .06; let i = p.xy - vec2f(EYE.x * side, EYE.y - .008) - look;
  var ec = mix(hex(0x1A0D06u), hex(0x8A4E14u), sm(.03, -.09, i.y) * sm(-.004, -.026, d));
  ec = mix(ec, hex(0x090505u), sm(1.10, .80, length(i / vec2f(.046, .060))));
  ec = mix(ec, hex(0x0C0604u), sm(-.022, -.004, e.y - top));
  let g2 = i + vec2f(.026, -.030 + .042 * k) + look * .6; ec = mix(ec, hex(0xFFFDF6u), sm(1.12, .86, length(g2 / vec2f(.021, .025))) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}
fn solid(q: vec2f, px: f32) -> vec4f {
  let o = to_local(vec3f(q, 1.)); let d = to_local(vec3f(0, 0, -1));
  if (length(q - R[2].xy * .1 - vec2f(0, -.08)) > .78) { return vec4f(0); }
  var t = 0.; var hit = false;
  for (var i = 0; i < 48; i++) { let h = head(o + d * t); hit = h < .0008; if (hit || t > 1.4) { break; } hit = h < .006; t += h * .85; }
  if (!hit) { return vec4f(0); }
  return vec4f(face(o + d * t, px), 1.);
}
fn ears(at: vec2f, px: f32) -> vec4f {
  let g = under(at, .0); let side = sign(g.x);
  let twitch = .05 * m.warm * sin(m.time * 2.2 + side) + .12 * gape;
  let p = turn2(vec2f(abs(g.x), g.y) - vec2f(.42, .50), twitch) - vec2f(.150, .215);
  let d = ellipse(turn2(p, .62), vec2f(.200, .215)); if (d > .1) { return vec4f(0); }
  let r = sat(1. + d / .20); let n = normalize(p + 1e-4) * r * r;
  var c = fur(.52 + .34 * n.y - .06 * n.x * side);
  let k = ellipse(turn2(p, .62) + vec2f(.0, .035), vec2f(.128, .140));
  c = mix(c, mix(hex(0x6A3410u), hex(0xB87434u), sm(.06, -.12, p.y)), sm(.014, -.014, k));
  return vec4f(c, 1.) * sat(.5 - d / px);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  gape = roar();
  let f = solid(q, px); let e = ears(q, px);
  var o = vec4f(0);
  for (var i = 0; i < LOCKS + min(i32(m.res), 0); i++) {
    if (i == EARS) { o = e + o * (1. - e.a); }
    if (i == FACE) { o = select(o, f, f.a > 0.); }
    o = strand(o, q, i, px);
  }
  return o;
}
