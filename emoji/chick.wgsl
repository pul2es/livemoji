//! name: Chick
//! char: 🐥
//! kind: free
//! zoom: 1.05
//! turn: 0.40
//! poke: squash=-1.3 hop=2.0 act=6 flip=1.5

// A click: it peeps three times and beats its wings.
fn glad() -> f32 { return sm(.03, .12, m.flip) * sm(.94, .74, m.flip); }
fn peep() -> f32 { let f = m.flip; return sm(.05, .11, f) * sm(.86, .78, f) * (.52 + .48 * cos((f - .13) * TAU * 4.)); }
fn pose() -> mat3x3f { return rz(.050 * m.warm * sin(m.time * 4.6) * (1. - glad())) * rx(.10); }

// ---- Worked out once a sample: cosine and sine of both wings, the nod of the head,
// how far the beak is open.
var<private> wing: vec4f;
var<private> nod: f32;
var<private> gape: f32;
fn swing(side: f32) -> vec2f {
  let g = glad();
  let a = .92 + m.warm * (.10 + .13 * sin(m.time * 9. + side * .5)) * (1. - g) + g * (.40 + .55 * sin(m.flip * TAU * 7.));
  return vec2f(cos(a), sin(a));
}
fn ready() {
  wing = vec4f(swing(-1.), swing(1.)); gape = peep();
  nod = .022 * m.warm * sin(m.time * 9.2) + .02 * gape;
}

// ---- Shape. Both halves are one.
const HEAD = vec3f(0, .425, .05);
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0003), p.yz); }
fn body(q: vec3f) -> f32 {
  let head = ellipsoid(q - HEAD - vec3f(0, nod, 0), vec3f(.485, .455, .46));
  let trunk = ellipsoid(q - vec3f(0, -.285, 0), vec3f(.615, .530, .55));
  return smin(head, trunk, .24);
}
// A wing from its shoulder: y down to the tip, x outwards.
fn in_wing(p: vec3f) -> vec3f {
  let v = vec3f(abs(p.x), p.yz) - vec3f(.440, .010, .03); let t = select(wing.xy, wing.zw, p.x > 0.);
  return vec3f(t.x * v.x + t.y * v.y, t.y * v.x - t.x * v.y, v.z);
}
fn wing2(w: vec3f) -> f32 {
  let y = w.y - .205; let x = w.x + .55 * y * y - .035;
  let d = ellipse(vec2f(x / (1. - .85 * y), y), vec2f(.158, .320));
  // Three soft feathers at the hind edge.
  return d + .036 * sm(.27, .35, w.y) * sm(.05, -.05, x) * sq(1. - abs(sin(w.y * 27. - .5)));
}
fn flap(p: vec3f) -> f32 {
  let w = in_wing(p);
  return smax(wing2(w), abs(w.z + .10 * w.y) - .052, .085);
}
fn foot(p: vec3f) -> f32 {
  let v = vec3f(abs(p.x) - .215, p.y + .895, p.z - .10);
  let leg = capsule(v, vec3f(-.01, .16, -.06), vec3f(0), .033);
  // Toes: one ahead, one to each side.
  let s = vec3f(abs(v.x), v.yz);
  let side = capsule(s, vec3f(0), vec3f(.155, -.030, .13), .040 - .05 * max(s.x - .03, 0.));
  let mid = capsule(v, vec3f(0), vec3f(0, -.045, .20), .040);
  return smin(smin(side, mid, .03), leg, .04) * .9;
}
// The beak points forwards and a little down; x across, y up, z along it.
fn in_beak(q: vec3f) -> vec3f {
  let v = q - vec3f(0, .368 + nod, .425); return vec3f(v.x, .88 * v.y + .47 * v.z, .88 * v.z - .47 * v.y);
}
// How far above the upper cutting edge, and below the lower one.
fn jaws(b: vec3f) -> vec2f {
  let k = sat(b.z / .230); let z = gape * max(b.z, 0.); let y = b.y + .05 * k * k;
  return vec2f(y - .20 * z, -y - .62 * z);
}
fn beak(q: vec3f) -> f32 {
  // Both halves are one, folded at the line where they meet.
  let v = in_beak(q) / (1. + .4 * m.small); let j = jaws(v); let k = sat(v.z / .230); let s = 1. - k * sqrt(k);
  let up = j.x > j.y;
  let e = ellipse(vec2f(v.x, max(select(j.y, j.x, up), 0.)), select(vec2f(.098, .066), vec2f(.112, .092), up) * s + .006);
  return smax(max(e, -select(j.y, j.x, up)), abs(v.z - .05) - .175, .02) * .75;
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(min(smin(body(q), flap(p), .045), foot(p)), beak(q));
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
  return vec4f(n, sat(1. - 2.4 * o));
}

