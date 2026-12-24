//! name: See-no-evil monkey
//! char: 🙈
//! kind: free
//! zoom: 1.03
//! turn: 0.32
//! poke: squash=-1.2 hop=.4 flip=2.0

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// The click: the fingers part, an eye looks out, and they shut again fast.
var<private> peep: f32;
fn shy() -> f32 { return m.warm * sin(m.time * 1.7); }
fn pose() -> mat3x3f { return rz(.045 * shy()); }

fn fur(v: f32) -> vec3f {
  var c = mix(hex(0x3E1F0Du), hex(0x6E421Fu), sm(.0, .30, v)); c = mix(c, hex(0x9C6A39u), sm(.22, .58, v));
  c = mix(c, hex(0xBD8A50u), sm(.50, .82, v)); return mix(c, hex(0xD6AB72u), sm(.80, 1.02, v));
}
fn bare(v: f32) -> vec3f {
  var c = mix(hex(0x9A5A34u), hex(0xCB9064u), sm(.0, .30, v)); c = mix(c, hex(0xE8BF94u), sm(.22, .58, v));
  c = mix(c, hex(0xF6D9B4u), sm(.50, .84, v)); return mix(c, hex(0xFEECD2u), sm(.82, 1.02, v));
}
fn hairs(p: vec2f) -> f32 { return 1. + .075 * (noise(p) - .5) * (1. - m.small); }
const FOLD = vec3f(.47, .23, .11);

// Where the ray of this pixel meets the height z over the plane of the face.
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return -.06 + .92 * max(w.z, 0.) + .34 * w.y - .06 * w.x;
}
fn lay(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(c, 1.) * k + a * (1. - k); }
fn dim(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(mix(a.rgb, c * a.a, k), a.a); }

// An oval as a cushion: distance and slope, steep over the outer part.
fn oval(p: vec2f, r: vec2f, sharp: f32) -> vec3f {
  let k = length(p / r); let g = normalize(p / (r * r) + vec2f(0, 1e-5));
  return vec3f(ellipse(p, r), g * pow(min(k, 1.), sharp) * .97);
}
fn head(p: vec2f) -> f32 {
  return smin(ellipse(p - vec2f(0, .130), vec2f(.735, .715)), ellipse(p - vec2f(0, -.330), vec2f(.600, .530)), .20);
}

fn face(c0: vec3f, p: vec2f, up: vec2f, px: f32) -> vec3f {
  var c = c0; let a = vec2f(abs(p.x), p.y);
  // Bare skin around the eyes and over the muzzle.
  let patch_ = smin(ellipse(a - vec2f(.250, .100), vec2f(.330, .345)), ellipse(p - vec2f(0, -.430), vec2f(.500, .460)), .12);
  c = mix(c, FOLD, .45 * exp(-max(patch_, 0.) / .030));
  var v = .74 - .30 * sm(-.10, .0, patch_);
  let mz = oval(up - vec2f(0, -.485), vec2f(.430, .395), 2.2);
  v = mix(v, light(mz.yz) * .95 - .02, sm(.02, -.14, mz.x)) - .26 * m.small;
  c = mix(c, bare(v), sat(.5 - patch_ / px));
  // The chin turns under.
  c = mix(c, hex(0xA8643Cu), .75 * sm(-.075, .0, head(p)) * sm(-.45, -.70, p.y));
  // Nostrils.
  let u = vec2f(abs(up.x), up.y);
  let n = ellipse(turn2(u - vec2f(.062, -.290), .45), vec2f(.026, .038) * (1. + .35 * m.small));
  c = mix(c, bare(1.), bump(n - .016, .014) * sm(-.29, -.34, up.y) * .8);
  c = mix(c, hex(0x3A170Au), sat(.5 - n / px) * (1. - .7 * m.small));
  // A small open smile.
  let w = .200 + .02 * peep + .04 * m.small; let x = min(u.x / w, 1.);
  let top = -.520 + .075 * x * x; let low = -.520 + .075 * x * x - .110 * (1. - x * x) * (1. + .3 * peep) - .02 * m.small;
  let d = smax(max(up.y - top, low - up.y) , u.x - w, .02) * .8;
  c = mix(c, bare(1.), bump(low - .022 - up.y, .018) * sm(1., .6, x) * .8);
  c = mix(c, bare(.30), exp(-max(d, 0.) / .014) * .5);
  var mc = mix(hex(0x32080Au), hex(0x5E1A18u), sm(-.53, -.60, up.y));
  let tongue = ellipse(up - vec2f(0, -.655), vec2f(.120, .065));
  mc = mix(mc, mix(hex(0xC23A48u), hex(0xF07F86u), sm(-.65, -.60, up.y)), sat(.5 - tongue / px));
  return mix(c, mc, sat(.5 - d / px));
}
fn eye(c0: vec3f, p: vec2f, px: f32) -> vec3f {
  let e = p - vec2f(.262, .175); let d = ellipse(e, vec2f(.150, .165));
  var c = mix(hex(0xFFFFFFu), hex(0xC9BBB4u), sm(-.05, .0, d) * .8 + .2 * sm(0., .16, e.y));
  let i = e - vec2f(-.010 + .030 * sin(m.flip * 30.), -.004); let l = length(i);
  c = mix(c, mix(hex(0x9A5A24u), hex(0x4A220Cu), sm(-.07, .06, i.y)), sat(.5 - (l - .092) / px));
  c = mix(c, hex(0x160803u), sat(.5 - (l - .052) / px));
  c = mix(c, vec3f(1), sat(.5 - (length(i - vec2f(-.030, .036)) - .021) / px));
  return mix(mix(c0, FOLD, .5 * exp(-max(d, 0.) / .02)), c, sat(.5 - d / px));
}

