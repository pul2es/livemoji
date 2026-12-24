//! name: Nauseated
//! char: 🤢
//! kind: free
//! turn: 0.40
//! zoom: 1.06
//! poke: squash=-.5 act=5 flip=2.2

// ---- The click, told in the time of `flip`: the cheeks fill, it holds on, it swallows.
fn puff() -> f32 { return sm(.02, .20, m.flip) * sm(.60, .50, m.flip) * (1. + .10 * sin(m.flip * 95.)); }
fn gulp() -> f32 { return sm(.48, .58, m.flip) * sm(.88, .66, m.flip); }
fn reel() -> f32 { return m.warm * sin(m.time * 1.9); }
fn pose() -> mat3x3f {
  return rz(.065 * reel() + .02 * m.act + .025 * puff() * sin(m.flip * 95.)) * ry(.05 * m.warm * sin(m.time * 1.3)) * rx(.13 * gulp() - .06 * puff());
}

// The family's skin gone green: olive light above, a cold deep foot.
fn green_skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let low = sm(.45, -.75, y);
  var c = mix(hex(0x6F9A06u), hex(0x86AC0Au), sm(-1., -.45, y));
  c = mix(c, hex(0x9ABB14u), sm(-.60, .10, y)); c = mix(c, hex(0xB4CC34u), sm(.0, .5, y));
  c = mix(c, hex(0x7EA60Cu), sm(.42, .96, r) * .62);
  c = mix(c, hex(0x578A08u), sm(.66, .94, r) * low * .80);
  c = mix(c, hex(0x2F6A0Au), sm(.84, 1.01, r) * mix(.25, .80, low));
  c = mix(c, hex(0x5E9208u), sm(.86, .94, r) * sm(-.35, .30, y) * .8);
  let k = sm(.016, -.016, r - .914) * sm(.0, .95, y) * mix(1., .75, sm(.4, .95, abs(q.x)));
  return mix(c, hex(0xF4F9DEu), k * .94);
}

const EYE = vec2f(.325, .175);
fn eye(q: vec2f) -> f32 {
  let j = puff(); let g = gulp();
  let o = ellipse(q - EYE, vec2f(.116, .163) * (1. + vec2f(.10, .16) * j) + .010 * m.small);
  // Heavy lids that sink to the outside.
  let lid = q.y - (EYE.y + .126 - .13 * (q.x - EYE.x) + .12 * j - .160 * g + .010 * reel());
  return smax(o, lid * .99, .075);
}
fn rippled(x: f32) -> f32 {
  return .025 * cos(x * 16.5) * (1. - .5 * puff()) + .016 * m.warm * sin(x * 16.5 - m.time * 6.5) + .012 * puff() * sin(x * 24. + m.flip * 90.);
}
fn mouth(p: vec2f) -> f32 {
  let j = puff(); let g = gulp(); let wide = .370 - .030 * j + .02 * g;
  // The lips, pressed into a wave.
  let x = clamp(p.x, .035 - wide, wide - .035); let t = x / wide; let e = .01;
  let arch = .050 + .02 * g;
  let y = -.395 + .02 * j + arch * (1. - t * t) + rippled(x); let slope = (rippled(x + e) - rippled(x - e)) / (2. * e) - 2. * arch * t / wide;
  let line = length(vec2f(p.x - x, (p.y - y) / sqrt(1. + slope * slope))) - mix(.034, .022, t * t) - .014 * m.small;
  // Folds of the cheeks at both ends.
  let q = vec2f(abs(p.x) - wide - .205, p.y + .375 - .02 * j);
  let fold = arc(vec2f(q.y, -q.x), vec2f(0), .210, .74 + .10 * j, .12, .029 + .006 * m.small, .008 + .012 * m.small);
  return smin(line, fold, .028);
}
fn feat(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y); let j = puff();
  let brow = arc(vec2f(q.x, -q.y), vec2f(.700, -.800 - .045 * j + .03 * gulp()), .420, .56, -.68, .042, .013) - .012 * m.small;
  return min(min(eye(q), brow), mouth(p));
}
fn face(col0: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let j = puff(); let q = vec2f(abs(f.x), f.y);
  // Sick cheeks: a dull brown flush, round when they fill.
  let ch = (q - vec2f(.640, -.300)) / vec2f(.34, .30); let c2 = dot(ch, ch);
  var col = mix(col0, hex(0xC47814u), exp(-c2 * 1.5) * .66);
  let b = (q - vec2f(.640, -.290)) / .30; let bb = length(b);
  col = mix(col, hex(0xDCCB52u), exp(-dot(b - vec2f(.0, .40), b - vec2f(.0, .40)) * 3.5) * .65 * j);
  col = mix(col, hex(0x55800Au), sm(.62, 1., bb) * sm(1.45, 1., bb) * sm(.4, -.7, b.y) * .85 * j);
  // Tired shade round the eyes.
  let r = (q - EYE - vec2f(0, -.045)) / vec2f(.19, .215); let ring = length(r);
  col = mix(col, hex(0x6C8C10u), sm(1.10, .55, ring) * sm(.35, -.5, r.y) * .55);
  let bag = abs(ring - 1.02) * .20;
  col = mix(col, hex(0x5E8A0Cu), sm(.050, .0, bag) * sm(-.40, -1., r.y / ring) * .42 * (1. - m.small));
  let d = feat(f);
  if (d > .16) { return col; }
  let in_eye = sm(.02, -.01, eye(q)); let deep_at = par * mix(.014, .045, in_eye);
  var g = vec2f(0); var roof = 0.; var fd = 0.; let looks = 5 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + deep_at * f32(i > 2) + up * .036 * f32(i == 3));
    g += o * x; roof -= x * f32(i == 3); fd += x * f32(i == 4);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let e = max(d, 0.); let at = f + deep_at;
  col = mix(col, hex(0xE3F08Au), exp(-e * e / .0004) * sat(-gy * 1.1) * .60);
  var fl = mix(hex(0x0E3A06u), hex(0x2F7A0Cu), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x0C3405u), hex(0x3C860Eu), sat(-gy * .9 + .10)), sat(.5 + fd / px * .7)) * (1. - .20 * m.small);
  // The eyes are wet: lighter low down, one small light.
  let k = vec2f(at.x - EYE.x * sign(at.x), at.y - EYE.y);
  fl = mix(fl, hex(0x4C9A14u), in_eye * sm(.02, -.13, k.y) * .55);
  fl = mix(fl, hex(0xEFF8D2u), in_eye * sm(1.15, .80, length((k - vec2f(-.034, .038)) / vec2f(.028, .033))) * (.90 - .8 * m.small) * (1. - gulp()));
  return mix(col, fl, sat(.5 - d / px));
}
fn render(at: vec2f, px: f32) -> vec4f {
  var q = squashed(at);
  // Full cheeks push the outline out.
  q.x /= 1. + .045 * puff() * exp(-sq((q.y + .22) / .62));
  let r = length(q); let a = sat((1. - r) / px + .5);
  if (a <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
  let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
  var col = green_skin(q);
  if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, p.z)); }
  return vec4f(col, 1) * a;
}
