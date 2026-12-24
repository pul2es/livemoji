//! name: Owl
//! char: 🦉
//! kind: free
//! zoom: 1.04
//! turn: 0.34
//! poke: squash=.8 hop=.9 act=6 flip=2.1

fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.4)) * rx(.08); }

// ---- Worked out once a sample: the head's own turn, how far the lids are shut,
// how much the feathers are fluffed up.
var<private> H: mat3x3f;
var<private> lids: f32;
var<private> fluff: f32;
fn ready() {
  let f = m.flip; let t = m.time;
  // Far to one side, a look around, and back; then a slow blink.
  let far = 1.50 * sm(.04, .20, f) * sm(.60, .42, f);
  H = rz(.09 * m.warm * sin(t * 1.1) * (1. - far * .5)) * ry(far + m.look.x * .45) * rx(m.look.y * .30);
  lids = max(sm(.60, .70, f) * sm(.92, .80, f), m.warm * pow(max(sin(t * 1.3 - .4), 0.), 90.));
  fluff = max(m.act, -.1) * .5 + .5 * sm(.58, .70, f) * sm(1., .82, f);
}

// ---- Shape. Both halves are one.
const HEAD = vec3f(0, .390, .02);
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0003), p.yz); }
fn in_head(p: vec3f) -> vec3f { return fold((p - HEAD) * H); }
const EYE = vec3f(.224, .010, .328);
fn disc(h: vec2f) -> f32 { return ellipse(h - vec2f(.232, -.010), vec2f(.262, .290)); }
fn head(h: vec3f) -> f32 {
  let ball = ellipsoid(h, vec3f(.590, .435, .455) * (1. + .05 * fluff));
  // Tufts: long feathers that go on from the brows, bent up a little.
  let v = h - vec3f(.290, .235, .10); let y = (.74 * v.x + .673 * v.y) / .385; let x = .673 * v.x - .74 * v.y + .09 * y * y;
  let tuft = (length(vec2f(x, v.z * 1.2)) - .145 * (1. - sat(y)) - .004) * .80;
  let d = smin(ball, max(tuft, .385 * max(y - 1., -.2 - y)), .10);
  // The face lies in two shallow dishes.
  return d + .030 * sm(.02, -.10, disc(h.xy)) * step(0., h.z);
}
fn ball(h: vec3f) -> f32 { return length(h - EYE) - .158; }
fn beak(h: vec3f) -> f32 {
  let v = h - vec3f(0, -.140, .435);
  return ellipsoid(vec3f(v.x / (1. + 3.6 * v.y), v.y, v.z + 3.2 * v.y * v.y), vec3f(.066, .120, .085)) * .8;
}
fn body(q: vec3f) -> f32 { return ellipsoid(q - vec3f(0, -.300, 0), vec3f(.545, .565, .49) + .045 * fluff); }
// A folded wing from its shoulder: y down to the tip, x outwards.
fn in_wing(q: vec3f) -> vec3f {
  let v = q - vec3f(.455, .080, .03); const A = .13;
  return vec3f(cos(A) * v.x - sin(A) * v.y * -1., sin(A) * v.x * -1. - cos(A) * v.y, v.z);
}
fn wing(q: vec3f) -> f32 {
  let w = in_wing(q); let y = w.y - .375;
  return ellipsoid(vec3f((w.x + .015 + .18 * y * y) / (1. - .5 * y), y, (w.z + .10 * y) / (1. - .75 * y)), vec3f(.150 + .03 * fluff, .490, .360)) * .8;
}
// Three toes are one: x across, y up, z along it.
fn toe(q: vec3f) -> vec3f {
  let v = q - vec3f(.228, -.862, .17); let x = abs(v.x); const C = .682; const S = .731;
  let side = x * .94 > v.z * .34 + .012;
  return select(v, vec3f(C * x - S * v.z, v.y, S * x + C * v.z), side);
}
fn foot(q: vec3f) -> f32 {
  let t = toe(q);
  // Round toes with a bent claw at the end.
  let k = sat(t.z / .245); let claw = max(t.z - .145, 0.);
  let r = .046 + .006 * cos(t.z * 38.) * step(t.z, .145) - .36 * claw;
  return (length(vec3f(t.x, t.y + 3.2 * claw * claw, t.z - .245 * k)) - max(r, .006)) * .75;
}
fn map(p: vec3f) -> f32 {
  let q = fold(p); let h = in_head(p);
  let b = min(smin(body(q), head(h), .10), foot(q));
  return min(min(b, wing(q)), min(ball(h), beak(h)));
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

// ---- Feathers in rows that lie over each other like tiles, the tips down.
// Gives: across the feather, up from its tip, below the tip that covers it.
fn rows(u: vec2f) -> vec3f {
  let r = floor(u.y); let f = 1. - (u.y - r);
  let a = fract(u.x + .5 * r + .5) - .5; let b = fract(u.x + .5 * r) - .5;
  let over = .62 * sqrt(max(1. - 3.7 * a * a, 0.));
  if (f < over) { return vec3f(a, over - f, 1.); }
  return vec3f(b, 1. - f + .62 * sqrt(max(1. - 3.7 * b * b, 0.)), f - over);
}
fn brown(v: f32) -> vec3f {
  var c = mix(hex(0x2E1608u), hex(0x553012u), sm(.0, .28, v)); c = mix(c, hex(0x825124u), sm(.20, .54, v));
  c = mix(c, hex(0xAD773Cu), sm(.48, .80, v)); return mix(c, hex(0xD2A268u), sm(.76, 1.05, v));
}
fn cream(v: f32) -> vec3f {
  var c = mix(hex(0x735340u), hex(0xA98B70u), sm(.0, .28, v)); c = mix(c, hex(0xD8C2A6u), sm(.20, .52, v));
  c = mix(c, hex(0xEFE0CAu), sm(.44, .76, v)); return mix(c, hex(0xFBF4E6u), sm(.72, 1., v));
}
fn horn(v: f32) -> vec3f {
  let c = mix(hex(0x1C1614u), hex(0x4B403Au), sm(.0, .5, v)); return mix(c, hex(0x9C8E82u), sm(.45, .95, v));
}
fn eye(h: vec3f, n: vec3f, side: f32, px: f32, v: f32) -> vec3f {
  // The iris lies deep behind the clear front, so it shifts against the rim.
  let p = h - EYE; let view = to_local(vec3f(0, 0, 1)) * H; let look = vec2f(m.look.x * side, -m.look.y) * .085;
  let i = p.xy - vec2f(view.x * side, view.y) / max(view.z, .4) * .030 - look;
  let r = length(i); let a = atan2(i.x, i.y);
  let wide = .078 + .010 * m.warm * sin(m.time * 2.3) + .012 * m.warm - .008 * m.small;
  var c = mix(hex(0xC8500Au), hex(0xF59A12u), sm(.10, -.05, i.y)); c = mix(c, hex(0xFFD24Au), sm(-.01, -.11, i.y) * .9);
  c *= 1. + .035 * (sin(a * 29.) + sin(a * 47. + 1.)) * (1. - m.small);
  c = mix(c, hex(0xFFB62Eu), .8 * m.small);
  c = mix(c, hex(0x7A2E06u), .75 * sm(.100, .150, r));
  c = mix(c, hex(0x5A2004u), .6 * bump(r - wide, .014));
  c = mix(c, mix(hex(0x070506u), hex(0x33241Cu), sm(.0, -.09, i.y) * .8), sat(.5 - (r - wide) / px));
  c = mix(c, hex(0x120A06u), sat(.5 + (length(p.xy) - .138) / px) * (1. - .6 * m.small));
  c = mix(c, brown(v + .10), sm(.040, .015, p.z));
  // One window above, a weak return below.
  let g = p.xy - vec2f(-.040 * side, .058) - look * .35;
  c = mix(c, hex(0xFFFFFFu), .96 * sm(1.10, .86, length(g / vec2f(.036, .030))));
  // Lids come together a little below the middle.
  let up = p.y - mix(.200, -.030, lids) + .9 * p.x * p.x; let low = mix(-.200, -.030, lids) - p.y - .9 * p.x * p.x * (1. - 2. * lids);
  let d = max(up, low);
  c *= mix(.45, 1., sm(.0, -.05, d));
  let lid = mix(brown(v + .16), hex(0x2A1408u), bump(d, .012));
  return mix(c, lid, sat(.5 + d / px));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let ao = f.w; let n = to_world(f.xyz); let q = fold(p); let h = in_head(p); let edge = 1. - sat(n.z);
  let hw = (p - HEAD) * H; let side = sign(hw.x); let big = m.small;
  let dh = head(h); let db = body(q); let dw = wing(q); let df = foot(q); let de = ball(h); let dk = beak(h);
  let v = .40 * n.z + .38 * n.y - .08 * n.x + .20 + .06 * p.y;
  let rest = min(min(dh, db), min(dw, df));
  if (dk < min(rest, de)) {
    var c = horn(.45 * n.y + .45 * n.z + .06);
    c = mix(c, hex(0xE8DCCAu), .42 * pow(sat(dot(n, vec3f(-.28, .42, .864))), 9.));
    return mix(c * .4, c, ao);
  }
  if (de < rest) { return eye(h, n, side, px, v) * mix(.55, 1., ao); }
  if (df < min(db, dw)) {
    let t = toe(q); let u = .55 * n.y + .40 * n.z;
    var c = mix(hex(0x6B4B30u), hex(0xB38C62u), sm(.0, .45, u)); c = mix(c, hex(0xE0C398u), sm(.45, .95, u));
    c = mix(c, horn(u - .08), sat(.5 + (t.z - .145) / px));
    return mix(c * vec3f(.42, .34, .30), c, ao);
  }
  var c: vec3f; let d = select(1., disc(h.xy), h.z > 0.); let on = dw < min(dh, db);
  let w = in_wing(q);
  let s = rows(select(vec2f(atan2(p.x, p.z + .12) * 4.2, p.y * 6.4 + .3), vec2f((w.z + .06 * w.y) * 5.2 + .25, -7.5 * pow(max(w.y + .13, 0.), .82)), on));
  if (on) {
    c = brown(v + .02 - .10 * w.y + (1. - big) * (.10 * sm(.55, .0, s.y) - .16 * exp(-s.z / .16) - .06 * bump(s.x, .05)));
    c = mix(c, cream(v - .05), .45 * sm(.16, .04, s.y) * sm(.40, .15, abs(s.x)) * (1. - big));
  } else if (db < dh + .035 && d > .03) {
    // The breast: pale feathers with a dark drop on each, in the shade of the chin above.
    let bib = sm(.05, -.05, ellipse(q.xy - vec2f(0, -.30), vec2f(.420, .620)));
    c = cream(v + .03 + .06 * sm(.5, .0, s.y) - .10 * exp(-s.z / .14));
    let drop = ellipse(vec2f(s.x, s.y - .36), vec2f(.150 * (1. + .9 * (.36 - s.y)), .27) * (1. + .5 * big));
    c = mix(c, brown(v + .02), .82 * sm(.03, -.05, drop) * sm(.10, .0, p.y));
    c = mix(brown(v - .05), c, bib);
    c = mix(c, c * vec3f(.50, .40, .34), .88 * exp(-max(dh - db + .02, 0.) / .10));
  } else {
    // The head: brown and finely flecked, a dark ring around the face, pale brows.
    let e = h.xy - EYE.xy; let r = length(e); let face = d < .0;
    let grain = (noise(select(vec2f(atan2(hw.x, hw.z) * 22. + 60., h.y * 16. + 20.), vec2f(atan2(e.x, e.y) * 16. + 60., r * 5.), face)) - .5) * (1. - big);
    c = brown(v + .02 + .20 * grain);
    // The tufts are dark in front, with pale edges.
    let up = (.74 * (h.x - .290) + .673 * (h.y - .235)) / .385;
    c = mix(c, brown(v - .30 + .25 * grain), .85 * sm(.10, .45, up) * sm(.085, .030, abs(.673 * (h.x - .290) - .74 * (h.y - .235) + .09 * up * up) / max(1. - .55 * up, .2)));
    var fc = cream(v + .09 + .10 * grain - .32 * sm(.220, .150, r));
    fc = mix(fc, hex(0x9A6236u), .40 * sm(-.09, .0, d));
    fc = mix(fc, hex(0x140B07u), sat(.5 - (r - .156) / px) * (1. - .6 * m.small));
    c = mix(c, brown(v - .36), .85 * sm(.055, .005, d));
    c = mix(c, fc, sat(.5 - (d + .016) / (px + .010)));
    // Brows: along the upper edge of both dishes, out to the tufts.
    let brow = abs(d + .012) - .052 * sm(-.02, .16, h.y) * sm(.52, .24, h.x);
    c = mix(c, cream(v + .10 + .10 * grain), sat(.5 - brow / (px + .012)) * sm(.0, .06, h.y));
  }
  c = mix(c, brown(.02), .50 * pow(edge, 2.6) * mix(.95, .40, sm(-.4, .7, n.y)));
  return mix(c * vec3f(.42, .32, .26), c, ao);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  ready();
  // The rays of a pixel share most of their way: the first sample goes it as a beam as
  // wide as the pixel. One loop for both parts, it compiles faster.
  let wide = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 1.4));
  var own = spot.start >= 0.; var t = max(spot.start, 0.); var hit = false; var c = vec4f(0);
  for (var i = 0; i < 125 + min(i32(m.res), 0); i++) {
    let h = map(select(wide, o, own) + d * t);
    if (own) { hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .85; }
    else { let g = h * .85 - spot.r * 1.1; own = g < .003 || t > 2.6; if (own) { spot.start = t; } else { t += g; } }
  }
  if (hit) { c = vec4f(clamp(paint(o + d * t, px), vec3f(0), vec3f(1)), 1.); }
  return c;
}
