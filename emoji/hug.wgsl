//! name: Hug
//! char: 🤗
//! kind: free
//! turn: 0.32
//! zoom: 1.05
//! poke: squash=-.8 hop=.9 flip=2.1

// The head; all that sits on it is measured in its radius.
const BALL = .905;
const MID = vec2f(.0, .110);

// ---- The click, told in the time of `flip`: wide open, a tight hug, and open again.
fn within(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn wide() -> f32 { return within(.0, .13, .15, .30) + .55 * within(.66, .82, .84, 1.); }
fn close() -> f32 { return within(.15, .38, .60, .80); }
fn squeeze() -> f32 { return within(.32, .42, .56, .68) * (.88 + .12 * cos((m.flip - .42) * 58.)); }
fn beckon() -> f32 { return m.warm * (.5 - .5 * cos(m.time * 3.0)); }
fn joy() -> f32 { return .35 * m.warm + .6 * wide() + squeeze(); }
fn pose() -> mat3x3f { return rz(.028 * m.warm * sin(m.time * 1.5) + .07 * squeeze() * sin(m.time * 9.)); }

fn feat(p: vec2f) -> f32 {
  let j = joy(); let s = squeeze(); let q = vec2f(abs(p.x), p.y);
  let eye = arc(q, vec2f(.325, .010 + .02 * j), .185, 1.16 - .10 * s, 0., .064 - .012 * s, .022) - .010 * m.small;
  // A broad closed smile: one stroke that swells in the middle.
  let lips = arc(vec2f(p.x, -p.y), vec2f(0, -.015), .465 + .02 * j, 1.04 + .06 * j, 0., .060 + .012 * j, .0115) - .014 * m.small;
  return min(eye, lips);
}
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three looks around the point give the slope, two more the roof and the floor. They share
  // a loop that is not unrolled: it compiles faster.
  let sunk = par * .016; var g = vec2f(0); var roof = 0.; var fd = 0.; let looks = 5 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + sunk * f32(i > 2) + up * .036 * f32(i == 3)); g += o * x; roof -= x * f32(i == 3); fd += x * f32(i == 4);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + fd / px * .7)) * (1. - .24 * m.small);
  return mix(c, fl, sat(.5 - d / px));
}
fn blush(col: vec3f, f: vec2f, k: f32) -> vec3f {
  let c = (vec2f(abs(f.x), f.y) - vec2f(.635, -.17)) / vec2f(.34, .28);
  return mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * k * 1.25);
}

