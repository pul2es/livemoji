//! name: Folder
//! char: 📁
//! kind: march
//! zoom: 1.08
//! turn: 0.36
//! poke: squash=-1.2 hop=1.4 act=9

const STEP = .85;
const LOW = -.76;                  // the fold at the foot
const BACK = -.125; const FRONT = .035;   // z of the back, and of the crease the flap turns about
const CARD = .020;                 // half the thickness of the card
const WIDE = .935;
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 2.)) * rx(.20) * ry(-.34 + (.24 - .8 * m.look.x) * max(m.act, 0.)); }
fn slab(d: f32, z: f32, half: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - half) + e;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
// One card: the back with its tab, and the foot that is folded round to the flap.
fn back(p: vec3f) -> f32 {
  let body = box2(p.xy - vec2f(0, -.09), vec2f(WIDE, .69), select(.040, .060, p.y > 0.));
  let wide = .355 - .20 * (clamp(p.y, .55, .81) - .68);
  let tab = box2(p.xy - vec2f(wide - WIDE, .54), vec2f(wide, .245), .055) * .96;
  let foot = slab(abs(p.x) - WIDE + .022, 0., 1., .009);
  let bend = seg(p.yz, vec2f(LOW, BACK), vec2f(LOW, FRONT)) - CARD;
  return min(slab(select(min(body, tab), smin(body, tab, .045), p.x > -.5), p.z - BACK, CARD, .009), smax(bend, foot, .012));
}
fn open_by() -> f32 { return max(.17 + .74 * m.act + .07 * m.warm * (.5 - .5 * cos(m.time * 3.)), .06); }
fn on_flap(p: vec3f) -> vec3f { let q = turn2(p.yz - vec2f(LOW, FRONT), -open_by()); return vec3f(p.x, q.x, q.y); }
// The flap bows a little, as card does.
fn flap(q: vec3f) -> f32 {
  let bow = .035 * sat(1. - sq((q.y - .52) / .53));
  return slab(box2(q.xy - vec2f(0, .515), vec2f(WIDE, .530), select(.045, .080, q.y > .5)), q.z - bow, CARD, .009);
}
fn rise() -> f32 { return .28 * max(m.act, 0.); }
fn leaf(p: vec2f) -> f32 { return box2(p - vec2f(.02, -.09), vec2f(.850, .635), .022); }
// Two sheets, the hinder one a little askew.
fn paper(p: vec3f) -> vec2f {
  let y = p.y - rise();
  let a = slab(leaf(vec2f(p.x, y)), p.z + .010 - .03 * y, .010, .004);
  let b = slab(leaf(turn2(vec2f(p.x + .015, y * 1. - .045 + rise() * .4), -.022)), p.z + .062 - .02 * y, .010, .004);
  return vec2f(a, b);
}
fn map(p: vec3f) -> f32 { let s = paper(p); return min(min(back(p), min(s.x, s.y)), flap(on_flap(p))); }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = on_flap(p); let s = paper(p);
  if (min(s.x, s.y) < .002) {
    var c = mix(lin(0x9A9FAAu), lin(0xFFFEFCu), sm(-.6, .45, h.key));
    // The flap's shade creeps up the sheet.
    c *= mix(vec3f(.68, .55, .40), vec3f(1), sm(1.04, 1.30, q.y - q.z));
    if (s.y < s.x) { c *= vec3f(.88, .90, .94); }
    else if (h.nl.z > .5) {
      // Lines of writing that show when it slides up.
      let y = p.y - rise(); let row = abs(fract(y / .105 + .25) - .5) * .105;
      c = mix(c, lin(0xA3ADBFu), sat(.5 - max(row - .011, abs(p.x + .05) - .70) / .005) * step(y, mix(.14, .36, sat(m.act * 4.))) * (1. - m.small));
    }
    return c * mix(vec3f(.60, .52, .44), vec3f(1), h.ao);
  }
  let front = flap(q) < .002; let face = step(.7, abs(h.nl.z));
  let at = select(p.xy, vec2f(q.x, q.y - .52), front);
  let n = normalize(h.n + to_world(vec3f(at.x * .16, at.y * .18, 0)) * face);
  // Two scored lines above the fold, where the card gives when the folder fills.
  let score = q.y - vec2f(.105, .165); let line = select(0., 1. - m.small, front) * face;
  let dip = exp(-score * score / .000042); let lip = exp(-(score + .013) * (score + .013) / .000042);
  let w = dot(n, normalize(KEY));
  var c = mix(lin(0xC47808u), lin(0xF8B62Eu), sm(-.45, .36, w));
  c = mix(c, lin(0xFFD45Eu), sm(.28, .80, w));
  c = mix(c, lin(0xFFE79Au), sm(.70, 1., w) * .6);
  c *= 1. - .30 * line * (dip.x + dip.y); c = mix(c, lin(0xFFE7A6u), .38 * line * (lip.x + lip.y));
  if (front) {
    // Satin card: a broad light falls in from the upper left, amber gathers below.
    c = mix(c, lin(0xFFEBA0u), exp(-dot((at - vec2f(-.62, .40)) * vec2f(.95, 1.5), (at - vec2f(-.62, .40)) * vec2f(.95, 1.5)) / .30) * .60 * face);
    c = mix(c, lin(0xD27608u), sm(.10, 1.40, at.x * .75 - at.y * 1.05 + .15) * .72 * face);
  }
  // The cut edge that faces up is one thin line of light.
  c = mix(c, lin(0xFFEDB4u), sm(.35, .75, h.nl.y) * .8);
  if (!front && h.nl.z > .5) {
    // The inside lies in the shade of the flap.
    c *= mix(vec3f(.50, .36, .20), vec3f(1., .92, .74), sm(.20, .74, p.y));
  }
  return c * mix(vec3f(.46, .30, .18), vec3f(1), h.ao);
}
