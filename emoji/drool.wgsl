//! name: Drooling
//! char: 🤤
//! kind: free
//! turn: 0.38
//! zoom: 1.04
//! poke: squash=-.8 act=4 flip=2.4

// The head is a ball of radius BALL around MID; all on it is measured in its radius.
const BALL = .930;
const MID = vec2f(.0, .070);

// ---- The click, told in the time of `flip`: it stretches, snaps, falls, and grows again.
const SNAP = .27;
fn stretch() -> f32 { return sm(.0, SNAP, m.flip) * step(m.flip, SNAP); }
fn fallen() -> f32 { return max(m.flip - SNAP, 0.); }
fn grown() -> f32 { return select(1., sm(.42, .95, m.flip), m.flip > SNAP); }
fn sigh() -> f32 { return sm(.24, .42, m.flip) * sm(.90, .60, m.flip); }
fn breath() -> f32 { return m.warm * sin(m.time * 1.6); }
fn pose() -> mat3x3f { return rz(-.075 + .030 * breath() - .06 * sigh()) * rx(-.05 * sigh()); }

// ---- What is pressed into the skin.
// A lens with pointed ends: half its length, half its width. The distance is exact.
fn lens(p0: vec2f, half: f32, wide: f32) -> f32 {
  let p = abs(p0); let k = (half * half - wide * wide) / (2. * wide);
  return select(length(p + vec2f(0, k)) - k - wide, length(p - vec2f(half, 0)), k * (p.x - half) > p.y * half);
}
const LIPS = vec2f(-.010, -.300);
const HALF = .430;
// The smile hangs between its corners and is fuller on the side that drools.
fn sag(x: f32) -> f32 { let t = clamp(x / HALF, -1.3, 1.3); return -(.140 + .012 * sigh()) * (1. - t * t) - .030 * t; }
fn mouth(p: vec2f) -> f32 {
  let q = p - LIPS; let k = 1. + .30 * q.x;
  return lens(vec2f(q.x, (q.y - sag(q.x)) / k), HALF, .088 + .022 * sigh() + .014 * m.small) * .92 - .016;
}
fn feat(p: vec2f) -> f32 {
  let l = p.x < 0.; let x = abs(p.x); let j = sigh() + .35 * m.warm * (.5 + .5 * sin(m.time * 1.6));
  let brow = arc(vec2f(x, p.y), vec2f(.405, select(.315, .275, l) + .045 * j), .310, .60, .30, .041, .013);
  // Heavy lids, shut in bliss.
  let eye = arc(vec2f(x, p.y), vec2f(.360, -.020 + .012 * j), .215, .72, .34, .056, .036);
  return min(min(brow, eye) - .012 * m.small, mouth(p));
}
fn dents(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  // Looks around the point give slope, depth and roof, in a loop that is not unrolled.
  let deep_at = par * mix(.014, .040, sm(-.10, -.16, f.y));
  var g = vec2f(0); var d = 0.; var roof = 0.; var fd = 0.; let looks = 6 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + deep_at * f32(i > 3) + up * .036 * f32(i == 4));
    g += o * x; d += x * f32(i == 3); roof -= x * f32(i == 4); fd += x * f32(i == 5);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let e = max(d, 0.);
  let c = col + vec3f(.0, .09, .07) * exp(-e * e / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + fd / px * .7)) * (1. - .24 * m.small);
  // The mouth is a little redder than the strokes.
  fl *= mix(vec3f(1), vec3f(.98, .82, .70), sm(-.10, -.16, f.y));
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The drool. It hangs straight down whichever way the head turns.
var<private> root: array<vec2f, 4>;   // along the lower lip, on the screen
var<private> long: f32;    // how far the string reaches down
var<private> ball: f32;    // radius of the drop
var<private> sway: f32;
fn on_head(p: vec2f) -> vec2f { return to_world(vec3f(p, sqrt(max(1. - dot(p, p), 0.)))).xy; }
fn on_lip(x: f32) -> vec2f { return on_head(LIPS + vec2f(x, sag(x) - (.088 + .3 * .088 * x) * (1. - sq(x / HALF)) - .006)); }
fn hang() {
  root = array(on_lip(.120), on_lip(.215), on_lip(.310), on_lip(.408));
  let g = grown(); let s = stretch();
  long = mix(.06, .470 + .020 * breath() + .035 * m.warm, g) + .080 * s;
  ball = mix(.030, .082 + .012 * m.warm + .020 * m.small, g) + .012 * s;
  // It never leaves the picture.
  long = min(long, root[2].y + 1.095);
  sway = (.060 * sin(m.time * 3.1) * m.warm + .10 * m.act) * long / .47;
}
// Its parts as x: thickness squared, less than 0 outside; y: how far down the string, 0..1.
// So the slope of all of it is smooth, wherever parts flow together.
fn thread(q: vec2f, a: vec2f, b: vec2f, ra: f32, rb: f32) -> f32 {
  let d = b - a; let t = sat(dot(q - a, d) / dot(d, d)); let o = q - a - d * t; return sq(mix(ra, rb, t)) - dot(o, o);
}
fn drool(q: vec2f) -> vec2f {
  let a = root[2]; let y = a.y - q.y; let t = sat(y / long); let x = q.x - a.x - sway * t * t;
  // The string runs out into the drop.
  let thin = mix(.037, .019, sm(.0, .42, t)) * (1. - .40 * stretch() * sm(.05, .3, t)) + .020 * m.small;
  let up = long - ball - y; let v = sat(up / (2.7 * ball)); let wide = thin + (ball - thin) * sq(1. - v * v);
  var g = sq(wide) - x * x - sq(min(up, 0.)) - sq(min(y, 0.));
  // A wet film on the lip, and a short second one.
  let film = smax(thread(q, root[0], root[1], .019, .024), smax(thread(q, root[1], root[2], .024, .034), thread(q, root[2], root[3], .034, .011), .0002), .0002);
  let b = mix(root[0], root[1], .25);
  let two = thread(q, b, b - vec2f(0, .115 * mix(.4, 1., grown())),   .016, .032);
  g = smax(g, smax(film, two, .0014), .0022);
  // The one that fell.
  let f = fallen();
  if (f > 0. && f < .16) {
    let k = vec2f(q.x - a.x - sway, a.y - q.y - .555 - 9. * f * f); let r = .092 * sm(.16, .07, f); let h = sat(-k.y / (3.4 * r + 1e-4));
    let s = sq(r * sq(1. - h * h)) - k.x * k.x - sq(max(k.y, 0.)) - .008 * sm(.6, 1., h);
    if (s > g) { return vec2f(s, 1.); }
  }
  return vec2f(g, t);
}
fn water(under: vec4f, q: vec2f, px: f32) -> vec4f {
  let s = drool(q); if (s.x < -.02) { return under; }
  let e = vec2f(.0015, 0); let g = vec2f(drool(q + e.xy).x, drool(q + e.yx).x) - s.x; let slope = g / e.x;
  let d = -s.x / max(length(slope), 1e-4); if (d > px) { return under; }
  let n = normalize(vec3f(-slope * .5, sqrt(max(s.x, 0.)) + 1e-4)); let u = length(n.xy);
  // Light inside, a deep wall around it; the drop is bluer and gathers light at its foot.
  let low = max(sm(.55, .92, s.y), .7 * m.small);
  var c = mix(hex(0x9BE5FFu), hex(0x5CCFFFu), low);
  c = mix(c, hex(0x1FA2F5u), low * sm(.10, .80, dot(n, vec3f(-.30, .75, .25))) * .75);
  c = mix(c, hex(0xCBF7FFu), sm(.10, .70, -n.y + .2 * n.x) * low * .90);
  c = mix(c, hex(0x0F86DEu), sm(.55, .99, u) * mix(.80, .92, low));
  // One light on the side of the lamp.
  let l = dot(n, normalize(vec3f(-.42, .46, .78)));
  c = mix(c, hex(0xF6FEFFu), sm(.86, .97, l) * mix(.90, .92, low));
  return mix(under, vec4f(c, 1), sat(.5 - d / px));
}

fn render(at: vec2f, px0: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let px = px0 / BALL; var q = q0; var out = vec4f(0);
  hang();
  let r = length(q); let a = sat((1. - r) / px + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let f = p.xy; let c = (vec2f(abs(f.x), f.y) - vec2f(.650, -.13)) / vec2f(.32, .26);
      let s = mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * (.42 + .20 * sigh()));
      col = mix(col, dents(s, f, f * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, px * 1.1), sm(0., .12, p.z));
    }
    let sh = drool(q0 + vec2f(-.010, .034)).x;
    col = mix(col, hex(0xC96A08u), sm(-.0050, .0010, sh) * .50);
    out = vec4f(col, 1) * a;
  }
  return water(out, q0, px);
}
