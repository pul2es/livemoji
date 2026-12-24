//! name: Mind blown
//! char: 🤯
//! kind: free
//! zoom: 1.08
//! turn: 0.34
//! idle: 1.6
//! poke: squash=-1.4 hop=.7 act=7 flip=1.7

// The head is a hollow shell of radius BALL around MID; what is on it is measured in its radius.
const BALL = .880;
const MID = vec2f(0., -.095);
const WALL = .932;    // the inside of the shell
fn pose() -> mat3x3f { return rx(.20 + .03 * m.act) * rz(.022 * m.warm * sin(m.time * 1.9)); }

// A click: the cloud is drawn in, then shoots up and settles.
fn burst() -> f32 {
  let f = m.flip; if (f >= 1.) { return 1.; }
  return mix(1., .32, sm(.0, .07, f)) + .715 * sm(.07, .24, f) - .035 * sm(.24, .50, f);
}
fn shock() -> f32 { return max(m.act, -.2) + .06 * m.warm * sin(m.time * 2.1); }

// ---- The face.
fn eye_oval(p: vec2f) -> f32 { return ellipse(vec2f(abs(p.x) - .300, p.y - .055), vec2f(.112, .142) * (1. + .34 * shock())) - .012 * m.small; }
fn mouth(p: vec2f) -> f32 {
  let j = shock(); let q = p - vec2f(0, -.470 - .03 * j);
  // Open, high in the middle, its corners drawn down.
  let r = vec2f(.268, .222 + .12 * j);
  let low = q.y + .102 + .10 * j - .16 * q.x * q.x;
  return smax(ellipse(q, r), -low, .085);
}
fn feat(p: vec2f) -> f32 { return min(eye_oval(p), mouth(p)) - .010 * m.small; }
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  var g = vec2f(0); let around = 3 + min(i32(m.res), 0);
  for (var i = 0; i < around; i++) { let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944)); g += e * feat(f + e * .004); }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.); let at = f + par * .045;
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .10, -feat(at + up * .040)));
  let e = eye_oval(at);
  if (e < .03) {
    let q = vec2f(at.x - select(.300, -.300, at.x < 0.), at.y - .055);
    fl = mix(fl, mix(hex(0x421B02u), hex(0x9A5A0Au), sm(.08, -.15, q.y)), sm(.02, -.03, e));
    fl = mix(fl, hex(0xFFF6E2u), sm(1.12, .80, length((q - vec2f(-.034, .058)) / vec2f(.032, .037))) * (.95 - .65 * m.small));
  }
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + feat(at) / px * .7)) * (1. - .20 * m.small);
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The broken rim: how high the shell stands, all around the y axis.
fn tri(x: f32) -> f32 { return abs(fract(x) - .5) * 2.; }
// A crack runs down from it.
fn crack(p: vec3f, a: f32) -> f32 { return max(.25 - abs(a + .108 + .022 * tri(p.y * 6. + .3)) * 17., 0.) * (1. - m.small); }
fn rim(p: vec3f) -> f32 {
  let a = atan2(p.x, p.z) / TAU;
  // Calmer at the sides, where the teeth are seen from their edge.
  let h = .265 + .130 * tri(a * 8. + .35) + .095 * tri(a * 13. + .60) * sm(.05, .55, abs(p.z));
  return h - crack(p, a);
}

// ---- The cloud: balls that melt into each other. x, y, z, radius, from the middle of the head.
var<private> B: array<vec4f, 15> = array<vec4f, 15>(
    vec4f(.00, .780, -.08, .30),
    vec4f(-.660, .680, .02, .145), vec4f(.655, .690, .00, .150), vec4f(-.430, .665, .24, .195), vec4f(.500, .640, .22, .150),
    vec4f(-.130, .625, .38, .165), vec4f(.230, .660, .34, .205), vec4f(-.520, .815, .04, .170), vec4f(.510, .810, .03, .190),
    vec4f(-.225, .840, .20, .245), vec4f(.170, .860, .22, .200), vec4f(-.310, .945, -.04, .150), vec4f(.010, .950, .00, .172),
    vec4f(.315, .930, .00, .160), vec4f(-.020, .735, .29, .150));