// ---- A hand in its own space: fingers up, the thumb at +x, the wrist at the foot.
// Fore, middle, ring, little finger: root, length, lean, radius at root and tip.
const RX = vec4f(.176, .058, -.062, -.174); const RY = vec4f(.030, .055, .040, .000);
const LEN = vec4f(.330, .375, .345, .265); const LEAN = vec4f(.045, .015, -.020, -.060);
const R0 = vec4f(.070, .071, .069, .062); const R1 = vec4f(.061, .063, .060, .052);
fn hand(base: vec4f, p: vec2f, open_: f32, px: f32) -> vec4f {
  if (max(abs(p.x) - .52, abs(p.y) - .60) > 0.) { return base; }
  let a = LEAN + open_ * vec4f(.33, .32, -.36, -.42);
  let x = p.x - RX; let y = p.y - RY; let s = sin(a); let c = cos(a);
  let along = clamp((x * s + y * c) / LEN, vec4f(0), vec4f(1)); let r = mix(R0, R1, along) + .004 * m.small;
  let ex = x - along * LEN * s; let ey = y - along * LEN * c;
  let d = sqrt(ex * ex + ey * ey) - r;
  let near = min(min(d.x, d.y), min(d.z, d.w));
  let palm = box2(p - vec2f(.004, -.110), vec2f(.242 - .11 * sm(.12, -.34, p.y), .215), .10);
  // The thumb lies beside the palm.
  let ta = vec2f(.170, -.130); let tv = vec2f(.150, .195);
  let tk = sat(dot(p - ta, tv) / dot(tv, tv)); let te = p - ta - tv * tk; let td = length(te) - mix(.084, .062, tk);
  let flat_ = smin(near, palm, .07); let all = min(flat_, td);
  if (all > .16) { return base; }
  var o = dim(base, FOLD, .62 * exp(-max(min(all, 1.), 0.) / mix(.040, .06, m.small)));
  if (all > px) { return o; }
  // Thumb.
  var tc = bare(light(te / mix(.084, .062, tk) * .92));
  tc = mix(tc, FOLD, .70 * exp(-max(min(palm, near), 0.) / .020));
  o = lay(o, tc, sat(.5 - td / px));
  // The back of the hand, then the fingers growing out of it over the knuckles.
  let one = vec4f(d == vec4f(near)); let pick = one / max(dot(one, vec4f(1)), 1.);
  let grow = sm(-.03, .13, p.y) * sm(.030, -.015, near);
  let nf = vec2f(dot(ex, pick), dot(ey, pick)) / dot(r, pick); let kf = min(length(nf), 1.);
  let np = vec2f(clamp((p.x - .004) / (.250 - .10 * sm(.12, -.34, p.y)), -1., 1.), 0.);
  let n = mix(np * np.x * np.x * .96, nf * kf * .93, grow);
  var v = light(n) * .94 + .10 * m.small - .12 * sm(.18, .45, p.y);
  v += .10 * bump(p.y - .055, .07) * (1. - kf * kf) - .36 * sm(-.02, -.34, p.y);
  v -= .07 * grow * bump(dot(along, pick) - .50, .035) * (1. - m.small);
  let next = min(min(select(d.x, 9., one.x > 0.), select(d.y, 9., one.y > 0.)), min(select(d.z, 9., one.z > 0.), select(d.w, 9., one.w > 0.)));
  var h = mix(bare(v), hex(0xBC7448u), .40 * sm(-.020, .0, flat_));
  h = mix(h, FOLD, .85 * exp(-max(next - near, 0.) * .5 / mix(.012, .020, m.small)) * sm(.02, .14, p.y));
  return lay(o, h, sat(.5 - flat_ / px));
}
// The forearm in the same space; its fur ends in soft tufts over the wrist.
fn arm(base: vec4f, p: vec2f, foot: f32, px: f32) -> vec4f {
  let x = p.x - .01; let t = sm(-.20, -.95, p.y);
  let w = mix(.142, .180, t); let far = max(-.20 - p.y, 0.); let bend = -(.17 + .09 * far) * far;
  let s = (x - bend) / w;
  let tuft = .060 * (1. - abs(sin(s * 3.6 + .5))) + .026 * (1. - abs(sin(s * 8.3 + 1.1)));
  let top = p.y - (-.262 + tuft - .05 * s * s);
  let d = max(max(abs(s) - 1., 0.) * w + min(abs(s) - 1., 0.) * w, max(top * .6, -.965 - foot));
  if (d > .10) { return base; }
  var o = dim(base, FOLD, .55 * exp(-max(d, 0.) / .022));
  var v = light(vec2f(s * .97, .0)) * 1.02 - .08;
  v -= .20 * sm(-.45, -1., foot); v += .06 * bump(top + .05, .05);
  // Fine hairs let the hand shine through at the edge.
  return lay(o, fur(v) * hairs(vec2f((s + .5 * p.y) * 12., p.y * 9.)), sat(.5 - d / px) * sm(.004, -.022, top));
}

