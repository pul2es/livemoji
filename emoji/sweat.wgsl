//! name: Awkward laugh
//! char: 😅
//! kind: free
//! turn: 0.40
//! zoom: 1.10
//! poke: squash=-2.2 hop=1.8 act=8 flip=2

// Nervous laughter: it bobs, and a click is one more burst.
fn laugh() -> f32 { return m.warm * (.42 + .22 * sin(m.time * 1.9)) + 1.2 * abs(m.act); }
fn shake() -> f32 { return laugh() * sin(m.time * 15.); }
fn pose() -> mat3x3f { return rz(.022 * shake()) * rx(-.03 * laugh() + .035 * laugh() * sin(m.time * 15. + 1.3)); }

fn mouth(p: vec2f) -> f32 {
  let j = min(laugh(), 1.3);
  let o = ellipse(p - vec2f(0, -.185), vec2f(.525, .500 + .030 * j));
  return smax(o, p.y - (-.180 + .28 * p.x * p.x), .050);
}
fn feat(p: vec2f) -> f32 {
  let j = min(laugh(), 1.3); let q = vec2f(abs(p.x), p.y);
  if (p.y < -.03) { return min(mouth(p), arc(q, vec2f(.310, .080 + .025 * j), .180, 1.04, 0., .062, .040)) - .010 * m.small; }
  let eye = arc(q, vec2f(.310, .080 + .025 * j), .180, 1.04, 0., .062, .040);
  let brow = arc(q, vec2f(.245, .165 + .05 * j), .330, .39, .24, .033, .012);
  return min(eye, brow + m.small) - .014 * m.small;
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let deep = sm(-.05, -.14, f.y);
  let at = f + par * mix(.014, .050, deep);
  var c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  let inside = sat(.5 - d / px);
  if (inside <= 0.) { return c; }
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7)) * (1. - .24 * m.small);
  if (deep > 0.) {
    // Warm dark throat; the tongue lies in it, round and lit from above.
    var t = mix(hex(0x451005u), hex(0x8A3412u), sm(-.30, -.66, f.y));
    let tongue = ellipse(at - vec2f(0, -.725), vec2f(.330, .225));
    t *= mix(.62, 1., sm(.0, .075, tongue));
    var tc = mix(hex(0xD02F3Eu), hex(0xFF6A70u), sm(-.70, -.52, at.y));
    tc = mix(tc, hex(0xFFA6A0u), bump(tongue + .048, .032) * sm(-.70, -.52, at.y) * .70);
    tc = mix(tc, hex(0xB81F38u), sm(-.030, .004, tongue) * .55 + bump(at.x, .020) * sm(-.51, -.61, at.y) * .28);
    t = mix(t, tc, sat(.5 - tongue / px));
    // One even band of teeth.
    let tf = f + par * .022;
    let te = smax(mouth(tf) + .016, -(tf.y - (-.360 + .28 * tf.x * tf.x)), .022);
    t = mix(t, t * .50, sm(.060, 0., te));
    var w = mix(hex(0xC2C6CCu), hex(0xFAFAF9u), sm(.0, .060, -mouth(tf + up * .018)));
    w = mix(w, hex(0xCDD1D8u), sm(.26, .50, abs(tf.x)) * .75);
    w = mix(hex(0xCED2D8u), w, sat(sm(.0, .030, -te) * .75 + .25 + .5 * m.small));
    t = mix(t, w, sat(.5 - te / px));
    fl = mix(fl, t, deep * sat(.5 - (mouth(f) + .010) / px));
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
// Where the drop is: middle on the screen, size, lean.
fn sweat() -> vec4f {
  let f = m.flip; let on = f < 1.;
  let run = select(0., sm(.10, .50, f), on); let fall = select(0., sq(sat((f - .46) / .22)), on);
  // Home on the brow, down the temple and the cheek, then off into the air.
  let creep = m.warm * (.5 - .5 * cos(m.time * 1.3));
  let p = vec2f(.665 + .19 * run * (1. - run) + .06 * run, .395 - .035 * creep - .78 * run);
  var at = to_world(vec3f(p, sqrt(max(1. - dot(p, p), .02))) * 1.03).xy;
  at.y -= .50 * fall;
  var k = 1. - sm(.56, .68, f);
  if (f >= .70 || !on) { let g = sat((f - .70) / .30); at = to_world(vec3f(.665, .395 - .035 * creep, .636) * 1.03).xy; k = select(1., sm(0., .7, g) + .12 * sin(g * 9.) * (1. - g), on); }
  return vec4f(smin(at.x, .86, .12), at.y, .210 * k * (1. + .10 * m.small), .10 * m.warm * sin(m.time * 3.1) + .30 * m.act);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = squashed(at); var q = q0; var out = vec4f(0);
  let s = sweat(); let k = max(s.z, 1e-3);
  let r = length(q); let a = sat((1. - r) / px + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let b = (vec2f(abs(p.x), p.y) - vec2f(.650, -.16)) / vec2f(.32, .27);
      let c = mix(col, hex(0xFF7A10u), exp(-dot(b, b) * 1.5) * .55);
      col = mix(col, face(c, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, p.z));
    }
    // Its short warm shade on the skin.
    let sh = drop(turn2(q0 - s.xy - vec2f(.006, -.045), s.w) / k) * k;
    col = mix(col, hex(0xCC6A08u), sm(.070, -.05, sh) * .58 * sat(s.z * 9.));
    out = vec4f(col, 1) * a;
  }
  let t = turn2(q0 - s.xy, s.w) / k; let d = drop(t);
  return mix(out, vec4f(water(t, d), 1), sat(.5 - d * k / px) * sat(s.z * 30.));
}
