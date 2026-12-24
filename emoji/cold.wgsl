//! name: Freezing
//! char: 🥶
//! kind: free
//! turn: 0.38
//! zoom: 1.05
//! poke: squash=-1.3 hop=.8 act=8 flip=1.6

// The head; all that sits on it is measured in its radius.
const BALL = .935;
const MID = vec2f(.0, .070);
fn fright() -> f32 { return select(0., pow(1. - m.flip, 1.3) * sm(0., .05, m.flip), m.flip < 1.); }
fn shiver() -> f32 { return (.010 * m.warm + .055 * fright()) * sin(m.time * 47.); }
fn pose() -> mat3x3f { return ry(1.2 * shiver()) * rz(.8 * shiver()); }
// How far the teeth part when they chatter.
fn chatter() -> f32 { return (.10 * m.warm + 1.1 * fright()) * (.5 - .5 * cos(m.time * 61.)); }

fn ice_skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y;
  var c = mix(hex(0x26C4E6u), hex(0x3EDBFFu), sm(-1., -.62, y));
  c = mix(c, hex(0x34B2FAu), sm(-.66, -.20, y)); c = mix(c, hex(0x4398F8u), sm(-.32, .12, y));
  c = mix(c, hex(0x5A8CF6u), sm(.0, .50, y)); c = mix(c, hex(0x3C74F0u), sm(.4, 1., y));
  // The rim turns from cold cyan at the foot to deep blue above.
  var rim = mix(hex(0x179FC6u), hex(0x1F78D2u), sm(-.75, .0, y)); rim = mix(rim, hex(0x1C52DEu), sm(-.05, .55, y));
  c = mix(c, rim, sm(.60, 1.04, r) * mix(.95, .70, sm(-.2, .4, y)));
  c = mix(c, rim, sm(.88, .94, r) * sm(-.35, .30, y));
  // The glass ends in a pale blue.
  let k = sm(.014, -.014, r - .912) * sm(.0, .30, y);
  var g = mix(hex(0x6B9BF9u), hex(0xA9C5FFu), sm(.10, .48, y)); g = mix(g, hex(0xE6F3FFu), sm(.38, .86, y));
  return mix(c, g, k * mix(1., .70, sm(.40, .95, abs(q.x))));
}

const MOUTH = vec2f(.0, -.300);
const JAWS = vec2f(.580, .188);
fn mouth(p: vec2f) -> f32 {
  let j = chatter();
  return box2(p - MOUTH + vec2f(0, .020 * j), JAWS + vec2f(0, .020 * j), .165);
}
fn feat(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y); let j = fright();
  let eye = ellipse(q - vec2f(.290, .165), vec2f(.108, .142 - .02 * j)) - .016 * m.small;
  // Brows that rise towards the middle.
  let brow = arc(q, vec2f(.255, .185 + .03 * j), .300, .46, .46, .034 + .010 * m.small, .012 + .010 * m.small);
  return min(min(eye, brow + m.small), mouth(p));
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let thin = sm(.36, .38, f.y); let at = f + par * mix(.045, .014, thin);
  let c = mix(col, hex(0xB4F0FFu), exp(-o * o / .0004) * sat(-gy * 1.1) * .50);
  var fl = mix(hex(0x02264Eu), hex(0x0B5C94u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x02264Eu), hex(0x0E6BA4u), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  let e = vec2f(abs(at.x) - .290, at.y - .165);
  if (f.y > -.05) {
    let q = vec2f(e.x * sign(at.x), e.y);
    fl = mix(fl, hex(0xE4F8FFu), sm(1.12, .80, length((q - vec2f(-.034, .060)) / vec2f(.031, .037))) * (.92 - .8 * m.small));
  } else {
    // Two rows of teeth.
    let j = chatter(); let t = f + par * .020 - MOUTH; let lip = mouth(f + par * .020) + .030;
    let row = select(-1., 1., t.y > -.012 * j); let w = .1833;
    let y = abs(t.y + .024 * j) - .012 * (1. + 1.4 * j) - .022 * m.small;
    let cell = vec2f(abs(fract(t.x / w) - .5) * w, y);
    // Each a little rounded at its corners.
    let one = smax(cell.x - w * .5 + .0055, -y, .022);
    let tooth = max(smax(one, lip, .02), -y);
    // Enamel: grey under the lip and at the corners, clear in front.
    var tc = mix(hex(0xB4BFCAu), hex(0xF6F9FBu), sm(.0, .070, -mouth(f + par * .020 + up * .022) - .020));
    tc = mix(tc, hex(0xC3CDD6u), sm(.25, .56, abs(t.x)) * .75); tc = mix(tc, hex(0xCBD6DFu), step(row, 0.) * sm(.05, .16, y) * .7);
    tc = mix(tc * mix(.86, 1., sm(.0, .020, -one)), hex(0xF6FAFDu), m.small * .7);
    fl = mix(fl, mix(hex(0x5F7C92u), fl, max(sm(-.012, .0, lip), sm(.004, -.004, y))), .9 * (1. - .7 * m.small));
    fl = mix(fl, tc, mix(sat(.5 - tooth / px), sat(.5 - max(lip, -y) / px), m.small));
  }
  return mix(c, fl, sat(.5 - d / px));
}