// ---- The hands, solid, because they turn round in the hug. In its own measure the left one
// stands upright with the palm to us: x towards the thumb, y along the fingers, the origin
// between the knuckles. Four fingers at once, index to little.
const SIZE = .525;
const KX = vec4f(.285, .088, -.112, -.300); const KY = vec4f(-.025, .025, -.005, -.100);
const LEN = vec4f(.54, .61, .56, .43);
const RAD = vec4f(.1200, .1240, .1200, .1080);
const WX = vec4f(.130, .050, -.060, -.175); const WY = vec4f(-.450, -.500, -.500, -.390);
// How far below the knuckles the palm begins.
const LOW = vec4f(.045, .045, .045, .130);
// From the roots to the tips, and the way to the tip of the thumb.
var<private> DX: vec4f; var<private> DY: vec4f; var<private> DZ: vec4f; var<private> THUMB: vec2f;
fn fingers(curl: vec4f, spread: f32) {
  let a = vec4f(.14, .00, -.14, -.27) * spread; let long = LEN * cos(curl * .95);
  DX = sin(a) * long; DY = cos(a) * long; DZ = LEN * sin(curl * .95);
  THUMB = turn2(vec2f(.440, .440) * (1. - .12 * close()), .20 * curl.x + .42 * close() - .14 * wide());
}
// Four limbs at once that bend towards the palm on their way.
fn limbs(p: vec3f, ax: vec4f, ay: vec4f, dx: vec4f, dy: vec4f, dz: vec4f, ra: vec4f, rb: vec4f) -> vec4f {
  let x = p.x - ax; let y = p.y - ay;
  let t = clamp((x * dx + y * dy + p.z * dz) / (dx * dx + dy * dy + dz * dz), vec4f(0), vec4f(1));
  let u = x - dx * t; let v = y - dy * t; let w = p.z - dz * t * t;
  return sqrt(u * u + v * v + w * w) - mix(ra, rb, t);
}
// The thumb: one limb that bows, from the ball at its root to the tip.
fn thumb(p: vec3f) -> f32 {
  let v = p - vec3f(.200, -.350, .040); let t = sat(dot(v.xy, THUMB) / dot(THUMB, THUMB)); let bow = .20 * t * (1. - t);
  return length(v - vec3f(THUMB * t + vec2f(THUMB.y, -THUMB.x) * bow, 0.)) - mix(.215, .126, sm(-.05, .85, t));
}
// A short wrist, flat and wide, with a round end.
fn wrist(p: vec3f) -> f32 {
  let d = vec2f(length(vec2f(max(abs(p.x) - .080, 0.), p.z)) - .135, abs(p.y + .64) - .18) + .130;
  return length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - .130;
}
var<private> web: f32;
fn hand(p: vec3f) -> f32 {
  let r = RAD + .010 * m.small;
  let f = limbs(p, KX, KY, DX, DY, DZ, r * 1.03, r * .96);
  let b = limbs(p, KX * .93, KY - LOW, WX - KX * .93, WY - KY + LOW, vec4f(0), vec4f(.130, .135, .135, .104), vec4f(.150, .150, .150, .162));
  let palm = smin(smin(smin(smin(b.x, b.y, .10), smin(b.z, b.w, .10), .10), wrist(p), .25), thumb(p), .13);
  let g = smin(smin(f.x, f.y, .022), smin(f.z, f.w, .022), .022);
  // Deep between two fingers that lie side by side.
  let e = abs(f.xyz - f.yzw); web = sm(.055, .0, min(e.x, min(e.y, e.z))) * sm(-.03, .05, palm - g);
  return smin(palm, g, .085);
}

// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);
// A line of the palm: part of a circle that thins out at both ends.
fn crease(p: vec2f, c: vec2f, r: f32, mid: f32, half: f32) -> f32 {
  let v = turn2(p - c, -mid); let a = atan2(v.y, v.x) / half;
  return exp(-abs(length(v) - r) / mix(.021, .007, sat(a * a))) * sm(1., .3, abs(a));
}

