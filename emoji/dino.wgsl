//! name: T-Rex
//! char: 🦖
//! kind: free
//! zoom: 1.06
//! turn: 0.40
//! poke: squash=-.7 flip=2.0

// The roar: how wide the jaw stands open. While it lasts the feet stamp in turn.
fn roar() -> f32 { return sm(.04, .20, m.flip) * sm(.92, .66, m.flip); }
fn pose() -> mat3x3f { return rz(-.07 * roar() + .012 * roar() * sin(m.flip * 90.)) * ry(-.14) * rx(.09); }

// ---- Worked out once a sample. It looks to the left; its own x runs forwards.
var<private> nod: vec2f;    // cosine and sine of the head's turn
var<private> gape: vec2f;   // and of the jaw's
var<private> open_: f32;
var<private> shake: f32;
var<private> neck: vec2f;   // where the head sits
var<private> tail_: vec3f;  // the tip of the tail
var<private> lift: vec2f;   // near and far foot
fn ready() {
  open_ = roar(); let breath = m.warm * sin(m.time * 2.6);
  let a = -.10 + .40 * open_ + .035 * breath - .10 * m.look.y; nod = vec2f(cos(a), sin(a));
  let b = .035 + .58 * open_ + .05 * open_ * sin(m.flip * 85.); gape = vec2f(cos(b), sin(b));
  neck = vec2f(.345 - .02 * open_, .505 + .010 * breath + .015 * open_);
  let w = m.warm * m.time * 2.9;
  tail_ = vec3f(-.985 + .02 * m.warm * cos(w), .170 + .075 * m.warm * sin(w) + .06 * open_, .22 * m.warm * sin(w * .5));
  shake = open_ * sin(m.flip * 100.) + .25 * breath;
  let s = sin(m.flip * TAU * 3.5) * open_; lift = max(vec2f(s, -s), vec2f(0)) * .13;
}

// ---- Trunk: two bent lines, neck to hip and hip to tail, both at once.
const HIP = vec2f(-.220, -.060);
struct Trunk { d: f32, u: f32, back: f32 }   // u: 0 at the head, 1 at the hip, 2 at the tip
fn trunk(p: vec3f) -> Trunk {
  let ax = vec2f(neck.x + .020, HIP.x); let ay = vec2f(neck.y - .040, HIP.y);
  let bx = vec2f(.215, -.560); let by = vec2f(.085, -.170);
  let cx = vec2f(HIP.x, tail_.x); let cy = vec2f(HIP.y, tail_.y);
  let ux = bx - ax; let uy = by - ay; let vx = ax - 2. * bx + cx; let vy = ay - 2. * by + cy; let dx = ax - p.x; let dy = ay - p.y;
  var t = clamp(((p.x - ax) * (cx - ax) + (p.y - ay) * (cy - ay)) / ((cx - ax) * (cx - ax) + (cy - ay) * (cy - ay)), vec2f(0), vec2f(1));
  t.y = sat((p.x - HIP.x) / (tail_.x - HIP.x));   // its x runs nearly evenly
  for (var i = 0; i < 2 + min(i32(m.res), 0); i++) {
    let ex = dx + t * (2. * ux + vx * t); let ey = dy + t * (2. * uy + vy * t); let wx = 2. * (ux + vx * t); let wy = 2. * (uy + vy * t);
    let ww = wx * wx + wy * wy; t = clamp(t - (ex * wx + ey * wy) / max(ww + 2. * (ex * vx + ey * vy), .4 * ww), vec2f(0), vec2f(1));
  }
  let ex = -(dx + t * (2. * ux + vx * t)); let ey = -(dy + t * (2. * uy + vy * t)); let wx = ux + vx * t; let wy = uy + vy * t;
  let ez = vec2f(p.z, p.z - tail_.z * t.y * t.y);
  let s = t.y; let breath = 1. + .025 * m.warm * sin(m.time * 2.6);
  let r = vec2f((mix(.142, .258, sm(.0, .74, t.x)) - .020 * sm(.5, 1., t.x)) * breath, mix(.238, .012, pow(s, 1.4) * (1.32 - .32 * s)));
  let l = sqrt(ex * ex + ey * ey + ez * ez * vec2f(1.30, mix(1.30, 1., sat(2. * s)))); let ww = sqrt(wx * wx + wy * wy);
  // The rib cage hangs deeper than the back is high.
  let side = (wx * ey - wy * ex) / (ww * max(l, vec2f(.02)));
  let d = l - r * (1. + vec2f(.16 * sm(.05, .55, t.x) * sm(1.1, .7, t.x), 0.) * max(side, vec2f(0)) * side);
  let one = d.x < d.y; let up = -side * l / r;
  return Trunk(min(d.x, d.y), select(1. + t.y, t.x, one), select(up.y, up.x, one));
}

