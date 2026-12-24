//! name: Melting face
//! char: 🫠
//! kind: free
//! turn: 0.30
//! zoom: 1.05
//! idle: 1.0
//! poke: squash=-1.0 act=3 flip=1.9

// How far it has sunk after a click; it comes back like jelly.
fn slump() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  let t = max(f - .42, 0.);
  return sm(0., .34, f) * select(1., exp(-t * 8.) * cos(t * 19.) * mix(1., .40, sm(.0, .1, t)) * sm(.58, .40, t), t > 0.);
}
const SEEN = .52;    // how far from above it is seen
const FLOOR = -.425;
const R0 = .860;
var<private> low_: f32;
var<private> tall: f32;
var<private> wide: f32;
var<private> mid: vec3f;
fn set_up() {
  low_ = slump() + .05 * m.warm * sin(m.time * 1.1) - .05 * m.act;
  tall = 1. - .36 * low_; wide = 1. - .10 * low_;
  mid = vec3f(-.020 + .015 * m.warm * sin(m.time * .9), .610 * (1. - .66 * low_), 0.);
}
fn pose() -> mat3x3f { return rx(SEEN - .65 * m.look.y); }
// Two thick drops that run down the sides of the head, on its round surface.
fn runs(n: vec3f) -> vec2f {
  let s = .05 * m.warm * sin(m.time * .8) - .10 * low_;
  let v = asin(clamp(n.y, -1., 1.)); let u = (atan2(n.x, n.z) - vec2f(-.98, .92)) * cos(v);
  let foot = vec2f(-.10, -.30) + s; let up = vec2f(v) - foot;
  let w = mix(vec2f(.125, .145), vec2f(.050, .055), sm2(up / .42));
  let d = sqrt(u * u + min(up, vec2f(0)) * min(up, vec2f(0))) - w;
  let e = clamp(-d / w, vec2f(0), vec2f(1)); let on = mix(e * (2. - e), e * e * (3. - 2. * e), .6) * (1. - sm2(up / vec2f(.50, .62)));
  return vec2f(max(on.x, on.y), min(d.x, d.y));
}
fn sm2(x: vec2f) -> vec2f { let t = clamp(x, vec2f(0), vec2f(1)); return t * t * (3. - 2. * t); }
fn head(p: vec3f) -> f32 {
  let q = (p - mid) / vec3f(wide, tall, wide); let l = length(q);
  if (l > 1.1 || l < .3) { return (l - R0) * min(tall, 1.); }
  return (l - R0 - .040 * runs(q / l).x) * min(tall, 1.);
}
// How far the pool reaches this way; the second value is 1 on its lobes.
fn shore(p: vec3f) -> vec2f {
  let a = atan2(p.x, p.z); let u = a + .35; let w = m.phase; let k = m.warm;
  // Unequal lobes: a broad one in front, one to each side.
  let lobe = cos(TAU * u * (.971 - .155 * u) + .3 * k * sin(w * .7)) * sm(-.10, .25, p.z);
  return vec2f(.930 + .020 * low_ - .30 * sm(.24, -.50, p.z) + .022 * cos(a - 1.2 + .25 * k * sin(w * .9)) + (.080 + .014 * k * sin(w * 1.3)) * lobe + .016 * k * (.6 + sin(w * 1.1)), lobe);
}
fn pool(p: vec3f) -> f32 {
  // Its rim swells like that of a drop.
  let h = vec2f(.260, .092); let v = vec2f(max(length(p.xz) - shore(p).x + h.x, 0.), p.y);
  let l = length(v / h); return l * (l - 1.) / max(length(v / (h * h)), 1.) * .85;
}
fn map(p: vec3f) -> f32 { return max(smin(head(p), pool(p), .24), -p.y - .05); }

