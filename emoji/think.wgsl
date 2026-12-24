//! name: Thinking
//! char: 🤔
//! kind: free
//! turn: 0.36
//! zoom: 1.05
//! poke: squash=-1.5 hop=1.0 act=7 flip=1.7

// The head; all that sits on it is measured in its radius.
const BALL = .960;
const MID = vec2f(.015, .040);
fn pose() -> mat3x3f { return rz(-.03 * m.warm * sin(m.time * .8) - .05 * m.act) * rx(-.4 * max(m.look.y, 0.)); }

// Where the eyes glance: up and aside; after a click they roll over to the other side and back.
fn glance() -> vec2f {
  let f = m.flip; let a = select(0., sm(.04, .30, f) * sm(.86, .54, f), f < 1.);
  let t = mix(.62, 2.50, a) + .10 * m.warm * sin(m.time * .9);
  return vec2f(cos(t), sin(t));
}
fn jump() -> f32 { return max(m.act, -.25) + .12 * m.warm * sin(m.time * 1.3); }
fn eye(p: vec2f) -> vec2f {
  let g = glance(); let s = select(1., -1., p.x < 0.);
  return turn2(p - vec2f(.315 * s, .125) - g * vec2f(.066, .050), .10 * g.x);
}
fn eyes(p: vec2f) -> f32 { return ellipse(eye(p), vec2f(.112, .158)) - .014 * m.small; }
fn brows(p: vec2f) -> f32 {
  let j = jump(); let k = .010 * m.small;
  let up = arc(p, vec2f(.385, .270 + .09 * j), .275, .74, -.02, .045 + k, .014 + k);
  let low = arc(p, vec2f(-.255, -.060 - .06 * j), .440, .40, -.26, .042 + k, .015 + k);
  return min(up, low);
}
fn lips(p: vec2f) -> f32 {
  return arc(p, vec2f(.030 + .02 * m.act, -.640), .420, .50, .22 + .10 * m.act, .029 + .015 * m.small, .012 + .012 * m.small);
}
fn feat(p: vec2f) -> f32 { return min(min(eyes(p), brows(p)), lips(p)); }
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  // Three samples around the point give the slope; a loop that is not unrolled compiles faster.
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  // Strokes are shallow, the eyes are deep.
  let in_eye = sat(.5 - eyes(f) / px);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.014, .050, in_eye);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  fl *= 1. - .24 * m.small;
  let q = eye(at);
  fl = mix(fl, mix(hex(0x3A1902u), hex(0x945606u), sm(.10, -.18, q.y)), sm(.02, -.03, eyes(at)));
  fl = mix(fl, hex(0xFFF8E4u), sm(1.12, .80, length((q - vec2f(.034 * glance().x, .072)) / vec2f(.034, .041))) * (.95 - .80 * m.small));
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The hand, around the middle of its back.
struct Hand { turn: mat3x3f, c: vec3f, tap: f32 }
fn hand() -> Hand {
  // Two taps and a rest; the finger lifts off the chin and comes back.
  let x = m.time % 1.7;
  let tap = m.warm * (bump(x - .35, .10) + .8 * bump(x - .68, .10)) + .8 * max(m.act, 0.);
  let look = m.look * vec2f(.65, .40);
  return Hand(ry(look.x) * rx(look.y) * rz(.03 * m.warm * sin(m.time * .8 + 1.)),
    vec3f(-.455 + .30 * m.look.x, -.700 - .08 * m.look.y, .80), tap);
}
// Across each of the three curled fingers from -1 to 1.
fn knuckle(y: f32) -> f32 {
  let t = (y + .105) / .064; let v = t - 2. * clamp(round(t * .5), -1., 1.);
  return clamp(select(v, v * .4, abs(t) > 2.), -1., 1.);
}
// From 0 to 1 along a limb, easing into both ends: a hard end would show as a line of light.
fn along(x: f32) -> f32 { return x + .5 * (sqrt(x * x + .016) - x) - .5 * (x - 1. + sqrt((x - 1.) * (x - 1.) + .016)); }
fn flesh(p: vec3f, tap: f32) -> f32 {
  // The back of the hand, a little narrower at the wrist.
  let back = box3(p - vec3f(-.045 - .06 * p.y, -.058 + .9 * sq(p.x + .02) * sm(-.05, -.30, p.y), -.02), vec3f(.250, .275, .165), .165);
  // The thumb, bent back at the tip. Its width changes without a joint, or its light would show one.
  let ty = along((p.y - .04) / .46); let tw = ty * ty * (3. - 2. * ty);
  let thumb = length((p - vec3f(-.155 - .090 * tw, .04 + .46 * ty, .02 - .05 * tw)) * vec3f(1., .80, 1.)) - mix(.118, .068, tw);
  // The forefinger along the chin.
  let f0 = vec2f(.030, .115); let u = turn2(vec2f(1, 0), .235 + .30 * tap); let l = .575;
  let k = along(dot(p.xy - f0, u) / l); let kw = k * k * (3. - 2. * k);
  let mid = f0 + u * l * k + vec2f(-u.y, u.x) * .075 * k * (1. - k) * (1. - k);
  let finger = length(p - vec3f(mid, .02 + .10 * k * (1. - k))) - mix(.112, .063, kw) - .003 * bump(k - .55, .16);
  // Three fingers curl away: round knuckles at the side, their creases run out on the back.
  let v = knuckle(p.y);
  let round_ = .040 * (1. - sqrt(1.06 - v * v)) * sm(-.02, .20, p.x);
  let curl = box3(p - vec3f(.090 + .10 * p.y, -.092, -.045), vec3f(.165, .195, .120), .105) + round_;
  return smin(smin(smin(back, curl, .10), finger - .012 * m.small, .09), thumb - .012 * m.small, .16);
}
// Its outline without the small forms, for the shade it throws.
fn outline(p: vec2f, tap: f32) -> f32 {
  let f0 = vec2f(.030, .115); let f = seg(p, f0, f0 + turn2(vec2f(.52, 0), .235 + .30 * tap)) - .066;
  let t = seg(p, vec2f(-.17, .10), vec2f(-.235, .455)) - .070;
  return smin(smin(ellipse(p - vec2f(-.010, -.035), vec2f(.285, .290)), f, .10), t, .10);
}
fn see_hand(q: vec2f, px: f32, h: Hand) -> vec4f {
  let w = vec3f(q - h.c.xy, .5);
  if (abs(w.x - .13) > .60 || abs(w.y - .1) > .56) { return vec4f(0); }
  let o = w * h.turn; let dir = vec3f(0, 0, -1) * h.turn;
  let steps = 40 + min(i32(m.res), 0); let corners = 4 + min(i32(m.res), 0);
  var t = 0.; var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    let e = o + dir * t; let d = flesh(e, h.tap);
    if (d < near) { near = d; p = e; }
    if (d < .0006 || t > .95) { break; }
    t += max(d * .85, .001);
  }
  let a = sat(1. - (near - .0006) / px);
  if (a <= 0.) { return vec4f(0); }
  var g = vec3f(0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * flesh(p + e * .002, h.tap);
  }
  let n = h.turn * normalize(g); let edge = 1. - sat(n.z);
  // The same skin, a step lighter than the cheek behind it.
  let y = p.y; let up = n.y - .25 * n.x; let lit = dot(n, vec3f(-.20, .60, .775));
  var c = mix(hex(0xF59A0Cu), hex(0xFFB722u), sm(-.34, -.10, y)); c = mix(c, hex(0xFFC63Au), sm(-.16, .12, y));
  c = mix(c, hex(0xFFED9Au), sm(.62, .99, lit) * sm(-.26, .12, y) * .95);
  c = mix(c, hex(0xF29008u), sm(-.05, -.75, up) * .80);
  c = mix(c, hex(0xDC7604u), sm(.42, 1., edge) * mix(.90, .62, sm(-.2, .7, up)));
  let v = abs(knuckle(y));
  c = mix(c, hex(0xC86204u), sm(.55, 1., v) * sm(.02, .22, p.x) * sm(.03, -.02, y) * .55 * (1. - m.small));
  return vec4f(c, a);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let q0 = (squashed(at) - MID) / BALL; let ps = px / BALL; var q = q0;
  var out = vec4f(0); let h = hand();
  let r = length(q); let a = sat((1. - r) / ps + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1), sm(0., .12, p.z)); }
    // The hand throws its shade down on the chin.
    let u = vec3f(q0 + vec2f(-.034, .060) - h.c.xy, 0.) * h.turn; let sh = outline(u.xy, h.tap);
    col = mix(col, hex(0xC45C08u), sm(.095, -.03, sh) * (.60 + .25 * m.small));
    col = mix(col, hex(0x7A2E10u), sm(.035 + .03 * m.small, -.03, sh) * .60);
    out = vec4f(col, 1) * a;
  }
  let g = see_hand(q0, ps, h);
  return mix(out, vec4f(g.rgb, 1), g.a);
}
