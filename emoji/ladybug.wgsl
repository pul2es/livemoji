//! name: Ladybug
//! char: 🐞
//! kind: free
//! zoom: 1.07
//! turn: 0.36
//! poke: squash=-.8 flip=2.3

// The click: the cases open, the wings come out and whirr, then all of it back.
fn between(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn pose() -> mat3x3f {
  let up = between(.16, .30, .68, .86);
  return rz(.030 * m.warm * sin(m.time * 2.1) + .10 * up * sin(m.flip * 15.));
}

// Worked out once a sample: the turn of a case around its hinge, how open it is, the size in flight.
var<private> CASE: mat3x3f;
var<private> ajar: f32;
var<private> size: f32;
const HINGE = vec3f(.17, .36, .10);
fn ready() {
  ajar = between(.02, .20, .80, .97); size = 1. - .24 * between(.02, .24, .74, .95);
  let up = rx(.62 * ajar); let out_ = rz(1.10 * ajar);
  CASE = out_ * up;
}

// ---- Shape, seen from above: x to the side and folded, y to the head, z to the viewer.
fn dome(p: vec3f) -> f32 {
  // Broad shoulders: the front half is drawn out longer and ends under the collar.
  let y = p.y + .230;
  return ellipsoid(vec3f(p.x, y, p.z + .05), vec3f(.690, select(.715, .830, y > 0.), .48)) * .95;
}
fn in_case(q: vec3f) -> vec3f { return (q - HINGE) * CASE + HINGE; }
fn wing_case(q: vec3f) -> f32 {
  let e = in_case(q); let d = dome(e);
  return smax(smax(d, -d - .05, .02), -e.x, .030);
}
fn collar(q: vec3f) -> f32 {
  // Widest behind, where it lies on the cases; a shallow bay in front takes the head.
  let d = ellipsoid(vec3f(q.x, q.y - .385, q.z + .05), vec3f(.515, .320, .43));
  return smax(smax(d, .355 - .16 * q.x * q.x - q.y, .035), .20 - length(vec2f(q.x * .75, q.y - .815)), .05);
}
fn head(q: vec3f) -> f32 { return ellipsoid(q - vec3f(0, .665, -.06), vec3f(.225, .150, .20)); }
fn eye(q: vec3f) -> f32 { return ellipsoid(q - vec3f(.186, .700, -.03), vec3f(.058, .066, .07)); }
fn belly(q: vec3f) -> f32 {
  return ellipsoid(q - vec3f(0, -.20, -.10), vec3f(.500, .640, .32)) - .008 * cos(q.y * 44.) * sm(.2, .0, q.y);
}
// How far the parts were at the last look: case, collar, head, belly.
var<private> near: vec4f;
fn map(p: vec3f) -> f32 {
  let q = vec3f(sqrt(p.x * p.x + .00001), p.yz);
  near = vec4f(wing_case(q), collar(q), min(head(q), eye(q)), belly(q));
  return min(min(near.x, near.y), min(near.z, near.w));
}
// ---- Colour.
fn lacquer(v: f32) -> vec3f {
  var c = mix(hex(0x3E0307u), hex(0x7C070Au), sm(.00, .24, v)); c = mix(c, hex(0xB9110Du), sm(.18, .46, v));
  c = mix(c, hex(0xE22A12u), sm(.40, .68, v)); c = mix(c, hex(0xF7461Au), sm(.62, .84, v)); return mix(c, hex(0xFF7A36u), sm(.80, 1.02, v));
}
fn horn(v: f32) -> vec3f {
  var c = mix(hex(0x0C0C0Fu), hex(0x212227u), sm(.05, .40, v)); c = mix(c, hex(0x3B3D45u), sm(.35, .72, v));
  return mix(c, hex(0x6D717Cu), sm(.70, 1.02, v));
}
fn pearl(v: f32) -> vec3f { return mix(mix(hex(0x8E8F98u), hex(0xD5D6DAu), sm(.15, .55, v)), hex(0xF7F6F2u), sm(.50, .90, v)); }
// Seven black spots: one shared by both cases, three on each.
fn spots(e: vec2f) -> f32 {
  let big = 1. + .22 * m.small;
  var d = ellipse(e - vec2f(0, .200), vec2f(.135, .125) * big);
  d = min(d, ellipse(turn2(e - vec2f(.365, .060), .30), vec2f(.112, .134) * big));
  d = min(d, ellipse(turn2(e - vec2f(.245, -.370), -.10), vec2f(.122, .136) * big));
  // In text the outer pair would only blur into the outline.
  return min(d, ellipse(turn2(e - vec2f(.530, -.330), .36), vec2f(.060, .132)) + .2 * m.small);
}
fn paint(p: vec3f, f: vec3f, by: vec4f, ao: f32, px: f32) -> vec4f {
  let n = to_world(f); let q = vec3f(abs(p.x), p.yz);
  let edge = 1. - sat(n.z); 
  let v = .44 * n.z + .44 * n.y - .16 * n.x + .12;
  // Each case is a dome of its own and carries its own window.
  let on_case = by.x < by.y;
  let bent = to_world(vec3f(1.15 * (p.x - .34 * sign(p.x)), f.y, abs(f.z)));
  let u = reflect(vec3f(0, 0, -1), normalize(select(n, bent, on_case)));
  let window = lamp(u, normalize(select(vec3f(-.15, .74, .66), vec3f(-.05, .64, .77), on_case)), select(vec2f(.62, .26), vec2f(.40, .17), on_case), select(.20, .07, on_case))
    * sm(.38, .82, u.y) * mix(1., .55, sm(-.1, .1, p.x) * f32(on_case));
  let dc = by.x; let da = by.y; let dh = by.z; let db = by.w;
  if (db < min(dc, min(da, dh))) {
    var c = mix(hex(0x120B0Cu), hex(0x4A3432u), sm(.2, .9, v)); c = mix(c, hex(0x8A3A1Cu), .5 * sm(.30, .42, q.x));
    return vec4f(c * mix(.45, 1., ao), 0.);
  }
  if (dc < min(da, dh)) {
    let e = in_case(q); let inner = sm(-.022, -.030, dome(e));
    var c = lacquer(.16 + .52 * pow(sat(n.z), 1.3) + .36 * n.y - .16 * n.x + .20 * sm(-.7, .5, p.y) - .10);
    c = mix(c, hex(0x5A0508u), .55 * pow(edge, 3.) * mix(1., .4, sm(-.5, .7, n.y)));
    let s = sat(.5 - spots(e.xy) / (px * 1.2 + .003));
    var b = mix(hex(0x080507u), hex(0x1C1213u), sm(.2, .8, v)); b = mix(b, hex(0x4A3432u), sm(.80, 1.10, v));
    c = mix(c, b, s);
    // Clear lacquer over both.
    let clear = window;
    c = mix(c, mix(hex(0xFFC2A8u), hex(0xA08C8Cu), s), .72 * clear);
    c = mix(c, hex(0xF0502Au), .30 * (1. - s) * pow(edge, 2.) * sm(.2, .8, n.x - n.y * .6));
    c *= mix(vec3f(.42, .28, .30), vec3f(1), ao);
    c = mix(c, hex(0x1C0405u), sm(.0135 + .012 * m.small, .0075 + .012 * m.small, e.x) * .95);
    return vec4f(mix(c, hex(0x3A0A0Au), inner), 1.);
  }
  var c = horn(v + .02);
  if (da < dh) {
    // White marks in both front corners of the collar.
    let w = turn2(q.xy - vec2f(.345, .500), .55);
    c = mix(c, pearl(v + .08), sat(.5 - ellipse(w, vec2f(.085, .125) + .02 * m.small) / (px * 1.2 + .003)));
  } else if (q.x < .16) {
    c = mix(c, pearl(v), sat(.5 - (length(q.xy - vec2f(.120, .735)) - .032) / (px * 1.2 + .003)) * (1. - m.small));
  }
  c = mix(c, hex(0x8D919Cu), .55 * pow(edge, 3.) * sm(-.1, .8, n.y));
  c = mix(c, hex(0xA9AEBAu), .34 * window);
  return vec4f(c * mix(vec3f(.42, .40, .42), vec3f(1), ao), 1.);
}

// ---- Legs and feelers lie under the body. They are round sticks between joints, seen flat.
const LEG = array<vec3f, 24>(
  vec3f(.300, .420, -.16), vec3f(.560, .600, -.04), vec3f(.745, .800, -.14), vec3f(.810, .880, -.20), vec3f(.890, .925, -.20), vec3f(.955, .925, -.22),
  vec3f(.480, .060, -.16), vec3f(.790, .120, -.02), vec3f(.915, -.060, -.14), vec3f(.950, -.150, -.20), vec3f(.980, -.225, -.20), vec3f(.985, -.290, -.22),
  vec3f(.380, -.500, -.16), vec3f(.700, -.640, -.02), vec3f(.775, -.840, -.14), vec3f(.815, -.915, -.20), vec3f(.870, -.965, -.20), vec3f(.930, -.980, -.22),
  vec3f(.110, .760, -.06), vec3f(.150, .820, -.05), vec3f(.185, .868, -.04), vec3f(.225, .905, -.03), vec3f(.268, .925, -.02), vec3f(.310, .930, -.02));
const THICK = array<vec2f, 10>(vec2f(.040, .034), vec2f(.024, .034), vec2f(.018, .025), vec2f(.017, .023), vec2f(.018, .004),
  vec2f(.018, .014), vec2f(.013, .013), vec2f(.012, .013), vec2f(.013, .020), vec2f(.020, .017));
// Lays one stick over what is there.
fn stick(under: vec4f, q: vec2f, a: vec2f, b: vec2f, w: vec2f, bulge: f32, px: f32) -> vec4f {
  let d = b - a; let k = dot(q - a, d) / dot(d, d); let t = sat(k); let o = q - a - d * t;
  let r = mix(w.x, w.y, t) + bulge * t * (1. - t) + .018 * m.small; let l = length(o); let cover = sat(.5 - (l - r) / px);
  if (cover <= 0.) { return under; }
  let u = min(l / r, 1.); let n = vec3f(o / r, sqrt(1. - u * u));
  let v = .30 * n.z + .52 * n.y - .30 * n.x + .22;
  var c = mix(hex(0x111116u), hex(0x33353Du), sm(.05, .50, v)); c = mix(c, hex(0x6B6F7Au), sm(.45, .72, v)); c = mix(c, hex(0xAEB2BDu), sm(.70, .90, v));
  c = mix(c, hex(0x5E616Bu), .7 * m.small) * (1. - .45 * sm(.16, .0, k) * (1. - m.small));
  return mix(under, vec4f(c, 1), cover);
}
fn limbs(q: vec2f, px: f32) -> vec4f {
  let side = select(-1., 1., q.x - R[1].x * q.y / R[1].y > 0.); var c = vec4f(0);
  let fly = between(.10, .28, .70, .88);
  for (var l = 0; l < 4 + min(i32(m.res), 0); l++) {
    let i = l * 6; let root = LEG[i];
    // They step in threes: two of one side with the middle one of the other.
    var a = m.warm * .075 * sin(m.time * 8.5 + select(0., 3.14, (l == 1) != (side > 0.))) + fly * (.30 * f32(1 - l) - .10 + .05 * sin(m.flip * 60. + f32(l)));
    if (l == 3) { a = m.warm * .15 * sin(m.time * 6.3 + side * 1.1) * side; }
    var last = vec2f(0);
    for (var j = 0; j < 6; j++) {
      var v = LEG[i + j]; let w = root.xy + turn2(v.xy - root.xy, a * (1. + .15 * f32(j))) * vec2f(1. - .12 * fly, 1.);
      let at = (R * vec3f(w.x * side, w.y, v.z)).xy;
      if (j > 0) { c = stick(c, q, last, at, THICK[j - 1 + select(0, 5, l == 3)], select(.036, .008, l == 3), px); }
      last = at;
    }
  }
  return c;
}

// ---- One clear wing at a given beat: smoky skin with a few veins.
fn sheet(q: vec2f, side: f32, beat: f32, px: f32) -> vec4f {
  let open_ = between(.14, .28, .70, .84); if (open_ <= 0.) { return vec4f(0); }
  let a = mix(-1.45, -.30 + .30 * beat, open_); let lift = .55 * beat * open_;
  let u = R * vec3f(side * cos(a) * cos(lift), sin(a) * cos(lift), sin(lift) + .1); let w = R * vec3f(side * sin(a), -cos(a), 0.);
  let v = q - (R * vec3f(.15 * side, .20, .10)).xy; let k = u.x * w.y - w.x * u.y;
  let p = vec2f(v.x * w.y - w.x * v.y, u.x * v.y - v.x * u.y) / k / mix(.55, 1., open_);
  // p.x runs along the wing, p.y to its hind edge.
  let t = p.x / 1.26; let s = sat(t);
  let top = -.030 - .075 * sin(s * 3.0); let low = .40 * pow(s, .55) * sqrt(max(1. - s * s * s, 0.)) + .01;
  let mid = (top + low) * .5; let d = max(abs(p.y - mid) - (low - top) * .5, max(-p.x, p.x - 1.26)) * .8;
  let cover = sat(.5 - d / px);
  var c = mix(hex(0xC9D6E2u), hex(0x8FA3B8u), sm(-.1, .35, p.y)); c = mix(c, hex(0xE8D9C2u), .5 * bump(t - .6, .22));
  var alpha = .50;
  let fan = p.y / (.10 + .42 * s); let vein = min(min(abs(fan - .15), abs(fan - .38)), abs(fan - .60)) * (.10 + .42 * s);
  let line = max(sm(.010, .003, vein) * sm(.95, .8, t), max(sm(.030, .010, abs(p.y - top)), sm(-.016, -.004, d) * .6));
  c = mix(c, hex(0x4A3F3Cu), .75 * line); alpha = mix(alpha, .85, line);
  return vec4f(c, 1) * alpha * cover * sm(.0, .25, open_);
}

// How open the first sample of a pixel found the point it hit, and how far that lay.
var<private> air: vec2f = vec2f(0, -9);
fn render(at: vec2f, px0: f32) -> vec4f {
  ready();
  let hover = between(.20, .34, .66, .84);
  let rise = hover * (.05 + .035 * sin(m.flip * 34.)); let s = m.squash; let px = px0 / size;
  let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1. - rise) / size;
  let o = to_local(vec3f(q, 1.5)); let d = to_local(vec3f(0, 0, -1));
  // One loop for all: first a beam as wide as the pixel, which its samples share, then
  // the ray, then looks around the point for its slope and how open it lies. So the
  // shape is compiled only once.
  var t = max(spot.start, 0.); var beam = spot.start < 0. && m.grid > 1.; let r = spot.r / size * 1.1;
  let mid = to_local(vec3f(vec2f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1. - rise) / size, 1.5));
  var hit = false; var at_ = vec3f(0); var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; var j = -1; var looks = 8; var by = vec4f(0);
  for (var i = 0; i < 80 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((j + 3) >> 1u) & 1, (j >> 1u) & 1, j & 1)) * 2. - 1.;
    let l = f32(j - 3); let far = .010 * l * l + .01;
    let h = map(select(select(o, mid, beam) + d * t, at_ + select(n * far, e * .0010, j < 4), j >= 0));
    if (j < 0) {
      if (beam) {
        if (h * .9 - r < .003) { beam = false; spot.start = t; } else { t += h * .9 - r; if (t > 2.2) { spot.start = 9.; break; } }
      } else if (h < .0008 || (i > 66 && h < .008)) {
        hit = true; j = 0; at_ = o + d * t; if (abs(t - air.y) < .02) { looks = 4; }
      } else { t += h * .9; if (t > 2.2 || i > 67) { break; } }
    } else {
      if (j < 4) { g += e * h; if (j == 3) { n = normalize(g); by = near; } } else { ao += max(far - h, 0.) * k; k *= .62; }
      j++; if (j >= looks) { break; }
    }
  }
  if (looks == 8) { air = vec2f(sat(1. - 2.8 * ao), t); }
  var top = vec4f(0);
  if (hit) { top = paint(at_, n, by, air.x, px); if (top.a > .5) { return top; } top.a = 1.; }
  else { top = limbs(q, px); }
  if (m.flip < 1.) {
    let side = select(-1., 1., q.x - R[1].x * q.y / R[1].y > 0.);
    // Too fast for the eye: two places of the beat at once.
    let b = sin(m.flip * 150.);
    var w = vec4f(0);
    for (var i = 0; i < 2 + min(i32(m.res), 0); i++) {
      w += sheet(q, side, select(b, -.6 * b - .3, i == 1) * hover, px) * select(1. - .38 * hover, .62 * hover, i == 1);
    }
    top = w + top * (1. - w.a);
  }
  return top;
}
