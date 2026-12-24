//! name: Bear
//! char: 🐻
//! kind: free
//! zoom: 1.03
//! turn: 0.36
//! poke: squash=1.1 hop=1.2 act=8 flip=1.9

fn pose() -> mat3x3f { return rz(-.05 * m.act + .022 * m.warm * sin(m.time * 1.4)) * rx(-.16 * yawn()); }
// A click: a great yawn with shut eyes, then a sniff.
fn yawn() -> f32 { return sm(.02, .24, m.flip) * sm(.74, .56, m.flip); }
fn blink() -> f32 { return max(m.warm * pow(max(sin(m.time * 1.6 - .9), 0.), 60.), sm(.02, .14, m.flip) * sm(.78, .66, m.flip)); }

// ---- The body. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
var<private> gap: f32;
var<private> sniff: f32;
fn snout(q: vec3f) -> f32 { return ellipsoid(q - vec3f(0, -.440, .49), vec3f(.335, .225, .27)); }
fn chin(q: vec3f) -> f32 { return ellipsoid(q - vec3f(0, -.592 - .115 * gap, .40), vec3f(.226, .148, .26)); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .13, 0), vec3f(.715, .605, .58));
  let cheek = ellipsoid(q - vec3f(.40, -.245, .02), vec3f(.525, .425, .46));
  return smin(smin(smin(skull, cheek, .16), chin(q), .10), snout(q), .07);
}
fn nose(q: vec3f) -> f32 {
  let v = q - vec3f(0, -.300 + sniff, .735);
  return ellipsoid(vec3f(v.x * (1. - 2.0 * v.y), v.yz), vec3f(.158, .108, .085));
}
// Round ears; how far the left and the right one turn is worked out once a sample.
var<private> ears: vec2f;
fn perk() -> vec2f {
  let t = m.time * 2.0; let w = vec2f(pow(max(sin(t), 0.), 6.), pow(max(sin(t + 2.4), 0.), 6.));
  return .24 * m.warm * w * sin(m.time * 15.) + .42 * m.act;
}
fn in_ear(q: vec3f, side: f32) -> vec3f {
  let k = select(ears.x, ears.y, side > 0.);
  let v = q - vec3f(.42, .34, -.10); let a = .22 + k * .5;
  let u = vec2f(cos(a) * v.x - sin(a) * v.y, sin(a) * v.x + cos(a) * v.y) - vec2f(.03, .335);
  let b = .30 + k;
  return vec3f(cos(b) * u.x + sin(b) * v.z, u.y, cos(b) * v.z - sin(b) * u.x);
}
fn ear2(e: vec2f) -> f32 { return ellipse(e, vec2f(.295, .290)); }
fn ear(e: vec3f) -> f32 {
  let r = ear2(e.xy); let dish = .10 * sm(-.045, -.17, r);
  return smax(r, abs(e.z + .5 * dish) - .100 + .5 * dish, .13);
}
fn map(p: vec3f) -> f32 {
  let q = fold(p);
  return min(min(head(q), ear(in_ear(q, sign(p.x)))), nose(q));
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
const EYE = vec2f(.300, -.030);
// The light muzzle ends in the crease around the snout and runs up the bridge of the nose.
fn muzzle(q: vec3f) -> f32 {
  return smin(smin(snout(q), chin(q), .08) - .012, ellipse(q.xy - vec2f(0, -.26), vec2f(.112, .215)), .13);
}
// The open mouth, below the lips.
fn gape(q: vec2f) -> f32 {
  let k = gap; let a = ellipse(q - vec2f(0, -.535 - .075 * k), vec2f(.168, .165) * k + .002);
  return max(a, .094 - length(q - vec2f(.092, -.458)));
}

// ---- Light. Fur is matt: it takes light softly from above and the front.
fn fur(v: f32) -> vec3f {
  var c = mix(hex(0x2E1609u), hex(0x51290Fu), sm(.0, .30, v)); c = mix(c, hex(0x744019u), sm(.22, .56, v));
  c = mix(c, hex(0x955A2Bu), sm(.48, .82, v)); return mix(c, hex(0xBE8456u), sm(.76, 1.06, v));
}
fn cream(v: f32) -> vec3f {
  var c = mix(hex(0x8A5A2Eu), hex(0xB98850u), sm(.0, .30, v)); c = mix(c, hex(0xDDB57Cu), sm(.22, .56, v));
  c = mix(c, hex(0xEFD2A0u), sm(.48, .80, v)); return mix(c, hex(0xF9E7C4u), sm(.76, 1.04, v));
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let nl = f.xyz; let ao = f.w; let n = to_world(nl); let q = fold(p);
  let edge = 1. - sat(n.z); let dh = head(q); let e = in_ear(q, sign(p.x)); let de = ear(e);
  if (nose(q) < min(dh, de)) {
    var c = mix(hex(0x0B0A0Cu), hex(0x3A383Du), sm(-.3, .95, n.y));
    c = mix(c, hex(0x6A6A74u), sm(.55, .95, edge) * sm(.0, .6, n.y) * .6);
    c = mix(c, hex(0xD9DEE8u), .62 * lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.10, .80, .60)), vec2f(.46, .20), .32));
    let hole = ellipse(turn2(vec2f(q.x, p.y - sniff) - vec2f(.068, -.330), -.25), vec2f(.030, .019));
    return mix(c, hex(0x020203u), sm(.012, -.008, hole));
  }
  var v = .46 * n.z + .30 * n.y + .22 + .10 * p.y;
  // Short hair, seen only close by.
  let on_ear = de < dh; let ray = select(p.xy - vec2f(0, -.30), e.xy, on_ear);
  let hair = (noise(vec2f(atan2(ray.x, ray.y) * 46., length(ray) * 9.)) - .5) * (1. - m.small);
  v += .034 * hair;
  if (on_ear) {
    let r = ear2(e.xy);
    var c = fur(v - .02);
    let inner = mix(hex(0x8A5236u), hex(0xD69C78u), sm(-.20, .20, e.y - .5 * e.x));
    c = mix(c, inner, sm(-.055, -.105, r + .010 * hair) * step(0., nl.z));
    c = mix(c, hex(0x4A220Fu), .62 * bump(r + .080, .026) * step(0., nl.z) * mix(.45, 1., sm(-.2, .25, e.y)));
    return mix(c * vec3f(.46, .38, .34), c, min(ao, sm(-.03, .10, dh)));
  }
  v += .16 * exp(-dot(p.xy - vec2f(0, .34), p.xy - vec2f(0, .34)) * 6.);
  v += .07 * exp(-dot(q.xy - vec2f(.62, -.20), q.xy - vec2f(.62, -.20)) * 14.);
  var c = fur(v);
  if (p.z < 0.) { return mix(c * vec3f(.52, .44, .40), c, ao); }
  let md = muzzle(q) + .004 * hair;
  c = mix(c, cream(v + .03), sm(.010 + px, -.010 - px, md));
  c = mix(c * vec3f(.62, .50, .42), c, ao);
  // The mouth goes down from the nose and out under both cheeks.
  let my = -p.y;
  let l = min(arc(vec2f(q.x, my), vec2f(.092, .458), .092, 1.18, .10, .0125 + .010 * m.small, .005), seg(p.xy, vec2f(0, -.37), vec2f(0, -.505)) - .0080 - .006 * m.small);
  c = mix(c, hex(0x3A1D12u), sat(.5 - l / px) * .92);
  if (gap > .02) {
    var mc = mix(hex(0x3A0C10u), hex(0x7C2228u), sm(-.50, -.72, p.y));
    let tg = ellipse(p.xy - vec2f(0, -.775), vec2f(.112, .115));
    mc = mix(mc, mix(hex(0xD85A6Cu), hex(0xF58E98u), sm(.0, -.05, tg) * (1. - .5 * bump(p.x, .014))), sat(.5 - tg / px));
    c = mix(c, mc, sat(.5 - gape(q.xy) / px));
  }
  // Eyes: dark, kind and wet.
  let shut = blink(); let big = 1. + .26 * m.small;
  let side = sign(p.x); let u = turn2(vec2f(q.x, p.y) - EYE, .08);
  let d = mix(ellipse(u, vec2f(.088, .112) * big), arc(vec2f(u.x, -u.y), vec2f(0, -.07), .110, 1.0, 0., .019, .007), sm(.1, 1., shut));
  let look = vec2f(m.look.x, -m.look.y) * .07 + m.warm * vec2f(.014 * sin(m.time * 1.2), .005 * sin(m.time * 1.9));
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  c = mix(c, c * .55, .75 * exp(-max(d, 0.) / .022) * sm(.12, -.05, -u.y));
  var ec = mix(hex(0x0A0605u), hex(0x6A3C1Cu), sm(.05, -.11, i.y) * sm(-.004, -.050, d));
  ec = mix(ec, hex(0x050304u), sm(1.15, .65, length(i / vec2f(.052, .066))));
  let g = p.xy - vec2f(EYE.x * side - .024, EYE.y + .046) - look * .4;
  ec = mix(ec, hex(0xFFFFFFu), sm(1.12, .88, length(g / vec2f(.028, .034))) * (1. - sm(.0, .5, shut)) * (1. - .3 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  gap = yawn(); ears = perk();
  sniff = .012 * sin(m.time * 14.) * m.warm * pow(max(sin(m.time * 1.9 + 1.), 0.), 8.) + .014 * sin(m.flip * 80.) * sm(.74, .80, m.flip) * sm(1., .92, m.flip);
  // The rays of a pixel share most of their way.
  if (spot.start < 0.) {
    spot.start = 0.; let r = spot.r * 1.1;
    let c = to_local(vec3f(spot.at.x * sqrt(m.squash), (spot.at.y + 1.) / m.squash - 1., 1.4));
    for (var i = 0; i < 50; i++) { let h = map(c + d * spot.start) * .85 - r; if (h < .003 || spot.start > 2.6) { break; } spot.start += h; }
  }
  var t = spot.start; var hit = false; var c = vec4f(0);
  if (t < 2.6) {
    for (var i = 0; i < 80; i++) { let h = map(o + d * t); hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += max(h * .85, .0025); }
  }
  if (hit) { let p = o + d * t; c = vec4f(paint(p, px), 1.); }
  return c;
}
