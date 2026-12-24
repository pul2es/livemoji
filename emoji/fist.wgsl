//! name: Fist bump
//! char: 👊
//! kind: free
//! zoom: 1.03
//! turn: 0.32
//! poke: flip=1.05

// A click: drawn back, shot forward, and the shock of the hit rings out.
fn hit() -> f32 { return max(m.flip - .34, 0.) * 1.05; }
fn size() -> f32 {
  let f = m.flip;
  let back = -.27 * sm(.0, .20, f) * sm(.34, .26, f);
  let h = hit(); return 1. + back + select(0., .085 * exp(-h * 7.) * cos(h * 19.), f > .34) + .085 * sm(.27, .34, f) * f32(f <= .34);
}
fn shock() -> f32 { let h = hit(); return exp(-h * 8.) * sin(h * 62.) * sm(1., .8, m.flip); }
// How hard it is clenched.
fn grip() -> f32 { return m.warm * (.55 + .45 * sin(m.time * 2.6)) + 1.4 * sm(.02, .2, m.flip) * sm(1., .6, m.flip); }

// Seen a little from above and from the side of the thumb.
fn pose() -> mat3x3f { return rz(-.03 + .035 * shock()) * rx(.24) * ry(-.10); }

// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);

// Four fingers at once, little to fore: middles, half widths, how they lean; heights of
// the knuckle, of the joint in front and of the last one, that is tucked in.
const FX = vec4f(-.720, -.355, .050, .475); const FW = vec4f(.186, .206, .224, .226); const LEAN = vec4f(-.100, -.045, .010, .060);
const KY = vec4f(.19, .34, .43, .36); const JY = vec4f(-.200, -.210, -.200, -.175); const TY = vec4f(-.40, -.47, -.48, -.44);
const JZ = vec4f(.29, .37, .40, .36); const BACK = vec4f(-.165, -.215, -.235, -.225);
const THICK = vec4f(.185, .200, .215, .215);
var<private> tight: f32;

// Distance to the four bent fingers.
fn fingers(p: vec3f) -> vec4f {
  let x = abs(p.x - FX - LEAN * p.y);
  // From the knuckle to the joint, and back under it.
  let ay = p.y - KY; let az = p.z - .20; let by = JY - KY; let bz = JZ - .20;
  let s = clamp((ay * by + az * bz) / (by * by + bz * bz), vec4f(0), vec4f(1));
  let cy = p.y - JY; let cz = p.z - JZ; let dy = TY + .02 * tight - JY; let dz = BACK;
  let t = clamp((cy * dy + cz * dz) / (dy * dy + dz * dz), vec4f(0), vec4f(1));
  let tuck = t * t * (3. - 2. * t);
  let u = ay - by * s; let v = az - bz * s; let waist = 16. * s * s * (1. - s) * (1. - s);
  let a = sqrt(u * u + v * v) + .044 * waist;
  let g = cy - dy * t; let h = cz - dz * t; let b = sqrt(g * g + h * h) + .02 * tuck;
  let c = THICK * .92; let w = FW - .016 * waist - .010 * tuck;
  // Both are equally near around the joint: there it swells a little, without an edge.
  let o = max(.075 - abs(a - b), vec4f(0)); let e = x - w + c; let f = min(a, b) - o * o * 3.333 - THICK + c;
  let m0 = max(e, vec4f(0)); let m1 = max(f, vec4f(0));
  return sqrt(m0 * m0 + m1 * m1) + min(max(e, f), vec4f(0)) - c;
}
// The thumb: down the side of the hand, round the corner and across below the fingers.
const BEND = vec2f(.412, -.382); const WIDE = .258; const LONG = .40;
fn thumb(p: vec3f) -> f32 {
  let q = p.xy - BEND - vec2f(0., .015 * tight); var foot = vec2f(0); var l = 0.;
  if (q.y > 0. && q.x > -q.y) { let y = min(q.y, .62); foot = vec2f(WIDE - .66 * y * y, y); l = -y; }
  else if (q.x < 0.) { let x = max(q.x, -LONG); foot = vec2f(x, -WIDE + .036 * sm(0., -LONG, x)); l = WIDE * 1.571 - x; }
  else { foot = WIDE * q / max(length(q), 1e-4); l = WIDE * atan2(-q.y, q.x); }
  let deep = mix(-.40, .33, sm(-.60, .72, l));
  let r = mix(.215, .160, sm(-.15, .62, l)) - .018 * bump(l - .58, .13) + .018 * bump(l - .20, .15);
  return length(vec3f(q - foot, p.z - deep)) - r;
}
fn hand(p: vec3f) -> vec3f {
  let f = fingers(p);
  // The creases run out over the knuckles.
  let k = mix(.012, .16, sm(-.10, .42, p.y - .13 * p.x));
  let d = smin(smin(f.x, f.y, k), smin(f.z, f.w, k), k);
  // The back of the hand and the palm, narrower towards the wrist.
  let w = 1. + .30 * min(p.z, 0.);
  let b = vec3f((p.x + .115) / w, p.y - .17 * p.x + .30 * p.x * p.x - .13, p.z + .28);
  let back = box3(b, vec3f(.74, .43, .47), .425) * .85;
  let g = f + 9. * vec4f(f == vec4f(min(min(f.x, f.y), min(f.z, f.w))));
  return vec3f(smin(d, back, .14), thumb(p), min(min(g.x, g.y), min(g.z, g.w)));
}
fn map(p: vec3f) -> f32 { let h = hand(p); return smin(h.x, h.y, mix(.020, .22, sm(-.36, .10, p.y))); }
// Full and matt: brightest where it faces us, a little more from above.
fn light(w: vec3f) -> f32 { let y = dot(w.xy, vec2f(-.20, .98)); return -.04 + .92 * max(w.z, 0.) + select(.14, .32, y > 0.) * y; }

