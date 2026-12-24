//! name: Penguin
//! char: 🐧
//! kind: free
//! zoom: 1.12
//! turn: 0.40
//! poke: squash=-1.4 hop=1.7 act=6 flip=1.6

fn glad() -> f32 { return sm(.03, .12, m.flip) * sm(.92, .74, m.flip); }
// The walk: from one foot to the other.
fn step_() -> f32 { return m.warm * sin(m.time * 5.2); }
fn pose() -> mat3x3f { return rz(.065 * step_() * (1. - glad())) * rx(.05); }

// Worked out once a sample: cosine and sine of both flippers, how high each foot is
// held, how far the beak is open.
var<private> wing: vec4f;
var<private> foot_up: vec2f;
var<private> gape: f32;
fn swing(side: f32) -> vec2f {
  let g = glad();
  let a = .47 + m.warm * (.16 + .15 * sin(m.time * 5.2 + side * .7)) * (1. - g) + g * (1.00 + .60 * sin(m.flip * TAU * 5.));
  return vec2f(cos(a), sin(a));
}
fn ready() {
  wing = vec4f(swing(-1.), swing(1.));
  foot_up = max(vec2f(1., -1.) * step_(), vec2f(0)) * .075 * (1. - glad());
  gape = glad() * (.7 + .3 * cos(m.flip * TAU * 5.));
}

// ---- Shape. Both halves are one.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
fn body(q: vec3f) -> f32 {
  let head = ellipsoid(q - vec3f(0, .515, .03), vec3f(.455, .425, .43));
  let trunk = ellipsoid(q - vec3f(0, -.335, 0), vec3f(.605, .570, .52));
  return smin(head, trunk, .34);
}
// A flipper from its shoulder: y down to the tip, x outwards.
fn in_wing(p: vec3f) -> vec3f {
  let v = vec3f(abs(p.x), p.yz) - vec3f(.445, .060, .02); let t = select(wing.xy, wing.zw, p.x > 0.);
  return vec3f(t.x * v.x + t.y * v.y, t.y * v.x - t.x * v.y, v.z);
}
fn flipper(p: vec3f) -> f32 {
  let w = in_wing(p); let y = w.y * (1. + .10 * glad()) - .310;
  let x = w.x - .030 + .42 * y * y;
  let d = ellipse(vec2f(x / (1. - .75 * y), y), vec2f(.108, .385));
  return smax(d, abs(w.z + .10 * w.y) - .050, .085);
}
fn foot(p: vec3f) -> f32 {
  let up = select(foot_up.x, foot_up.y, p.x > 0.);
  let v = vec3f(abs(p.x) - .235, p.y + .805 - up, p.z - .28);
  // Three toes that go down to the front, with a web between them.
  let a = clamp(round(atan2(v.x - .02, v.z + .02) / .52), -1., 1.) * .52; let t = turn2(vec2f(v.x - .02, v.z + .02), a);
  let toe = capsule(vec3f(t.x, v.y, t.y), vec3f(0, .0, .0), vec3f(0, -.115, .285), .048);
  let web = ellipsoid(vec3f(v.x - .02, v.y + .050 + .42 * (v.z - .12), v.z - .12), vec3f(.150, .045, .15));
  return smin(toe, web, .032);
}
fn beak(q: vec3f) -> f32 {
  let v = q - vec3f(0, .415, .40); let k = sat(v.z / .30); let s = 1. - .90 * k * k;
  // Two halves that part along a bent line, the upper one longer; the lower one opens.
  let y = v.y + .10 * k * k - 1.2 * v.x * v.x; let open_ = gape * (.05 + .40 * k * .3);
  let up = ellipse(vec2f(v.x, max(y, 0.)), vec2f(.110, .076) * s + .004);
  let lo = ellipse(vec2f(v.x, min(y + open_, 0.)), vec2f(.097, .073) * s + .004);
  return smax(min(max(up, -y), max(lo, y + open_)), max(-v.z, v.z - .285), .02) * .7;
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(min(smin(body(q), flipper(p), .10 * sm(-.12, .08, p.y) + .002), foot(p)), beak(q));
}
fn feel(p: vec3f) -> vec4f {
  var n = vec3f(0); var o = 0.; var k = 1.;
  for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    let j = f32(i - 3); let far = .014 * j * j + .01;
    if (i == 4) { n = normalize(n); }
    let d = map(select(p + n * far, p + e * .0012, i < 4));
    if (i < 4) { n += e * d; } else { o += max(far - d, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 2.6 * o));
}

// ---- What is painted on it.
const EYE = vec2f(.176, .520);
fn eye(at: vec2f) -> f32 {
  let p = vec2f(abs(at.x), at.y) - EYE; let big = .020 * m.small;
  return mix(ellipse(p, vec2f(.066, .088) + big), arc(p, vec2f(0, -.075), .092, 1.05, 0., .019 + big, .006 + big), sm(.2, 1., glad()));
}
// White: two round cheeks that meet in a point over the beak, a waist, the belly.
fn face(q: vec2f) -> f32 { return smin(ellipse(q - vec2f(.165, .500), vec2f(.178, .225)), ellipse(q - vec2f(0, .335), vec2f(.275, .175)), .10); }
fn bib(q: vec2f) -> f32 {
  let y = q.y + .37;
  return ellipse(vec2f(q.x * (1. + .22 * y), y), vec2f(.440, .600));
}

