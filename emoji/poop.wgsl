//! name: Poop
//! char: 💩
//! kind: free
//! turn: 0.40
//! zoom: 1.07
//! poke: squash=-2.6 hop=1.6 act=7 flip=1.6

// A solid with a marcher of its own that compiles faster than `march`.
fn wink() -> f32 { return sm(.20, .28, m.flip) * sm(.74, .62, m.flip); }
fn whip() -> f32 { return sm(.03, .62, m.flip); }
fn pose() -> mat3x3f { return rx(-.68 * m.look.y) * rz(.03 * m.warm * sin(m.time * 1.6)); }

// Jelly: the higher, the further it swings.
var<private> SWAY: vec2f;
var<private> TIP: vec2f;    // which way the tip hooks, x and z
fn settle() {
  let w = m.warm * vec2f(sin(m.time * 5.2), .6 * cos(m.time * 4.1)); 
  SWAY = .050 * w + vec2f(.16 * m.act, .0);
  let a = TAU * whip(); let far = 1. + .9 * sq(sin(.5 * a));
  TIP = vec2f(cos(a), sin(a)) * far;
}
fn loosen(p: vec3f) -> vec3f {
  let h = p.y + 1.; let k = h * h * .30;
  let ripple = m.warm * .018 * sin(p.y * 7. - m.time * 7.);
  return vec3f(p.x - SWAY.x * k - ripple, p.y, p.z - SWAY.y * k);
}

// ---- One rope of cream wound up in ever smaller turns; t counts the turns from the back.
// Four turns lie over each other at any angle, so they are measured at once.
fn coils(p: vec3f) -> f32 {
  let t = min(fract(atan2(p.x, p.z) / TAU + .5) + vec4f(0., 1., 2., 3.), vec4f(3.10));
  let v = t - .62; var w = .5 * (v + sqrt(v * v + .05)); w.x = .10;
  let out = .965 - .232 * w; let wide = .345 - .050 * w; let tall = .285 - .034 * w; let k = wide / tall;
  let x = length(p.xz) - max(out - wide, vec4f(0)); var y = (p.y + .735 - .430 * w) * k;
  // The lowest turn is a plain ring that stands broad on the ground.
  y.x *= mix(.74, 1., sm(-.20, .10, y.x));
  let d = (sqrt(x * x + y * y) - wide) / k;
  return smin(smin(d.x, d.y, .022), smin(d.z, d.w, .022), .022);
}
// The rope runs out into a hooked point.
fn peak(p: vec3f) -> f32 {
  let s = (p.y - .30) / .66; let k = sat(s);
  let off = .105 * sin(k * 3.5) - .19 * k * k * k * k;
  let o = p.xz - TIP * off; let w = .285 * (1. - k) * (1. + .75 * k) + .007;
  return (length(vec3f(o, (s - k) * .66)) - w) * .78;
}
fn body(p: vec3f) -> f32 { return smax(min(smin(coils(p), peak(p), .12), max(ellipsoid(p - vec3f(0, -.78, 0), vec3f(.72, .30, .72)), -.930 - p.y)), -.975 - p.y + .07 * dot(p.xz, p.xz), .18); }

