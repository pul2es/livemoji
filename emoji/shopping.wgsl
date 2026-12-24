//! name: Shopping bags
//! char: 🛍️
//! kind: free
//! zoom: 1.02
//! turn: 0.28
//! poke: squash=-1.0 flip=1.9

// Two paper bags. Their corners are thrown flat onto the picture, and every sheet is
// drawn between them, the far ones first.
const KEY = vec3f(-.40, .76, .51);
const FLOOR = -.80;
fn pose() -> mat3x3f { return rx(.20) * ry(-.52); }

struct Bag { mid: vec2f, half: vec2f, top: f32, loop_: f32 }
fn bag(i: i32) -> Bag {
  if (i == 0) { return Bag(vec2f(.290, -.300), vec2f(.470, .250), .425, .400); }
  return Bag(vec2f(-.230, .345), vec2f(.500, .260), .200, .400);
}
// One hop after the other, the front bag first: x how high, y how the paper gives, z the tissue.
fn jump(i: i32) -> vec3f {
  let f = m.flip; if (f >= 1.) { return vec3f(0); }
  let t = (f - select(.24, .03, i == 1)) / .34; let a = sat(t);
  let up = 4. * a * (1. - a); let land = max(t - 1., 0.);
  return vec3f(.19 * up, .055 * sin(a * TAU) - .07 * sin(land * 11.) * exp(-land * 5.) - .05 * sm(-.10, .0, t) * sm(.12, .0, t),
    .17 * sm(.25, .75, t) * exp(-max(t - .75, 0.) * 2.2) * cos(max(t - .75, 0.) * 9.));
}
fn swing(i: i32) -> f32 {
  let f = m.flip; let t = max(f - select(.24, .03, i == 1), 0.) * 1.9;
  return .26 * m.warm * sin(m.time * 3.1 + f32(i) * 1.3) + select(0., .50 * sin(t * 13.) * exp(-t * 3.2) * sm(1., .85, f), f < 1.);
}

var<private> O: vec2f; var<private> X: vec2f; var<private> Y: vec2f; var<private> Z: vec2f;
var<private> at_: vec2f; var<private> px_: f32; var<private> acc: vec4f;
fn on(p: vec3f) -> vec2f { return O + X * p.x + Y * p.y + Z * p.z; }
fn lay(c: vec3f, a: f32) { acc = mix(acc, vec4f(c, 1.), vec4f(sat(a))); }
// Distance to a sheet with four corners, whichever way round they come.
fn edge_(a: vec2f, b: vec2f) -> f32 { let e = b - a; return dot(at_ - a, vec2f(e.y, -e.x)) / max(length(e), 1e-4); }
fn sheet(a: vec2f, b: vec2f, c: vec2f, d: vec2f) -> f32 {
  let u = c - a; let v = d - b; let s = select(1., -1., u.x * v.y - u.y * v.x < 0.);
  return max(max(edge_(a, b) * s, edge_(b, c) * s), max(edge_(c, d) * s, edge_(d, a) * s));
}
fn cover(d: f32) -> f32 { return sat(.5 - d / px_); }
// Where the point lies on a plane spanned by u and v.
fn within(q: vec2f, u: vec2f, v: vec2f) -> vec2f { return vec2f(q.x * v.y - q.y * v.x, u.x * q.y - u.y * q.x) / (u.x * v.y - u.y * v.x); }

// A cord: two legs and a round top; z runs along it.
fn cord(q: vec2f, r: f32, h: f32) -> vec2f {
  let y = q.y - h * .42; let e = vec2f(r, h * .58);
  if (y < 0.) { return vec2f(abs(q.x) - r, y - 1.); }
  return vec2f(ellipse(vec2f(q.x, y), e), atan2(y / e.y, abs(q.x) / e.x) * .40);
}
fn loop_(i: i32, z: f32, b: Bag, dim: f32) {
  let a = swing(i) * select(.8, 1., z > 0.) + .10; let r = b.half.x * .46; let h = b.loop_ + .13;
  let o = on(vec3f(b.mid.x, b.top - .125, b.mid.y + z)); let v = Y * cos(a) + Z * sin(a);
  let k = px_ * .5; let q = within(at_ - o, X, v); let c = cord(q, r, h); if (q.y < -.04 || abs(c.x) > .10) { return; }
  let g = vec2f(cord(within(at_ - o + vec2f(k, 0), X, v), r, h).x - c.x, cord(within(at_ - o + vec2f(0, k), X, v), r, h).x - c.x) / k;
  let l = max(length(g), 1e-3); let d = c.x / l; let w = .0195 + .020 * m.small;
  let cov = min(sat(.5 + (w - abs(d)) / px_), sat(.5 + (q.y + .012) / px_)); if (cov <= 0.) { return; }
  let t = clamp(d / w, -1., 1.); let u = dot(vec3f(g / l * t, sqrt(1. - t * t)), normalize(KEY));
  var tone = select(vec3u(0x8C1F45u, 0xE0506Cu, 0xFF9DA0u), vec3u(0x9A5408u, 0xEBA420u, 0xFFDC78u), i == 0);
  var s = mix(mix(lin(tone.x), lin(tone.y), sm(-.7, .45, u)), lin(tone.z), sm(.45, .95, u));
  // Twisted strands.
  let along = select(c.y, q.y - h * .42, q.y < h * .42);
  s *= 1. - .24 * sm(.55, 1., sin(along * 95. - t * 1.7 * sign(q.x))) * (1. - m.small);
  s *= mix(.50, 1., sm(-.01, .055, q.y)); 
  lay(s * mix(1., .62, dim), cov);
}

