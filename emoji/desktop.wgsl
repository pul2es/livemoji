//! name: Desktop computer
//! char: 🖥️
//! kind: free
//! zoom: 1.03
//! turn: 0.28
//! poke: squash=-.6 hop=.5 flip=2.3

// A solid like those of `march`, but its shade is told by the drawing: that compiles faster.
struct Hit { p: vec3f, nl: vec3f, n: vec3f, key: f32 }
const KEY = vec3f(-.40, .76, .51);
const SIZE = vec2f(.965, .590);   // half of the screen
const MID = vec3f(0, .245, .02);
const DOWN = -.735;               // top of the foot
const NECK = -.115;               // z of the neck
fn pose() -> mat3x3f { return rz(.010 * m.warm * sin(m.time * 1.9)) * rx(.235); }
fn slab(d: f32, z: f32, half: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - half) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
// The screen leans back, so that it looks at you.
fn on_screen(p: vec3f) -> vec3f { let q = p - MID; return vec3f(q.x, turn2(q.yz, .205)); }
fn plan(q: vec2f) -> f32 { return box2(q, SIZE, .048); }
fn screen(p: vec3f) -> f32 {
  let q = on_screen(p); let d = plan(q.xy);
  // Thin at the edges, a little fuller behind.
  return slab(d, q.z + .012, .020, .008);
}
// One sheet of aluminium: the neck runs out into the foot.
fn neck2(q: vec2f) -> f32 { return abs(q.x) - .165 - .030 * sm(-.36, DOWN, q.y) - .02 * m.small; }
fn foot2(p: vec3f) -> f32 { return box2(vec2f(p.x, p.z - .055), vec2f(.430, .300), .060); }
fn stand(p: vec3f) -> f32 {
  let foot = slab(foot2(p), p.y - DOWN + .019 + .012 * m.small, .019 + .012 * m.small, .008);
  let neck = max(slab(neck2(p.xy), p.z - NECK, .018, .008), max(p.y - .20, DOWN - .02 - p.y));
  return smin(foot, neck, .040);
}
fn map(p: vec3f) -> f32 { return min(screen(p), stand(p)); }

