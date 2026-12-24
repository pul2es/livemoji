//! name: Crown
//! char: 👑
//! kind: march
//! zoom: 1.205
//! turn: 0.33
//! poke: hop=2.4 squash=-1.2 flip=1.15

const STEP = .8;
fn ease() -> f32 { let f = m.flip; return f * f * f * (f * (f * 6. - 15.) + 10.); }
fn pose() -> mat3x3f { return rz(-.05 + .025 * m.warm * sin(m.time * 1.7)) * rx(.27) * ry(.09 + .12 * m.warm * sin(m.time * 1.1) + ease() * TAU); }
const LOW = -.62;
const BAND = -.43;     // middle of the band
const TIP = .53;
fn wall(y: f32) -> f32 { let t = y + .62; return .835 + .05 * t + .105 * t * t; }
// Angle around the axis, folded so that every one of n parts looks the same.
fn fold(a: f32, n: f32) -> f32 { return a - round(a * n / TAU) * TAU / n; }
// Way from the axis, height, angle from the nearest point of the crown.
fn around(p: vec3f) -> vec3f { return vec3f(length(p.xz), p.y, fold(atan2(p.x, p.z), 5.)); }
// The sheet between the points: negative inside it.
fn cut(q: vec3f) -> f32 {
  let s = (TAU / 10. - abs(q.z)) * .92;
  return -ellipse(vec2f(s, q.y - .50), vec2f(.525 - .05 * m.small, .655));
}
fn body(q: vec3f) -> f32 {
  let e = cut(q); let r = q.x - wall(q.y);
  // A thin sheet with a raised hem along its edge.
  let hem = sm(-.060, -.046, e);
  let sheet = smax(max(r - .011 * hem, -r) * .97 - .017 - .012 * m.small, max(e, max(q.y - TIP, LOW - q.y)), .012);
  let y = abs(q.y - BAND);
  let band = max(max(r - .034, -.018 - r), y - .17);
  let rims = length(vec2f(r - .014, y - .172)) - .030;
  return min(smin(sheet, band, .02), rims);
}
fn tips(q: vec3f) -> f32 {
  return length(vec3f(q.x * sin(q.z), q.y - TIP - .035, q.x * cos(q.z) - wall(TIP))) - .086 - .025 * m.small;
}
// Under every point an oval stone, between them small round ones that go at text size. xyz in the stone, w its size.
fn stone(q: vec3f) -> vec4f {
  let h = TAU / 20.; let big = abs(q.z) < h; let a = select(abs(q.z) - 2. * h, q.z, big);
  return vec4f(q.x * sin(a), q.y - BAND, q.x * cos(a) - .882, select(0., 1., big));
}
fn size(s: vec4f) -> vec2f { return mix(vec2f(.064, .064), vec2f(.150, .112), s.w) * (1. + .40 * m.small); }
fn jewel(s: vec4f) -> f32 { return max(ellipsoid(s.xyz, vec3f(size(s), .045 + .035 * s.w)), -.01 - s.z) + m.small * (1. - s.w); }
fn setting(s: vec4f) -> f32 { return length(vec2f(ellipse(s.xy, size(s) + .010), s.z)) - .019 + m.small * (1.03 - s.w); }
fn map(p: vec3f) -> f32 {
  let q = around(p); let s = stone(q);
  return min(min(smin(body(q), tips(q), .022), setting(s)), jewel(s));
}
// Gold by brightness: olive brown, ochre, gold, pale light.
// The room in the metal: tall lamps with dark between, by the direction around the axis.
fn turned(h: Hit) -> f32 {
  let up = h.n.y; let u = h.n.x / max(length(h.n.xz), .05); let on = sm(1., .45, abs(up));
  var c = .60 + on * (.42 * bump(u + .50, .15) + .12 * bump(u + .60, .36) - (.34 - .24 * m.small) * bump(u - .33, .21) + .28 * bump(u - .74, .12));
  c -= .34 * sm(.84, 1., abs(u)) * on;
  return c + .26 * sm(.2, .8, up) * sm(-.9, .5, h.key) - .34 * sm(-.15, -.9, up);
}
fn ball(h: Hit) -> f32 {
  // Lit from above, dark towards the foot, with a last light along the lower edge.
  return .10 + .72 * sm(-.25, .95, h.key) + .34 * bump(h.edge - .72, .20) * sm(.15, -.35, h.key) - .16 * sm(.75, 1., h.edge) * sm(-.4, .2, h.key)
    + .60 * lamp(h.r, normalize(vec3f(-.50, .54, .64)), vec2f(.18, .13), .20);
}
fn shade(h: Hit) -> vec3f {
  let q = around(h.p); let s = stone(q); let j = jewel(s); let t = tips(q);
  let run = to_world(h.p).x - mix(-1.5, 1.5, sm(.30, 1., m.flip)) + .3 * (h.p.y - BAND);
  let glint = bump(run, .12) * step(m.flip, .9999) * step(0., h.n.z);
  if (j < min(min(body(q), t), setting(s))) {
    // A domed stone: deep at the rim, light gathers on the far side of the lamp.
    let d = s.xy / size(s) * vec2f(sign(select(q.z, 1., s.w > .5)), 1.);
    var c = mix(lin(0x3E0010u), lin(0xC40A2Cu), sm(1.05, .25, length(d - vec2f(.16, -.22))));
    c = mix(c, lin(0xFF4A5Eu), bump(length((d - vec2f(.26, -.46)) * vec2f(.8, 1.3)), .42) * .85);
    if (s.w < .5) {
      c = mix(lin(0x04123Eu), lin(0x1246C0u), sm(1.05, .2, length(d - vec2f(.16, -.22))));
      c = mix(c, lin(0x5CA4FFu), bump(length(d - vec2f(.26, -.46)), .42) * .85);
    }
    c = mix(c, vec3f(1), lamp(h.r, normalize(vec3f(-.52, .60, .60)), vec2f(.25, .13), .17) * .92);
    return c * (1. + 1.3 * glint) * mix(.5, 1., h.ao);
  }
  let dark = mix(vec3f(.30, .19, .08), vec3f(1), h.ao);
  // Inside the gold sees only itself.
  let into = sm(-.004, -.014, q.x - wall(q.y)) * sm(.1, -.1, dot(h.nl.xz, h.p.xz));
  let x = to_world(vec3f(h.p.x, 0, h.p.z)).x / q.x;
  let v = .22 + .16 * sm(-.7, .5, h.p.y) - .16 * bump(x + .45, .30) + .26 * bump(x + .05, .16) + .20 * bump(x - .55, .22) - .13 * m.small;
  var c = mix(gold(turned(h) + glint * .42), gold(v) * vec3f(1., .90, .72), into);
  c = mix(c, gold(ball(h)), sm(.025, .0, t)) * dark;
  return c;
}
