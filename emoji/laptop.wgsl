//! name: Laptop
//! char: 💻
//! kind: march
//! zoom: 1.045
//! turn: 0.27
//! poke: squash=-.7 hop=.8 flip=1.8

const STEP = .74;
const W = .900;            // half width
const D = .610;            // half depth of the base
const LID = .585;          // half height of the lid
const LOW = -.525;         // top of the base
const BACK = -.480;        // z of the hinge
const THIN = .030;
fn pose() -> mat3x3f { return rz(.012 * m.warm * sin(m.time * 2.)) * rx(.60); }
// Seen from close by: what is nearer looks larger.
fn near_by(p: vec3f) -> vec3f { let w = to_world(p); return to_local(vec3f(w.xy / (1. + .20 * w.z), w.z)); }
// How far the lid leans from standing upright, forwards.
fn lean() -> f32 {
  let f = m.flip; let t = sat((f - .72) / .28);
  return -.24 + 1.62 * sm(.0, .30, f) * sm(.74, .42, f) - .07 * sin(t * TAU) * (1. - t);
}
fn slab(d: f32, z: f32, half: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - half) + e;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
// On the base: x, depth towards the viewer from its middle, height above its top.
fn on_base(p: vec3f) -> vec3f { return vec3f(p.x, p.z - BACK - D - .02, p.y - LOW); }
// On the lid: x, height from its middle, towards the viewer.
fn on_lid(p: vec3f) -> vec3f {
  let q = turn2(p.yz - vec2f(LOW + .008, BACK + .035), -lean()); return vec3f(p.x, q.x - LID - .002, q.y - .022);
}
fn base(q: vec3f) -> f32 {
  // A dip for the finger in the front edge.
  let dip = max(abs(q.x) - .15, abs(q.z) - .012) ;
  return smax(slab(box2(q.xy, vec2f(W, D), .070), q.z + THIN, THIN, .012), -max(dip, D - .016 - q.y), .006);
}
fn lid(q: vec3f) -> f32 { return slab(box2(q.xy, vec2f(W, LID), .060), q.z, .018, .010); }
fn map(at: vec3f) -> f32 { let p = near_by(at); return min(base(on_base(p)), lid(on_lid(p))); }

// The keys: distance to the nearest one, and its height inside the key.
const KEYS = vec4f(0., -.255, .820, .285);   // middle and half size of their field
fn keys(q: vec2f) -> vec2f {
  let k = (q - KEYS.xy) / KEYS.zw; let rows = 5.;
  let y = (k.y * .5 + .5) * rows; let row = clamp(floor(y), 0., rows - 1.);
  let x = (k.x * .5 + .5) * 13.;
  // Wider keys end the rows; the space bar lies in the last.
  let a = select(select(1., 1.75, row > 1.), 1.5, row == 1.) * step(row, 3.5) + step(3.5, row);
  let b = select(a, 2.25, row > 1. && row < 4.);
  var c = a + floor(x - a) + .5; var half = .5;
  if (x < a) { c = a * .5; half = c; }
  if (x > 13. - b) { c = 13. - b * .5; half = b * .5; }
  if (row == 4. && x > 4. && x < 9.) { c = 6.5; half = 2.5; }
  let cell = vec2f(KEYS.z * 2. / 13., KEYS.w * 2. / rows);
  let o = vec2f((x - c) * cell.x, (y - row - .5) * cell.y);
  let e = vec2f(half * cell.x, .5 * cell.y) - .012;
  return vec2f(box2(o, e, .016), o.y / e.y);
}
fn metal(v: f32) -> vec3f {
  let c = mix(lin(0x5F656Eu), lin(0xA4AAB2u), sm(.0, .45, v)); return mix(c, lin(0xE8EBEEu), sm(.40, 1., v));
}
fn wall(q: vec2f) -> vec3f {
  let t = m.time * .5;
  let w = q.y + .22 * sin(q.x * 2.2 + t) + .10 * sin(q.x * 4.1 - t * 1.3);
  var c = mix(lin(0x2B2F8Fu), lin(0x5B62E0u), sm(-.6, .0, w)); c = mix(c, lin(0x58B9F0u), sm(-.05, .40, w));
  return mix(c, lin(0xF6A7C8u), sm(.30, .75, w + .3 * q.x) * .8);
}
fn shade(h: Hit) -> vec3f {
  let p = near_by(h.p); let b = on_base(p); let l = on_lid(p);
  let db = base(b); let dl = lid(l);
  let on = max(sat(m.warm), sm(.48, .62, m.flip) * sm(1., .82, m.flip)); let ao = mix(vec3f(.34, .35, .40), vec3f(1), h.ao); let px = .006;
  if (dl < db) {
    let front = -h.nl.y * sin(lean()) + h.nl.z * cos(lean());
    if (front > .7) {
      let g = box2(l.xy, vec2f(W, LID) - .022 - .042 * m.small, .042); let s = box2(l.xy - vec2f(0, .012), vec2f(W, LID) - vec2f(.075, .085), .012);
      var c = metal(.75);
      var k = mix(lin(0x08090Bu), lin(0x15171Bu), sm(-.6, .6, l.y));
      // One sheet of light with a slanted edge.
      let e = l.x - .28 + .42 * l.y; 
      let sheen = sat(.5 + e / .008) * mix(.35, 1., sm(-.6, .6, l.y));
      k += lin(0x6A7078u) * sheen * .55;
      let lit = wall(l.xy) + lin(0xFFFFFFu) * sheen * .06;
      k = mix(k, lit, sat(.5 - s / px) * on);
      return mix(c, k, sat(.5 - g / px)) * mix(vec3f(1), ao, .5);
    }
    return metal(max(.26 + .5 * h.key + .22 * l.y - .10 * l.x, .30)) * mix(vec3f(1), ao, .6);
  }
  if (h.nl.y > .8) {
    var v = .78 + .13 * b.y - .13 * b.x + (noise(vec2f(b.x * 2., b.y * 190.)) - .5) * .06 * (1. - m.small);
    var c = metal(v);
    let f = box2(b.xy - KEYS.xy, KEYS.zw + .012, .025);
    c = mix(c, lin(0x3A3D43u), sat(.5 - f / px) * mix(.55, 1., m.small));
    let k = keys(b.xy);
    var kc = mix(lin(0x2B2E34u), lin(0x15171Bu), sm(-1., 1., k.y));
    kc = mix(kc, lin(0x5A5F68u), sm(-.012, -.004, k.x) * sm(-.4, -1., k.y) * .7);
    c = mix(c, kc, sat(.5 - k.x / px) * step(f, .0) * (1. - m.small));
    let t = box2(b.xy - vec2f(0, .325), vec2f(.340, .215), .018);
    c = mix(c, metal(.62 - .1 * b.x), sat(.5 - t / px));
    c = mix(c, metal(.25), sm(.006, .0, abs(t)) * .6);
    c += wall(vec2f(b.x, -.2)) * .10 * on * sm(.4, -.6, b.y);
    return c * ao;
  }
  return metal(max(.30 + .5 * h.key, .26)) * mix(vec3f(1), ao, .4);
}