// ---- Head, in its own place: x along the muzzle from the joint of the neck.
const LARGE = 1.07;
fn in_head(p: vec3f) -> vec3f { let v = (p.xy - neck) / LARGE; return vec3f(nod.x * v.x + nod.y * v.y, nod.x * v.y - nod.y * v.x, p.z / LARGE); }
const HINGE = vec2f(.090, -.075);
fn in_jaw(h: vec3f) -> vec3f { let v = h.xy - HINGE; return vec3f(gape.x * v.x - gape.y * v.y, gape.x * v.y + gape.y * v.x, h.z); }
fn lip(x: f32) -> f32 { return -.096 + .42 * sq(x - .44); }
// A row of small pointed teeth: x along, y from the root, z from the gum line.
fn teeth(x: f32, y: f32, z: f32, long: f32) -> f32 {
  let w = .0430; let i = clamp(round(x / w), 1., 6.); let k = sat(y / long);
  return max((length(vec2f(x - i * w, (z + .020 * (1. - k)) * 1.2)) - .0185 * (1. - pow(k, 1.7)) - .001) * .8, max(y - long, -.02 - y));
}
// A round stick between two joints.
fn stick(p: vec3f, a: vec3f, b: vec3f, ra: f32, rb: f32) -> f32 { let d = b - a; let t = sat(dot(p - a, d) / dot(d, d)); return length(p - a - d * t) - mix(ra, rb, t * t * (3. - 2. * t)); }
// Skin, teeth, the soft inside of the mouth.
fn head(p: vec3f) -> vec3f {
  let h = in_head(p); let j = in_jaw(h); let s = clamp((h.x - .36) / .21, -1., 1.); let az = abs(h.z);
  let skull = ellipsoid(h - vec3f(.110, -.004, 0), vec3f(.200, .146, .160));
  let v = h - vec3f(.360, .004 - .030 * s, 0.);
  let snout = box3(vec3f(v.x, v.y / (1. - .16 * s), v.z), vec3f(.235, .142, .126 - .030 * s), .122 - .030 * s);
  var top = smin(skull, snout, .14);
  // Ridges: over the eye and over the nostril.
  top = smin(top, stick(vec3f(h.xy, az), vec3f(.130, .124, .100), vec3f(.268, .130, .094), .016, .034), .050);
  top = smin(top, ellipsoid(vec3f(h.x - .535, h.y - .066, az - .045), vec3f(.046, .030, .036)), .06);
  top = smax(top, lip(h.x) - h.y, .022);
  let cheek = ellipsoid(h - vec3f(.045, -.050, 0), vec3f(.150, .165, .150));
  let js = clamp((j.x - .25) / .22, -1., 1.);
  let low = box3(j - vec3f(.232, -.090 + .018 * js, 0.), vec3f(.250, .078 - .020 * js, .104 - .028 * js), .064 - .012 * js);
  // Lips in front, one cheek behind.
  let skin = smin(smin(top, cheek, .05), smin(low, cheek, .10), mix(.004, .10, sm(.17, -.02, h.x)));
  let edge = .096 - .030 * s;
  let up = teeth(h.x - .258, lip(h.x) - h.y + .004, az - edge, .050);
  let down = teeth(j.x - .150, j.y + .020, az - .062 + .022 * js, .030);
  // Between the open jaws hangs the dark of the throat; the tongue lies in the lower one.
  let mid = vec2f(gape.x + 1., -gape.y) * inverseSqrt(2. + 2. * gape.x);
  let g = vec2f(dot(h.xy - HINGE, mid), dot(h.xy - HINGE, vec2f(-mid.y, mid.x)));
  let soft = smin(ellipsoid(j - vec3f(.200, -.024, 0.), vec3f(.170, .030, .058)), ellipsoid(vec3f(g.x - .120, g.y, h.z), vec3f(.125, .030 + .22 * gape.y, .062)), .015);
  return vec3f(skin, min(up, down), soft) * LARGE;
}