// ---- Two eyes that lean back with the slope.
const EYE = vec3f(.280, -.040, .690);
const EYE_R = vec3f(.190, .240, .220);
fn in_eye(p: vec3f) -> vec3f { let q = vec3f(abs(p.x), p.yz) - EYE; return vec3f(q.x, turn2(q.yz, .36)); }
// The winking one sinks in once its lids have met.
fn eyes(p: vec3f) -> f32 { return ellipsoid(in_eye(p) + vec3f(0, 0, .80 * sm(.45, 1., wink()) * step(0., p.x)), EYE_R * (1. + .20 * m.small)); }
fn map(p0: vec3f) -> f32 { let p = loosen(p0); return smin(body(p), eyes(p), .003); }

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
// The shut eye: one dark bow.
fn arch(x: f32) -> f32 { return .045 - 3.0 * x * x; }
fn lashes(e: vec2f, px: f32) -> f32 {
  let d = max((abs(e.y - arch(e.x)) / sqrt(1. + 36. * e.x * e.x)) - .034 + .5 * e.x * e.x, abs(e.x) - .185);
  return sat(.5 - d / px) * sm(.42, .55, wink());
}
struct Hit { p: vec3f, n: vec3f, ao: f32, edge: f32 }
fn shade(h: Hit, px: f32) -> vec3f {
  let p = loosen(h.p); let n = h.n;
  let key = dot(n, normalize(vec3f(-.34, .80, .49))) + .10 * h.p.y;
  // Chocolate cream, wet and smooth.
  var c = mix(lin(0x2C1008u), lin(0x65300Fu), sm(-.70, .12, key));
  c = mix(c, lin(0x8E5026u), sm(-.05, .55, key)); c = mix(c, lin(0xB5753Fu), sm(.40, .98, key));
  let r = reflect(vec3f(0, 0, -1), n);
  c = mix(c, lin(0xE9B98Cu), lamp(r, normalize(vec3f(-.30, .88, .36)), vec2f(.75, .10), .42) * .66);
  c = mix(c, lin(0x401A0Au), pow(h.edge, 3.) * mix(.80, .25, sm(-.4, .7, n.y)));
  c *= mix(vec3f(.42, .30, .26), vec3f(1), h.ao);
  let q = in_eye(p); let near = eyes(p);
  if (near < .004) {
    let sx = select(1., -1., p.x < 0.); let e = q.xy; let k = length(e / EYE_R.xy);
    var w = mix(lin(0xF2F3F6u), vec3f(1), sm(.8, .1, k)); w = mix(w, lin(0xB9BFCEu), sm(.55, 1., k) * (.85 - .6 * m.small));
    let g = vec2f(e.x * sx, e.y) - vec2f(sin(m.look.x), -sin(m.look.y)) * vec2f(.11, .13) - vec2f(-.022 * sx, -.045);
    let i = ellipse(g, vec2f(.098, .136) + .014 * m.small);
    var ic = mix(lin(0x120807u), lin(0x4A2614u), sm(-.02, -.13, g.y) * sm(-.0, -.03, i));
    ic = mix(ic, vec3f(1), sat(.5 - ellipse(g - vec2f(-.032, .056), vec2f(.027, .035)) / px) * (1. - .5 * m.small));
    w = mix(w, ic, sat(.5 - i / px));
    w *= mix(vec3f(1), vec3f(.55, .55, .66), sm(.45, 1., e.y / .24) * (.7 - .6 * m.small));
    // The wink: a lid of the same cream comes down to one dark arc.
    let shut = select(0., wink(), sx > 0.);
    if (shut > 0.) {
      let line = arch(e.x); let up = e.y - mix(.27, line, sm(0., .5, shut)); let low = e.y - mix(-.27, line, sm(0., .5, shut));
      w = mix(w, c, max(sat(.5 + up / px), sat(.5 - low / px)));
      w = mix(w, lin(0x1E0B05u), lashes(e, px));
    }
    return w * mix(vec3f(.60, .50, .48), vec3f(1), h.ao);
  }
  c *= mix(vec3f(.40, .32, .28), vec3f(1), sm(-.01, .075, near + wink() * step(0., p.x)));
  if (p.x > 0. && p.z > 0.) { c = mix(c, lin(0x1E0B05u), lashes(p.xy - EYE.xy - vec2f(0, -.02), px)); }
  // The smile.
  if (p.z > .3 && p.y < -.35) {
    let j = .3 * m.warm + max(m.act, 0.) * .6; let w = .375 + .02 * j; let hi = -.500; let deep = .275 + .05 * j; let sag = .045;
    let rl = (w * w + deep * deep) / (2. * deep); let ru = (w * w + sag * sag) / (2. * sag);
    let d = smax(length(p.xy - vec2f(0, hi - deep + rl)) - rl, ru - length(p.xy - vec2f(0, hi - sag + ru)), .015);
    c = mix(c, lin(0x2A0E06u), sm(.045, .0, d) * .45);
    var t = mix(lin(0xB9BAC4u), lin(0xFBFBFAu), sm(.0, .070, ru * -1. + length(p.xy - vec2f(0, hi - sag + ru))));
    t = mix(t, lin(0xC4C8D4u), sm(.10, .36, abs(p.x)) * .4);
    c = mix(c, lin(0x2A0E06u), sat(.5 - (d - .012) / px));
    c = mix(c, t, sat(.5 - (d + .010) / px));
  }
  return c;
}

fn render(at: vec2f, px: f32) -> vec4f {
  settle();
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  var t = max(spot.start, .7); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  if (beam) { t = .7; }
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let steps = 100 + none; let fine = clamp(px * .2, .0004, .002);
  for (var i = 0; i < steps; i++) {
    if (t > 3.2) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * .88;
    if (beam) {
      if (h - r < .002 || i > 50) { beam = false; spot.start = t; } else { t += h - r; }
      continue;
    }
    near = h; if (h < fine) { t += min(h, 0.); break; }
    t += max(h, .002 + .0003 * f32(i));
  }
  if (near > .03) { return vec4f(0); }
  let p = o + d * t;
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let known = abs(t - air.y) < .012; let looks = select(9, 5, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .0120 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0010, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 2.6 * ao), t); }
  let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, w, air.x, 1. - sat(w.z)), px), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