fn render(at: vec2f, px: f32) -> vec4f {
  at_ = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.); px_ = px; acc = vec4f(0);
  let none = min(i32(m.res), 0); let fine = 1. - m.small;
  let k = 1. - .13 * sm(.0, .10, m.flip) * sm(1., .82, m.flip);
  X = to_world(vec3f(1, 0, 0)).xy * k; Z = to_world(vec3f(0, 0, 1)).xy * k; let Y0 = to_world(vec3f(0, 1, 0)).xy * k;
  for (var i = 0; i < 2 + none; i++) {
    let j = jump(i); let b = bag(i); let lo = FLOOR;
    // The foot stays, the paper stretches above it.
    Y = Y0 * (1. + j.y); O = Y0 * (.80 * j.y + j.x) - vec2f(0, .80 * (1. - k));
    let w = b.half.x; let d = b.half.y; let c = vec3f(b.mid.x, 0, b.mid.y); let nip = .035; let into = .105; let rise = .30;
    // F front, B back, M the fold between them; top and foot. The mouth is a little narrower.
    let Lt = on(c + vec3f(-w + nip, b.top, d)); let Lf = on(c + vec3f(-w, lo, d));
    let Ft = on(c + vec3f(w - nip, b.top, d)); let Ff = on(c + vec3f(w, lo, d));
    let Bt = on(c + vec3f(w - nip, b.top, -d)); let Bf = on(c + vec3f(w, lo, -d));
    let Mt = on(c + vec3f(w - nip - into, b.top, 0)); let Ma = on(c + vec3f(w - into * .25, lo + rise, 0));
    let Kt = on(c + vec3f(-w + nip, b.top, -d));
    let deep = select(lin(0x9E2A4Eu), lin(0xB4640Au), i == 0); let dark = select(lin(0xC63E5Cu), lin(0xDB8A14u), i == 0);
    let base = select(lin(0xEE6274u), lin(0xF9BC2Eu), i == 0); let pale = select(lin(0xFF9A98u), lin(0xFFDF7Eu), i == 0);

    if (i == 1) {
      // The front bag keeps the light from the one behind it.
      let near = min(sheet(Lt, Ft, Ff, Lf), sheet(Ft, Bt, Bf, Ff));
      acc = vec4f(acc.rgb * mix(vec3f(1), vec3f(.68, .42, .22), sm(.13, .0, near) * sm(b.top + .10, b.top - .25, at_.y)), acc.a);
    }
    // Inside, then the far cord and the tissue.
    loop_(i, -d, b, 1.);
    lay(deep * .60, cover(sheet(Kt, Bt, Ft, Lt)));
    let rim = edge_(Ft, Bt);
    for (var n = 0; n < 6 + none; n++) {
      // Sheets that lean outwards, each with one long corner; the tips curl a little.
      let a = f32(n) + f32(i) * 6.; let at_side = f32((n * 2 + 1) % 3) - 1.; let z = select(-.55, .30, n > 2);
      let x = at_side * select(.60, .50, n > 2) + select(-.04, .10, n > 2);
      let high = (.150 + .045 * sin(a * 2.7)) * select(1.15, .66, n > 2) + j.z * (.8 + .5 * sin(a * 5.));
      let q = at_ - on(c + vec3f(x * w, b.top + high, z * d)); let y = -q.y;
      let out = at_side * .55 + .28 * sin(a * 3.1); let side = q.x + out * y - .9 * out * y * y - .006 * sin(y * 38. + a * 2.);
      let wide = max(y, 0.) * (.62 + 1.7 * y); let e = max((abs(side) - wide - .003) * .78, max(y - high - .10, -y));
      // A broad soft light, and creases that run out from the tip.
      let g = side / max(wide, 1e-3); let turn = g * 2.1 + .5 * sin(a * 7.) + 8.; let f = fract(turn);
      let tone = sat(.80 - .26 * g + .30 * (hash(vec2f(floor(turn), a)) - .5) + .22 * (f - .5));
      var t = mix(select(lin(0xE79FA8u), lin(0xECC27Au), i == 0), select(lin(0xFFF1EFu), lin(0xFFF8E6u), i == 0), sm(.0, .80, tone));
      t *= mix(vec3f(1), select(vec3f(.72, .34, .42), vec3f(.76, .50, .20), i == 0), sm(.40, 1.25, y / high) * .85);
      lay(t, min(cover(e), select(1., sat(.5 + rim * sign(Ft.x - Bt.x) / px), at_.x > Ft.x)));
    }
    // The folded side: the half that turns away, the half that turns to the light, the foot.
    let u = sat((at_.y - Ff.y) / (Ft.y - Ff.y));
    lay(dark, cover(sheet(Ft, Bt, Bf, Ff)));
    let bk = cover(sheet(Mt, Bt, Bf, Ma)); let fd = edge_(Mt, Ma);
    lay(mix(mix(dark, base, .18 + .25 * u) * mix(.72, 1., sm(.0, .09, abs(fd))), pale, sm(.016, .004, abs(edge_(Mt, Bt))) * .55 * fine), bk);
    lay(mix(deep, dark, .10 + .35 * u) * mix(.80, 1., sm(.0, .05, abs(fd))), cover(sheet(Ft, Mt, Ma, Ff)));
    lay(mix(dark, deep, .30) * mix(.86, 1., sm(.0, .10, at_.y - Bf.y)), cover(sheet(Ma, Bf, mix(Bf, Ff, .5), Ff)));

    // The front.
    let f = sheet(Lt, Ft, Ff, Lf); let cf = cover(f);
    if (cf > 0.) {
      let q = within(at_ - on(c + vec3f(0, lo, d)), X, Y); let v = q.y / (b.top - lo); let x = q.x / (w - nip * v);
      var s = mix(mix(dark, base, sm(-.05, .55, v)), mix(base, pale, .55), sm(.50, 1.05, v - .12 * x));
      // The sheet is not quite flat, and keeps the folds it was packed with.
      s = mix(s, pale, .22 * bump(x + .50 - .20 * v, .28)); s = mix(s, dark, .20 * bump(x - .38 - .15 * v, .30));
      let y = q.y - (b.top - lo);
      if (i == 1) { let g = abs(fract(x * 6.5) - .5); s = mix(s, pale, .26 * sat(.5 + (.17 - g) / (px * 14.)) * fine); }
      else {
        let g = vec2f(x * 5.5, q.y * 9.4); let row = floor(g.y); let o = vec2f(fract(g.x + .5 * row), fract(g.y)) - .5;
        s = mix(s, pale, .38 * sat(.5 - (length(o) - .15) / (px * 11.)) * fine);
      }
      s = mix(s, pale, bump(y + .118, .006) * .45 * fine); s = mix(s, dark, bump(y + .128, .008) * .35 * fine);
      s = mix(s, dark, bump(q.y - .30, .010) * .22 * fine); s = mix(s, pale, bump(q.y - .285, .007) * .25 * fine);
      // Light on the cut above and on the turned edge to the right.
      s = mix(s, mix(pale, vec3f(1), .25), sm(.016, .004, -y) * .8 * fine); s = mix(s, pale, sm(.022, .004, (w - nip * v) - q.x) * .55 * fine);
      // The cord throws a little shade; it goes through a brass eyelet.
      let e = vec2f(abs(q.x) - w * .46, y + .125);
      s *= mix(vec3f(1), select(vec3f(.76, .50, .56), vec3f(.80, .60, .38), i == 0), .7 * bump(abs(q.x - .012) - w * .46, .022) * sm(-.04, .02, e.y));
      let ring = length(e); s *= mix(1., .72, sm(.060, .036, length(e + vec2f(0, .008))) * fine);
      let gl = dot(normalize(e + 1e-4), vec2f(-.45, .89));
      s = mix(s, gold(.52 + .36 * gl * sign(ring - .034)), sat(.5 - (ring - .042 - .01 * m.small) / px));
      s = mix(s, deep * .30, sat(.5 - (ring - .026) / px));
      lay(s, cf);
    }
    loop_(i, d, b, 0.);
  }
  return vec4f(pow(max(acc.rgb, vec3f(0)) / max(acc.a, 1e-4), vec3f(1. / 2.2)) * acc.a, acc.a);
}
