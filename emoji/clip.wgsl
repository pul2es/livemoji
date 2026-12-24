//! name: Paperclip
//! char: 📎
//! kind: march
//! zoom: 1.115
//! turn: 0.45
//! idle: 1
//! poke: flip=1.6

const STEP = .72;
// One wire: outer end, big bend below, left leg, top bend, second leg, small bend, inner end.
const TOP = .800;                             // middles of the three bends
const LOW = -.745;
const INNER = -.440;
const END = vec2f(.460, .400);                // where the wire was cut
// Outer end, left, second, inner end.
fn legs() -> vec4f { return vec4f(.455, -.455, .305, -.255) + vec4f(.075, -.075, -.02, .055) * m.small; }
fn thick() -> f32 { return .0675 + .018 * m.small; }
// Pulled open, held a moment, let go: it trembles to rest.
fn spring() -> f32 {
  let f = m.flip; let g = max(f - .44, 0.);
  let loose = cos(g * 58.) * exp(-g * 8.) * sm(1., .86, f);
  return select(loose, sm(.0, .26, f), f < .44);
}
fn aside() -> f32 { let f = m.flip; return sm(.0, .24, f) * sm(.98, .50, f); }
fn pose() -> mat3x3f {
  return rz(.785 + .03 * m.warm * sin(m.time * 2.6) + .05 * spring()) * rx(.10) * ry(-.16 - .66 * aside());
}
// Bent open, the tongue comes forward and the frame goes back.
fn part(y: f32) -> f32 { let l = max(TOP - y, 0.); return l * l * spring(); }
fn map(at: vec3f) -> f32 {
  let size = 1. + .10 * aside(); let p = at * size; let LEGS = legs();
  let r = thick(); let b = part(p.y);
  let z = p.z + b * vec4f(.085, .085, -.25, -.25);
  let y = p.y - clamp(vec4f(p.y), vec4f(LOW, LOW, INNER, INNER), vec4f(2., TOP, TOP, 2.));
  let x = vec4f(p.x) - LEGS;
  let q = sqrt(x * x + y * y + z * z);
  let cut = vec2f(smax(q.x - r, p.y - END.x, .035), smax(q.w - r, p.y - END.y, .035));
  var d = min(min(cut.x, cut.y), min(q.y, q.z) - r);
  let mid = .5 * vec3f(LEGS.x + LEGS.y, LEGS.y + LEGS.z, LEGS.z + LEGS.w);
  let rad = .5 * vec3f(LEGS.x - LEGS.y, LEGS.z - LEGS.y, LEGS.z - LEGS.w);
  let v = vec3f(p.y) - vec3f(LOW, TOP, INNER); let u = vec3f(p.x) - mid;
  let ring = sqrt(u * u + v * v) - rad; let w = vec3f(z.x, p.z, z.z);
  let a = sqrt(ring * ring + w * w) - r + step(vec3f(0), v * vec3f(1., -1., 1.)) * 9.;
  return min(d, min(a.x, min(a.y, a.z))) / size;
}
// How far along the wire, from the outer end (0) to the inner one (about 7.6).
fn along(p: vec3f) -> f32 {
  let a = .455 * 3.1416; let b = .380 * 3.1416; let c = .280 * 3.1416;
  let s1 = END.x - LOW; let s2 = s1 + a; let s3 = s2 + TOP - LOW; let s4 = s3 + b; let s5 = s4 + TOP - INNER;
  if (p.y > TOP) { return s3 + .380 * atan2(p.y - TOP, -(p.x + .075)); }
  let inside = abs(p.x - .025) < .355 && p.y > INNER - .355 && length(vec2f(p.x - .025, min(p.y - INNER, 0.))) < .355;
  if (inside) {
    if (p.y < INNER) { return s5 + .280 * atan2(INNER - p.y, p.x - .025); }
    return select(s5 + c + p.y - INNER, s4 + TOP - p.y, p.x > 0.);
  }
  if (p.y < LOW) { return s1 + .455 * atan2(LOW - p.y, p.x); }
  return select(s2 + p.y - LOW, END.x - p.y, p.x > 0.);
}
fn shade(h: Hit) -> vec3f {
  // A round bright wire: blue sky, a white core, a dark horizon, a warm floor.
  let u = dot(h.n, normalize(vec3f(.42, .86, .30)));
  var c = mix(lin(0xB59A88u), lin(0x6A5A56u), sm(-.86, -.62, u));
  c = mix(c, lin(0x262A34u), sm(-.66, -.46, u));
  c = mix(c, lin(0x9AA3B0u), sm(-.40, -.16, u)); c = mix(c, lin(0xDFE4EAu), sm(-.14, .05, u));
  c = mix(c, vec3f(1), sm(.08, .24, u));
  c = mix(c, lin(0xA6C6ECu), sm(.40, .56, u)); c = mix(c, lin(0x5E82B4u), sm(.62, .94, u));
  c *= 1. - .58 * pow(h.edge, 1.8) - .30 * m.small;
  let s = along(h.p);
  // Touched, a lamp and the shade behind it travel along the wire.
  let k = vec2f(fract(m.phase * .32), fract(m.phase * .32 + .5)) * 10. - 1.2 - s;
  let shine = exp(-k * k * 14.); let gap = k - .42; let dusk = exp(-gap * gap * 22.);
  c *= 1. - .50 * m.warm * (dusk.x + dusk.y);
  c = mix(c, vec3f(1), m.warm * (shine.x + shine.y) * .8 * sm(-.5, .1, u) * sm(.9, .4, h.edge));
  if (h.nl.y > .85 && h.p.y < .47) { c = lin(0xB9C4D2u); }
  return c * mix(vec3f(.42, .40, .44), vec3f(1), h.ao);
}