fn white(v: f32) -> vec3f {
  var c = mix(hex(0x7C8290u), hex(0xAEB3BFu), sm(.0, .28, v)); c = mix(c, hex(0xDADEE5u), sm(.20, .52, v));
  c = mix(c, hex(0xF1F3F6u), sm(.44, .74, v)); return mix(c, hex(0xFDFDFBu), sm(.70, .95, v));
}
fn black(v: f32) -> vec3f {
  var c = mix(hex(0x0E0F12u), hex(0x202227u), sm(.0, .35, v)); c = mix(c, hex(0x36383Fu), sm(.28, .66, v));
  return mix(c, hex(0x5E6169u), sm(.60, 1., v));
}
fn orange(v: f32) -> vec3f {
  var c = mix(hex(0xA23E04u), hex(0xE06A08u), sm(.0, .35, v)); c = mix(c, hex(0xF98F14u), sm(.28, .62, v));
  return mix(c, hex(0xFFBE4Eu), sm(.58, 1., v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let edge = 1. - sat(n.z); let db = body(q); let dw = flipper(p); let df = foot(p); let dk = beak(q);
  let v = .40 * n.z + .38 * n.y + .22 - .06 * n.x;
  if (dk < min(db, df)) {
    var c = orange(v + .06);
    let k = sat((p.z - .40) / .30); let y = p.y - .415 + .10 * k * k - 1.2 * p.x * p.x;
    c = mix(c, hex(0x7A2A06u), .8 * sm(.012, .002, abs(y)) * (1. - gape));
    c = mix(c, hex(0x8C1F1Cu), sm(.1, .5, gape) * sm(.02, -.01, y) * sm(.6, .9, nl.y));
    return mix(c * vec3f(.62, .42, .32), c, ao);
  }
  if (df < min(db, dw)) {
    let c = orange(.62 * n.y + .22 * n.z + .12);
    return mix(c * vec3f(.55, .36, .30), c, ao);
  }
  // Black feathers: a broad dull sheen, and a lighter line where they turn away.
  var c = black(.50 * n.y + .30 * n.z + .02 + .10 * p.y);
  c += .10 * exp(-dot(q.xy - vec2f(.12, .80), (q.xy - vec2f(.12, .80)) * vec2f(8., 34.)));
  c = mix(c, hex(0x9299A8u), (.70 + .2 * m.small) * pow(edge, 2.6) * sm(-1.1, .5, n.y));
  // The front edge of the flipper takes the light.
  let w = in_wing(p); let on = sm(-.03, .05, db - dw + .5 * sm(.05, .0, dw) * step(dw, db) * sm(.10, -.05, p.y));
  c += vec3f(.13, .14, .165) * on * sm(.030, .085, w.z + .10 * w.y + .05) * sm(-.3, .7, n.y + .5 * n.z);
  if (dw < db) { return mix(c * .35, c, ao); }
  if (p.z > -.15) {
    let a = face(q.xy); let b = bib(q.xy); let d = smin(a, b, .07);
    var w = white(v + .10 * p.y + .03);
    // Gold at the neck, that runs out into the white of the breast.
    let g = sm(-.20, .12, p.y) * sm(.34, .20, p.y);
    var y = mix(hex(0xFB9A06u), hex(0xFFCB26u), sm(.05, -.10, d));
    w = mix(w, y * mix(.86, 1.04, sat(v * 1.5)), g * sat(1. + 1.5 * d) * .95);
    w = mix(w, w * mix(vec3f(.80, .82, .88), vec3f(.97, .78, .55), g), .7 * sm(-.045, .0, d));
    c = mix(c, w, sat(.5 - d / (px * 1.4 + .004)));
  }
  c = mix(c * mix(vec3f(.52, .50, .55), vec3f(.86, .66, .42), sm(-.12, .10, p.y) * step(.6, c.r)), c, ao);
  if (p.z < 0.) { return c; }
  let d = eye(p.xy); let side = sign(p.x); let look = vec2f(m.look.x, -m.look.y) * .05;
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x0B0A0Du), hex(0x54321Eu), sm(.03, -.09, i.y) * sm(-.002, -.030, d));
  ec = mix(ec, hex(0x060507u), sm(1.15, .60, length(i / vec2f(.040, .052))));
  let g = p.xy - vec2f(EYE.x * side - .018, EYE.y + .036) - look * .4;
  ec = mix(ec, vec3f(1), sm(1.12, .88, length(g / vec2f(.022, .027))) * (1. - glad()) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  ready();
  if (spot.start < 0.) {
    spot.start = 0.; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 1.4));
    for (var i = 0; i < 50 + min(i32(m.res), 0); i++) { let h = map(c + d * spot.start) * .85 - r; if (h < .003 || spot.start > 2.6) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.6) {
    for (var i = 0; i < 80 + min(i32(m.res), 0); i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .85; }
  }
  if (hit) { c = vec4f(clamp(paint(o + d * t, px), vec3f(0), vec3f(1)), 1.); }
  return c;
}