fn metal(v: f32) -> vec3f {
  var c = mix(lin(0x4A4F58u), lin(0x8E949Du), sm(.0, .36, v)); c = mix(c, lin(0xC3C7CDu), sm(.30, .66, v));
  return mix(c, lin(0xF6F7F9u), sm(.64, 1., v));
}
// What is on it while it is awake: slow bands of evening light.
fn wall(q: vec2f) -> vec3f {
  let t = m.time * .45;
  let a = q.y + .16 * sin(q.x * 2.1 + t) + .06 * sin(q.x * 4.3 - t * 1.4);
  var c = mix(lin(0x12305Eu), lin(0x1C6E96u), sm(-.60, -.22, a)); c = mix(c, lin(0x35B7A8u), sm(-.30, .06, a));
  c = mix(c, lin(0xA9DFA0u), sm(.0, .30, a)); c = mix(c, lin(0xFFD59Au), sm(.24, .50, a + .12 * q.x));
  return mix(c, lin(0xFF9F87u), sm(.42, .80, a + .22 * q.x));
}
fn over(c: vec3f, k: vec3f, d: f32) -> vec3f { return mix(c, k, sat(.5 - d / .006)); }
// The window: springs open, stays a while, shrinks away.
fn window(c0: vec3f, at: vec2f) -> vec3f {
  let f = m.flip; let t = max(f - .06, 0.) * 2.3;
  let s = (1. - exp(-t * 9.) * cos(t * 15.)) * step(.06, f) * sm(.90, .76, f);
  if (s < .02) { return c0; }
  let q = (at - vec2f(0, -.42 * (1. - min(s, 1.)))) / s; let half = vec2f(.560, .375);
  let d = box2(q, half, .034);
  let show = sat(s * 2.5);
  var c = c0 * (1. - .50 * show * exp(-max(box2(q + vec2f(0, .035), half, .05), 0.) / .055));
  var k = mix(lin(0xE9EBEFu), lin(0xFFFFFFu), sm(-.4, .3, q.y));
  k = over(k, lin(0xD9DEE6u), q.x + .235);                       // list at the left
  for (var i = 0; i < 4; i++) {
    let y = .165 - .110 * f32(i);
    k = over(k, select(lin(0xAEB7C5u), lin(0x2FA79Bu), i == 0), box2(q - vec2f(-.400, y), vec2f(.110, .026), .026));
  }
  // A picture and two lines of text.
  let pic = box2(q - vec2f(.160, .080), vec2f(.340, .140), .022);
  k = over(k, wall(vec2f(q.x * 1.5, q.y * 2.4 - .1)), pic);
  k = over(k, lin(0xB4BCC8u), box2(q - vec2f(.120, -.150), vec2f(.300, .022), .022));
  k = over(k, lin(0xCDD3DBu), box2(q - vec2f(.040, -.245), vec2f(.220, .022), .022));
  k = over(k, mix(lin(0x3C4656u), lin(0x596579u), sm(.29, .37, q.y)), .275 - q.y);   // title bar
  k = over(k, lin(0xFF8F7Au), length(q - vec2f(.505, .325)) - .020);
  k = over(k, lin(0x9AA6B8u), box2(q - vec2f(-.330, .325), vec2f(.150, .016), .016));
  return mix(c, k, sat(.5 - d * s / .006) * show);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = on_screen(p); let fine = 1. - m.small;
  let on = max(sat(m.warm), sm(.0, .07, m.flip) * sm(1., .86, m.flip));
  let turn = 1.6 * h.n.x + h.n.y;
  if (screen(p) < stand(p)) {
    let d = plan(q.xy);
    if (h.nl.z * cos(.205) + h.nl.y * sin(.205) > .9) {
      // Black glass up to a thin frame of metal, and in it the picture.
      let g = d + .017 + .035 * m.small; let s = box2(q.xy, SIZE - .062, .014);
      var k = mix(lin(0x07080Au), lin(0x2B2E34u), sm(-.70, .62, q.y));
      // One sheet of light with a slanted edge; it slides as the thing turns.
      let e = q.x - .36 + .40 * q.y - turn * .9;
      let sheen = sat(.5 + e / .006) * mix(.04, 1., sm(-.62, .62, q.y));
      k += lin(0x7A8089u) * sheen * .42;
      if (on > 0.) {
        let lit = window(wall(q.xy), q.xy) + sheen * .045;
        k = mix(k, lit, sat(.5 - s / .005) * on);
      }
      // The border is a shade darker than the picture, and holds a small lens.
      k *= mix(1., .62, sat(.5 + s / .005) * fine);
      let eye = length(q.xy - vec2f(0, SIZE.y - .039));
      k = mix(k, mix(lin(0x3C4B66u), lin(0x0A0D14u), sm(.0, .007, eye)), sat(.5 - (eye - .010) / .004) * fine);
      let v = .66 - .10 * m.small + .13 * q.y / SIZE.y - .10 * q.x;
      return mix(metal(v), k, sat(.5 - g / .005));
    }
    return metal(.26 + .58 * sm(-.4, .9, h.key));
  }
  let brush = noise(vec2f(p.x * 2., p.y * 190.)) + noise(vec2f(p.x * 1.3, p.y * 83.)) - 1.;
  let light = wall(vec2f(p.x * .6, -.12)) * on;
  if (h.nl.y > .86) {
    // The foot, brushed across, bright where the screen's light would fall.
    let grain = noise(vec2f(p.x * 2., p.z * 170.)) + noise(vec2f(p.x * 1.1, p.z * 71.)) - 1.;
    var v = .74 + .22 * bump(p.x + .16 + turn * .3, .22) - .16 * sm(.05, .42, p.x) + grain * .06 * fine;
    // Mirrors the neck a little, and lies in its shade.
    v -= .40 * exp(-max(length(vec2f(max(abs(p.x) - .20, 0.), p.z - NECK - .05)), 0.) / .055);
    let rim = -foot2(p);
    v += .16 * sm(.018, .008, rim);
    return metal(v - .12 * m.small) + light * .22 * sm(-.2, .3, p.z);
  }
  if (p.y < DOWN - .006) { return metal(.30 + .30 * bump(p.x + .16, .25) + .3 * sm(.2, .8, h.nl.y)); }
  // The neck: light along it, the shade of the screen above, a hole for the cable.
  let under = MID.y - SIZE.y - .035 - p.y;
  let bend = sm(.15, .8, h.nl.y);
  var v = .60 + .24 * bump(p.x + .045 + R[2].x * .35, .085) - .20 * sm(.0, .20, p.x) - .08 * sm(-.09, -.19, p.x) + brush * .05 * fine+ .10 * bend * sm(.2, .0, abs(p.x));
  v = mix(v, .50, sm(.5, .9, abs(h.nl.x)));
  v *= mix(.36, 1., sm(.0, .12, under));
  var c = metal(v - .12 * m.small) + light * .06;
  let o = length(p.xy - vec2f(0, -.535)) - .043; let below = sat(.5 + .5 * (-.535 - p.y) / .05);
  c = mix(c, metal(.95 * below + .30), sat(.5 - (o - .009) / .005) * fine);
  c = mix(c, mix(lin(0x14161Au), lin(0x4A4F57u), below * below), sat(.5 - o / .005) * fine);
  return c;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let o = to_local(vec3f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1., 1.4)); let d = to_local(vec3f(0, 0, -1));
  var t = .7; var near = false;
  for (var i = 0; i < 80; i++) {
    let h = map(o + d * t);
    if (h < .0005) { near = true; break; }
    t += h * .92;
    if (t > 2.4) { break; }
  }
  if (!near) { return vec4f(0); }
  let p = o + d * t; var nl = vec3f(0); let four = 4 + i32(m.small * .1);
  for (var i = 0; i < four; i++) {
    let e = vec3f(vec3<i32>(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    nl += e * map(p + e * .0007);
  }
  nl = normalize(nl); let n = to_world(nl);
  return vec4f(pow(clamp(shade(Hit(p, nl, n, dot(n, normalize(KEY)))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
