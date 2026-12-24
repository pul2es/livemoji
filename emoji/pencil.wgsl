//! name: Pencil
//! char: ✏️
//! kind: march
//! zoom: 1.06
//! turn: 0.40
//! idle: 1
//! poke: act=8 flip=1.0

const STEP = .9;
const TIP = -1.30;      // the point, the wood ends where the paint begins by itself
fn ease() -> f32 { let f = m.flip; return f * f * f * (f * (f * 6. - 15.) + 10.); }
fn pose() -> mat3x3f {
  let sway = .035 * m.warm * sin(m.time * 5.);
  let write = .24 * m.act * sin(m.time * 19.);
  return rz(-.785 + sway + write) * rx(.10) * ry(.30 + ease() * TAU);
}
fn wide() -> f32 { return .255 + .035 * m.small; }
// Six sides around y; the edges are rounded.
fn hex6(q: vec2f, r: f32) -> f32 {
  let k = vec3f(-.8660254, .5, .5773503); var p = abs(q);
  p -= 2. * min(dot(k.xy, p), 0.) * k.xy;
  p -= vec2f(clamp(p.x, -k.z * r, k.z * r), r);
  return length(p) * sign(p.y);
}
fn wood(p: vec3f) -> f32 { return (length(p.xz) - (p.y - TIP) * .46) * .908; }
// Its sides swell a little, so that light runs over them softly.
fn paint(p: vec3f) -> f32 { return mix(hex6(p.xz, wide() - .07) - .07, length(p.xz) - wide() - .012, .28); }
fn rod(p: vec3f) -> f32 {
  // Round off the point as well.
  let r = length(p.xz); let y = p.y - TIP;
  let d = smax(paint(p), smax(wood(p), .035 - y, .05), .006);
  return smax(d, p.y - .64, .02);
}
fn tin(p: vec3f) -> f32 {
  let y = p.y - .75;
  let g = .012 * (1. - m.small) * cos(y * TAU / .088) * sm(.150, .10, abs(y));
  return cyl(p - vec3f(0, .75, 0), wide() + .040 + g, .150, .028) * .85;
}
fn rubber(p: vec3f) -> f32 { return cyl(p - vec3f(0, 1.01, 0), wide() + .008, .21, .13); }
fn held(p: vec3f) -> vec3f { return p + vec3f(0, .045, 0); }   // its middle in the middle
fn map(at: vec3f) -> f32 { let p = held(at); return min(rod(p), min(tin(p), rubber(p))); }
fn shade(h: Hit) -> vec3f {
  let p = held(h.p); let a = rod(p); let b = tin(p); let e = rubber(p); let lo = min(a, min(b, e));
  let w = sm(-.7, 1., h.key);
  let top = lamp(h.r, normalize(vec3f(-.55, .60, .60)), vec2f(.8, .08), .14);
  var c = vec3f(0);
  if (lo == b) {
    // Bright metal: a broad light, a dark band beside it, a second light from below.
    // Taken from the round body, so that the bands run straight over the grooves.
    let u = dot(to_world(normalize(vec3f(p.x, 0., p.z))).xy, vec2f(-.7071, .7071));
    c = mix(steel(u), vec3f(dot(steel(u), vec3f(.3, .6, .1))), .55);
    c = mix(c, lin(0xFFFFFFu), bump(u - .50, .17) * .9); c = mix(c, lin(0x555861u), bump(u - .06, .19) * .8);
    c = mix(c, lin(0xDADEE5u), bump(u + .50, .13) * .7);
    c = c * (1. + .60 * h.nl.y) * mix(.70, 1., sm(-.150, -.115, p.y - .75));
  } else if (lo == e) {
    c = mix(lin(0xA8315Cu), lin(0xEE7096u), sm(-.75, .15, h.key)); c = mix(c, lin(0xFF9DB4u), sm(.0, .65, h.key));
    c = mix(c, lin(0xFFC4D0u), sm(.55, 1., h.key) * .8);
    // Deep where the metal holds it.
    c *= mix(lin(0xB87088u), vec3f(1.), sm(.0, .085, p.y - .90));
  } else {
    let y = p.y - TIP; let cut = wood(p) - paint(p);
    // Six flat sides, each one tone, and a line of light on the ridges between them.
    let at = atan2(p.x, p.z) / (TAU / 6.); let side = round(at) * TAU / 6.;
    let k = mix(h.key, dot(to_world(vec3f(sin(side), 0., cos(side))), normalize(KEY)), .55);
    var paintc = mix(lin(0xD97404u), lin(0xF59C02u), sm(-.75, -.25, k)); paintc = mix(paintc, lin(0xFFC90Eu), sm(-.40, .16, k));
    paintc = mix(paintc, lin(0xFFDC2Cu), sm(.25, .85, k)) + top * vec3f(.40, .36, .22);
    paintc = mix(paintc, lin(0xFFEE78u), bump((abs(at - round(at)) - .5) * wide(), .012) * sm(-.35, .3, h.key) * .7 * (1. - m.small));
    paintc *= mix(vec3f(.93, .84, .7), vec3f(1.), sm(.1, .9, y));
    // Under the metal it is dark for a short way.
    paintc *= mix(lin(0xC88E50u), vec3f(1.), sm(.0, .055, .60 - p.y));
    var woodc = mix(lin(0xA5672Fu), lin(0xEFC48Cu), sm(-.7, .35, h.key));
    woodc = mix(woodc, lin(0xFFE6BEu), sm(.2, .95, h.key));
    woodc *= 1. - .10 * (1. - m.small) * noise(vec2f(atan2(p.x, p.z) * 16., y * 9.));
    var lead = mix(vec3f(.012, .013, .017), vec3f(.13, .135, .15), w) + lamp(h.r, normalize(vec3f(-.5, .6, .6)), vec2f(.5, .04), .25) * .35;
    woodc = mix(woodc, lead, sat(.5 - (y - .25 - .07 * m.small) / .006));
    c = mix(paintc, woodc, sat(.5 + cut / .006));
  }
  return c * mix(vec3f(.5, .38, .34), vec3f(1), h.ao);
}
