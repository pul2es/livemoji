//! name: Pushpin
//! char: 📌
//! kind: march
//! zoom: 1.09
//! turn: 0.40
//! poke: flip=1.5

const STEP = .85;
const TIP = -1.42;
const FOOT = -.20;     // the lip of the lower disc
// It is pulled out towards the viewer, and stabs back to its place.
fn pull() -> f32 { let f = m.flip; return sm(.0, .20, f) * sm(.335, .27, f); }
fn quiver() -> f32 { let f = m.flip; return .070 * exp(-(f - .32) * 7.) * sin((f - .32) * 62.) * step(.32, f) * sm(1., .85, f); }
fn pose() -> mat3x3f {
  return rz(-.785 + .035 * m.warm * sin(m.time * 2.3)) * rx(-.50 - .42 * pull()) * ry(.0);
}
fn held(p: vec3f) -> vec3f {
  let y = p.y - .08 * pull();
  return vec3f(p.x - quiver() * (y - TIP), y, p.z);
}
// The head, turned on a lathe: the way from the axis, and the height.
fn head(q: vec2f) -> f32 {
  let cap = box2(vec2f(q.x, q.y - .930), vec2f(.350, .115), .060);
  let y = sat((q.y - .0) / .8);
  let waist = max((q.x - mix(.225, .165, y)) * .99, abs(q.y - .42) - .45);
  let c = vec2f(q.x, q.y - FOOT);
  var skirt = smax(ellipse(c, vec2f(.530, .270)), -c.y, .035);
  let d = smin(smin(waist, cap, .15), skirt, .16);
  return smax(d, -ellipse(c, vec2f(.430, .130)), .030);
}
fn needle(q: vec2f) -> f32 {
  let w = .036 + .026 * m.small;
  let cone = (q.x - (q.y - TIP) * .125) * .992;
  return max(smax(q.x - w, cone, .01), q.y - .10);
}
fn map(at: vec3f) -> f32 { let p = held(at); let q = vec2f(length(p.xz), p.y); return min(head(q), needle(q)); }
fn shade(h: Hit) -> vec3f {
  let p = held(h.p); let q = vec2f(length(p.xz), p.y);
  if (needle(q) < head(q)) {
    var c = steel(dot(h.n.xy, vec2f(-.7071, .7071)) * 1.05 - .05);
    c *= 1. - .55 * bump(dot(h.n.xy, vec2f(-.7071, .7071)) + .42, .20);
    // Near the head it mirrors the red.
    c = mix(c, c * lin(0xE04038u), sm(-.42, -.18, p.y) * .8);
    return c * mix(vec3f(.4, .2, .2), vec3f(1), h.ao);
  }
  // The way of the light through the plastic: how long it is, and whether it
  // meets the steel that is cast in.
  let d = to_local(vec3f(0, 0, -1)); let v = refract(d, h.nl, .72);
  var t = .03; let n = 12 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) { let s = p + v * t; t += max(-head(vec2f(length(s.xz), s.y)), .008); }
  let near = clamp(-dot(p.xz, v.xz) / max(dot(v.xz, v.xz), .02), 0., t); let a = p + v * near;
  let core = max(length(a.xz) - .042, a.y - .42);
  let under = sm(.05, -.30, h.nl.y) * step(q.y, .1);
  // Across the round body: deep towards the lamp, a glow where the light leaves it again.
  let u = dot(h.n.xy, vec2f(-.7071, .7071));
  let thick = 1. - exp(-t * 2.4);
  var c = mix(lin(0xE0262Au), lin(0xA80C18u), sm(.25, .85, thick));
  c = mix(c, lin(0x8A0814u), sm(.35, .95, u) * .55 * (1. - under));
  c = mix(c, lin(0x8E0914u), bump(u + .10, .28) * .35 * (1. - under));
  c = mix(c, lin(0xFF5548u), bump(u + .58, .24) * .75 * (1. - under));
  // The hollow: through it the waist shows dark, and the far lip gathers the light.
  let side = dot(to_world(p).xy, vec2f(.45, -.89)) + .25;
  var low = mix(lin(0xE8352Fu), lin(0x8C0A16u), sm(.20, .80, thick));
  low = mix(low, lin(0x9C0E1Au), sm(.05, -.55, side) * .55);
  low = mix(low, lin(0xFF7D68u), bump(q.x - .385, .055) * sm(-.05, .50, side) * .75);
  low = mix(low, lin(0xFF8E7Eu), bump(q.x - .475, .022) * sm(.45, -.35, side) * .55);
  // Straight through the thin disc: the waist behind it, pale at its outlines.
  let back = p + d * clamp(-dot(p.xz, d.xz) / max(dot(d.xz, d.xz), .02), 0., 3.);
  let wr = .215 - length(back.xz); let behind = sm(-.012, .012, wr) * sm(-.16, .04, back.y) * sm(1.0, .8, back.y);
  low = mix(low, mix(lin(0xF26A58u), lin(0xA01020u), sm(.0, .085, wr)), behind * .62 * (1. - .6 * m.small));
  c = mix(c, low, under);
  let gleam = bump(dot(to_world(vec3f(a.x, 0., a.z)).xy, vec2f(-.7071, .7071)) - .012, .018);
  c = mix(c, mix(lin(0x6A0C18u), lin(0xF59A92u), gleam * (1. - m.small)), sm(.008, -.008, core) * .70 * sm(.36, .27, q.x));
  c = mix(c, lin(0x6E050Eu), pow(h.edge, 3.) * .70);
  // One long window, that follows the body along its length, and one on the brim.
  let on = sm(.60, .10, abs(h.nl.y)) * sm(-.02, .10, q.y);
  let brim = lamp(h.r, normalize(vec3f(-.42, .72, .50)), vec2f(.36, .07), .16) * sm(.10, .0, q.y);
  c = mix(c, lin(0xFFB4AAu), (bump(u - .52, .080) * on * .85 + brim * .70) * (1. - under));
  return c * mix(vec3f(.50, .30, .32), vec3f(1), h.ao);
}
