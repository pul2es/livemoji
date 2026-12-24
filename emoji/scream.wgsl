//! name: Screaming in fear
//! char: 😱
//! kind: free
//! turn: 0.34
//! zoom: 1.05
//! poke: squash=-1.0 hop=1.2 act=11

// The head; all that sits on it is measured in its radius.
const BALL = .925;
const MID = vec2f(.0, .085);
fn fright() -> f32 { return max(m.act, -.25) + .10 * m.warm; }
fn shiver() -> f32 { return (.010 * m.warm + .030 * max(m.act, 0.)) * sin(m.time * 47.); }
fn pose() -> mat3x3f { return ry(1.2 * shiver()) * rz(.6 * shiver()); }

// All colour has left the forehead: blue above, drained in the middle, yellow below.
fn pale_skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let warm_ = skin(q);
  if (y < -.32) { return warm_; }
  var c = mix(hex(0xA9C0F6u), hex(0x86A6F8u), sm(.05, .55, y));
  c = mix(c, hex(0x5E88F2u), sm(.45, 1., r) * .8);
  let rim = mix(hex(0x5D86DCu), hex(0x2F62E6u), sm(.10, .75, y));
  c = mix(c, rim, sm(.86, .94, r));
  let g = mix(hex(0xB4C8FCu), hex(0xF1F6FFu), sm(.30, .90, y));
  c = mix(c, g, sm(.016, -.016, r - .915) * sm(.02, .60, y) * mix(1., .75, sm(.4, .95, abs(q.x))));
  // A drained tone between, or blue and yellow would meet in grey.
  let mid = mix(hex(0xEFE3B4u), hex(0xDDB66Au), sm(.70, 1., r));
  c = mix(mid, c, sm(mix(-.02, .04, sm(.7, 1., r)), .34, y));
  return mix(warm_, c, sm(-.30, .12, y));
}

fn eye(p: vec2f) -> f32 {
  let s = select(1., -1., p.x < 0.); let k = 1. + .16 * fright();
  return ellipse(turn2(vec2f(p.x * s, p.y) - vec2f(.350, .178), -.18), vec2f(.254, .306) * k);
}
fn mouth(p: vec2f) -> f32 {
  let a = fright(); let h = .130 + .15 * a;
  let c = p - vec2f(0, -.455 - .04 * a); let w = .172 + .02 * a + .010 * c.y;
  return length(vec2f(c.x, max(abs(c.y) - h, 0.))) - w;
}
fn feat(p: vec2f) -> f32 { return min(eye(p) - .010 * m.small, mouth(p) - .010 * m.small); }
fn face(col0: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col0; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let above = sm(-.18, -.14, f.y);
  var col = col0; var fl = vec3f(0);
  if (eye(f) < mouth(f)) {
    // White eyes that bulge out of their sockets.
    col = mix(col, mix(hex(0x9C7A3Cu), hex(0x5D77B8u), sm(-.05, .30, f.y)), exp(-o / .030) * (.50 + .25 * gy));
    let at = f - par * .02; let e = eye(at);
    fl = mix(hex(0xC9D0DEu), hex(0xFDFDFDu), sm(.0, .110, -e - .035 * dot(g, up)));
    fl = mix(fl, hex(0x3D4660u), sm(-.022, -.004, d));
  } else {
    col += vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
    let at = f + par * .034; let deep = f + par * .11; let a = fright();
    fl = mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10));
    var c = mix(hex(0x3C0D04u), hex(0x8E3812u), sm(-.24, -.74, deep.y));
    let low = -.455 - .04 * a - (.130 + .15 * a) - .172;
    let t = ellipse(deep - vec2f(0, low + .004), vec2f(.140, .105) * (1. + .3 * a));
    var tc = mix(hex(0xA82432u), hex(0xE4606Au), sm(low - .02, low + .09, deep.y));
    c = mix(c, tc, sat(.5 - t / (px * 1.5)));
    c *= mix(.60, 1., sm(.0, .07, -mouth(f + par * .05 + up * .03)));
    fl = mix(fl, c, sat(.5 - (mouth(at) + .009) / px));
  }
  return mix(col, fl, sat(.5 - d / px));
}

