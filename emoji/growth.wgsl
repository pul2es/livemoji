//! name: Chart going up
//! char: 📈
//! kind: free
//! zoom: 1.03
//! turn: 0.36
//! idle: .55
//! poke: squash=-.7 hop=.8 flip=1.7

// Everything here is a flat shape with a height, so a ray needs no march through
// space: it is followed in the plane, from the top of a shape down to its foot.
const KEY = vec3f(-.40, .76, .51);
const PAGE = vec2f(.835, .955);
const PAD = .075;      // depth of the pad
const ROLL = .066;     // radius of the rolled corner
const RAISED = .060;   // height of the line over the paper
const AXIS = vec2f(-.665, -.790);
const A = vec2f(-.535, -.560); const B = vec2f(-.215, -.055); const C = vec2f(.125, -.275); const D = vec2f(.640, .760);
fn pose() -> mat3x3f { return rz(.016 * m.warm * sin(m.time * 2.)) * rx(.13) * ry(-.17); }

struct Run { a: f32, b: f32, tip: vec2f, dir: vec2f, head: f32 }   // drawn from a to b; the arrow
struct Red { d: f32, s: f32 }   // distance, and how far along
var<private> now: Run;
var<private> part: vec3f;       // lengths of the three strokes
const HEAD = .305;

// The old line runs out through its end, the new one follows and overshoots a little.
fn plan() -> Run {
  part = vec3f(distance(A, B), distance(B, C), distance(C, D));
  let all = part.x + part.y + part.z; let f = m.flip;
  let a = select(0., all * sm(0., .22, f), f < .24);
  let e = sat((f - .24) / .42); let g = sat((f - .66) / .34);
  let spring = .075 * exp(-g * 4.6) * sin(g * 17.) * (1. - g);
  var b = all; if (f >= .24) { b = all * (e * e * (3. - 2. * e) * .35 + .65 * e) + spring; }
  let head = select(sm(.225, .17, f), sm(.235, .275, f), f > .235);
  // The arrow swings round the corners.
  let u = normalize(B - A); let v = normalize(C - B); let w = normalize(D - C);
  let k = b - .5 * HEAD;
  let dir = normalize(mix(mix(u, v, sm(-.07, .07, k - part.x)), w, sm(-.07, .07, k - part.x - part.y)));
  let tip = select(select(C + w * (b - part.x - part.y), B + v * (b - part.x), b < part.x + part.y), A + u * b, b < part.x);
  return Run(a, b, tip, dir, head);
}
fn stroke(p: vec2f, a: vec2f, b: vec2f, len: f32, w: f32) -> vec2f {
  let u = (b - a) / len; let q = p - a; return vec2f(abs(q.x * u.y - q.y * u.x) - w, dot(q, u));
}
// Three strokes with pointed joints: a line halves the angle at each corner.
fn red(p: vec2f) -> Red {
  let w = .062 + .030 * m.small;
  let s1 = stroke(p, A, B, part.x, w); let s2 = stroke(p, B, C, part.y, w); let s3 = stroke(p, C, D, part.z, w);
  let j1 = dot(p - B, normalize(B - A) + normalize(C - B)); let j2 = dot(p - C, normalize(C - B) + normalize(D - C));
  var d = s1.x; var s = min(s1.y, part.x);
  if (j1 > 0.) { d = s2.x; s = part.x + clamp(s2.y, 0., part.y); }
  if (j2 > 0. && (j1 > 0. || s3.x < s1.x)) { d = s3.x; s = part.x + part.y + max(s3.y, 0.); }
  d = max(d, max(now.a - s, s - now.b + HEAD * .8 * now.head));
  if (now.head > .01) {
    let q = p - now.tip; let k = now.head * (1. + .16 * m.small); let along = -dot(q, now.dir); let off = abs(q.x * now.dir.y - q.y * now.dir.x);
    d = min(d, max(along - HEAD * k, off * .8829 - along * .4695));
  }
  return Red(d, s);
}
// The same with round corners, for the shade it throws.
fn cast_(p: vec2f) -> f32 {
  let r = red(p); let w = .055 + .030 * m.small;
  var d = max(min(min(seg(p, A, B), seg(p, B, C)), seg(p, C, D - .2 * (D - C) / part.z)) - w, max(now.a - r.s, r.s - now.b + HEAD * .8));
  let q = p - now.tip; let along = -dot(q, now.dir); let off = abs(q.x * now.dir.y - q.y * now.dir.x);
  let e = max(vec2f(max(along - HEAD, -along), off * .8829 - along * .4695), vec2f(0));
  return min(d, length(e) + (1. - now.head) * .3);
}
fn page(p: vec2f) -> f32 { return box2(p, PAGE, .022); }
// The lower right corner of the top sheet rolls up. How far a point is past the fold.
const OUT = vec2f(.7432, -.6690);
fn fold(p: vec2f) -> f32 { return dot(p - vec2f(PAGE.x, -PAGE.y), OUT) + .345 + .035 * m.warm * sin(m.time * 2.4); }