// How the left hand is held; the right one is its mirror. `at` is where the knuckles are.
struct Held { at: vec3f, r: mat3x3f }
fn held(other: f32) -> Held {
  let c = close(); let w = wide(); let b = beckon(); let s = squeeze();
  let tilt = .85 - .17 * w + .10 * b + .52 * c;
  let away = ry(2.72 * c) * rz(tilt);
  var heel = mix(vec3f(-.366, -.765, .50), vec3f(-.565, -.725, 1.05), c);
  heel += vec3f(.06 * s, .03 * s, 0.) + vec3f(-.025, .035, .0) * w + vec3f(.02, .015, .0) * b + vec3f(0., .10 * c, -.16 * c) * other;
  let tp = heel + away * vec3f(0, .70 * SIZE, 0);
  return Held(tp, away);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let all = squashed(at); let ps = px / BALL; var q = (all - MID) / BALL;
  q.x /= 1. - .035 * squeeze();
  fingers(vec4f(.13) + beckon() * vec4f(.34, .40, .45, .50) + .10 * close() - .12 * wide(), 1. + .14 * wide() - .55 * close());
  let r = length(q); let a = sat((1. - r) / ps + .5);
  let tilt = ry(m.look.x) * rx(m.look.y); let shift = vec3f(m.look.x, -m.look.y, 0.) * .11;

  // The hands, the front one first. One loop does it all, so that the solid is compiled
  // once: the shade on the ball, the way of the ray, the slope, and how deep the place lies.
  var hands = vec4f(0); var shade = 9.; var gap = 9.; let two = 2 + min(i32(m.res), 0);
  for (var i = 0; i < two; i++) {
    let side = vec3f(1. - 2. * f32(i), 1., 1.); let h = held(f32(i));
    // Into the measure of the left hand: turned back, mirrored, turned back again.
    let mid = h.at * side + shift; let d = ((vec3f(0, 0, -1) * tilt) * side) * h.r;
    let o = (((vec3f(all, mid.z + 1.2 * SIZE) - mid) * tilt) * side) * h.r / SIZE;
    let c = vec3f(.06, -.02, .0) - o; let far = dot(c, d);
    if (length(c - d * far) > 1.10) { continue; }
    let below = (((vec3f(0., .036 + .05 * close(), -1.2 * SIZE) * tilt) * side) * h.r) / SIZE;
    var t = far - 1.; var low = 9.; var at_low = t; var stage = 0; var valley = 0.; var n = vec3f(0); var open_ = 1.; var p = o + below;
    let steps = 52 + min(i32(m.res), 0);
    for (var k = 0; k < steps; k++) {
      let x = hand(p);
      if (stage == 0) { shade = min(shade, x * SIZE); stage = 1; }
      else if (stage == 1) {
        if (x < low) { low = x; at_low = t; valley = web; }
        t += x;
        if (x < .002 || t > far + 1. || k > 40) {
          if (x < .002) { low = -9.; }
          if (low * SIZE > px) { break; }
          t = at_low; stage = 2;
        }
      } else if (stage < 6) {
        let j = stage - 2; n += x * vec3f(f32(j == 0 || j == 3) - .5, f32(j == 2 || j == 3) - .5, f32(j == 1 || j == 3) - .5); stage += 1;
        if (stage == 6) { n = normalize(n); }
      } else { open_ = sat(x / .10); stage = 7; break; }
      let j = stage - 2;
      let e = vec3f(f32(j == 0 || j == 3) - .5, f32(j == 2 || j == 3) - .5, f32(j == 1 || j == 3) - .5) * .04;
      p = o + d * t + select(select(vec3f(0), e, stage > 1), n * .10, stage == 6);
    }
    if (stage < 7) { gap = min(gap, low * SIZE); continue; }
    let w = tilt * ((h.r * n) * side); p = o + d * t;
    // The palm: a hollow beside the ball of the thumb, and three lines.
    let bare = sm(.2, .7, n.z) * (1. - m.small); let g = p.xy - vec2f(-.03, -.27);
    let hollow = sm(.27, .42, length(p.xy - vec2f(.34, -.44))) * exp(-dot(g, g) / .06);
    let lines = max(crease(p.xy, vec2f(.34, -.44), .345, 2.62, .95), max(crease(p.xy, vec2f(.10, -1.02), .80, 1.80, .30), crease(p.xy, vec2f(-.13, .42), .50, -1.46, .50)));
    let v = -.04 - .14 * m.small + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.20, .98)) - .10 * sm(-.60, -1., all.y) - .20 * hollow * bare;
    var col = mix(mix(flesh(v), FOLD, .26 * lines * bare), FOLD, max(.75 * (1. - open_), .72 * valley));
    col = mix(col, FOLD, .80 * exp(-max(gap, 0.) / .035) * close());
    let cover = sat(.7 - low * SIZE / px) * (1. - hands.a);
    hands += vec4f(col, 1.) * cover; gap = min(gap, low * SIZE);
  }
  if (a <= 0. || hands.a >= 1.) { return hands; }

  if (r > .9999) { q *= .9999 / r; }
  let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
  let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
  var col = skin(q);
  if (p.z > 0.) {
    col = mix(col, face(blush(col, p.xy, .66 + .2 * joy()), p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z));
  }
  // The hands throw their shade down on the ball.
  col = mix(col, min(col, hex(0xB24C04u)), sm(.070 + .03 * m.small, -.02, shade) * (.70 + .20 * m.small - .25 * close()));
  return hands + vec4f(col, 1.) * a * (1. - hands.a);
}
