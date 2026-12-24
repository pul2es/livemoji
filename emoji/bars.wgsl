//! name: Bar chart
//! char: 📊
//! kind: free
//! zoom: 1.03
//! turn: 0.36
//! poke: squash=-.7 hop=.8 flip=1.5

// As in `growth`: flat shapes with a height, so a ray is followed in the plane,
// from the top of a shape down to its foot.
const KEY = vec3f(-.40, .76, .51);
const PAGE = vec2f(.835, .955);
const PAD = .075;     // depth of the pad
const DEEP = .150;    // how far the bars stand out from the paper
const FOOT = -.690;
const LEFT = -.665;
const TALL = vec3f(1.045, .665, 1.425);
const ROLL = .045;    // radius of the rolled corner
fn pose() -> mat3x3f { return rz(.016 * m.warm * sin(m.time * 2.)) * rx(.14) * ry(-.19); }

struct Bar { d: f32, i: i32, p: vec2f, b: vec2f }   // distance, which one, the point from its middle, half its size
var<private> now: vec3f;   // heights
fn heights() -> vec3f {
  let f = m.flip; let live = m.warm * .045 * sin(vec3f(0., 2.1, 4.2) + m.time * 2.6);
  if (f >= 1.) { return TALL * (1. + live); }
  let fall = 1. - sm(.0, .17, f);
  let t = max(vec3f(f) - vec3f(.20, .29, .38), vec3f(0)) / .62;
  // Up like a spring let go.
  let up = (1. - exp(-t * 8.5) * (cos(t * 19.) + .30 * sin(t * 19.))) * step(vec3f(1e-4), t);
  return TALL * mix(max(up, vec3f(fall * fall)), vec3f(1), sm(.86, 1., f)) * (1. + live);
}
fn bar(p: vec2f) -> Bar {
  var r = Bar(9., 0, vec2f(0), vec2f(0));
  for (var i = 0; i < 3; i++) {
    let h = max(now[i], .022) * .5; let b = vec2f(.158 + .020 * m.small, h);
    let q = p - vec2f(f32(i - 1) * .425 + .018, FOOT + h); let d = box2(q, b, .006);
    if (d < r.d) { r = Bar(d, i, q, b); }
  }
  return r;
}
fn page(p: vec2f) -> f32 { return box2(p, PAGE, .022); }
// The lower right corner of the top sheet rolls up. How far a point is past the fold.
const OUT = vec2f(.7432, -.6690);
fn fold(p: vec2f) -> f32 { return dot(p - vec2f(PAGE.x, -PAGE.y), OUT) + .245 + .030 * m.warm * sin(m.time * 2.4); }
fn ruled(x: f32, step_: f32, w: f32, px: f32) -> f32 {
  let d = abs(fract(x / step_ + .5) - .5) * step_; return min(sat(.5 - (d - w) / px), 2. * w / px);
}
fn paper(p: vec2f, px: f32, drawn: f32) -> vec3f {
  let y = p.y / PAGE.y; let g = p - vec2f(LEFT, FOOT); let big = 1. - m.small;
  var c = mix(lin(0xD3D8E0u), lin(0xF0F1F3u), sm(-1.1, .35, y - .25 * p.x)); c = mix(c, lin(0xFAFAF9u), sm(.2, 1., y));
  let fine = max(ruled(g.x, .095, .0030, px), ruled(g.y, .095, .0030, px));
  let bold = max(ruled(g.x, .475, .0036, px), ruled(g.y, .475, .0036, px));
  c = mix(c, c * lin(0xA9D2F0u), fine * .85 * big);
  c = mix(c, c * lin(0x7DB6E2u), bold * .55 * big);
  if (m.small > .5) { let t = max(ruled(g.x, .333, .012, px), ruled(g.y, .333, .012, px)); c = mix(c, c * lin(0xB4D7EFu), t); }
  let w = .0085 + .0125 * m.small;
  let ax = min(max(abs(g.x) - w, max(-g.y - w, g.y - 1.525)), max(abs(g.y) - w, max(-g.x - w, g.x - 1.36)));
  return mix(c, lin(0x4B5668u), sat(.5 - ax / px) * drawn * (1. - .45 * m.small));
}
// Foot, middle, top, lit edge of each enamel.
const DARK = array<u32, 3>(0x07692Bu, 0xAE0C18u, 0x0E3C9Cu);
const BODY = array<u32, 3>(0x1BA23Cu, 0xD61F26u, 0x1F5FC8u);
const PALE = array<u32, 3>(0x45C558u, 0xEC443Cu, 0x4A8EEAu);
const EDGE = array<u32, 3>(0xB4F0AEu, 0xFFA99Cu, 0xAED4FFu);
fn done(c: vec3f) -> vec4f { return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1); }
fn render(at: vec2f, px: f32) -> vec4f {
  if (spot.start < 0.) { now = heights(); spot.start = 0.; }
  let k = m.squash; let o = to_local(vec3f(at.x * sqrt(k), (at.y + 1.) / k - 1., 0.)); let d = to_local(vec3f(0, 0, -1));
  let v = -d.xy / d.z; let slant = max(length(v), .02); let kd = normalize(KEY);
  let p0 = o.xy + v * o.z;          // where the ray meets the paper
  let q = p0 - v * DEEP;            // and the front of the bars
  var z = 0.; var r = bar(q); let r0 = r; let front = r.d < 0.;
  if (!front) { for (var i = 0; i < 12; i++) { z = min(z + max(r.d, .0008) / slant, DEEP); r = bar(q + v * z); if (r.d < .0005 || z >= DEEP) { break; } } }
  // A ray that just misses a bar still takes a part of its colour.
  var full = 1.;
  if (!front && r.d >= .0005) {
    if (r0.d < r.d) { r = r0; z = 0.; }
    full = sat(1. - (r.d - .0005) / px);
  }
  var over = vec3f(0);
  if (full > 0.) {
    let i = r.i; let y = r.p.y + r.b.y; let u = r.p / r.b;
    // The tone runs over the whole sheet, so tall and short bars share one light.
    var c = mix(lin(DARK[i]), lin(BODY[i]), sm(-.25, .75, y)); c = mix(c, lin(PALE[i]), sm(.35, 1.45, y));
    if (front) {
      let bev = .0105 + .014 * m.small; let e = r.b - abs(r.p);
      // A satin light lies across the upper left.
      c = mix(c, lin(PALE[i]), .40 * sm(.9, -.9, u.x) * sm(-.3, 1., u.y));
      if (min(e.x, e.y) < bev) {
        let w = select(vec2f(sign(u.x), 0.), vec2f(0., sign(u.y)), e.y < e.x);
        let l = dot(to_world(vec3f(w * .72, .69)), kd);
        c = mix(mix(lin(DARK[i]) * .75, c * .86, sm(-.1, .45, l)), lin(EDGE[i]), sm(.52, 1.0, l) * .85);
      }
    } else {
      let side = r.b - abs(r.p);
      if (side.y < side.x && u.y > 0.) { c = mix(c, lin(EDGE[i]), .28); }
      else { c = c * mix(.44, .60, 1. - z / DEEP); }
    }
    over = c; if (full >= 1.) { return done(c); }
  }
  var e = page(p0);
  if (e < 0.) {
    let t = fold(p0);
    let up = p0 - v * ROLL * 1.6; let tu = fold(up); let bow = clamp(tu / ROLL, 0., 1.);
    let leaf = page(up + OUT * (ROLL * (3.14159 - asin(bow)) - tu - min(tu, 0.)));
    if (tu < ROLL && leaf < 0. && tu > -.3) {
      let l = dot(to_world(vec3f(OUT * (bow * .95 + .10), sqrt(1. - .9 * bow * bow))), kd);
      var c = mix(lin(0x8B93A2u), lin(0xD9DDE4u), sm(-.45, .25, l)); c = mix(c, lin(0xFBFBFAu), sm(.15, .62, l));
      return done(mix(c, vec3f(1), sm(-.012, -.003, leaf) * .7 * step(tu, 0.)));
    }
    // Before the fold the sheet starts to climb; past it lies the next one.
    let low = p0 - v * ROLL * sq(sat(t / ROLL)); let tl = clamp(fold(low) / ROLL, 0., 1.);
    let climbs = page(low + OUT * ROLL * (asin(tl) - tl)) < 0. && fold(low) < ROLL && (leaf > 0. || tu < 0.);
    let under = t > 0. && !climbs;
    var c = paper(p0, px, select(1., 0., under));
    if (under) { c *= mix(vec3f(.93), vec3f(.44, .46, .54), exp(-max(t - ROLL, 0.) / .045)); }
    else { c *= mix(vec3f(1), vec3f(.58, .60, .68), exp(-max(leaf, 0.) / .020) * step(-.3, t) * .8); }
    // The bars throw a soft shade to the right and down.
    let s = bar(p0 + vec2f(-.036, .040)); let n = bar(p0);
    c *= mix(vec3f(1), vec3f(.46, .48, .56), exp(-sq(max(s.d, 0.) / .060)) * .80);
    c *= mix(vec3f(1), vec3f(.52, .52, .58), exp(-max(n.d, 0.) / .014) * .7);
    c = mix(c, vec3f(1), sm(-.014, -.004, e) * sm(-.2, .9, p0.y) * .6);
    c = mix(c, lin(0x9AA2B0u), sm(-.012, .0, e) * .55 * sm(.6, -.8, p0.y));
    return done(mix(c, over, full));
  }
  // The cut edge of the pad, sheet by sheet.
  z = 0.;
  for (var i = 0; i < 12; i++) { z += max(e, .0008) / slant; if (z > PAD) { break; } e = page(p0 + v * z); if (e < .0005) { break; } }
  // Just past the outline the edge fades within a pixel.
  let e0 = page(p0); z = min(z, PAD); e = page(p0 + v * z); if (e0 < e) { e = e0; z = 0.; }
  let cover = sat(1. - (e - .0005) / px); if (cover <= 0.) { return vec4f(0); }
  let p = p0 + v * z;
  var c = mix(lin(0x8E97A6u), lin(0xC3C9D3u), select(.35, 1., p.y > PAGE.y - .02));
  return done(c * (1. - .16 * (.5 - .5 * cos(z / PAD * TAU * 4.)) * (1. - m.small))) * cover;
}