// ---- Down: matt, and light goes into it, so that its shade is warm orange.
fn down_(v: f32) -> vec3f {
  var c = mix(hex(0xCF7608u), hex(0xEE9F0Eu), sm(-.06, .24, v)); c = mix(c, hex(0xFBC21Cu), sm(.16, .44, v));
  c = mix(c, hex(0xFFDE3Au), sm(.38, .68, v)); return mix(c, hex(0xFFF486u), sm(.60, .94, v));
}
fn orange(v: f32) -> vec3f {
  var c = mix(hex(0x9C3A06u), hex(0xD9620Au), sm(.0, .32, v)); c = mix(c, hex(0xF58A1Au), sm(.26, .60, v));
  return mix(c, hex(0xFFB95Cu), sm(.58, 1., v));
}
const EYE = vec2f(.205, .480);
fn eye(at: vec2f) -> f32 {
  let p = vec2f(abs(at.x), at.y - nod) - EYE; let big = .022 * m.small;
  return ellipse(p, vec2f(.066, .085) + big);
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let ao = f.w; let n = to_world(f.xyz); let q = fold(p); let edge = 1. - sat(n.z);
  let db = body(q); let dw = flap(p); let df = foot(p); let dk = beak(q);
  // The head keeps the light from the neck, the breast swells into it again.
  let v = .38 * n.z + .46 * n.y - .07 * n.x + .25 + .05 * p.y - .17 * bump(p.y - .00, .13) * sm(.62, .40, abs(p.x));
  if (dk < min(db, df)) {
    let b = in_beak(q); var c = orange(v + .05);
    c = mix(c, hex(0xFFD493u), .50 * bump(b.x, .030) * sm(-.02, .06, b.z) * sm(.23, .10, b.z) * sm(-.01, .02, b.y));
    let k = sat(b.z / .230); let e = jaws(b); let y = max(e.x, e.y);
    c = mix(c, hex(0x7A2806u), .8 * sm(.014, .002, y) * (1. - gape));
    // Open, it is red inside and darkest at the back.
    c = mix(c, mix(hex(0x6A1016u), hex(0xD9473Cu), sm(.02, .16, b.z)), sm(.05, .3, gape) * sm(.010, .002, y) * sm(.0, .012, .086 * (1. - k * sqrt(k)) - b.x));
    return mix(c * vec3f(.62, .40, .30), c, ao);
  }
  if (df < min(db, dw)) {
    let c = orange(.56 * n.y + .28 * n.z + .10);
    return mix(c * vec3f(.55, .34, .26), c, ao);
  }
  // It lies in fine tufts from the crown down to the feet.
  let tuft = (noise(vec2f(atan2(p.x, p.z + .10) * 24. + 40., p.y * 7. + 9.)) - .5) * (1. - m.small);
  let on = dw < db;
  var c = down_(v + .050 * tuft - .10 * f32(on) * sm(.05, .30, in_wing(p).y));
  c = mix(c, down_(.02), .55 * pow(edge, 2.4) * mix(.95, .35, sm(-.4, .7, n.y)));
  if (!on && p.z > 0.) {
    let ch = q.xy - vec2f(.300, .320 + nod); c = mix(c, hex(0xFF9A2Eu), .34 * exp(-dot(ch, ch) * 95.));
  }
  c = mix(c * vec3f(.80, .52, .20), c, ao);
  if (p.z < 0. || on) { return c; }
  let d = eye(p.xy); let side = sign(p.x); let look = vec2f(m.look.x, -m.look.y) * .05;
  let i = p.xy - vec2f(EYE.x * side, EYE.y + nod) - look;
  c = mix(c, down_(.05), .40 * exp(-max(d, 0.) / .018));
  var ec = mix(hex(0x0C0906u), hex(0x60381Au), sm(.02, -.085, i.y) * sm(-.002, -.028, d));
  ec = mix(ec, hex(0x070504u), sm(1.15, .60, length(i / vec2f(.038, .047))));
  let g = p.xy - vec2f(EYE.x * side - .017, EYE.y + nod + .033) - look * .4;
  ec = mix(ec, vec3f(1), sm(1.12, .88, length(g / vec2f(.021, .026))) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  ready();
  // The rays of a pixel share most of their way: the first sample goes it as a beam as
  // wide as the pixel. One loop for both parts, it compiles faster.
  let wide = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 1.4));
  var own = spot.start >= 0.; var t = max(spot.start, 0.); var hit = false; var least = 1.; var at_least = t;
  for (var i = 0; i < 125; i++) {
    let h = map(select(wide, o, own) + d * t);
    if (own) {
      if (h < least) { least = h; at_least = t; }
      hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .85;
    } else {
      let g = h * .85 - spot.r * 1.1 - .035; own = g < .003 || t > 2.6; if (own) { spot.start = t; } else { t += g; }
    }
  }
  var a = f32(hit);
  // Past the outline stand the soft ends of the down.
  if (!hit && least < .032 && m.small < .5) {
    t = at_least; let p = o + d * t; let e = fold(p); let g = p.xy - vec2f(0, select(.05, .45, p.y > .05)); let k = noise(vec2f(atan2(g.x, g.y) * 120. + 400., length(g) * 6.));
    if (min(body(e), flap(p)) < least + .016) { a = sat(1. - least / (.006 + .026 * k * k + px)); a *= a; }
  }
  if (a <= 0.) { return vec4f(0); }
  return vec4f(clamp(paint(o + d * t, px), vec3f(0), vec3f(1)) * a, a);
}