// ---- Icicles: root on the head, length, half width. They hang straight down however it turns.
const N = 12;
const ICE = array<vec4f, 12>(
  vec4f(-.385, -.500, .510, .050), vec4f(-.245, -.505, .150, .032), vec4f(-.490, -.480, .180, .032),
  vec4f(.130, -.505, .270, .040), vec4f(.330, -.500, .385, .050), vec4f(.475, -.485, .215, .034),
  vec4f(-.850, -.450, .520, .050), vec4f(-.690, -.680, .280, .036), vec4f(-.130, -.965, .100, .026),
  vec4f(.160, -.960, .125, .030), vec4f(.660, -.700, .240, .034), vec4f(.835, -.470, .480, .048));
struct Ice { d: f32, u: f32, t: f32, z: f32, rim: f32, own: f32 }
fn on_head(p: vec2f) -> vec3f { return to_world(vec3f(p, sqrt(max(1. - dot(p, p), 0.)))); }
fn ice(q: vec2f) -> Ice {
  var best = Ice(1e3, 0., 0., 0., 0., 0.); let count = N + min(i32(m.res), 0);
  let foot = (-1.030 - MID.y) / BALL; let k = 1. + .45 * m.small; var edge = 1e3;
  // Ice has gathered along the lip, in two places.
  let l0 = on_head(vec2f(-.505, -.470)).xy; let l1 = on_head(vec2f(-.350, -.505)).xy; let l2 = on_head(vec2f(-.215, -.500)).xy;
  let l3 = on_head(vec2f(.080, -.500)).xy; let l4 = on_head(vec2f(.330, -.508)).xy; let l5 = on_head(vec2f(.505, -.470)).xy;
  var all = min(min(seg(q, l0, l1), seg(q, l1, l2)), min(seg(q, l3, l4), seg(q, l4, l5))) - .014 + m.small;
  for (var i = 0; i < count; i++) {
    let h = ICE[i]; let a = on_head(h.xy);
    if (m.small > .5 && h.z < .26) { continue; }
    let len = min(h.z, a.y - foot); let y = a.y - q.y; let t = y / len;
    // A narrow cone, faintly ringed as ice grows.
    let w = h.w * k * (.20 + .80 * sat(1. - t) + .05 * sin(y * 58. + f32(i) * 2.));
    let x = q.x - a.x - .006 * sin(y * 9. + f32(i) * 1.7);
    let d = smax((length(vec2f(x, max(y - len + .012, 0.))) - w) * .95, -y - .010, .02);
    all = smin(all, d, .060); if (i > 5) { edge = min(edge, d); }
    if (d < best.d) { best = Ice(d, x / w, y / .45, a.z, step(5.5, f32(i)), 0.); }
  }
  // It clings to the round of the head.
  let r = length(q); best.own = min(edge, all + .055); best.d = select(all, min(all, smin(edge, r - 1., .075)), r > 1.); return best;
}
fn ice_colour(i: Ice, px: f32) -> vec4f {
  let u = i.u; let deep = sm(.018, .0, -i.d);
  // Clear ice: it bends the light into a pale band on one side, and is dark where it is seen lengthwise.
  var c = mix(hex(0x86D6F5u), hex(0xD9F6FFu), sm(.30, -.05, i.t)); c = mix(c, hex(0xCFF3FFu), sm(.55, 1., i.t));
  c = mix(c, hex(0x4AACDCu), bump(u - .36, .22) * .70 * sm(.02, .25, i.t));
  c = mix(c, hex(0xFAFFFFu), bump(u + .24, .26) * .92 * sm(-.02, .16, i.t));
  c = mix(c, hex(0x1E78B2u), deep * mix(.45, .80, sm(-.02, .12, i.t)));
  // A flash runs down them after a click.
  let f = select(0., bump(i.t - mix(-.6, 1.8, m.flip * 1.4), .28), m.flip < 1.);
  c = mix(c, vec3f(1), f * .85 * (1. - deep * .5));
  return vec4f(c, sat(.5 - i.d / px) * sm(.072, .055, i.own) * mix(.90, 1., deep));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let ps = px / BALL; var q = q0;
  var out = vec4f(0);
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = ice_skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z)); }
    if (q.y < -.2) {
      let i = ice(q0 + vec2f(-.018, .030));
      col = mix(col, hex(0x0B6E9Eu), sm(.045, -.02, i.d) * .50 * mix(1., sm(.10, .45, i.t), i.rim));
    }
    out = vec4f(col, 1) * a;
  }
  if (q0.y > -.2) { return out; }
  let i = ice(q0); let c = ice_colour(i, ps);
  // Those on the round grow out of the skin without an edge.
  let root = mix(sm(.02, .30, i.t), 1., sm(.975, 1.005, r));
  return mix(out, vec4f(c.rgb, 1), c.a * select(mix(1., root, i.rim), 1. - a, i.z < 0.));
}