// One loop marches the beam of the pixel and its samples, one looks around the point.
var<private> air: vec2f = vec2f(0, -9);
fn render(on: vec2f, px: f32) -> vec4f {
  tight = grip();
  let z = size() * (1. - .012 * tight); let none = min(i32(m.res), 0); let d = to_local(vec3f(0, 0, -1)); let off = vec2f(.028 * shock(), .10);
  let o = to_local(vec3f((on - off) / z, 1.3)); let o0 = to_local(vec3f((spot.at - off) / z, 1.3));
  let wide = spot.r / z; var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, .35); var h = 1.;
  for (var i = 0; i < 110 + none; i++) {
    if (t > 2.6) { break; }
    h = map(select(o, o0, beam) + d * t) * .92;
    if (beam) { if (h - wide < .002) { beam = false; spot.start = t; h = 1.; } else { t += h - wide; } continue; }
    if (h < .0006) { break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (h > .02 || t > 2.6) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var k = 1.; let known = abs(t - air.y) < .015;
  for (var i = 0; i < select(9, 4, known) + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let v = map(p + select(nl * far, c * .0007, i < 4));
    if (i < 4) { g += c * v; if (i == 3) { nl = normalize(g); } } else { shut += max(far - v, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * shut), t); }
  let n = to_world(nl); let w = hand(p);
  // Narrow and deep where two fingers meet, and where the thumb lies against them.
  let crease = exp(-max(w.z, 0.) / mix(.026, .045, m.small)) * sm(.30, -.12, p.y - .13 * p.x) * step(w.x, w.y);
  let joint = exp(-abs(w.x - w.y) / mix(.028, .050, m.small)) * sm(.05, -.25, p.y);
  let tucked = sm(.52, -.02, p.z) * sm(-.10, -.40, p.y) * step(w.x, w.y);
  let under = exp(-max(w.x, 0.) / .085) * step(w.y, w.x) * sm(.25, -.15, p.y);
  var c = flesh(light(n) - .34 * (1. - air.x) - .5 * crease - .20 * tucked - .24 * under - .3 * joint);
  c = mix(c, FOLD, max(.92 * crease, .95 * joint));
  return vec4f(c, 1);
}