// ---- The face, in the radius of the head.
fn eye_at(p: vec2f) -> vec2f {
  let l = p.x < 0.;
  return turn2(p - select(vec2f(.300, .010), vec2f(-.245, .235), l), .16);
}
fn eyes(p: vec2f) -> f32 {
  let q = eye_at(p); let y = q.y;
  // The lower one is already running.
  return ellipse(vec2f(q.x * (1. - .5 * y), y), vec2f(.112, select(.158, .180, p.x > 0.))) - .014 * m.small;
}
fn smile_y(x: f32) -> vec2f {
  // Height and slope: a smile whose right end slides away.
  let u = x - .02; let v = max(u - .24, 0.);
  return vec2f(-.450 + 1.20 * u * u - 2.8 * v * v, 2.4 * u - 5.6 * v);
}
fn mouth(p: vec2f) -> f32 {
  var x = clamp(p.x, -.46, .60); let steps = 4 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) { let h = smile_y(x); x = clamp(x + ((p.x - x) + (p.y - h.x) * h.y) / (1. + h.y * h.y) * .8, -.46, .60); }
  let w = mix(.060 * sqrt(sat((x + .46) / .46)), .018, sm(-.0, .36, x)) * sm(.66, .40, x);
  return length(p - vec2f(x, smile_y(x).x)) - w - .006 - .012 * m.small;
}
fn feat(p: vec2f) -> f32 { return min(eyes(p), mouth(p)); }
fn face(col0: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col0; }
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let ey = eyes(f); let is_eye = step(ey, .02);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * mix(.014, .050, is_eye);
  let col = col0 + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, -feat(at + up * .036)));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7));
  fl *= 1. - .24 * m.small;
  let q = eye_at(at);
  fl = mix(fl, mix(hex(0x421B02u), hex(0x9A5A0Au), sm(.09, -.18, q.y)), sm(.02, -.03, eyes(at)) * is_eye);
  fl = mix(fl, hex(0xFFF6E2u), sm(1.12, .80, length((q - vec2f(-.034, .068)) / vec2f(.034, .041))) * is_eye * (.95 - .75 * m.small));
  return mix(col, fl, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  set_up();
  let q = squashed(at); let c = vec3f(0., FLOOR, 0.);
  let o = to_local(vec3f(q, 2.) - c); let dir = to_local(vec3f(0, 0, -1));
  let steps = 60 + min(i32(m.res), 0); var t = .9; var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    let e = o + dir * t; let d = map(e);
    if (d < near) { near = d; p = e; }
    if (d < .0008 || t > 3.1) { break; }
    t += max(d * .92, .004);
  }
  let a = sat(1. - (near - .0008) / px);
  if (a <= 0.) { return vec4f(0); }
  var g = vec3f(0); let corners = 4 + min(i32(m.res), 0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * map(p + e * .003);
  }
  let nl = normalize(g); let n = to_world(nl);
  let hd = head(p); let away = sm(.0, .11, hd);
  // The head keeps the skin of the family.
  let s = n.xy * min(1., .99 / max(length(n.xy), 1e-3));
  var col = skin(s);
  // The melt: orange in the hollow and at the foot, a lit upper lip.
  var w = mix(hex(0xD07406u), hex(0xF99E12u), sm(-.80, .15, n.y)); w = mix(w, hex(0xFFB41Eu), sm(-.1, .45, n.y));
  w = mix(w, hex(0xFFCE3Au), sm(.45, .95, n.y));
  // Wet light along the shore, broken between the lobes.
  let sh = shore(p); let rr = length(p.xz) - sh.x; let lip = sm(-.75, .75, sh.y) * sm(-.10, .12, p.z);

  col = mix(col, mix(hex(0xE08408u), w, mix(.25, 1., sm(.02, .24, hd))), away);
  col = mix(col, hex(0xFFDC38u), bump(rr + .120, .080) * mix(.40, .90, lip) * away);
  col = mix(col, hex(0xFFF9BCu), bump(rr + .092, .032) * lip * sm(.05, .22, hd) * (.85 - .45 * m.small));
  // A short shade under each running drop.
  let e = normalize(p - mid + to_local(vec3f(-.01, .05, 0.))); let own = runs(normalize(p - mid)).y;
  col = mix(col, hex(0xD87808u), sm(.045, -.02, runs(e).y) * sm(-.02, .01, own) * .55 * sm(.05, .02, hd) * sm(.35, -.15, e.y));
  let P = pose(); let f3 = P * ((p - mid) / vec3f(wide, tall, wide)) / R0; let nf = P * nl;
  if (nf.z > .05) {
    let v = P * -dir; let up = (P * to_local(vec3f(0, 1, 0))).xy;
    col = mix(col, face(col, f3.xy, nf.xy * n.z - v.xy, up, px / R0 * 1.1), sm(.05, .2, nf.z));
  }
  return vec4f(col, 1) * a;
}