fn render(at: vec2f, px: f32) -> vec4f {
  peep = hold(.06, .16, .50, .58);
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  var o = vec4f(0);
  // Ears.
  let b = under(q, -.18); let s0 = select(-1., 1., b.x > 0.);
  let e = vec2f(b.x * s0, b.y) - vec2f(.745, .230); let er = oval(e, vec2f(.225, .255), 3.);
  if (er.x < px) {
    var c = fur(light(vec2f(er.y * s0, er.z)));
    let i = ellipse(e - vec2f(-.020, -.005), vec2f(.150, .180));
    c = mix(c, mix(hex(0xA05C40u), hex(0xEDB998u), sm(.02, -.11, i) * sm(.30, -.10, e.y + .4 * e.x)), sat(.5 - i / (px + .012)));
    o = lay(o, c, sat(.5 - er.x / px));
  }
  // The head: round towards its outline.
  let p = under(q, .0); let d = head(p);
  o = dim(o, FOLD, .6 * exp(-max(d, 0.) / .035));
  if (d < px) {
    let k = vec2f(p.x / .735, (p.y - .0) / .845); let l = min(length(k), 1.);
    let n = k * l * .95;
    var c = fur(light(n) + .02) * hairs(vec2f(atan2(p.x, p.y + .6) * 52. + 7., length(p) * 4.));
    c = face(c, under(q, .22), under(q, .36), px);
    if (peep > 0.) { c = eye(c, under(q, .28), px); }
    o = lay(o, c, sat(.5 - d / px));
  }
  // Both hands with their arms.
  let g = under(q, .40);
  for (var i = 0; i < 2 + min(i32(m.res), 0); i++) {
    let s = select(1., -1., i == 1); let f = select(.0, 1., i == 0);
    let c = vec2f(.375 + .05 * peep * (1. - f), -.045 - peep * mix(.05, .085, f) - .010 * abs(shy()));
    let h = turn2(vec2f(g.x * s, g.y) - c, -.235 - .03 * shy() * s);
    o = hand(o, h, peep * f, px);
    o = arm(o, h, q.y, px);
  }
  return o;
}