struct Heap { d: f32, n: vec3f, fold: f32 }
fn heap(at: vec3f) -> Heap {
  // Touched, it rolls slowly: every part swells and sinks in its own time.
  let p = at + m.warm * vec3f(.022, .018, .022) * sin(at.yzx * vec3f(8., 7., 6.) + m.phase * vec3f(1.3, 1., 1.7) + at.x * 4.);
  var h = Heap(9., vec3f(0, 0, 1), 0.);
  let count = 15 + min(i32(m.res), 0);
  for (var i = 0; i < count; i++) {
    let b = B[i];
    let o = p - b.xyz; let l = length(o); let d = l - b.w;
    let t = sat(.5 + (h.d - d) / MELT); let q = t * (1. - t);
    h.n = mix(h.n, o / l, t); h.fold = max(h.fold * (1. - t), 4. * q); h.d = mix(h.d, d, t) - MELT * .5 * q;
  }
  return h;
}
const MELT = .135;
fn cloud(at: vec2f, px: f32) -> Cloud {
  let g = burst(); let o = to_local(vec3f(at, 0.)) / g; let v = to_local(vec3f(0, 0, 1));
  let mid = vec3f(0, .78, .05); let rel = o - mid; let start = -dot(rel, v);
  let miss = rel + v * start;
  if (length(miss / vec3f(.92, .42, .92)) > 1.) { return Cloud(0., -9., vec3f(0, 0, 1), 0.); }
  // The first ray of this pixel passed too far away for the others to hit.
  if (spot.start > 0.) { return Cloud(0., -9., vec3f(0, 0, 1), 0.); }
  // Where the ray first meets a ball, taken a little too large.
  var t = -9.; let count = 15 + min(i32(m.res), 0);
  for (var i = 0; i < count; i++) {
    let c = B[i].xyz - o; let mid_ = dot(c, v); let e = sq(B[i].w + .062 + .03 * m.warm) - (dot(c, c) - mid_ * mid_);
    if (e > 0.) { t = max(t, mid_ + sqrt(e)); }
  }
  if (t < -8.) { return Cloud(0., -9., vec3f(0, 0, 1), 0.); }
  var near = 9.; var h: Heap; let steps = 20 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    h = heap(o + v * t); near = min(near, h.d);
    if (h.d < .004 || t < start - .5) { break; }
    t -= max(h.d, .005 + .0013 * f32(i));
  }
  if (h.d < .020 && t > start - .5) { near = 0.; }
  if (spot.start < 0.) { spot.start = select(0., 1., (near - .004) * g > 3. * spot.r); }
  if (near * g > px * 2. + .004) { return Cloud(0., -9., vec3f(0, 0, 1), 0.); }
  // The light of the whole heap shows through that of its balls.
  let whole = normalize((o + v * t - mid) / vec3f(.70, .16, .70));
  let n = normalize(mix(normalize(h.n), whole, .46));
  return Cloud(sat(1. - (near - .004) * g / px), t * g, to_world(n), h.fold);
}
struct Cloud { a: f32, z: f32, n: vec3f, fold: f32 }
const SKY = vec3f(-.30, .84, .45);
fn vapour(c: Cloud, y: f32) -> vec3f {
  let k = dot(c.n, normalize(SKY)) + .35 * (y - .76);
  var col = mix(hex(0x9C4A26u), hex(0xD58B55u), sm(-.80, -.25, k)); col = mix(col, hex(0xF0CB95u), sm(-.45, .12, k));
  col = mix(col, hex(0xFBEBC6u), sm(-.05, .45, k)); col = mix(col, hex(0xFFFBEEu), sm(.35, .95, k));
  // Heat from the head glows on its underside.
  col = mix(col, hex(0xDB8238u), sm(.62, .46, y) * .42);
  col = mix(col, hex(0xDDA468u), sq(1. - sat(c.n.z)) * mix(.55, .30, sm(-.2, .9, c.n.y)));
  return mix(col, col * vec3f(.84, .64, .44), c.fold * .26 * (1. - .4 * m.small));
}
// The column that carries it: narrow in the middle, wide where it leaves and arrives.
fn column(at: vec2f, px: f32) -> vec4f {
  let g = burst(); let foot = to_world(vec3f(0, -.05, 0)); let head = to_world(vec3f(0, .68, 0) * g);
  let u = (at.y - foot.y) / max(head.y - foot.y, .05); let x = at.x - mix(foot.x, head.x, u);
  let r = (.175 + 1.1 * sq(max(u - .55, 0.)) + .55 * sq(max(.50 - u, 0.))) * mix(.6, 1., g);
  let a = sat(.5 - (abs(x) - r) / px) * step(-.2, u) * step(u, 1.1);
  if (a <= 0.) { return vec4f(0); }
  let s = clamp(x / r, -1., 1.); let turn = asin(s) + m.look.x;
  let flute = sin(turn * 7. + 1.2 * sin(u * 5.) + .6 * m.warm * sin(u * 5. - m.phase * 1.5)) * .5 + .5 * sin(turn * 12. + 2.);
  var c = mix(hex(0xA5501Eu), hex(0xEDAA66u), sm(-1.1, .9, -.75 * s + .34 * flute * (1. - .7 * m.small)));
  c = mix(c, hex(0xFBDDA6u), sm(.5, 1.2, -.75 * s + .35 * flute) * .6);
  c *= mix(vec3f(.62, .45, .38), vec3f(1), sm(.86, .55, u)) * mix(vec3f(.70, .50, .40), vec3f(1), sm(.10, .40, u));
  return vec4f(c, 1.) * a;
}

