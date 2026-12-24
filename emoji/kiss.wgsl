//! name: Kiss
//! char: 😘
//! kind: free
//! turn: 0.40
//! zoom: 1.08
//! poke: squash=-1.8 hop=1.6 act=8

fn blow() -> f32 { return max(m.act, -.30); }
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * .9) + .10 * blow()); }

const OPEN = vec2f(-.365, .125);
const SHUT = vec2f(.335, .105);
const LIPS = vec2f(-.045, -.375);
fn eye(p: vec2f) -> f32 { return ellipse(p - OPEN, vec2f(.128, .176)) - .014 * m.small; }
fn brows(p: vec2f) -> f32 {
  let j = blow();
  let up = arc(p, vec2f(-.390, .225 + .05 * j), .310, .62, -.12, .044, .015);
  return min(up, arc(p, vec2f(.375, .105 - .02 * j), .300, .58, .16, .040, .014));
}
// An arc that opens to the left, thin at its free end only.
fn bow(q: vec2f, r: f32, tilt: f32) -> f32 {
  let p = vec2f(-q.y, q.x + r * .25); let s = sign(tilt);
  let a = clamp(atan2(p.x, p.y) - tilt, -1.70, 1.70);
  return length(p - r * vec2f(sin(a + tilt), cos(a + tilt))) - (.047 - .028 * sm(-.2, 1.7, a * s) - .014 * sm(-.4, -1.6, a * s));
}
// Two small bows, one over the other, meet in a soft point: lips in a kiss.
fn lips(p: vec2f) -> f32 {
  let k = 1. + .22 * blow() + .04 * m.small;
  let q = turn2(p - LIPS + vec2f(.05 * m.small, 0), .10) / k;
  let a = vec2f(q.x, q.y - .078); let b = vec2f(q.x, q.y + .078);
  let u = bow(a, .080, -.22); let l = bow(b, .074, .22);
  return smin(u, l, .045) * k;
}
fn feat(p: vec2f) -> f32 {
  let shut = arc(p - SHUT, vec2f(0, -.190), .215, .98 + .1 * blow(), -.06, .050, .038);
  return min(min(min(eye(p), shut), brows(p)), lips(p)) - .010 * m.small;
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; this loop is not unrolled either.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  // Strokes are shallow, the eye is deep.
  let in_eye = sat(.5 - eye(f) / px);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.014, .050, in_eye);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  fl *= 1. - .24 * m.small;
  let q = at - OPEN;
  fl = mix(fl, mix(hex(0x3A1902u), hex(0x945606u), sm(.12, -.20, q.y)), sm(.02, -.03, eye(at)));
  fl = mix(fl, hex(0xFFF8E4u), sm(1.12, .80, length((q - vec2f(-.040, .078)) / vec2f(.038, .046))) * (.95 - .80 * m.small));
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The heart.
const HEART = vec3f(.425, -.440, .73);
const TILT = .10;
fn grown() -> f32 { return (1. + .36 * blow() + .04 * m.warm * sin(m.time * 2.6)) * (1. + .06 * m.small); }
fn in_heart(p: vec3f) -> vec3f {
  // Turned to the right it floats further out, clear of the lips.
  let q = (p - HEART - vec3f(0, 0, .22 * max(m.look.x, 0.)) - vec3f(.10 - .52 * max(m.look.x, 0.), -.06, .14) * blow()) / grown();
  return vec3f(turn2(q.xy, TILT), q.z);
}
fn heart(p: vec3f) -> f32 { return heart3(p / .305, .60) * .305; }
fn gloss(base: vec4f, q: vec2f, px: f32) -> vec4f {
  let k = grown(); let o = in_heart(to_local(vec3f(q, 1.6))); let e3 = to_local(vec3f(0, 0, -1));
  let dir = vec3f(turn2(e3.xy, TILT), e3.z);
  // Skip the pixels that pass it by.
  let along = -dot(o, dir); let miss = o + dir * along;
  if (dot(miss, miss) > .20) { return base; }
  // Loops that are not unrolled compile faster.
  let steps = 40 + min(i32(m.res), 0); let corners = 4 + min(i32(m.res), 0);
  var t = max(along - .42, 0.); var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    p = o + dir * t; let d = heart(p); near = min(near, d);
    if (d < .0006 || t > along + .45) { break; }
    t += d * .62;
  }
  let a = sat(1. - (near - .0006) * k / px);
  if (a <= 0.) { return base; }
  var g = vec3f(0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * heart(p + e * .002);
  }
  g = normalize(g);
  let n = to_world(vec3f(turn2(g.xy, -TILT), g.z));
  let edge = 1. - sat(n.z);
  // The red heart of the set, lit in linear light like it.
  let up = n.y - .10 * n.x; let lobe = sm(.03, .30, abs(p.x) / .305); let low = p.xy / .305 + vec2f(0, .30);
  var c = mix(lin(0xFF3527u), lin(0xFF5040u), exp(-dot(low, low) / .16) * .60);
  c = mix(c, lin(0xE01208u), sm(.03, .30, edge) * sm(.10, -.35, up));
  c = mix(c, lin(0x980500u), sm(.16, .85, edge) * sm(.0, -.45, up));
  c = mix(c, lin(0xFF8A80u), sm(.12, .66, up) * mix(.35, 1., lobe) * .90);
  c = mix(c, lin(0xFFEAE7u), sm(.40, .76, up) * lobe * .92);
  c = mix(c, mix(lin(0xC40D03u), lin(0xDE2A1Cu), sm(.55, .95, edge)), sm(.345, .455, edge) * sm(-.62, -.05, up));
  c = pow(c, vec3f(1. / 2.2));
  return mix(base, vec4f(c, 1), a);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = squashed(at); var q = q0; let r = length(q); let a = sat((1. - r) / px + .5);
  var out = vec4f(0);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let c = (vec2f(abs(p.x), p.y) - vec2f(.635, -.17)) / vec2f(.34, .28);
      var s = mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * (.62 + .30 * blow()));
      s = face(s, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1);
      col = mix(col, s, sm(0., .12, p.z));
    }
    // Its shadow falls down and to the right.
    let sh = heart(in_heart(p + to_local(vec3f(-.05, .10, .10)))) * grown();
    col = mix(col, hex(0xC85E08u), sm(.13, -.04, sh) * .62);
    out = vec4f(col, 1) * a;
  }
  return gloss(out, q0, px);
}
