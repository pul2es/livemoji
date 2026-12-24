//! name: Smiling with a tear
//! char: 🥲
//! kind: free
//! turn: 0.42
//! zoom: 1.06
//! poke: squash=-1.4 hop=.6 act=6 flip=2.4

// Moved: how much it smiles and glistens.
fn moved() -> f32 {
  let glad = select(0., sm(.02, .16, m.flip) * sm(.95, .55, m.flip), m.flip < 1.);
  return .5 * clamp(m.act, -.3, .6) + .75 * glad + .25 * m.warm * (1. - glad);
}
fn beat(k: f32, a: f32) -> f32 { return m.warm * sin(m.time * k + a); }
fn pose() -> mat3x3f { return rz(.020 * beat(1.1, 0.) + .05 * m.act) * rx(-.02 * m.warm - .06 * m.act); }

const EYE = vec2f(.305, .125);
fn eyes(q: vec2f) -> f32 {
  let j = moved();
  // A soft oval; the cheek pushes its lower lid up when the smile widens.
  return smax(ellipse(q - EYE, vec2f(.108, .150)), -(q.y - (EYE.y - .175 + .080 * j - 1.6 * j * sq(q.x - EYE.x))), .05);
}
fn feat(p: vec2f) -> f32 {
  let j = moved(); let q = vec2f(abs(p.x), p.y);
  if (p.y < -.12) {
    // A small smile, its ends thin and lifted.
    return arc(vec2f(p.x - .015, -p.y), vec2f(0, .175 - .02 * j), .285 + .015 * j, .92 + .16 * j, 0., .050 + .012 * j, .013 + .012 * m.small) - .012 * m.small;
  }
  let brow = arc(q, vec2f(.235, .150 + .04 * j), .345, .355, .37, .032, .012);
  return min(eyes(q), brow + m.small) - .012 * m.small;
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let eye = sm(.33, .30, f.y) * sm(-.10, -.07, f.y);
  let at = f + par * mix(.014, .045, eye);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  let inside = sat(.5 - d / px);
  if (inside <= 0.) { return c; }
  let fd = feat(at);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + fd / px * .7)) * (1. - .24 * m.small);
  if (eye > 0.) {
    let j = max(moved(), 0.); let i = f + par * .012;
    let q = vec2f(select(i.x - EYE.x, i.x + EYE.x, i.x < 0.), i.y - EYE.y);
    // Wet eyes: deep above, warm below, water along the lower lid and one light.
    var e = mix(hex(0x7E3E08u), hex(0x3E1903u), sm(-.10, .07, q.y));
    let brim = q.y - (-.100 + 1.6 * q.x * q.x + .004 * beat(5., q.x * 40.) + .050 * j);
    let lid = sm(-.006, -.020, d) * (1. - m.small);
    e = mix(e, mix(hex(0x3DB0EEu), hex(0x9BE4FFu), sm(-.045, .0, brim)), sm(.004, -.006, brim) * lid * .90);
    e = mix(e, hex(0xF0FDFFu), bump(brim + .006, .0065) * lid * .95);
    e = mix(e, hex(0xFFF6E6u), sm(1.10, .86, length((q - vec2f(-.033, .058)) / vec2f(.033, .040) / (1. + .22 * j + .05 * beat(6.3, 0.)))) * (.95 - .8 * m.small));
    fl = mix(fl, e, eye * sat(.5 - (d + .004) / px));
  }
  return mix(c, fl, inside);
}

// ---- The drop, in its own measure: a belly of radius 1 around the origin, the tip above.
// Two circles and their common tangents, the flanks drawn in a little.
const TIP = 2.06;
fn drop(q: vec2f) -> f32 {
  let p = vec2f(abs(q.x), q.y); let r2 = .10; let b = (1. - r2) / TIP; let a = sqrt(1. - b * b);
  let k = dot(p, vec2f(-b, a));
  if (k < 0.) { return length(p) - 1.; }
  if (k > a * TIP) { return length(p - vec2f(0, TIP)) - r2; }
  let x = k / (a * TIP); let y = x * (1. - x);
  return dot(p, vec2f(a, b)) - 1. + .60 * y * y;
}
fn water(t: vec2f, d: f32) -> vec3f {
  let e = -d;
  // Light in the thin tip, deep in the belly, and light again where it leaves at the foot.
  var c = mix(hex(0x0F92E6u), hex(0x1FAAFBu), sm(-1., -.05, t.y));
  c = mix(c, hex(0x5CD6FFu), sm(-.15, .60, t.y)); c = mix(c, hex(0xA6F1FFu), sm(.40, 1.15, t.y)); c = mix(c, hex(0xDCFEFFu), sm(.95, 1.95, t.y));
  c = mix(c, hex(0x66E0FFu), bump(e - .25, .17) * sm(-.10, -.95, t.y) * .95);
  c = mix(c, hex(0x0A7FDAu), sm(.21, .0, e) * mix(.92, .60, sm(.4, 1.6, t.y)));
  // The window: a pane that follows the flank on the upper left and melts downwards.
  let side = sm(.05, -.30, t.x + .28 * sat(t.y)) ;
  let pane = sm(.12, .17, e) * sm(.54, .36, e) * side * sm(-.52, .30, t.y) * sm(1.75, .95, t.y);
  return mix(c, hex(0xF2FEFFu), pane * .92);
}
// Where the tear is: middle on the screen, size, lean.
fn tear() -> vec4f {
  let f = m.flip; let on = f < 1.; let fresh = f >= .52 || !on;
  // It rolls down the cheek and falls; the next one wells up at the lid and runs to its place.
  let run = select(0., sq(sat(f / .36)), !fresh); let fall = select(0., sq(sat((f - .34) / .16)), !fresh);
  let g = select(1., sat((f - .52) / .48), on);
  let slide = sm(.35, .95, g);
  let k = select(1. - sm(.40, .51, f), sm(.0, .55, g) * mix(.55, 1., slide), fresh);
  // While it swells its tip hangs at the lid.
  let grown = select(1., k, fresh);
  var p = vec2f(mix(-.355, -.435, grown), -.042 - .458 * grown - .012 * beat(1.7, 0.)) + vec2f(-.20, -.21) * run;
  p.x += .10 * run * (1. - run);
  var at = to_world(vec3f(p, sqrt(max(1. - dot(p, p), .02))) * 1.02).xy;
  at.y -= .22 * fall;
  return vec4f(at, .212 * k * (1. + .012 * beat(9., 0.) + .08 * m.small), .13 * (1. - run) + .035 * beat(7.3, 0.) + .22 * m.act);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = squashed(at); var q = q0; var out = vec4f(0);
  let s = tear(); let k = max(s.z, 1e-3);
  let r = length(q); let a = sat((1. - r) / px + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let b = (vec2f(abs(p.x), p.y) - vec2f(.630, -.15)) / vec2f(.32, .27);
      let c = mix(col, hex(0xFF7A10u), exp(-dot(b, b) * 1.5) * .55);
      col = mix(col, face(c, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, p.z));
    }
    // Its short warm shade on the skin.
    let sh = drop(turn2(q0 - s.xy - vec2f(.000, -.045), s.w) / k) * k;
    col = mix(col, hex(0xCC6A08u), sm(.070, -.05, sh) * .58 * sat(s.z * 9.));
    out = vec4f(col, 1) * a;
  }
  let t = turn2(q0 - s.xy, s.w) / k; let d = drop(t);
  return mix(out, vec4f(water(t, d), 1), sat(.5 - d * k / px) * sat(s.z * 30.));
}
