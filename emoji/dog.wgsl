//! name: Dog
//! char: 🐶
//! kind: free
//! zoom: 1.07
//! turn: 0.36
//! poke: squash=-1.2 hop=1.5 act=8 flip=1.5

fn pose() -> mat3x3f { return rz(.16 * m.act + .020 * m.warm * sin(m.time * 1.6)); }
fn glad() -> f32 { return sm(.04, .14, m.flip) * sm(.86, .68, m.flip); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .235, 0), vec3f(.585, .53, .55));
  let cheek = ellipsoid(q - vec3f(.33, -.265, .06), vec3f(.47, .385, .46));
  let pad = ellipsoid(q - vec3f(.135, -.42, .50), vec3f(.205, .160, .18));
  let chin = ellipsoid(q - vec3f(0, -.56, .26), vec3f(.25, .145, .26));
  return smin(smin(smin(skull, cheek, .20), chin, .10), pad, .13);
}
fn nose(q: vec3f) -> f32 {
  let v = q - vec3f(0, -.262, .655);
  return ellipsoid(vec3f(v.x * (1. - 2.6 * v.y), v.yz), vec3f(.148, .098, .085));
}
// The ears hang from the sides of the skull. Their swing is worked out once a sample:
// cosine and sine for the left and the right one.
var<private> ears: vec4f;
fn hang(side: f32) -> vec2f {
  let a = .50 + m.warm * .09 * sin(m.time * 4.6 + side * .6) - side * m.look.x * .22 + 1.35 * max(m.act, -.12);
  return vec2f(cos(a), sin(a));
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let v = q - vec3f(.42, .60, -.04); let t = select(ears.xy, ears.zw, side > 0.);
  // Along the ear y runs from its root down to its tip.
  return vec3f(t.x * v.x + t.y * v.y, t.y * v.x - t.x * v.y, v.z);
}
fn ear2(e: vec3f) -> f32 {
  let y = e.y * (1. + .55 * max(m.act, 0.)) - .36;
  return ellipse(vec2f((e.x - .05 + .38 * y * y) / (1. + .42 * y), y), vec2f(.205, .46));
}
fn ear(e: vec3f) -> f32 { return smax(ear2(e), abs(e.z + .05 * e.y) - .075, .11); }
// The tongue, from the mouth: cosine and sine of its swing, its length. A lick goes to
// one corner of the mouth and then to the other.
var<private> lick: vec3f;
fn tongue_at() -> vec3f {
  let f = m.flip; let a = 1.12 * (sm(.10, .22, f) - 2. * sm(.32, .50, f) + sm(.62, .76, f));
  return vec3f(cos(a), sin(a), .150 + .035 * m.warm * sin(m.time * 9.) + .11 * abs(a));
}
fn in_tongue(p: vec3f) -> vec3f {
  let v = p - vec3f(0, -.525, .645); return vec3f(lick.x * v.x + lick.y * v.y, lick.y * v.x - lick.x * v.y, v.z);
}
fn lip(p: vec2f) -> f32 { return length(vec2f(abs(p.x) - .128, p.y + .420)) - .128; }
fn tongue(p: vec3f) -> f32 {
  let t = in_tongue(p); let k = clamp(t.y, 0., lick.z);
  let wide = length(vec2f(t.x, t.y - k)) - .112 - .10 * k;
  let groove = .014 * bump(t.x, .022) * sm(.05, -.06, t.y - lick.z);
  let slab = smax(wide, abs(t.z - .10 * t.y + .7 * t.y * t.y + .8 * t.x * t.x) - .034 + groove, .055);
  // It comes out from under both lips.
  return max(slab, -lip(p.xy));
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(min(min(head(q), ear(in_ear(q, sign(p.x)))), nose(q)), tongue(p));
}
// The slope at p, then in w how open it lies. One loop for both, not unrolled: it
// compiles in half the time.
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
const EYE = vec2f(.285, .015);
fn eye(at: vec2f) -> f32 {
  let p = turn2(vec2f(abs(at.x), at.y) - EYE, .08); let big = .024 * m.small;
  return mix(ellipse(p, vec2f(.092, .122) + big), arc(p, vec2f(0, -.10), .125, 1.05, 0., .021 + big, .007 + big), sm(.2, 1., glad()));
}
fn patch_(p: vec2f) -> f32 {
  let q = turn2(p - vec2f(.335, .085), .42);
  return ellipse(vec2f(q.x * (1. + .55 * q.y), q.y), vec2f(.215, .300));
}

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn white(v: f32) -> vec3f {
  var c = mix(hex(0x818691u), hex(0xAEB3BEu), sm(.0, .28, v)); c = mix(c, hex(0xD9DDE4u), sm(.20, .52, v));
  c = mix(c, hex(0xF1F3F7u), sm(.44, .74, v)); return mix(c, hex(0xFDFDFCu), sm(.70, .95, v));
}
fn brown(v: f32) -> vec3f {
  var c = mix(hex(0x522405u), hex(0x82410Bu), sm(.0, .30, v)); c = mix(c, hex(0xAB5F16u), sm(.22, .58, v));
  c = mix(c, hex(0xC97C28u), sm(.50, .84, v)); return mix(c, hex(0xE09A48u), sm(.78, 1.05, v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let edge = 1. - sat(n.z); let dh = head(q); let e = in_ear(q, sign(p.x)); let de = ear(e);
  let dn = nose(q); let dt = tongue(p);
  if (dn < min(dh, dt)) {
    // Wet and black, with one soft window.
    var c = mix(hex(0x0B0A0Cu), hex(0x3A383Du), sm(-.3, .95, n.y));
    c = mix(c, hex(0x6A6A74u), sm(.55, .95, edge) * sm(.0, .6, n.y) * .6);
    c = mix(c, hex(0xD9DEE8u), .70 * lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.10, .80, .60)), vec2f(.46, .20), .30));
    let hole = ellipse(vec2f(q.x - .062, p.y + .292), vec2f(.028, .018));
    return mix(c, hex(0x020203u), sm(.012, -.008, hole));
  }
  if (dt < dh) {
    let t = in_tongue(p); let v = .5 * n.z + .4 * n.y + .15;
    var c = mix(hex(0xB3304Fu), hex(0xEC6C8Au), sm(.0, .5, v)); c = mix(c, hex(0xFB9DB2u), sm(.42, .85, v));
    c = mix(c, hex(0xC8415Fu), .60 * bump(t.x, .013) * sm(.02, -.10, t.y - lick.z));
    c = mix(c, hex(0x7A1A30u), .80 * exp(-max(lip(p.xy), 0.) / .035));
    return mix(c * vec3f(.62, .36, .42), c, ao);
  }
  var v = .46 * n.z + .30 * n.y + .24 + .10 * p.y;
  // Short hair, seen only close by.
  let on_ear = de < dh; let ray = p.xy - vec2f(0, -.25);
  let along = select(vec2f(atan2(ray.x, ray.y) * 46., length(ray) * 9.), vec2f(e.x * 60., e.y * 8.), on_ear);
  v += .022 * (noise(along) - .5) * (1. - m.small);
  if (on_ear) {
    let c = brown(v + .05 - .22 * sm(.22, .0, e.y));
    return mix(c * vec3f(.50, .40, .34), c, ao);
  }
  v += .10 * exp(-dot(p.xy - vec2f(0, .30), p.xy - vec2f(0, .30)) * 5.);
  var c = white(v);
  let pd = patch_(p.xy);
  c = mix(c, brown(v - .10), sat(.5 - pd / (px * 1.5 + .010)) * step(0., p.z));
  c = mix(c * vec3f(.66, .67, .72), c, ao);
  if (p.z < 0.) { return c; }
  // The mouth goes down from the nose and out under both cheeks.
  let l = min(arc(vec2f(q.x, -p.y), vec2f(.128, .420), .128, 1.22, .10, .0120 + .010 * m.small, .005), seg(p.xy, vec2f(0, -.33), vec2f(0, -.475)) - .0075 - .006 * m.small);
  c = mix(c, hex(0x3A2A30u), sat(.5 - l / px) * .9);
  // Eyes.
  let d = eye(p.xy);
  let side = sign(p.x); let look = vec2f(m.look.x, -m.look.y) * .07;
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  var ec = mix(hex(0x0E0908u), hex(0x6A3C1Au), sm(.05, -.12, i.y) * sm(-.002, -.045, d));
  ec = mix(ec, hex(0x080506u), sm(1.15, .60, length(i / vec2f(.058, .074))));
  let g = p.xy - vec2f(EYE.x * side - .024, EYE.y + .052) - look * .4;
  ec = mix(ec, hex(0xFFFFFFu), sm(1.12, .88, length(g / vec2f(.030, .036))) * (1. - glad()) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  ears = vec4f(hang(-1.), hang(1.)); lick = tongue_at();
  // The rays of a pixel share most of their way.
  if (spot.start < 0.) {
    spot.start = 0.; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(m.squash), (spot.at.y + 1.) / m.squash - 1., 1.4));
    for (var i = 0; i < 50; i++) { let h = map(c + d * spot.start) * .85 - r; if (h < .003 || spot.start > 2.6) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.6) {
    for (var i = 0; i < 80; i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .85; }
  }
  if (hit) { let p = o + d * t; c = vec4f(paint(p, px), 1.); }
  return c;
}
