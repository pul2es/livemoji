//! name: Briefcase
//! char: 💼
//! kind: free
//! zoom: 1.04
//! turn: 0.40
//! poke: squash=-.7 flip=1.9

const MID = vec3f(0, -.225, 0);      // middle of the body
const SIZE = vec3f(.912, .665, .205);
const HINGE = vec2f(.330, .205);     // y, z of the line the flap bends along
const LONG = .860;                   // from there to its lowest edge
const BOW = .260;                    // where its sides begin to curve
fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.9)) * rx(.13) * ry(-.20); }
// Cosine and sine of the flap's angle, and how far the button is in: `render` sets them.
var<private> bend: vec3f;
// The lock snaps, the flap swings up and falls shut with a small bounce.
fn snap() -> f32 { return sm(.0, .05, m.flip) * sm(.90, .82, m.flip); }
fn swing() -> f32 {
  let f = m.flip; let fall = max(f - .74, 0.);
  return 2.10 * sm(.07, .34, f) * sm(.76, .54, f) + .08 * abs(sin(fall * 26.)) * exp(-fall * 16.) * f32(f < 1.);
}
fn round3(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
// A filled bag swells a little in the middle.
fn swell(p: vec2f) -> f32 { let q = (p - MID.xy) / SIZE.xy; return .045 * max(1. - q.x * q.x, 0.) * max(1. - q.y * q.y, 0.); }
fn case_(p: vec3f) -> f32 {
  let q = p - MID; return round3(box2(q.xy, SIZE.xy, .075), abs(q.z) - SIZE.z - swell(p.xy), .070);
}
// The bag from the side, for what is wrapped around it.
fn profile(p: vec3f) -> f32 { return box2(vec2f(p.y - MID.y, max(abs(p.z) - swell(p.xy), 0.)), SIZE.yz, .070); }
// Below the flap it stands open in front.
fn mouth(p: vec3f) -> f32 { return box3(p - vec3f(0, .20, .16), vec3f(.800, .185, .28), .05); }
fn body(p: vec3f) -> f32 {
  let c = case_(p);
  // The flap goes on over the top and is the back of the bag.
  let cover = max(smax(profile(p) - .034 * sm(-.84, -.30, p.y), abs(p.x) - .900, .018), min(HINGE.x - p.y, max(p.z, -.840 - p.y)));
  return min(smax(c, -mouth(p), .015), cover);
}
// The strap goes the same way.
fn over(p: vec3f) -> f32 { return max(smax(profile(p) - .060, abs(p.x) - .150, .018), HINGE.x - p.y); }
fn sheets(p: vec3f) -> vec2f {
  let a = vec3f(turn2(p.xy - vec2f(-.10, -.10), .035), p.z - .125); let b = vec3f(turn2(p.xy - vec2f(.12, -.10), -.045), p.z - .06);
  return vec2f(box3(a, vec3f(.56, .36, .010), .006), box3(b, vec3f(.60, .41, .012), .006));
}
// Place on the flap: right, up from the hinge (0 to -LONG), out of the leather.
fn on_flap(p: vec3f) -> vec3f {
  let c = bend.x; let s = bend.y; let v = p.yz - HINGE; let y = c * v.x - s * v.y;
  return vec3f(p.x, y, c * v.y + s * v.x - swell(vec2f(p.x, HINGE.x + y)));
}
// Its outline: straight sides, a wide bow below.
fn outline(q: vec2f) -> f32 {
  let low = ellipse(vec2f(q.x, min(q.y + BOW, 0.)), vec2f(.900, LONG - BOW)); return low;
}
fn flap(q: vec3f) -> f32 { return round3(max(outline(q.xy), q.y - .03), abs(q.z - .014) - .020, .012); }
fn strap(q: vec3f) -> f32 { return round3(box2(vec2f(q.x, q.y + .36), vec2f(.150, .400), .01), abs(q.z - .040) - .020, .012); }
const LOCK = -.775;                  // the middle of the lock, from the hinge
fn plate(q: vec3f) -> f32 {
  let v = vec2f(q.x, q.y - LOCK); let d = box2(v, vec2f(.180, .165), select(.022, .100, v.y < 0.));
  return round3(d, abs(q.z - .058) - .032, .012);
}
fn button(q: vec3f) -> f32 {
  return round3(length(vec2f(q.x, q.y - LOCK + .030)) - .072, abs(q.z - .092 + .012 * bend.z) - .018, .008);
}
// The arch of the handle; its middle is wrapped thicker.
fn grip(p: vec3f) -> f32 {
  let b = box2(p.xy - vec2f(0, .640), vec2f(.345, .215), .168);
  let r = .046 + .034 * sm(.196, .176, abs(p.x)) + .02 * m.small;
  return max(length(vec2f(b, p.z)) - r, .595 - p.y) * .92;
}
fn brass_(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x) - .345, p.y, p.z);
  let o = length(vec2f(box2(q.xy - vec2f(0, .555), vec2f(.062, .058), .035), q.z)) - .019;
  let foot = box3(q - vec3f(0, .490, 0), vec3f(.105, .022, .080), .012);
  let cap = max(length(vec2f(q.x, q.z)) - .056 - .02 * m.small, abs(q.y - .612) - .020);
  return min(min(o, foot), cap);
}
// What of it is left on the bag when the lock is open.
fn catch_(p: vec3f) -> f32 { return box3(p - vec3f(0, HINGE.x + LOCK, .245), vec3f(.075, .055, .025), .012); }
// Every part by its own distance; the last look leaves them for `shade`.
var<private> bag: vec4f;             // body, flap, strap, handle
var<private> lock: vec4f;            // plate, button, other brass, paper
fn map(p: vec3f) -> f32 {
  let q = on_flap(p); let s = sheets(p);
  bag = vec4f(body(p), flap(q), min(strap(q), over(p)), grip(p)); lock = vec4f(plate(q), button(q), min(brass_(p), catch_(p)), min(s.x, s.y));
  let b = min(bag, lock); return min(min(b.x, b.y), min(b.z, b.w));
}

