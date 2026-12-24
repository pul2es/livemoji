//! name: Glasses
//! char: 👓
//! kind: free
//! zoom: 1.05
//! turn: 0.18
//! poke: squash=-.5 flip=1.9

// Seen with perspective from this far, so that the arms draw together behind.
const EYE = 4.2;
const HINGE = vec3f(.915, .185, -.170);
const LONG = 1.38;
fn pose() -> mat3x3f { return rz(.035 + .02 * m.warm * sin(m.time * 1.9)) * rx(.44) * ry(-.29); }
// A click: one arm folds in, then the other, and both open again.
var<private> FOLD: vec2f;
fn fold(f: f32) -> vec2f {
  let back = exp(-max(f - .74, 0.) * 14.) * sin((f - .74) * 60.) * .06 * step(.74, f) * sm(1., .9, f);
  return vec2f(1.50 * sm(.02, .28, f) * sm(.72, .50, f), 1.38 * sm(.10, .36, f) * sm(.76, .56, f)) - back;
}
// A rounded shape like |x|^3 + |y|^3 = 1.
fn egg(p: vec2f, r: vec2f) -> f32 {
  let v = abs(p) / r; let w = v * v; let f = pow(w.x * v.x + w.y * v.y + 1e-6, .33333);
  return (f - 1.) * f * f / max(length(w / r), 1e-3);
}
// q.x is folded to the right half. The glass, and the outline of the frame.
fn pane(q: vec2f) -> f32 {
  let p = vec2f(q.x - .488 - .10 * q.y, q.y); return egg(vec2f(p.x * (1. - .34 * p.y), p.y), vec2f(.345, .312) - .035 * m.small);
}
fn front2(q: vec2f) -> f32 {
  let p = vec2f(q.x - .492 - .11 * q.y, q.y - .010);
  let rim = egg(vec2f(p.x * (1. - .34 * p.y), p.y), vec2f(.421, .396) + .02 * m.small);
  let end = box2(turn2(q - vec2f(.905, .205), -.10), vec2f(.080, .088), .03);
  let bridge = box2(q - vec2f(0., .150 - .55 * q.x * q.x), vec2f(.16, .052 + .02 * m.small), .02);
  return smin(smin(rim, end, .09), bridge, .09);
}
fn curved(p: vec3f) -> f32 { return p.z + .11 * p.x * p.x; }
// Acetate cut from a plate, with a polished bevel along each edge.
fn front(p: vec3f) -> f32 {
  let q = vec2f(abs(p.x), p.y); let d = max(front2(q), -pane(q)); let z = abs(curved(p)) - .060;
  let plate = smax(smax(d, z, .010), (d + z + .034) * .7071, .012);
  let pad = ellipsoid(vec3f(q.x - .140, q.y + .075, p.z + .085) - vec3f(.10, 0., 0.) * (.1 - q.y) * .5, vec3f(.030, .085, .070));
  return smin(plate, pad, .03);
}
// Both arms at once, the right one in x: along it, up, and across.
struct Arms { l: vec2f, y: vec2f, x: vec2f }
fn arms_at(p: vec3f) -> Arms {
  let x = vec2f(p.x, -p.x) - HINGE.x; let z = p.z - HINGE.z; let c = cos(FOLD); let s = sin(FOLD);
  let l = -z * c - x * s; let b = max(l - .92, vec2f(0));
  return Arms(l, p.y - HINGE.y + .62 * b * b, x * c - z * s);
}
fn arms(a: Arms) -> vec2f {
  let k = clamp(a.l / LONG, vec2f(0), vec2f(1));
  let tall = mix(vec2f(.074), vec2f(.046), smoothstep(vec2f(0), vec2f(.45), k)) + .012 * smoothstep(vec2f(.7), vec2f(.95), k) + .014 * m.small;
  let r = .020; let end = LONG * .5;
  let dx = abs(a.x) - .032 - .008 * m.small + r; let dl = abs(a.l - end) - end + r;
  // The end is round.
  let dy = length2(max(a.l - LONG + .055, vec2f(0)), abs(a.y)) - tall + r;
  let ox = max(dx, vec2f(0)); let oy = max(dy, vec2f(0)); let ol = max(dl, vec2f(0));
  return sqrt(ox * ox + oy * oy + ol * ol) + min(max(dx, max(dy, dl)), vec2f(0)) - r;
}
fn length2(a: vec2f, b: vec2f) -> vec2f { return sqrt(a * a + b * b); }
fn joint(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x) - HINGE.x + .020, p.y - HINGE.y, p.z - HINGE.z - .015);
  return min(cyl(q, .026, .058, .006), box3(q - vec3f(-.004, 0., .04), vec3f(.030, .045, .035), .006));
}
fn map(p: vec3f) -> f32 { let a = arms(arms_at(p)); return min(min(front(p), min(a.x, a.y)), joint(p)); }

