//! name: Closed book
//! char: 📕
//! kind: march
//! zoom: 1.075
//! turn: 0.35
//! poke: hop=2.2 squash=-1 act=9

const STEP = .85;
const W = .655;      // half width of a board
const H = .800;      // half height
const T = .200;     // from the middle to the middle of a board
const B = .024;     // half thickness of a board
const ROUND = .12;  // how far the spine bulges
fn pose() -> mat3x3f { return rz(-.075 + .02 * m.warm * sin(m.time * 1.3)) * rx(.36) * ry(-.54); }
// How far the cover stands open, in radians.
fn ajar() -> f32 { return .76 * max(m.act, 0.) + .07 * m.warm * (.5 - .5 * cos(m.time * 2.1)); }
// Into the space of a leaf that turns about the front hinge.
fn leaf(p: vec3f, a: f32) -> vec3f {
  let q = turn2(p.xz - vec2f(-W, T), -a); return vec3f(q.x - W, p.y, q.y);
}
// Boards and spine are one profile seen from above, drawn out to the height.
fn case_(p: vec3f) -> f32 {
  let f = leaf(p, ajar()); let g = vec3f(p.xy, p.z + T);
  // The joint: a soft gutter between the spine and the boards.
  let df = abs(f.z) - B + .014 * exp(-sq((f.x + .575) / .026)); let dg = abs(g.z) - B + .014 * exp(-sq((g.x + .575) / .026));
  let left = -W;
  let ef = max(left - f.x, 0.); let eg = max(left - g.x, 0.);
  let bf = select(length(vec2f(ef, max(df + B, 0.))) - B, df, ef <= 0.);
  let bg = select(length(vec2f(eg, max(dg + B, 0.))) - B, dg, eg <= 0.);
  // Half an ellipse, that runs into the boards without a kink.
  let c = vec2f(p.x + W, abs(p.z));
  let d = min(min(bf, bg), select(length(c - vec2f(0, T)), abs(ellipse(c, vec2f(ROUND, T))), c.x < 0.) - B);
  var o = f; if (bg < bf) { o = g; }
  let w = vec2f(d, box2(vec2f(o.x + 2., o.y), vec2f(W + 2., H), .022)) + .010;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .010;
}
fn pages(p: vec3f) -> f32 {
  let t = T - B + .004; let c = vec2f(p.x + W, abs(p.z));
  let block = select(c.y - t, ellipse(c, vec2f(ROUND - B, t)), c.x < 0.);
  let fore = p.x + .025 * (1. - sq(p.z / T)) - W + .045;
  let w = vec2f(smax(block, fore, .02), abs(p.y) - H + .038);
  let d = length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.);
  // One loose leaf follows the cover.
  let a = ajar() * .45;
  if (a < .02) { return d; }
  let q = leaf(p, a);
  return min(d, box3(q - vec3f(-.03, 0, -B - .004), vec3f(W - .035, H - .045, .006), .005));
}
fn map(p: vec3f) -> f32 { return min(case_(p), pages(p)); }

// The label on the cover, let into the cloth.
fn label(q: vec2f) -> f32 { return box2(q - vec2f(.110, .375), vec2f(.275, .138) + .05 * m.small, .012); }
fn shade(h: Hit) -> vec3f {
  let p = h.p;
  if (case_(p) <= pages(p)) {
    let q = leaf(p, ajar());
    let front = q.z > 0. && h.nl.z > -.2 && q.x > -W;
    let x = select(p.x, q.x, front);
    // The spine is leather, drawn a hand's breadth over the boards; the rest is cloth.
    let cloth = sat(.5 + (x + .435) / .005);
    let fine = sm(180., 420., m.res);
    // Threads over and under each other.
    let g = select(p.xy, q.xy, front) * TAU / .034; let over = sin(g.x) * sin(g.y);
    let weave = vec3f(cos(g.x) * sin(g.y), sin(g.x) * cos(g.y), 0.) * fine * cloth * sm(.0, .02, select(1., label(q.xy), front));
    var t = 1.; var press = vec2f(0);
    if (front) {
      t = label(q.xy); let e = vec2f(.004, 0);
      press = vec2f(label(q.xy + e.xy) - label(q.xy - e.xy), label(q.xy + e.yx) - label(q.xy - e.yx)) / .008 * exp(-sq((t - .008) / .009));
    }
    let n = normalize(h.n + to_world(vec3f(p.x * .42, p.y * .42, 0) * step(.5, abs(h.nl.z)) + weave * .075 - vec3f(press, 0) * .5));
    let r = reflect(vec3f(0, 0, -1), n); let w = dot(n, normalize(KEY));
    var c = mix(lin(0x6E0710u), lin(0xC81824u), sm(-.30, .50, w));
    c = mix(c, lin(0xF0474Au), sm(.40, .98, w));
    c *= 1. + .08 * over * fine;
    var k = mix(lin(0x1A151Bu), lin(0x453D49u), sm(-.1, .8, w));
    k += vec3f(.62, .60, .66) * lamp(r, normalize(vec3f(-.80, .42, .42)), vec2f(.10, .60), .60) * .34;
    c = mix(k + lin(0x453F4Au) * .8 * m.small, c, cloth);
    // Paper with a word and a finer line on it.
    let l = q.xy - vec2f(.110, .375);
    var note = mix(lin(0xC9BFAAu), lin(0xFFF9EAu), sm(-.1, .7, w));
    let word = min(box2(l - vec2f(0, .026), vec2f(.145, .021 + .025 * m.small), .004), box2(l + vec2f(0, .044), vec2f(.080, .008), .002) + m.small);
    let line = abs(box2(l, vec2f(.245, .108), .004)) - .0045 + m.small;
    note = mix(note, lin(0x4B2A2Au), sat(.5 - word / .005) * .88);
    note = mix(note, lin(0x9A2A2Eu), sat(.5 - line / .005) * .75);
    c = mix(c, note, sat(.5 - t / .006));
    // The cloth is glued over the leather's edge and stands up a little.
    c *= 1. - .35 * exp(-sq((x + .447) / .010));
    c += vec3f(.75, .22, .20) * pow(sat(h.n.y), 2.) * sm(.9, .3, abs(h.nl.z)) * .30 * cloth;
    return c * mix(.32, 1., h.ao);
  }
  var c = mix(lin(0xC6C2BCu), lin(0xFFFEFBu), sm(-.30, .50, h.key));
  if (abs(h.nl.z) < .6) {
    // Sheet by sheet, some of them standing out.
    let k = .5 + .5 * cos(p.z * TAU / .026); let u = noise(vec2f(p.z * 95., 3.));
    c *= mix(vec3f(1), vec3f(.70, .67, .63), (sm(.40, 1., k) * .55 + u * .35) * (1. - m.small));
  }
  return c * mix(vec3f(.52, .46, .42), vec3f(1), h.ao);
}