// Waxed leather, from the shade to the sheen.
fn hide(v: f32) -> vec3f {
  var c = mix(lin(0x24110Bu), lin(0x4E2B1Du), sm(.0, .30, v)); c = mix(c, lin(0x7B4C33u), sm(.26, .58, v));
  c = mix(c, lin(0xA87C5Au), sm(.54, .82, v)); return mix(c, lin(0xCBA988u), sm(.80, 1.05, v));
}
// Thread along a seam: s runs along it, d is the distance to it. Light, and its shade below.
fn seam(c: vec3f, s: f32, d: f32) -> vec3f {
  let k = (abs(fract(s / .052) - .5) - .31) * .052; let e = length(vec2f(max(k, 0.), d)) - .0050;
  let r = mix(c, c * .45, sm(.012, .0, e) * .8); return mix(r, lin(0xCDA070u) * sat(.30 + c.x * 2.8), sm(.003, -.002, e));
}
const KEY = vec3f(-.4005, .7609, .5106);
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, ao: f32 }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = on_flap(p); let bo = bag.x; let fl = bag.y; let st = bag.z; let gr = bag.w; let pl = lock.x; let bu = lock.y; let br = lock.z;
  let low = min(bag, lock); let lo = min(min(low.x, low.y), min(low.z, low.w)); let dark = mix(vec3f(.34, .25, .22), vec3f(1), h.ao);
  let key = dot(h.n, KEY);
  if (lo == lock.w) {
    let front = p.z > .095; var c = mix(lin(0xE9C98Cu), lin(0xF4F2ECu), f32(front));
    let y = p.y - .035 * p.x; let row = abs(fract(y / .062) - .5) * .062;
    c = mix(c, lin(0x8A8F98u), sm(.010, .006, row) * step(abs(p.x + .10), .46) * step(y, .20) * .8 * f32(front));
    return c * mix(.45, 1., sm(-.2, .7, key)) * dark * mix(.55, 1., sm(-.02, .14, p.y - .015));
  }
  if (lo == pl || lo == bu || lo == br) {
    let x = q.x; let y = q.y - LOCK;
    var v = .50 + .42 * key + .20 * bump(h.r.y - .25, .22) - .25 * bump(h.r.y + .25, .18);
    if (lo == pl && h.nl.z * bend.x + h.nl.y * bend.y > .9) {
      v = .56 + .9 * y + .30 * bump(x + .35 * y + .075, .055) - .16 * bump(x - .08, .06) + .05 * (noise(vec2f(x * 3., y * 190.)) - .5) * (1. - m.small);
      // The hasp ends in a fine slit over the body of the lock.
      v = mix(v, .08, bump(y - .070, .006)); v = mix(v, .98, bump(y - .057, .006) * .8);
      v = mix(v, .15, sm(.095, .070, length(vec2f(x, y + .030))) * .8);
    }
    if (lo == bu) {
      let k = vec2f(x, y + .030); v = .70 + 3.4 * dot(k, vec2f(-.45, .8)) * select(-.4, 1., h.nl.z * bend.x + h.nl.y * bend.y > .9);
      let hole = min(length(k - vec2f(0, .012)) - .017, max(abs(k.x) - .008 + .10 * k.y, abs(k.y + .018) - .026));
      v = mix(v, .0, sm(.004, -.002, hole) * (1. - m.small));
    }
    return gold(v * .93 - .02) * dark;
  }
  // Leather: a broad dull sheen that follows the lamp, no window.
  let roam = .30 * m.warm * sin(m.time * 1.4);
  var v = .30 + .30 * key + .36 * sm(-.75, .50, p.y);
  let side = abs(h.nl.x) > .75 && abs(p.x) > .895;
  var grain = vec2f(0);
  if (lo == gr) { v = .16 + .52 * key + .12 * sm(.28, .10, abs(p.x)); }
  else if (lo != bo || !side) { v += .16 * bump(p.x + .42 - .4 * p.y - roam, .42) * h.n.z - .10 * sm(.2, .95, p.x); }
  if (lo == st) { v = v * .70 - .03; }
  if (lo == bo) { v = mix(v * mix(.92, 1., step(HINGE.x, p.y)), .27 + .12 * p.y, sm(.55, .85, abs(h.nl.x)) * step(.895, abs(p.x))); }
  // Fine pebbles, lit from above.
  let at = select(select(p.xy, p.zy, side), p.xz, abs(h.nl.y) > .8) * 118.;
  v += (noise(at) - noise(at + vec2f(-.4, .7))) * .060 * (1. - m.small);
  var c = hide(v) * dark;
  let cover = lo == bo && p.y > HINGE.x && abs(p.x) < .901 && !side; var thread = vec2f(0, 1);
  if (lo == fl || cover) {
    let t = atan2(q.x / .900, -(q.y + BOW) / (LONG - BOW));
    let d = select(outline(q.xy), abs(p.x) - .900, cover);
    let up = sign(q.x) * (1.183 + BOW + select(q.y, p.y - p.z + HINGE.y + .034 - HINGE.x, cover));
    // Burnished at the cut, with one thin light where the edge turns over.
    c *= mix(.42, 1., sm(-.004, -.024, d)) * (1. + .22 * bump(d + .030, .007));
    thread = vec2f(select(up, .753 * t + .076 * sin(2. * t), q.y < -BOW), d + .056);
    // The lining.
    if (lo == fl && h.nl.z * bend.x + h.nl.y * bend.y < -.3) { c = mix(lin(0x5A3A2Au), lin(0x8C6245u), sm(-.9, .0, q.y)) * dark; thread.y = 1.; }
  }
  if (lo == st) { c *= mix(.45, 1., sm(.150, .137, abs(q.x))); thread = vec2f(select(q.y, p.y - p.z, p.y > HINGE.x + .02), abs(q.x) - .118); }
  if (lo == bo && !side && p.y < HINGE.x && h.nl.z > .5) {
    let b = abs(p.xy - MID.xy) - SIZE.xy; thread = vec2f(select(p.x, p.y, b.x > b.y), max(b.x, b.y) + .055);
    // The flap shades the bag below it.
    c *= mix(1., .45, exp(-max(outline(q.xy), 0.) / .035) * max(bend.x, 0.));
  }
  if (side && lo == bo) { c *= 1. - .6 * bump(p.z, .012) + .3 * bump(p.z + .022, .010); }
  return seam(c, thread.x, thread.y);
}
// Rays of one pixel share the way of a beam as wide as the pixel, and the open air
// the first of them found, with the depth it lay at.
var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.); let none = min(i32(m.res), 0);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  var t = max(spot.start, .7); let first = spot.start < 0. && m.grid > 1.; var beam = first;
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  if (first) { t = .7; }
  let fall = swing(); bend = vec3f(cos(fall), sin(fall), snap());
  // One loop does it all, for the compiler unfolds `map` at every call: beam, ray,
  // four looks for the slope, four for the open air, and one at the point itself.
  let fine = clamp(px * .15, .0004, .0015); var look = -1; var p = vec3f(0); var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.;
  for (var i = 0; i < 118 + none; i++) {
    var e = select(o, mid, beam) + d * t; var far = 0.;
    let c = vec3f(f32(((look + 3) >> 1u) & 1), f32((look >> 1u) & 1), f32(look & 1)) * 2. - 1.;
    if (look >= 0) { far = .013 * f32((look - 3) * (look - 3)) + .012; e = p + select(n * far, c * .0008, look < 4); if (look == 8) { e = p; } }
    let h = map(e);
    if (look < 0) {
      if (t > 3.2) { if (beam) { spot.start = 9.; } return vec4f(0); }
      let near = h * .90;
      if (beam) { if (near - r < .002) { beam = false; spot.start = t; } else { t += near - r; } continue; }
      if (near < fine || i > 105) { if (near > .008) { return vec4f(0); } p = e; look = 0; continue; }
      t += near; continue;
    }
    if (look < 4) { g += c * h; if (look == 3) { n = normalize(g); if (abs(t - air.y) < .012) { look = 7; } } }
    else if (look < 8) { ao += max(far - h, 0.) * k; k *= .6; }
    else { break; }
    look++;
  }
  if (abs(t - air.y) >= .012) { air = vec2f(sat(1. - 3.4 * ao), t); }
  let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, n, w, reflect(vec3f(0, 0, -1), w), air.x)), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