// ---- Legs and arms: each half of space holds one of either. In w how far the claws are.
fn leg(p: vec3f) -> vec2f {
  // A stride: the far leg reaches forward, the near one pushes off behind.
  let far_ = p.z < 0.; let u = select(lift.x, lift.y, far_); let q = vec3f(p.xy, abs(p.z) - .180);
  let knee = vec3f(select(vec2f(.020, -.430), vec2f(.300, -.375), far_) + vec2f(.4, .6) * u, .0);
  let heel = vec3f(select(vec2f(-.250, -.650), vec2f(.165, -.655), far_) + vec2f(.0, .9) * u, .015);
  let ball = vec3f(select(vec2f(-.170, -.875), vec2f(.275, -.875), far_) + vec2f(.0, 1.) * u, .045);
  let hip = vec2f(-.205, -.095); let way = normalize(hip - knee.xy); let v0 = q.xy - mix(hip, knee.xy, .40);
  let o = vec2f(way.y * v0.x - way.x * v0.y, dot(way, v0));
  let thigh = ellipsoid(vec3f(o.x * (1. - .70 * o.y), o.y, q.z), vec3f(.200, .310, .135));
  var d = smin(thigh, stick(q, knee, heel, .102, .054), .13);
  d = smin(d, stick(q, heel, ball, .054, .066), .035) - .016 * m.small;
  // Three toes on the ground, one of them picked by its angle.
  let v = q - ball - vec3f(-.010, -.012, 0.); let a = clamp(round(atan2(v.z, v.x) / .70), -1., 1.) * .70; let t = turn2(v.xz, -a);
  let w = vec3f(t.x, v.y, t.y);
  d = smin(d, stick(w, vec3f(.0), vec3f(.180, -.016, 0.), .052, .040), .025);
  return vec2f(d, stick(w, vec3f(.196, -.006, 0.), vec3f(.275, -.040, 0.), .030, .004));
}
fn arm(p: vec3f) -> vec2f {
  let far_ = p.z < 0.; let a = shake * select(.16, -.16, far_) + select(0., .20, far_) + .22 * open_;
  let q = vec3f(turn2(p.xy - vec2f(.270, .060), -a), abs(p.z) - .195);
  let elbow = vec3f(.040, -.150, .030); let hand = vec3f(.200, -.150, .020);
  var d = smin(stick(q, vec3f(-.02, .03, -.04), elbow, .070, .040), stick(q, elbow, hand, .040, .027), .03);
  // Two fingers.
  let v = q - hand; let s = select(-1., 1., v.y > -.45 * v.x);
  let k = vec3f(.050, -.022 + .034 * s, .008 * s);
  d = smin(d, stick(v, vec3f(0), k, .024, .017), .012);
  return vec2f(d, stick(v, k * 1.15, k + vec3f(.030, -.024 + .010 * s, 0.), .013, .002));
}
// What was near at the last look: skin, ivory, soft inside, 0 on a limb; then the place on the trunk.
var<private> near: vec4f;
var<private> place: vec3f;   // u, back, 1 on the head
fn map(p0: vec3f) -> f32 {
  let p = vec3f(-p0.x, p0.yz); let t = trunk(p); let h = head(p); let l = leg(p); let a = arm(p);
  let trunk_ = smin(t.d, h.x, .27); let limbs = min(l.x, a.x);
  let skin = min(smin(trunk_, l.x, .040), smin(trunk_, a.x, .025));
  near = vec4f(skin, min(min(h.y, l.y), a.y), h.z, sm(.0, .05, limbs - trunk_)); place = vec3f(t.u, t.back, h.x - min(t.d, limbs));
  // Whatever stands in the other half is at least this far.
  return min(min(near.x, min(near.y, near.z)), abs(p.z) + .04);
}

