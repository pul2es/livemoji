//! name: Devil
//! char: 😈
//! kind: free
//! turn: 0.40
//! zoom: 1.06
//! poke: squash=-1.7 hop=.8 act=9 flip=1.2

// The head; all that sits on it is measured in its radius.
const BALL = .880;
const MID = vec2f(.0, -.140);
fn sly() -> f32 { return m.act + m.warm * (.16 + .22 * sin(m.time * 2.3)); }
fn flash() -> f32 { return select(0., sm(.0, .10, m.flip) * sm(1., .35, m.flip), m.flip < 1.); }
fn pose() -> mat3x3f { return rz(.035 * m.warm * sin(m.time * 1.15) + .05 * m.act); }

fn violet(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let low = sm(.40, -.75, y);
  var c = mix(hex(0x8E2FC4u), hex(0xB455E4u), sm(-1., -.40, y));
  c = mix(c, hex(0xA33EDCu), sm(-.45, .15, y));
  c = mix(c, hex(0x9030CEu), sm(.0, .6, y));
  // A soft glow in the lower middle, where the face speaks.
  let g = (q - vec2f(0, -.30)) / vec2f(.62, .46);
  c = mix(c, hex(0xD58CF6u), exp(-dot(g, g) * 1.3) * .62);
  c = mix(c, hex(0x7F1CB8u), sm(.45, .94, r) * .78);
  c = mix(c, hex(0x631098u), sm(.66, .95, r) * low * .80);
  c = mix(c, hex(0x42086Cu), sm(.84, 1.01, r) * mix(.42, .88, low));
  // Embers below, while it is touched.
  let e = sm(.62, 1., r) * sm(-.30, -.95, y) * (m.warm * (.80 + .20 * sin(m.time * 3.7)) + .5 * flash());
  c = mix(c, hex(0xFF5A6Eu), min(e, 1.) * .50);
  var k = sm(.014, -.014, r - .912) * pow(sm(.02, .98, y), 1.15);
  k *= mix(1., .55, sm(.45, .9, abs(q.x)));
  c = mix(c, hex(0xBE6AF0u), sat(k * 2.) * .80);
  return mix(c, hex(0xF6E4FFu), k * .86);
}