// ---- Pieces of the shell: place, turn, size. They come out of the head and back again.
fn pieces(at: vec2f, px: f32) -> vec4f {
  var P = array<vec4f, 7>(
    vec4f(-.850, .690, .4, .105), vec4f(.845, .640, 2.2, .115), vec4f(-.905, .270, 1.3, .090), vec4f(.910, .270, 5.1, .092),
    vec4f(-.660, .915, 3.6, .062), vec4f(.660, .925, .9, .066), vec4f(.745, .390, 4.0, .055));
  let f = m.flip; let go = select(1., mix(1., .20, sm(0., .07, f)) + .84 * sm(.07, .26, f) - .04 * sm(.3, .8, f), f < 1.);
  var out = vec4f(0); let n = 7 - i32(m.small * 3.);
  for (var i = 0; i < n; i++) {
    let c = P[i]; let k = f32(i);
    var o = c.xy * go + vec2f(m.look.x, -m.look.y) * .10 * sin(k * 2.1 + 1.);
    o += m.warm * .014 * vec2f(sin(m.time * 1.3 + k), cos(m.time * 1.7 + k * 2.));
    let size = c.w * (1. + .30 * m.small); o = clamp(o, vec2f(-1.05 + size * 1.5), vec2f(1.05 - size * 1.5));
    let spin = c.z + TAU * sm(.06, 1., f) * sign(c.x) * step(f, .9999) + .18 * m.warm * sin(m.time * 1.4 + k * 1.9);
    // The broken side lies below and behind, thicker than paper.
    let face_ = shard(at - o, spin, size, k); let back = shard(at - o - vec2f(.10, -.21) * size, spin, size, k);
    let w = dot(at - o, vec2f(-.4, .9)) / size;
    var side = mix(hex(0x8A3E08u), hex(0xC87414u), sm(-1., .6, w));
    out = mix(out, vec4f(side, 1), sat(.5 - min(back, face_) / px));
    var top = mix(hex(0xF08E10u), hex(0xFFB92Au), sm(-.9, .1, w)); top = mix(top, hex(0xFFE25Cu), sm(.0, .9, w));
    top = mix(top, hex(0xFFF0A0u), sm(-.035, -.005, face_) * sm(.0, .8, w) * .6 * (1. - m.small));
    out = mix(out, vec4f(top, 1), sat(.5 - face_ / px));
  }
  return out;
}
// Four straight cuts make a splinter with sharp corners, each one another shape.
fn shard(p: vec2f, a: f32, size: f32, k: f32) -> f32 {
  let q = turn2(p, -a) / size; let j = sin(vec4f(1.3, 3.1, 5.3, 7.7) * (k + 1.));
  let x = vec4f(.10 + .25 * j.x, .92, -.30 + .30 * j.y, -.88); let y = vec4f(1., .36 + .28 * j.z, -.95, .10 + .38 * j.w);
  let d = (q.x * x + q.y * y) / sqrt(x * x + y * y) - vec4f(.50, .62 + .20 * j.y, .46, .86);
  return max(max(d.x, d.y), max(d.z, d.w)) * size;
}