fn grad(p: vec2f) -> vec2f {
  var g = vec2f(1e-6);
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) { let a = f32(i) * TAU / 3.; let e = vec2f(cos(a), sin(a)); g += e * red(p + e * .0015).d; }
  return normalize(g);
}
fn ruled(x: f32, step_: f32, w: f32, px: f32) -> f32 {
  let d = abs(fract(x / step_ + .5) - .5) * step_; return min(sat(.5 - (d - w) / px), 2. * w / px);
}
fn glow(s: f32) -> f32 {
  let all = part.x + part.y + part.z; return m.warm * bump(s - mix(-.5, all + .5, fract(m.phase)), .20) * max(sm(.06, .0, m.flip), sm(.90, 1., m.flip));
}
fn paper(p: vec2f, px: f32, drawn: f32) -> vec3f {
  let y = p.y / PAGE.y;
  var c = mix(lin(0xD3D8E0u), lin(0xF0F1F3u), sm(-1.1, .35, y - .25 * p.x)); c = mix(c, lin(0xFAFAF9u), sm(.2, 1., y));
  let g = p - AXIS; let in_ = step(0., g.x) * step(0., g.y);
  let big = 1. - m.small;
  let fine = max(ruled(g.x, .095, .0030, px), ruled(g.y, .095, .0030, px));
  let bold = max(ruled(g.x, .475, .0036, px), ruled(g.y, .475, .0036, px));
  c = mix(c, c * lin(0xA9D2F0u), fine * .85 * big);
  c = mix(c, c * lin(0x7DB6E2u), bold * .55 * big);
  if (m.small > .5) { let t = max(ruled(g.x, .333, .012, px), ruled(g.y, .333, .012, px)); c = mix(c, c * lin(0xB4D7EFu), t); }
  let w = .0085 + .0125 * m.small;
  let ax = min(max(abs(g.x) - w, max(-g.y - w, g.y - 1.62)), max(abs(g.y) - w, max(-g.x - w, g.x - 1.18)));
  return mix(c, lin(0x4B5668u), sat(.5 - ax / px) * drawn * (1. - .45 * m.small));
}
fn render(at: vec2f, px: f32) -> vec4f {
  if (spot.start < 0.) { now = plan(); spot.start = 0.; }
  let k = m.squash; let o = to_local(vec3f(at.x * sqrt(k), (at.y + 1.) / k - 1., 0.)); let d = to_local(vec3f(0, 0, -1));
  let v = -d.xy / d.z; let slant = max(length(v), .02);
  let p0 = o.xy + v * o.z;             // where the ray meets the paper
  let q = p0 - v * RAISED;             // and the height of the line
  let kd = normalize(KEY);
  // Down the wall of the line.
  var z = 0.; var r = red(q); let r0 = r; let top = r.d < 0.;
  if (!top) { for (var i = 0; i < 10; i++) { z = min(z + max(r.d, .0008) / slant, RAISED); r = red(q + v * z); if (r.d < .0005 || z >= RAISED) { break; } } }
  // A ray that just misses the line still takes a part of its colour.
  var full = 1.;
  if (!top && r.d >= .0005) {
    if (r0.d < r.d) { r = r0; z = 0.; }
    full = sat(1. - (r.d - .0005) / px);
  }
  var over = vec3f(0);
  if (full > 0.) {
    let p = q + v * z; let y = p.y;
    let light = glow(r.s);
    var c = mix(lin(0xB40D18u), lin(0xD91F26u), sm(-.6, .1, y)); c = mix(c, lin(0xEE4038u), sm(.0, .85, y));
    let g = grad(p); let bev = .016 + .006 * m.small;
    if (top) {
      // A narrow bevel all round: lit above, dark below.
      let e = sm(-bev, -bev + max(px, .003), r.d) * (1. - .6 * m.small);
      let u = to_world(vec3f(g * .72, .69)); let l = dot(u, kd);
      var b = mix(lin(0x7E0712u), lin(0xC9202Au), sm(.0, .5, l)); b = mix(b, lin(0xFF9A8Cu), sm(.55, 1., l));
      c = mix(c, b, e);
    } else { c = mix(lin(0x5E0610u), lin(0xA5141Eu), sm(-.6, .8, dot(to_world(vec3f(g, 0.)), kd))); }
    over = mix(c, lin(0xFFB08Cu), light * select(.30, .62, top));
    if (full >= 1.) { return vec4f(pow(sat3(over), vec3f(1. / 2.2)), 1); }
  }
  var e = page(p0);
  if (e < 0.) {
    let t = fold(p0);
    let up = p0 - v * ROLL * 1.6; let tu = fold(up); let arc_ = clamp(tu / ROLL, 0., 1.);
    let far = up + OUT * (ROLL * (3.14159 - asin(arc_)) - 2. * max(tu, 0.) + max(tu, 0.) - min(tu, 0.) * 2.);
    let leaf = page(far);
    if (tu < ROLL && leaf < 0. && tu > -.4) {
      // The back of the corner, bent round like a pipe.
      let n = to_world(vec3f(OUT * (arc_ * .95 + .10), sqrt(1. - .9 * arc_ * arc_))); let l = dot(n, kd);
      var c = mix(lin(0x8B93A2u), lin(0xD9DDE4u), sm(-.45, .25, l)); c = mix(c, lin(0xFBFBFAu), sm(.15, .62, l));
      c = mix(c, vec3f(1), sm(-.012, -.003, leaf) * .7 * step(tu, 0.));
      return vec4f(pow(sat3(c), vec3f(1. / 2.2)), 1);
    }
    // Before the fold the sheet starts to climb; past it lies the next one.
    let low = p0 - v * ROLL * sq(sat(t / ROLL)); let tl = clamp(fold(low) / ROLL, 0., 1.);
    let climbs = page(low + OUT * ROLL * (asin(tl) - tl)) < 0. && fold(low) < ROLL && (leaf > 0. || tu < 0.);
    let under = t > 0. && !climbs;
    var c = paper(p0, px, select(1., 0., under));
    if (under) { c *= mix(vec3f(.93), vec3f(.44, .46, .54), exp(-max(t - ROLL, 0.) / .055)); }
    else { c *= mix(vec3f(1), vec3f(.58, .60, .68), exp(-max(leaf, 0.) / .024) * step(-.4, t) * .8); }
    // Its shade falls down on the paper, short and warm.
    let s = cast_(p0 + vec2f(-.012, .036)); let n = red(p0); let soft = max(s, 0.);
    c *= mix(vec3f(1), vec3f(.52, .44, .47), exp(-sq(soft / .040)) * (1. - .35 * m.small) * .85);
    c *= mix(vec3f(1), vec3f(.60, .46, .48), exp(-max(n.d, 0.) / .012) * .6);
    c += lin(0xFF6A50u) * glow(n.s) * exp(-max(n.d, 0.) / .07) * .45;
    c = mix(c, vec3f(1), sm(-.014, -.004, e) * sm(-.2, .9, p0.y) * .6);
    c = mix(c, lin(0x9AA2B0u), sm(-.012, .0, e) * .55 * sm(.6, -.8, p0.y));
    c = mix(c, over, full);
    return vec4f(pow(sat3(c), vec3f(1. / 2.2)), 1);
  }
  // The cut edge of the pad, sheet by sheet.
  z = 0.;
  for (var i = 0; i < 12; i++) { z += max(e, .0008) / slant; if (z > PAD) { break; } e = page(p0 + v * z); if (e < .0005) { break; } }
  // Just past the outline the edge fades within a pixel.
  let e0 = page(p0); z = min(z, PAD); e = page(p0 + v * z); if (e0 < e) { e = e0; z = 0.; }
  let cover = sat(1. - (e - .0005) / px); if (cover <= 0.) { return vec4f(0); }
  let p = p0 + v * z; let side = step(PAGE.y - .02, abs(p.y));
  var c = mix(lin(0x8E97A6u), lin(0xC3C9D3u), select(.35, 1., p.y > 0. && side > 0.));
  c *= 1. - .16 * (.5 - .5 * cos(z / PAD * TAU * 4.)) * (1. - m.small);
  return vec4f(pow(sat3(c), vec3f(1. / 2.2)), 1) * cover;
}
fn sat3(c: vec3f) -> vec3f { return clamp(c, vec3f(0), vec3f(1)); }