struct Hit { p: vec3f, n: vec3f, r: vec3f, ao: f32, edge: f32 }
// Tortoiseshell: honey clouds in dark brown.
fn shell(q: vec2f) -> vec3f {
  let w = q + .16 * vec2f(noise(q * 5. + 3.), noise(q * 5. + 31.));
  let v = noise(w * vec2f(5.2, 6.4) + 11.) * .68 + noise(w * vec2f(12., 14.) + 40.) * .32;
  var c = mix(lin(0x180A06u), lin(0x3E1A0Cu), sm(.30, .52, v)); c = mix(c, lin(0x7F3E16u), sm(.48, .64, v));
  return mix(c, lin(0xC27C30u), sm(.60, .82, v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let a = arms_at(p); let d = arms(a); let f = front(p); let j = joint(p); let l = min(d.x, d.y);
  let key = dot(h.n, normalize(vec3f(-.40, .76, .51))); let dark = mix(vec3f(.34, .28, .28), vec3f(1), h.ao);
  if (j < min(f, l)) { return gold(.20 + .75 * sm(-.5, .95, key)) * dark; }
  var q = p.xy + vec2f(4., 2.);
  if (l < f) { q = select(vec2f(a.l.y * .55 + 9.4, a.y.y + 5.), vec2f(a.l.x * .5 + 6.35, a.y.x + 8.), d.x < d.y); }
  var c = (shell(q) + lin(0x6B3A1Cu) * .55 * m.small) * mix(.45, 1.35, sm(-.7, .9, key));
  // Polished: the sky lies on what looks up, one soft window on the front.
  let sky = sm(.15, .95, h.r.y);
  c = c * (1. + .75 * sky) + lin(0xC98A54u) * sky * .16;
  c = mix(c, lin(0xFFE3BCu), .62 * lamp(h.r, normalize(vec3f(-.35, .62, .70)), vec2f(.30, .02), .20));
  c = mix(c, lin(0xB9804Au), pow(h.edge, 4.) * .30);
  if (f < l && curved(p) > .05) {
    // Two rivets of the hinge.
    let r = vec2f(abs(p.x) - .915, abs(p.y - .205) - .030); let e = length(r) - .0155;
    c = mix(c, gold(.45 + .5 * sm(.7, -.7, (r.x * .5 - r.y) / .016)), sat(.5 - e / .005) * (1. - m.small));
  }
  return c * dark;
}
// The glass: nearly clear, a cool breath of colour. Premultiplied, in screen colours.
fn lens(p: vec3f, d: f32) -> vec4f {
  let side = sign(p.x); let q = vec2f(p.x - side * .488, p.y);
  let r = sat(-d / .30);
  var c = mix(hex(0x7E9FB0u), hex(0xB4CDD6u), sm(-.30, .30, q.y)); var a = .26 + .12 * m.small;
  // The frame throws a thin shade on it.
  let near = sm(.06, .0, -d); c = mix(c, hex(0x33434Cu), near * .7); a = mix(a, .55, near * mix(.6, 1., sm(-.2, .3, q.y)));
  // Two slanted sheets of light with crisp edges; they slide with the hand.
  let s = q.x * .80 + q.y * .60 - .5 * q.x * q.x * side;
  let go = .75 * m.look.x + .16 * m.warm * sin(m.time * 1.7);
  let u = s + go + .13; let e = .010;
  let band = sm(e, -e, u - .06) * sm(-.24, .06, u) + .35 * sm(-e, e, u - .085) * sm(e, -e, u - .115);
  let sweep = bump(s - mix(-1.1, 1.1, sm(.74, .98, m.flip)), .15) * step(m.flip, .9999);
  let light = sat(band * mix(.30, .80, sm(-.32, .28, q.y)) + sweep) * sm(.004, .022, -d);
  return mix(vec4f(c * a, a), vec4f(vec3f(.985, 1., 1.) * .92, .92), light);
}

fn render(at: vec2f, px: f32) -> vec4f {
  FOLD = fold(m.flip);
  let s = m.squash; let k = vec2f(sqrt(s), 1. / s); let none = min(i32(m.res), 0); let up = vec2f(.095, .02); let wide = 1.12;
  let q = vec2f(at.x * k.x, (at.y + 1.) * k.y - 1.) * wide + up; let e = vec2f(spot.at.x * k.x, (spot.at.y + 1.) * k.y - 1.) * wide + up;
  let o = to_local(vec3f(0, 0, EYE)); let d = to_local(normalize(vec3f(q, -EYE))); let mid = to_local(normalize(vec3f(e, -EYE)));
  let r = spot.r * max(k.x, k.y) * 1.6;
  var beam = spot.start < 0. && m.grid > 1.; var t = select(max(spot.start, 2.9), 2.9, beam); var near = 1.;
  let fine = clamp(px * .15, .0004, .002); var hit = true;
  for (var i = 0; i < 130 + none; i++) {
    if (t > 6.2) { if (beam) { spot.start = 9.; beam = false; } hit = false; break; }
    let h = map(o + select(d, mid, beam) * t) * .84;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    near = h; if (h < fine) { break; }
    t += h;
  }
  hit = hit && near < .004;
  var col = vec4f(0);
  if (hit) {
    let p = o + d * t; var g = vec3f(0); var n = vec3f(0); var ao = 0.; var f = 1.;
    for (var i = 0; i < 9 + none; i++) {
      if (i == 4) { n = normalize(g); }
      let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; let far = .0096 * f32((i - 3) * (i - 3)) + .01;
      let h = map(p + select(n * far, c * .0007, i < 4));
      if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * f; f *= .65; }
    }
    let w = to_world(n); let v = to_world(d);
    col = vec4f(pow(clamp(shade(Hit(p, w, reflect(v, w), sat(1. - 3.2 * ao), 1. - sat(-dot(v, w)))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  }
  // Where the ray meets the curved glass.
  var u = -o.z / d.z;
  for (var i = 0; i < 3; i++) { let p = o + d * u; u -= curved(p) / (d.z + .22 * p.x * d.x); }
  let p = o + d * u; let l = pane(vec2f(abs(p.x), p.y));
  if (l < .01 && (!hit || u < t)) { let g = lens(p, l); col = g + col * (1. - g.a); }
  return col;
}