// ---- The hands. x runs outwards from the middle of the face, y along the fingers;
// the origin lies between the knuckles.
const BASE = vec4f(-.156, -.053, .052, .112);
const TIPX = vec4f(-.186, -.060, .070, .192);
const TIPY = vec4f(.285, .350, .325, .230);
const RAD = vec4f(.0590, .0600, .0580, .0500);
fn fingers(p: vec2f) -> vec4f {
  let y0 = vec4f(-.08, -.08, -.08, -.36); let dx = TIPX - BASE; let dy = TIPY - y0;
  let t = clamp(((p.x - BASE) * dx + (p.y - y0) * dy) / (dx * dx + dy * dy), vec4f(0), vec4f(1));
  let x = p.x - BASE - dx * t; let y = p.y - y0 - dy * t;
  return sqrt(x * x + y * y) - RAD * (1.03 - .08 * t) + vec4f(0., 0., 0., .030) * (1. - t);
}
fn hand(p: vec2f) -> f32 {
  let f = fingers(p); let fd = min(min(f.x, f.y), min(f.z, f.w));
  let u = p.y + .50; let w = .147 + .056 * (u + sqrt(u * u + .010)) + .008 * sm(-.50, -.66, p.y);
  let back = box2(vec2f(p.x, p.y + .32), vec2f(w, .35), .10);
  // The thumb bends towards the chin and up again.
  let v = p - vec2f(.150, .045); let k = clamp(atan2(-v.y, -v.x), -.06, 1.15);
  let t = length(v + .488 * vec2f(cos(k), sin(k))) - mix(.055, .094, sat(k / 1.15));
  return smin(smin(fd, back, .05), t, .055) - .008 * m.small;
}
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);
const LEAN = .15;
fn in_hand(q: vec2f) -> vec2f {
  let c = q - vec2f(.24 * m.look.x + 1.4 * shiver(), -.04 * m.look.y);
  let p = vec2f(abs(c.x), c.y) - vec2f(.655 - .075 * fright(), -.342 - .03 * fright());
  return turn2(p, LEAN - .10 * fright());
}
fn see_hand(q: vec2f, px: f32) -> vec4f {
  let p = in_hand(q); let d = hand(p);
  if (d > px) { return vec4f(0); }
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * hand(p + e * .016); }
  g /= max(length(g), 1e-5);
  let thin = max(sm(-.12, .06, p.y), sm(-.12, -.27, p.x) * sm(-.50, -.20, p.y));
  let s = 1. - sat(-d / mix(.145, .066, thin)); let n = g * s * sqrt(s) * .97;
  let up = turn2(vec2f(0, 1), LEAN);
  var v = -.04 + .98 * sqrt(max(1. - dot(n, n), 0.)) + .22 * dot(n, up) - .10 * sm(-.25, -.70, p.y);
  var c = flesh(v);
  // Where two fingers touch, a narrow fold that runs out on the back of the hand.
  let f = fingers(p); let a = min(min(f.x, f.y), min(f.z, f.w));
  let b = min(max(min(f.x, f.y), min(f.z, f.w)), min(max(f.x, f.y), max(f.z, f.w)));
  c = mix(c, FOLD, .80 * exp(-max(b - a, 0.) / mix(.016, .030, m.small)) * sm(-.10, .02, p.y) * sm(.02, -.02, d));
  return vec4f(c, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let all = squashed(at); let ps = px / BALL; var q = (all - MID) / BALL;
  // Long in the jaw; the hands squeeze the cheeks.
  q.x /= 1. - .055 * sm(.05, -.80, q.y) - .07 * max(fright(), 0.) * bump(q.y + .42, .34);
  var out = vec4f(0);
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = pale_skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z)); }
    let sh = hand(in_hand(all + vec2f(0., .030)));
    col = mix(col, hex(0xB24C04u), sm(.070 + .03 * m.small, -.03, sh) * (.72 + .20 * m.small));
    out = vec4f(col, 1) * a;
  }
  let h = see_hand(all, px);
  return mix(out, vec4f(h.rgb, 1), h.a);
}