fn over(a: vec4f, c: vec3f, k: f32) -> vec4f { return mix(a, vec4f(c, 1.), k); }
fn render(at: vec2f, px: f32) -> vec4f {
  let all = vec2f(at.x * sqrt(m.squash), (at.y + .975) / m.squash - .975); let ps = px / BALL;
  var q = (all - MID) / BALL;
  var out = pieces(all, px);
  let r = length(q); let head = sat((1. - r) / ps + .5);
  if (r > .9999) { q *= .9999 / r; }
  let z = sqrt(max(1. - dot(q, q), 0.)); let zi = sqrt(max(WALL * WALL - dot(q, q), 0.)); let has = sat(.5 + (WALL - r) / ps);
  let p = to_local(vec3f(q, z)); let e = ps * 1.3;
  // How far the shell stands above the ray: where it enters and leaves, outside and inside.
  let depth = vec4f(z, zi, -zi, -z); var stands = vec4f(0); let four = 4 + min(i32(m.res), 0);
  for (var i = 0; i < four; i++) { let me = select(vec4f(0), vec4f(1), vec4i(0, 1, 2, 3) == vec4i(i)); let w = to_local(vec3f(q, dot(depth, me))); stands += me * (rim(w) - w.y); }
  let front = -stands.x / e; let solid = clamp(.5 + stands / e, vec4f(0), vec4f(1));
  let open = head * (1. - solid.x);
  if (open > 0.) {
    // Through the hole: the far wall, and the break on top of it.
    let edge = mix(hex(0xE08A22u), hex(0xFFC860u), sm(-.6, .6, q.x * -.7 + .3));
    out = over(out, edge, open * solid.w);
    let wall = mix(hex(0xB8601Au), hex(0x4E1C08u), sm(.0, .42, stands.z));
    out = over(out, wall, open * has * solid.z);
  }
  let c = cloud(q * BALL + (all - MID - q * BALL), px);
  if (head < 1. || open > 0.) {
    let s = column(all - MID, px); out = out * (1. - s.a) + s;
  }
  out = over(out, vapour(c, (all.y - MID.y) / burst()), c.a);
  if (head > 0.) {
    // The near break, seen from above.
    let brk = open * mix(solid.w, solid.y, has) * step(-.6, front) * step(0., p.z);
    let slit = sm(.0, .06, crack(p, atan2(p.x, p.z) / TAU));
    out = over(out, mix(mix(hex(0xB8660Eu), hex(0xF2A838u), sm(-.5, .9, -q.x + .2)), hex(0x6A2C08u), slit), brk * select(1., 0., c.a > .5 && c.z / BALL > z));
    let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      let k = (vec2f(abs(p.x), p.y) - vec2f(.62, -.22)) / vec2f(.32, .26);
      var s = mix(col, hex(0xFF7A10u), exp(-dot(k, k) * 1.5) * .30);
      s = face(s, p.xy, p.xy * z - v.xy, to_local(vec3f(0, 1, 0)).xy, ps * 1.1);
      col = mix(col, s, sm(0., .12, p.z));
    }
    // The lip of the shell catches the light.
    let gap = -front * e;
    col = mix(col, hex(0xFFE98Au), sm(.030, .006, gap) * .55 * (1. - m.small));
    out = over(out, col, head * sat(.5 - front) * select(1., 1. - c.a, c.z / BALL > z));
  }
  return out;
}