// ---- Colour.
fn green(v: f32) -> vec3f {
  var c = mix(hex(0x11391Au), hex(0x1F5E1Cu), sm(.02, .26, v)); c = mix(c, hex(0x35801Eu), sm(.20, .46, v));
  c = mix(c, hex(0x62AB2Au), sm(.40, .68, v)); c = mix(c, hex(0x93C93Cu), sm(.62, .84, v)); return mix(c, hex(0xC4E469u), sm(.80, 1., v));
}
fn pale(v: f32) -> vec3f {
  var c = mix(hex(0x3F5418u), hex(0x7E9A36u), sm(.02, .30, v)); c = mix(c, hex(0xB9C765u), sm(.24, .54, v));
  return mix(c, hex(0xEDEBAEu), sm(.48, .92, v));
}
fn paint(p: vec3f, nl: vec3f, by: vec4f, at: vec3f, ao: f32, px: f32) -> vec3f {
  let n = to_world(nl); let edge = 1. - sat(n.z); let r = reflect(vec3f(0, 0, -1), n); let fine = 1. - m.small;
  let q = vec3f(-p.x, p.yz); let h = in_head(q);
  let v = .04 + .42 * n.z + .52 * n.y - .18 * n.x + .06 * p.y - .08 * step(p.z, -.02);
  if (by.z < min(by.x, by.y)) {
    var c = mix(hex(0x5E0F1Eu), hex(0xD4506Au), sm(.1, .75, v)); c = mix(c, hex(0xF58CA0u), sm(.7, 1., v));
    let j = in_jaw(h); c = mix(c, mix(hex(0x3C0710u), hex(0x8E1E30u), sm(.12, .26, j.x)), sm(.000, .022, j.y));
    return c * mix(vec3f(.4, .3, .3), vec3f(1), ao);
  }
  if (by.y < by.x) {
    let on_head = step(at.z, .0) * step(0., q.y);
    var c = mix(hex(0xA39470u), hex(0xF1EBD6u), sm(-.05, .45, v)); c = mix(c, hex(0xFFFDF3u), sm(.4, .8, v));
    c = mix(mix(hex(0x2A2A22u), hex(0xA39C84u), sm(.2, .95, v)), c, on_head);
    return c * mix(vec3f(.52, .48, .40), vec3f(1), ao);
  }
  let on_head = sm(.09, -.09, at.z);
  let grain = noise(p.xy * vec2f(96., 96.) + p.z * 40.) - .5;
  var c = green(v + .026 * grain * fine);
  // Pale from the throat along the belly to the tail.
  let chin = mix((q.y - neck.y) / LARGE, h.y + .35 * (h.x - .3) * open_, sm(-.05, .20, h.x));
  let under = by.w * mix(sm(-.08, -.50, at.y) * sm(2., 1.75, at.x), 1., on_head) * sm(-.145, -.235, chin);
  c = mix(c, pale(v + .12), under);
  // Soft stripes that run out downwards.
  let wave = cos((at.x - 1.) * select(16.5, 17., at.x > 1.) + 3.3) - (1.24 - 1.50 * at.y);
  let stripe = by.w * sm(-.05, .55, wave) * (1. - on_head) * sm(1.92, 1.7, at.x) * sm(.08, .2, at.x);
  c = mix(c, green(v * .50 - .06), .80 * stripe * (1. - .5 * m.small));
  c = mix(c, hex(0x1A4A14u), .45 * pow(edge, 3.) * mix(1., .4, sm(-.4, .7, n.y)));
  // Where the back turns to the sky it takes a yellow light.
  c = mix(c, hex(0xD3E85Eu), .42 * pow(edge, 1.6) * sm(.35, .95, n.y) * (1. - .6 * stripe));
  let sheen = lamp(r, normalize(vec3f(-.34, .76, .56)), vec2f(.28, .16), .34);
  c = mix(c, hex(0xD8F08Au), .34 * sheen);
  c *= mix(vec3f(.42, .46, .36), vec3f(1), ao);
  if (h.x > .0 && on_head > .5) {
    // Nostril, eye with its lid.
    c = mix(c, hex(0x123008u), .85 * sm(.008, -.004, ellipse(turn2(h.xy - vec2f(.535, .062), .5), vec2f(.019, .011))) * fine);
    let e = h.xy - vec2f(.200, .082); let d = length(e / vec2f(1.05, 1.)) - .046 - .016 * m.small;
    c = mix(c, hex(0x143A0Eu), .55 * sm(.020, .0, d));
    var b = mix(hex(0x0A0705u), hex(0x7A4A12u), sm(.012, -.034, e.y) * sm(-.002, -.018, d));
    b = mix(b, hex(0x060404u), max(sm(.026, .018, length(e - vec2f(.004, .0))), m.small));
    b = mix(b, hex(0xFFFFFFu), sm(.0135, .0095, length(e - vec2f(.014, .017))) * fine);
    c = mix(c, b, sat(.5 - d / px));
  }
  return c;
}

