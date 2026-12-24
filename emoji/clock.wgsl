//! name: Alarm clock
//! char: ⏰
//! kind: march
//! zoom: 1.05
//! turn: 0.34
//! idle: 1
//! poke: hop=1.2 squash=-.8 flip=1.3

const STEP = .85;
const MID = vec2f(0, -.125);     // middle of the dial
const BIG = .775;                // radius of the case
const DIAL = .620;
// How loud it rings.
fn ring() -> f32 { let f = m.flip; return sm(0., .06, f) * sm(1., .62, f); }
fn pose() -> mat3x3f {
  let s = ring() * sin(m.flip * 78.);
  return rz(.105 * s + .015 * m.warm * sin(m.time * 5.)) * rx(.12) * ry(-.30 + .04 * ring() * sin(m.flip * 61.));
}
fn round_(q: vec2f, e: f32) -> f32 { let w = q + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn body(p: vec3f, r: f32) -> f32 { return round_(vec2f(r - BIG, abs(p.z) - .235), .175); }
// The rim stands proud of the dial.
fn hollow(p: vec3f, r: f32) -> f32 { return max(r - DIAL, .150 - p.z); }
fn case_(p: vec3f, r: f32) -> f32 { return smax(body(p, r), -hollow(p, r), .035); }
const LEAN = .62;               // how far the bells lean outwards
fn in_bell(p: vec3f) -> vec3f {
  let q = turn2(vec2f(abs(p.x), p.y) - MID, LEAN);
  return vec3f(q.x, q.y - .800, p.z);
}
fn bell(b: vec3f) -> f32 {
  // A shallow dome, cut flat below, with a round lip.
  let q = vec2f(length(b.xz), b.y);
  return smax((length(q / vec2f(.355, .275)) - 1.) * .275, .012 - q.y, .05);
}
fn knob(b: vec3f) -> f32 { return min(length(b - vec3f(0, .290, 0)) - .056, capsule(b, vec3f(0, -.10, 0), vec3f(0, .02, 0), .055)); }
fn on_hammer(p: vec3f) -> vec3f {
  let a = .40 * ring() * sin(m.flip * 100.);
  return vec3f(turn2(vec2f(p.x, p.y - .60), a), p.z);
}
fn hammer(p: vec3f) -> f32 {
  let q = on_hammer(p);
  return smin(capsule(q, vec3f(0, 0, 0), vec3f(0, .235, 0), .034), ellipsoid(q - vec3f(0, .262, 0), vec3f(.140, .088, .092)), .03);
}
fn feet(p: vec3f) -> f32 {
  let q = turn2(vec2f(abs(p.x), p.y) - MID, -.62);
  // Short and plump, all round below.
  return length(vec3f(q.x, q.y - clamp(q.y, -.880, -.68), p.z)) - .084;
}
fn map(p: vec3f) -> f32 {
  let r = length(p.xy - MID); let b = in_bell(p);
  return min(min(case_(p, r), min(bell(b), knob(b))), min(hammer(p), feet(p)));
}
fn hand(p: vec2f, a: f32, l: f32, w: f32) -> f32 {
  let d = vec2f(sin(a), cos(a)); return seg(p, vec2f(0), d * l) - w;
}
// `up` is where the light comes from, across the part.
fn metal(h: Hit, up: vec2f) -> vec3f {
  let u = dot(h.n.xy, up); let c = mix(steel(u * .95 - .12), lin(0xB4BAC2u), .34);
  return c * mix(vec3f(.36, .30, .32), vec3f(1), h.ao) * (1. - .25 * pow(h.edge, 4.));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let f = p.xy - MID; let r = length(f); let b = in_bell(p);
  let cd = case_(p, r); let bd = bell(b); let kd = knob(b); let hd = hammer(p); let fd = feet(p);
  let d = min(min(cd, bd), min(kd, min(hd, fd)));
  if (d == kd || d == hd || d == fd) { return metal(h, select(vec2f(-.55, .75), vec2f(-.82, .42), d == fd)); }
  if (d == cd && r < DIAL + .02 && p.z < .165 && h.nl.z > .6) {
    // The dial, a little darker under the upper rim.
    var c = mix(lin(0xCFD5DDu), lin(0xF6F6F4u), sm(.62, -.40, f.y - f.x * .3));
    c = mix(c, lin(0x7E838Fu), sm(.10, -.02, DIAL - length(f + vec2f(-.02, .035))) * .85);
    // Glass: a soft bow of light along the upper left.
    let v = dot(f, normalize(vec2f(-.62, .78)));
    let bow = smax(r - .592, .70 - length(f - vec2f(.22, -.27)), .03);
    let glare = sm(.012, -.012, bow) * sm(.10, .55, v);
    c = mix(c, vec3f(1), glare * .45);
    let ink = lin(0x20232Bu); let px = .005;
    // Twelve ticks, the quarters bolder.
    let a = atan2(f.x, f.y); let step_ = TAU / 12.; let n = round(a / step_);
    let quarter = abs(n) % 3. < .5; let t = turn2(f, n * step_);
    let tick = select(box2(t - vec2f(0, .520), vec2f(.013, .032), .012), box2(t - vec2f(0, .495), vec2f(.024 + .016 * m.small, .055), .018), quarter);
    c = mix(c, ink, sat(.5 - tick / px) * select(1. - m.small, 1., quarter));
    // Ten past ten; the short hand goes a twelfth as fast.
    let long = TAU / 6. + m.phase * .9; let short = -TAU * (10. / 60. - 1. / 72.) + m.phase * .9 / 12.;
    let hands = min(hand(f, long, .405, .028 + .034 * m.small), hand(f, short, .270, .038 + .030 * m.small));
    let g = f + vec2f(-.018, .030);
    let under = min(hand(g, long, .405, .028), hand(g, short, .270, .038));
    c *= mix(vec3f(1), vec3f(.66, .70, .82), sm(.030, -.015, under));
    c = mix(c, ink, sat(.5 - hands / px));
    c = mix(c, mix(lin(0xFF5A4Eu), lin(0xC0141Cu), sm(.0, .085, length(f - vec2f(-.022, .030)))), sat(.5 - (r - .062) / px));
    return mix(c, vec3f(1), glare * .05);
  }
  // Red lacquer: deep below, one soft window above in its own tint.
  let on_case = f32(d == cd);
  let n = normalize(h.n + to_world(vec3f(f, 0)) * .15 * on_case);
  let rr = reflect(vec3f(0, 0, -1), n); let w = dot(n, normalize(KEY));
  var c = mix(lin(0x6E060Eu), lin(0xDC2026u), sm(-.75, .45, w)); c = mix(c, lin(0xFF5046u), sm(.30, .95, w) * .9);
  c = mix(c, lin(0x5A040Cu), pow(h.edge, 3.) * mix(.60, .10, sm(-.4, .6, h.n.y)));
  c = mix(c, lin(0xFFB3ACu), lamp(rr, normalize(vec3f(-.45, .68, .58)), mix(vec2f(.62, .17), vec2f(.46, .11), on_case), mix(.17, .24, on_case)) * mix(1., .85, on_case));
  // The ring is turned: a groove parts the bezel from the case.
  let g = r - .690; let front = on_case * sm(.2, .6, h.nl.z) * (1. - m.small); let lit = dot(f / r, vec2f(-.5, .8));
  c = mix(c, c * .42, bump(g, .009) * front);
  c = mix(c, lin(0xFF9A90u), bump(g + sign(lit) * .018, .008) * front * abs(lit) * .40);
  return c * mix(vec3f(.60, .20, .22), vec3f(1), h.ao);
}