// ---- The face.
const EYE = vec2f(.285, -.045);
fn feat(p: vec2f) -> f32 {
  let j = sly(); let q = vec2f(abs(p.x), p.y);
  // Brows: low at the nose, a rising arch that ends in a point.
  let g0 = turn2(q - vec2f(.500, -.112 + .035 * j), .10 * j); let x = clamp(atan2(g0.x, g0.y), -1.00, .17); let k = (x + 1.) / 1.17;
  let brow = length(g0 - .413 * vec2f(sin(x), cos(x))) - (.036 + .10 * k - .20 * k * k + .076 * k * k * k) - .012 * m.small;
  // Eyes: ovals under a slanting lid.
  let g = q - EYE - vec2f(0, .025 * m.small); let lid = dot(g - vec2f(0, .085 - .02 * j), vec2f(-.42, .907));
  let eye = smax(ellipse(g, vec2f(.112, .160)), lid, .035) - .014 * m.small;
  // The smile, lower down and shorter in text: a wide sickle whose ends run up.
  let low = length(q - vec2f(0, -.040 - .115 * m.small)) - .520 + .015 * m.small; let up = .700 - length(q - vec2f(0, .300 + .03 * j - .06 * m.small));
  let mouth = smax(low, up, .022) - .012 - .008 * m.small;
  return min(min(brow, eye), mouth);
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.040, .014, sm(.06, .12, f.y));
  let c = mix(col, hex(0xEBBEFFu), exp(-o * o / .0003) * sat(-gy * 1.1) * .60);
  var fl = mix(hex(0x1C0336u), hex(0x47107Au), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x18022Eu), hex(0x5A1A94u), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  fl *= 1. - .35 * m.small;
  let q = at - vec2f(select(EYE.x, -EYE.x, at.x < 0.), EYE.y);
  let own = ellipse(q, vec2f(.112, .160));
  if (own < .01) {
    // Something glows at the bottom of them.
    fl = mix(fl, hex(0xA02CC8u), sm(-.02, -.17, q.y) * .55);
    fl = mix(fl, mix(hex(0xFF2E5Au), hex(0xFFD890u), sm(.9, .1, length(q / vec2f(.10, .13)))), flash() * sm(.0, -.05, own));
    fl = mix(fl, hex(0xF6E4FFu), sm(1.12, .80, length((q - vec2f(-.032, .022)) / vec2f(.028, .034))) * (.94 - .75 * m.small));
  }
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The horns: round, tapering, bent. Three points of the head lead each of them.
struct Horn { d: f32, t: f32, n: vec3f, z: f32 }
fn horn(q: vec2f, s: f32) -> Horn {
  // A click draws them in, then they shoot up.
  let duck = select(0., sm(.0, .07, m.flip) * sm(.24, .10, m.flip), m.flip < 1.);
  let g = 1. + .26 * clamp(m.act, -.6, 1.) - .62 * duck;
  let a = to_world(vec3f(.590 * s, .560, .22));
  let b = to_world(vec3f(1.010 * s, .820 * mix(1., g, .5), .12));
  let c = to_world(vec3f(.930 * s, .560 + .660 * g, .06));
  let b1 = 2. * (b - a); let b2 = a - 2. * b + c; let wide = .270 + .02 * m.small;
  // The ball along the middle line that comes nearest to the viewer at q.
  var t = 0.; var best = 9.; let n = 9 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) {
    let x = f32(i) / 8.; let l = lift(q - (a + b1 * x + b2 * x * x).xy, wide * taper(x));
    if (l < best) { best = l; t = x; }
  }
  let k = 4 + min(i32(m.res), 0); let e = .01;
  for (var i = 0; i < k; i++) {
    var v = vec3f(0); let x = clamp(t, e, 1. - e);
    let xs = vec3f(x - e, x, x + e);
    for (var j = 0; j < 3 + min(i32(m.res), 0); j++) {
      let me = vec3f(f32(j == 0), f32(j == 1), f32(j == 2)); let w = dot(xs, me);
      v += me * lift(q - (a + b1 * w + b2 * w * w).xy, wide * taper(w));
    }
    let bend = max(v.x + v.z - 2. * v.y, 1e-5);
    t = clamp(x - clamp(e * .5 * (v.z - v.x) / bend, -.08, .08), 0., 1.);
  }
  let p = a + b1 * t + b2 * t * t; let r = wide * taper(t) + .004; let o = q - p.xy; let u = min(length(o) / r, 1.);
  let h = sqrt(1. - u * u);
  return Horn(length(o) - r, t, vec3f(o / max(length(o), 1e-4) * u, h), p.z + h * r);
}
fn lift(o: vec2f, r: f32) -> f32 { return dot(o, o) - r * r; }
fn taper(t: f32) -> f32 { return (1. - t) * (1. + .55 * t); }
// How far a point of the head is from the horn above it.
fn root(p: vec3f) -> f32 {
  let g = p - vec3f(select(.590, -.590, p.x < 0.), .560, .22); let u = vec3f(select(.84, -.84, p.x < 0.), .52, -.10);
  let t = clamp(dot(g, u), 0., .5);
  return length(g - u * t) - .270 + .12 * t;
}
fn horn_colour(h: Horn, y: f32) -> vec3f {
  let k = h.n.y; let edge = 1. - h.n.z;
  var c = mix(hex(0x400A66u), hex(0x7A22B2u), sm(-.85, .05, k));
  c = mix(c, hex(0xA94EE0u), sm(-.05, .75, k));
  c = mix(c, hex(0xDDB0FFu), sm(.42, .80, k) * sm(.90, .55, edge) * sm(1., .3, h.t) * .85);
  c = mix(c, hex(0x35085Eu), sm(.45, 1., edge) * mix(.80, .35, sm(-.3, .8, k)));
  return mix(c, c * vec3f(.60, .50, .72), sm(.45, 1., h.t));
}

fn render(at: vec2f, px0: f32) -> vec4f {
  let all = squashed(at); var q = (all - MID) / BALL; let q0 = q; let px = px0 / BALL;
  let r = length(q); let a = sat((1. - r) / px + .5); var z = -9.; var out = vec4f(0);
  let h = horn(q0, select(1., -1., (to_local(vec3f(q0, 0.))).x < 0.));
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    z = sqrt(max(1. - dot(q, q), 0.));
    let w = vec3f(q, z); let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = violet(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, p.z)); }
    // The skin is shaded where a horn leaves it.
    col = mix(col, hex(0x3A0670u), sm(.085, -.02, root(p)) * .62);
    out = vec4f(col, 1) * a;
  }
  var c = horn_colour(h, q0.y); let gap = h.z - z;
  let joint = sm(.16, .0, length(vec3f(q0, h.z)) - 1.);
  c = mix(c, min(c, hex(0x8A3CC8u)) * vec3f(.42, .22, .50), joint);
  return mix(out, vec4f(c, 1), sat(.5 - h.d / px) * sat(.5 + gap / (px * 2.)));
}