// How open the first sample of a pixel found the point it hit, and how far that lay.
var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  ready();
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.1)); let d = to_local(vec3f(0, 0, -1));
  // One loop for all: first a beam as wide as the pixel, which its samples share, then
  // the ray, then looks around the point for its slope and how open it lies. So the
  // shape is compiled only once.
  var t = max(spot.start, 0.); var beam = spot.start < 0. && m.grid > 1.; let r = spot.r * 1.15;
  let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 1.1));
  var hit = false; var at_ = vec3f(0); var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; var j = -1; var looks = 8; var by = vec4f(0); var pl = vec3f(0);
  for (var i = 0; i < 100 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((j + 3) >> 1u) & 1, (j >> 1u) & 1, j & 1)) * 2. - 1.;
    let l = f32(j - 3); let far = .010 * l * l + .01;
    let h = map(select(select(o, mid, beam) + d * t, at_ + select(n * far, e * .0010, j < 4), j >= 0));
    if (j < 0) {
      if (beam) {
        if (h * .97 - r < .003) { beam = false; spot.start = t; } else { t += h * .97 - r; if (t > 2.) { spot.start = 9.; break; } }
      } else if (h < clamp(px * .35, .0006, .002) || (i > 86 && h < .004)) {
        hit = true; j = 0; at_ = o + d * t; if (abs(t - air.y) < .02) { looks = 4; }
      } else { t += h * .97; if (t > 2. || i > 87) { break; } }
    } else {
      if (j < 4) { g += e * h; if (j == 3) { n = normalize(g); by = near; pl = place; } } else { ao += max(far - h, 0.) * k; k *= .62; }
      j++; if (j >= looks) { break; }
    }
  }
  if (!hit) { return vec4f(0); }
  if (looks == 8) { air = vec2f(sat(1. - 2.8 * ao), t); }
  return vec4f(paint(at_, n, by, pl, air.x, px), 1.);
}
