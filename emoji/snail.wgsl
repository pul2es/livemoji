//! name: Snail
//! char: 🐌
//! kind: free
//! zoom: 1.10
//! turn: 0.34
//! poke: squash=-.6 flip=2.4

// The click: first the stalks go in, then head and foot; a while later all comes back,
// the stalks last.
fn between(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn pose() -> mat3x3f { // Inside, it still rocks a little.
  return rz(.045 * between(.14, .26, .40, .56) * sin(m.flip * 46.)) * ry(-.10) * rx(.05); }

// ---- Worked out once a sample.
var<private> hide: f32;     // 1 while the body is in the shell
var<private> hub: vec2f;    // the middle of the spiral
var<private> A: vec2f;      // the middle line of the body: tail, bend, head
var<private> B: vec2f;
var<private> C: vec2f;
var<private> root: mat3x2f; // where the stalks begin and end, x, y, z of the far and the near one
var<private> tip: mat3x2f;
var<private> feeler: mat3x2f;
var<private> bulb: f32;
fn ready() {
  hide = between(.07, .24, .50, .80); let shy = between(.0, .10, .78, 1.); let out_ = 1. - shy;
  let mouth = vec2f(.20, -.52); let sway = m.warm * sin(m.time * 1.7) * .018;
  hub = vec2f(-.365, -.225 - .150 * hide);
  A = mix(vec2f(-.960, -.830), mouth, hide); B = mix(vec2f(.860, -.860), mouth, hide); C = mix(vec2f(.735 + sway, .165), mouth, hide);
  bulb = (.056 + .018 * m.small) * mix(1., .5, shy);
  let near_ = vec2f(-1., 1.);   // the far one, then the near one
  let w = m.warm * sin(m.time * 2.6 + near_ * .9); let up = m.warm * .015 * sin(m.time * 3.7 + near_);
  root = mat3x2f(C.x + .030 - .050 * near_, vec2f(C.y + .050), .060 * near_);
  tip = mat3x2f(root[0] + (.040 - .085 * near_ + .060 * w) * out_, root[1] + .02 + (.500 + .020 * near_ + up) * out_, root[2] + .050 * near_ * out_);
  feeler = mat3x2f(C.x + .150 + (.090 - .034 * near_ + .010 * w) * out_, C.y - .075 - (.098 + .016 * near_ + .018 * w.yx) * out_, .062 * near_);
}

// ---- The shell: a tube along a logarithmic spiral. It grows clockwise over the top and
// ends in a lip at the lower right; each turn is 2.2 times as large as the one before.
const GROW = .12549;
const BIG = .90;
const LAST = -.50;
struct Turn { d: f32, along: f32, across: f32 }
fn shell(p: vec3f) -> Turn {
  let s = vec3f(p.xy - hub, p.z); let r = max(length(s.xy), 1e-3); var a = atan2(s.y, s.x) - LAST; a -= TAU * floor(a / TAU);
  let k = clamp(floor((log(BIG / r) / GROW - a) / TAU), 0., 4.);
  // The turn below the point, and the next one inwards, which stands out a little more.
  let along = vec2f(a + TAU * k, a + TAU * k + TAU); let edge = BIG * exp(-GROW * along);
  let thick = .310 * edge; let u = vec2f(r) - edge + thick; let v = (vec2f(s.z) - .40 * (BIG - edge)) / 1.12;
  let e = sqrt(u * u + v * v); let rib = (1. - m.small) * .0105 * thick * cos(44. * along + 5. * (u / thick) * (u / thick));
  let d = e - thick + rib;
  // The lip, a flat ring of its own thickness.
  let t = turn2(s.xy, -LAST) - vec2f(BIG * .69, .0);
  let lip = ellipsoid(vec3f(t.x, t.y, s.z / 1.12), vec3f(.295, .040, .295));
  let one = d.x < d.y;
  let low = select(d.y, d.x, one);
  return Turn(min(low, lip), select(select(along.y, along.x, one), -.01, lip < low), select(u.y / thick.y, u.x / thick.x, one));
}

// The nearest place on a bent line, as a number from 0 to 1.
fn on_bend(p: vec2f) -> f32 {
  let a = B - A; let b = A - 2. * B + C; let d = A - p;
  // It starts from the nearer one of two guesses and slides to the foot of the plumb line.
  var t = sat(dot(p - A, B - A) / max(dot(a, a), 1e-4) * .62);
  let up = sat(.5 + .5 * (p.y - B.y) / max(C.y - B.y, 1e-3)); t = max(min(t, .75), up * step(.0, C.x - p.x + .35) * sm(-.72, -.30, p.y));
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let v = d + t * (2. * a + b * t); let w = 2. * (a + b * t); t = sat(t - dot(v, w) / max(dot(w, w) + 2. * dot(v, b), .35 * dot(w, w) + 1e-4));
  }
  return t;
}
fn body(p: vec3f) -> f32 {
  let t = on_bend(p.xy); let on = A + t * (2. * (B - A) + t * (A - 2. * B + C)); let w = 1. - .4 * hide;
  let thick = (.010 + .198 * sm(-.08, .42, t) - .064 * sm(.48, .86, t) + .040 * sm(.80, 1., t)) * w;
  var d = length(vec3f(p.xy - on, p.z * .92)) - thick;
  // The muzzle, then the foot: a flat sole, rounded in front, in waves while it creeps.
  d = smin(d, ellipsoid(p - vec3f(C + vec2f(.100, -.040), 0.), vec3f(.105, .090, .095) * w), .13);
  let wave = m.warm * .017 * sin(p.x * 19. - m.time * 7.); let a = mix(-.965, .10, hide); let e = clamp(p.x, a, mix(.495, .20, hide));
  let g = mix(.020, .150, sm(-.15, 1.15, (e - a) / 1.46)); let v = p.y - mix(-.880 + g, -.56, hide) - wave;
  d = smin(d, (length(vec3f(p.x - e, v, p.z * .60)) - g * w), .10);
  // The rim of skin at the mouth of the shell.
  d = smin(d, ellipsoid(p - vec3f(.120, -.570 + .08 * hide, 0.), vec3f(.200, .150, .190) * w), .12);
  return smax(d, -.862 - p.y, .030);
}
// Both stalks at once, then both feelers: distances of two in one number each.
fn sticks(p: vec3f, a: mat3x2f, b: mat3x2f, wa: f32, wb: f32) -> vec2f {
  let x = b[0] - a[0]; let y = b[1] - a[1]; let z = b[2] - a[2]; let u = p.x - a[0]; let v = p.y - a[1]; let w = p.z - a[2];
  let t = clamp((u * x + v * y + w * z) / max(x * x + y * y + z * z, vec2f(1e-5)), vec2f(0), vec2f(1));
  let i = u - x * t; let j = v - y * t; let k = w - z * t;
  return sqrt(i * i + j * j + k * k) - mix(vec2f(wa), vec2f(wb), t * (2. - t));
}
fn stalks(p: vec3f) -> vec2f {
  let s = sticks(p, root, tip, .052 + .010 * m.small, .020 + .022 * m.small);
  let x = (p.x - tip[0]) / .92; let y = (p.y - tip[1]) / 1.22; let z = p.z - tip[2]; let e = sqrt(x * x + y * y + z * z) - bulb;
  let f = sticks(p, mat3x2f(vec2f(C.x + .13), vec2f(C.y - .05), feeler[2] * .8), feeler, .028, .0125);
  return vec2f(min(smin(s.x, e.x, .035), smin(s.y, e.y, .035)), min(f.x, f.y));
}
// What was near at the last look: shell, body, place along and across the turn.
var<private> near: vec4f;
fn map(p: vec3f) -> f32 {
  let s = shell(p); let k = stalks(p); let b = smin(smin(body(p), k.x, .075), k.y, .035);
  near = vec4f(s.d, b, s.along, s.across);
  return min(s.d, b);
}

