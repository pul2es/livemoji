//! name: Calendar
//! char: 📅
//! kind: march
//! zoom: 1.04
//! turn: 0.34
//! poke: squash=-1.0 hop=1.0 flip=1.15

const STEP = .85;
const W = .865;       // half width of the pad
const TOP = .755;
const RED = .335;      // where the head ends
const HINGE = vec2f(.355, .150);   // y and z where the loose sheet is held
const LONG = 1.25;   // its length
// The sheet swings up, hangs a moment, and falls back with a small bounce.
fn lift() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  let t = max(f - .72, 0.) / .28;
  return sm(0., .34, f) * (1. - sq(sat((f - .40) / .32))) + .10 * sin(t * 3.14159) * (1. - t);
}
fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 2.)) * rx(.07 + .10 * lift()) * ry(-.10 + (.10 - m.look.x) * sm(0., .45, lift())); }
struct Sheet { s: f32, n: f32, x: f32 }   // along the sheet, off the sheet, across
fn sheet(p: vec3f) -> Sheet {
  let k = lift(); let a = 1.85 * k;
  let bend = .10 + 1.3 * k * (1.25 - k) + .07 * m.warm * (.5 - .5 * cos(m.time * 3.));
  let q = p.yz - HINGE; let e = vec2f(-cos(a), sin(a)); let f = vec2f(sin(a), cos(a));
  let u = vec2f(dot(q, e), dot(q, f)); let r = LONG / bend;
  // A piece of a circle that starts at the hinge.
  let t = clamp(atan(u.x / max(r - u.y, .01)), 0., bend); let c = vec2f(sin(t), 1. - cos(t)) * r;
  let g = vec2f(cos(t), sin(t));
  return Sheet(t * r + dot(u - c, g), dot(u - c, vec2f(-g.y, g.x)), p.x);
}
var<private> on_sheet: Sheet;   // the last point of `loose`
fn loose(p: vec3f) -> f32 {
  let s = sheet(p); on_sheet = s;
  let w = vec2f(box2(vec2f(s.x, s.s - LONG * .5 + .1), vec2f(W, LONG * .5 + .1), .11), abs(s.n) - .012) + .010;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .010;
}
// Two blocks of sheets, the lower one a little longer.
fn stack(p: vec3f) -> f32 {
  let y = abs(vec2f(p.y) + vec2f(.1595, .1725)) - vec2f(.6875, .7005); let z = abs(p.z - vec2f(.0125, -.0175)) - vec2f(.1125, .1025);
  let a = vec2f(abs(p.x) - W); let i = max(a + .085, vec2f(0)); let j = max(y, vec2f(0));
  let w = sqrt(i * i + j * j) + min(max(a + .085, y), vec2f(0)) - .079; let v = z + .006;
  let k = max(w, vec2f(0)); let l = max(v, vec2f(0));
  let d = sqrt(k * k + l * l) + min(max(w, v), vec2f(0)) - .006;
  return min(d.x, d.y);
}
// The head is bound over the pad; its lower edge is cut straight.
fn head(p: vec3f) -> f32 {
  let w = vec2f(box2(p.xy - vec2f(0, TOP - .4), vec2f(W + .005, .4), .085), abs(p.z - .025) - .160) + .022;
  return smax(length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .022, RED - p.y, .012);
}
// Pairs of wire loops.
const HOLE = .60;
fn rings(p: vec3f) -> f32 {
  let x = abs(abs(p.x) - .43) - .046 * (1. - m.small);
  let q = vec2f(x, length((p.yz - vec2f(.745, .02)) * vec2f(1., .72)) - .160);
  return length(q) - .025 - .035 * m.small;
}
fn map(p: vec3f) -> f32 { return min(min(stack(p), head(p)), min(rings(p), loose(p))); }
fn one(p: vec2f) -> f32 {
  let w = .060 + .024 * m.small; let q = vec2f(p.x - .055, p.y);
  let tall = abs(q.y) - .385; let stem = max(abs(q.x) - w, tall);
  // The flag: a slanted stroke cut off by the stem's top.
  let f = dot(q - vec2f(-w, .385), vec2f(-.545, .838)); let g = f + .112 + .04 * m.small;
  return min(stem, max(max(f, -g), max(max(q.x, tall), -.250 - q.x)));
}
fn zero(p: vec2f) -> f32 {
  let w = vec2f(.120, .088) + .038 * m.small; let r = vec2f(.262, .397);
  return max(ellipse(p, r), -ellipse(p, r - w));
}
fn number(p: vec2f, next: bool) -> f32 {
  let a = one(p + vec2f(select(.30, .23, next), 0));
  if (next) { return min(a, one(p - vec2f(.25, 0))); }
  return min(a, zero(p - vec2f(.205, 0)));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let hd = head(p); let rg = rings(p); let lo = loose(p);
  if (rg < min(min(hd, lo), .003)) {
    let u = h.n.y * .55 - h.n.x * .80;
    var c = mix(lin(0x4A505Bu), lin(0xC9CFD8u), sm(-.85, .65, u));
    c = mix(c, vec3f(1), exp(-sq((u - .45) / .22)));
    c = mix(c, lin(0x6B727Fu), exp(-sq((u + .05) / .16)) * .6);
    return c * mix(vec3f(.45, .38, .42), vec3f(1), h.ao);
  }
  if (hd < min(lo, .003)) {
    var c = mix(lin(0xB3121Fu), lin(0xE5323Au), sm(RED, TOP, p.y));
    c = mix(c, lin(0xF4605Fu), sm(.60, TOP + .02, p.y) * .55);
    c *= mix(.52, 1., sm(-.5, .45, h.key));
    c = mix(c, lin(0xFF9C94u), sm(.25, .8, h.n.y) * .55);
    if (h.nl.z > .5) {
      // Punched holes, lit on their lower lip.
      let q = vec2f(abs(p.x) - .43, p.y - HOLE); let o = vec2f(abs(abs(q.x) - .046 * (1. - m.small)), q.y);
      let r = .037 + .025 * m.small;
      c = mix(c, lin(0xFF8A84u), sat(.5 - (length(o + vec2f(0, .010)) - r) / .006) * .7);
      c = mix(c, lin(0x4A060Eu), sat(.5 - (length(o) - r) / .006));
    }
    return c * mix(vec3f(.50, .28, .32), vec3f(1), h.ao);
  }
  let top = lo < .003; let s = on_sheet;
  var at = p.xy; if (top) { at = vec2f(p.x, HINGE.x - s.s); }
  let face = sm(.6, .9, h.nl.z);
  var c = mix(lin(0x8E96A8u), lin(0xFFFFFFu), sm(-.55, .62, h.key));
  // A paper's own soft fall of light.
  c *= mix(vec3f(.80, .82, .87), vec3f(1), sm(-1.1, .1, at.y));
  let front = select(face, step(.0, s.n), top);
  // Light shines through the lifted sheet and slides over its bend.
  if (top) { c = mix(mix(lin(0xB4BAC8u), lin(0xF6F7FAu), sm(-.35, .75, h.n.y + .45 * h.n.z)), c, sm(-.004, .004, s.n)); }
  let nd = number(at + vec2f(0, .300), !top);
  c = mix(c, mix(lin(0x15171Du), lin(0x434955u), sm(-.75, .15, at.y)), sat(.5 - nd / .006) * front);
  // The shade of the head, and of the sheet above.
  c *= mix(vec3f(1), vec3f(.62, .60, .66), exp(-max(RED - at.y, 0.) / .030) * front);
  if (!top) {
    c = mix(c, c * vec3f(.70, .72, .78), (1. - face) * (.5 + .5 * cos(p.z * TAU / .032)) * (1. - m.small));
    c *= mix(1., .68, lift() * face * sm(-.95, .2, p.y));
  }
  return c * mix(vec3f(.58, .60, .67), vec3f(1), h.ao);
}