// ---- Colour.
fn horn(v: f32) -> vec3f {
  var c = mix(hex(0x34160Au), hex(0x73390Fu), sm(.02, .28, v)); c = mix(c, hex(0xB06C2Au), sm(.22, .48, v));
  c = mix(c, hex(0xDDA660u), sm(.42, .70, v)); return mix(c, hex(0xF8DDA8u), sm(.66, .96, v));
}
fn skin_(v: f32) -> vec3f {
  var c = mix(hex(0x543B2Cu), hex(0x8F7057u), sm(.02, .28, v)); c = mix(c, hex(0xC3AA8Cu), sm(.22, .50, v));
  c = mix(c, hex(0xE4D2B6u), sm(.44, .72, v)); return mix(c, hex(0xFAF0DEu), sm(.68, .96, v));
}
fn paint(p: vec3f, nl: vec3f, by: vec4f, ao: f32, px: f32) -> vec3f {
  let n = to_world(nl); let edge = 1. - sat(n.z); let r = reflect(vec3f(0, 0, -1), n); let fine = 1. - m.small;
  if (by.x < by.y) {
    let v = .10 + .48 * n.z + .40 * n.y - .18 * n.x;
    // Growth: uneven stripes across the tube, darker at the seam.
    let grain = noise(vec2f(by.z * 11., by.w * 1.2 + 7.)) - .5; let hair = noise(vec2f(by.z * 46., 3.)) - .5;
    let seam = max(sm(.50, 1.05, by.w), sm(-.10, -.75, by.w));
    var c = horn(v + (.12 * grain + .10 * hair) * fine + .05 - (.30 + .15 * m.small) * seam);
    c = mix(c, hex(0x9A4E16u), .28 * bump(by.w - .50, .16));
    if (by.z < .0) { c = horn(v + .12); }
    c = mix(c, hex(0x5A2A0Cu), .5 * pow(edge, 3.) * mix(1., .4, sm(-.4, .7, n.y)));
    let gloss = lamp(r, normalize(vec3f(-.34, .74, .58)), vec2f(.30, .20), .30);
    c = mix(c, hex(0xFFEBC4u), .42 * gloss);
    return c * mix(vec3f(.40, .30, .26), vec3f(1), ao);
  }
  let v = .17 + .40 * n.z + .44 * n.y - .14 * n.x + .06 * p.y;
  let pores = noise(p.xy * vec2f(90., 70.)) - .5;
  var c = skin_(v + .035 * pores * fine);
  // A small mouth.
  let lip = arc(vec2f(p.x - C.x, C.y - p.y), vec2f(.108, -.010), .105, .62, .16, .0050, .0020);
  c = mix(c, hex(0x5A3B2Cu), .7 * sm(.007, -.001, lip) * step(0., p.z) * fine * (1. - hide));
  c = mix(c, hex(0x7A5C48u), .5 * pow(edge, 3.) * mix(1., .4, sm(-.4, .7, n.y)));
  // Moist: a thin light where it turns to the lamp.
  let wet = lamp(r, normalize(vec3f(-.30, .80, .52)), vec2f(.34, .10), .14);
  c = mix(c, hex(0xFFFAEEu), .75 * wet);
  // The shell throws a short shade on the back.
  c *= mix(vec3f(.52, .42, .38), vec3f(1), ao);
  c = mix(c, hex(0x4E3324u), .55 * exp(-max(by.x, 0.) / .045));
  // Eyes at the tips.
  for (var i = 0; i < 2 + min(i32(m.res), 0); i++) {
    let q = p - vec3f(tip[0][i] + .008, tip[1][i] + .012, tip[2][i]);
    let d = ellipse(q.xy, vec2f(.72, 1.0) * bulb) - .012 * m.small;
    if (q.z > 0. && length(q) < .12) {
      var b = mix(hex(0x0B0706u), hex(0x4A3228u), sm(.02, -.05, q.y));
      b = mix(b, hex(0xFFFFFFu), sm(1.25, .75, length((q.xy - vec2f(-.012, .022)) / vec2f(.013, .016))) * fine);
      c = mix(c, b, sat(.5 - d / px));
    }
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
  var hit = false; var at_ = vec3f(0); var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; var j = -1; var looks = 8; var by = vec4f(0);
  for (var i = 0; i < 100 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((j + 3) >> 1u) & 1, (j >> 1u) & 1, j & 1)) * 2. - 1.;
    let l = f32(j - 3); let far = .010 * l * l + .01;
    let h = map(select(select(o, mid, beam) + d * t, at_ + select(n * far, e * .0010, j < 4), j >= 0));
    if (j < 0) {
      if (beam) {
        if (h * .92 - r < .003) { beam = false; spot.start = t; } else { t += h * .92 - r; if (t > 2.) { spot.start = 9.; break; } }
      } else if (h < clamp(px * .35, .0006, .002) || (i > 86 && h < .008)) {
        hit = true; j = 0; at_ = o + d * t; if (abs(t - air.y) < .02) { looks = 4; }
      } else { t += h * .92; if (t > 2. || i > 87) { break; } }
    } else {
      if (j < 4) { g += e * h; if (j == 3) { n = normalize(g); by = near; } } else { ao += max(far - h, 0.) * k; k *= .62; }
      j++; if (j >= looks) { break; }
    }
  }
  if (!hit) { return vec4f(0); }
  if (looks == 8) { air = vec2f(sat(1. - 2.8 * ao), t); }
  return vec4f(paint(at_, n, by, air.x, px), 1.);
}
