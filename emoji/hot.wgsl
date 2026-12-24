//! name: Hot
//! char: 🥵
//! kind: free
//! turn: 0.38
//! zoom: 1.08
//! poke: squash=-1.5 hop=.7 act=6 flip=2.4

// A click is a wave of heat: it rises through the face, sweat flies, then comes a deep breath.
fn span(a: f32, b: f32, c: f32, d: f32) -> f32 { return select(0., sm(a, b, m.flip) * sm(d, c, m.flip), m.flip < 1.); }
fn heat() -> f32 { return span(.0, .16, .42, .72); }
fn breath() -> f32 { return span(.44, .60, .66, .80); }
fn relief() -> f32 { return span(.68, .78, .88, 1.); }
// Panting, 0 in the still picture.
fn pant() -> f32 { return m.warm * sin(m.time * 9.) * (1. - breath()) * (1. - relief()); }
fn pose() -> mat3x3f {
  return rz(.03 * m.warm * sin(m.time * 1.1) + .03 * heat() * sin(m.time * 21.)) * rx(.022 * pant() - .13 * breath() + .07 * relief());
}

// The same, worked out once for each picture point.
var<private> hot: f32;
var<private> deep_breath: f32;
var<private> eased: f32;
var<private> panting: f32;

fn hot_skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let low = sm(.45, -.75, y);
  var c = mix(hex(0xE33A05u), hex(0xF4560Cu), sm(-1., -.45, y));
  c = mix(c, hex(0xFC7A18u), sm(-.62, .10, y)); c = mix(c, hex(0xFFA135u), sm(.0, .52, y));
  c = mix(c, hex(0xE84C0Au), sm(.42, .96, r) * .66);
  c = mix(c, hex(0xC82E04u), sm(.64, .94, r) * low * .60);
  c = mix(c, hex(0x9C1A03u), sm(.84, 1.01, r) * mix(.0, .66, low));
  c = mix(c, mix(hex(0xDE4A08u), hex(0xF58A14u), sm(.2, 1., y)), sm(.86, .94, r) * sm(-.35, .25, y) * .8);
  // The heat rises as a red level from the chin.
  let up = sm(.25, -.25, y - mix(-1.3, 1.3, sm(.0, .22, m.flip))) * hot;
  c = mix(c, mix(hex(0xC4140Au), hex(0xF4381Cu), sm(-.9, .5, y)), up * .72);
  let k = sm(.014, -.014, r - .912) * pow(sm(.0, .98, y), 1.1) * mix(1., .60, sm(.45, .9, abs(q.x)));
  c = mix(c, hex(0xFFBE66u), sat(k * 2.) * .80);
  return mix(c, hex(0xFFE2A2u), k * .94);
}

const EYE = vec2f(.300, .035);
fn lips(p: vec2f) -> f32 {
  let j = .018 * panting + .05 * deep_breath - .03 * eased;
  // Open and weary: a round upper lip, the corners drawn down.
  let o = ellipse(p - vec2f(0, -.500), vec2f(.315, .185 + j));
  return smax(o, -(p.y - (-.560 - .5 * j - .35 * p.x * p.x)), .07);
}
fn feat(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y);
  if (p.y < -.20) { return lips(p) - .010 * m.small; }
  // Tired eyes under heavy lids that fall outwards.
  let shut = max(eased, .35 * hot); let e = q - EYE;
  let eye = smax(ellipse(e + vec2f(0, .05 * shut), vec2f(.110, .140 - .105 * shut)), e.y - (.070 - .30 * e.x - .05 * shut), .035);
  // Brows that climb towards the middle and sag.
  let b = .03 * hot + .03 * deep_breath - .03 * eased;
  let brow = arc(vec2f(q.x, -q.y), vec2f(.625, -.745 - b), .440, .43, -.52, .036, .012 + .006 * m.small);
  return min(eye, brow) - .012 * m.small;
}
fn face(col: vec3f, d: f32, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  if (d > .16) { return col; }
  let deep = sm(-.15, -.25, f.y); let eye = sm(.24, .21, f.y) * (1. - deep);
  let at = f + par * mix(mix(.014, .040, eye), .050, deep);
  // Three samples around the point give the slope, two more the depth; one loop compiles faster.
  var g = vec2f(0); var above = 0.; var floor_d = 0.; let count = 5 + min(i32(m.res), 0);
  for (var i = 0; i < count; i++) {
    let e = vec2f(cos(f32(i) * 2.0944), sin(f32(i) * 2.0944));
    let v = feat(select(at + up * .036 * f32(i - 3), f + e * .004, i < 3));
    if (i < 3) { g += e * v; } else if (i == 3) { floor_d = v; } else { above = v; }
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.);
  let c = mix(col, hex(0xFFC070u), exp(-o * o / .0004) * sat(-gy * 1.1) * .60);
  let inside = sat(.5 - d / px);
  if (inside <= 0.) { return c; }
  var fl = mix(hex(0x3F0B03u), hex(0x80290Au), sm(-.03, .085, -above));
  fl = mix(fl, mix(hex(0x330803u), hex(0x93300Au), sat(-gy * .9 + .10)), sat(.5 + floor_d / px * .7));
  fl = mix(fl, mix(hex(0x5A1208u), hex(0x2A0503u), sm(-.60, -.36, f.y)), deep * .75);
  let i = f + par * .012; let q = vec2f(select(i.x - EYE.x, i.x + EYE.x, i.x < 0.), i.y - EYE.y);
  fl = mix(fl, hex(0xFFE2C6u), eye * sm(1.12, .84, length((q - vec2f(-.034, .012)) / vec2f(.027, .032))) * (.90 - .8 * m.small) * (1. - eased));
  return mix(c, fl, inside);
}

// ---- The tongue lies on the chin as a thick solid: p on the face, h above it.
var<private> sway: f32;    // how far its tip is to the side
var<private> tip: f32;     // how far down it reaches
fn swing(y: f32) -> f32 { let k = sat((-.44 - y) / .36); return k * k * sway; }
fn tongue(p: vec2f, h: f32) -> f32 {
  let x = p.x - swing(p.y); let y = clamp(p.y, tip, -.40);
  let w = mix(.200, .232, sm(-.42, tip, y)) + .016 * m.small;
  // A groove down the middle that runs out before the tip.
  let groove = .026 * exp(-sq(x / .026)) * sm(tip - .08, tip + .08, p.y) * (1. - m.small);
  return length(vec3f(x, p.y - y, h * 1.45)) - w + groove;
}
fn lick(col: vec3f, f0: vec2f, par: vec2f, px: f32, clip: f32) -> vec3f {
  let steps = 18 + min(i32(m.res), 0);
  var h = .165; var near = 1e3; var d = 0.;
  let k = .68 / sqrt(1. + dot(par, par));
  for (var i = 0; i < steps; i++) {
    d = tongue(f0 - par * h, h); near = min(near, d);
    if (d < .0008 || h <= 0.) { break; }
    h = max(h - d * k, 0.);
  }
  let a = sat(1. - (near - .001) / px) * clip;
  if (a <= 0.) { return col; }
  let f = f0 - par * h;
  var g = vec3f(0); let corners = 4 + min(i32(m.res), 0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * tongue(f + e.xy * .002, h + e.z * .002);
  }
  let up = vec3f(f0, sqrt(max(1. - dot(f0, f0), 0.))); let side = vec3f(g.xy, 0.);
  let n = to_world(normalize(side - up * dot(side, up) + up * max(g.z, 0.)));
  let edge = 1. - sat(n.z); let x = f.x - swing(f.y);
  // Pink, lightest on the bend, cold and deep at the sides and under the tip.
  var c = mix(hex(0xEE3F78u), hex(0xFF6FA0u), sm(-.75, .30, n.y));
  c = mix(c, hex(0xFFA2C2u), bump(f.y - tip - .02, .10) * sm(.62, .15, edge) * .80);
  c = mix(c, hex(0xB80F4Au), sm(.42, .95, edge) * .82);
  c = mix(c, hex(0xC41C54u), exp(-sq(x / .016)) * sm(tip - .04, tip + .12, f.y) * .55 * (1. - m.small));
  // Dark where it leaves the mouth.
  c = mix(c, hex(0x8A1034u), sm(-.60, -.44, f.y) * .80); c = mix(c, hex(0x2A0508u), sm(-.45, -.355, f.y) * .92);
  let l = turn2(vec2f(x, f.y - tip) - vec2f(-.108, .055), 1.20);
  c = mix(c, hex(0xFFD9E6u), sm(1.2, .1, length(vec2f(l.x, l.y + 1.8 * l.x * l.x) / vec2f(.085, .024))) * .58);
  return mix(col, c, a);
}

// ---- The drop, in its own measure: a belly of radius 1 around the origin, the tip above.
// Two circles and their common tangents, the flanks drawn in a little.
const TIP = 2.06;
fn drop(q: vec2f) -> f32 {
  let p = vec2f(abs(q.x), q.y); let r2 = .10; let b = (1. - r2) / TIP; let a = sqrt(1. - b * b);
  let k = dot(p, vec2f(-b, a));
  if (k < 0.) { return length(p) - 1.; }
  if (k > a * TIP) { return length(p - vec2f(0, TIP)) - r2; }
  let x = k / (a * TIP); let y = x * (1. - x);
  return dot(p, vec2f(a, b)) - 1. + .60 * y * y;
}
fn water(t: vec2f, d: f32) -> vec3f {
  let e = -d;
  // Light in the thin tip, deep in the belly, and light again where it leaves at the foot.
  var c = mix(hex(0x0F92E6u), hex(0x1FAAFBu), sm(-1., -.05, t.y));
  c = mix(c, hex(0x5CD6FFu), sm(-.15, .60, t.y)); c = mix(c, hex(0xA6F1FFu), sm(.40, 1.15, t.y)); c = mix(c, hex(0xDCFEFFu), sm(.95, 1.95, t.y));
  c = mix(c, hex(0x66E0FFu), bump(e - .25, .17) * sm(-.10, -.95, t.y) * .95);
  c = mix(c, hex(0x0A7FDAu), sm(.21, .0, e) * mix(.92, .60, sm(.4, 1.6, t.y)));
  // The window: a pane that follows the flank on the upper left and melts downwards.
  let side = sm(.05, -.30, t.x + .28 * sat(t.y)) ;
  let pane = sm(.12, .17, e) * sm(.54, .36, e) * side * sm(-.52, .30, t.y) * sm(1.75, .95, t.y);
  return mix(c, hex(0xF2FEFFu), pane * .92);
}
// Where the drop is: middle on the screen, size, lean.
fn sweat() -> vec4f {
  let f = m.flip; let on = f < 1.;
  let creep = m.warm * (.5 - .5 * cos(m.time * 1.2));
  // The heat drives it down; it is drawn in at the jaw and swells anew.
  let run = select(0., sm(.08, .46, f), on && f < .56);
  let p = vec2f(-.745 + .09 * run, -.190 - .06 * creep - .44 * run);
  let at = to_world(vec3f(p, sqrt(max(1. - dot(p, p), .02))) * 1.02).xy;
  let k = select(1., select(sm(.56, .95, f), 1. - sm(.40, .54, f), f < .56), on);
  return vec4f(-smin(-at.x, .84, .10), at.y, .200 * k * (1. + .08 * m.small), .05 * m.warm * sin(m.time * 4.3) + .22 * m.act);
}
// The nearest of the drop and the beads that are thrown off the brow towards the upper
// corners: distance, place in its own measure, size.
fn wet(q: vec2f, s: vec4f) -> vec4f {
  let k = max(s.z, 1e-3); let t = sat((m.flip - .05) / .50); let on = m.flip < 1. && t > 0. && t < 1.;
  var best = vec4f(1e3, 0., 0., 1.); let count = select(1, 7, on);
  for (var i = 0; i < count; i++) {
    var l = turn2(q - s.xy, s.w) / k; var z = k;
    if (i > 0) {
      let g = select(1., -1., i > 3); let o = f32((i - 1) % 3);
      let u = sat(t * 1.35 - .12 * o); let v = vec2f(g * (.42 - .09 * o), .46 - .22 * o);
      let p = vec2f(g * (.36 + .16 * o), .72 - .18 * o) + v * u - vec2f(0, .42 * u * u);
      z = (.086 - .008 * o) * sm(.0, .25, u) * sm(1., .74, u) + 1e-4;
      // The tail trails behind.
      let w = normalize(v - vec2f(0, .84 * u)); let e = q - p;
      l = vec2f(dot(e, vec2f(-w.y, w.x)), -dot(e, w)) / z;
    }
    let d = drop(l) * z;
    if (d < best.x) { best = vec4f(d, l, z); }
  }
  return best;
}
fn render(at: vec2f, px: f32) -> vec4f {
  hot = heat(); deep_breath = breath(); eased = relief(); panting = pant();
  let q0 = squashed(at); var q = q0; var out = vec4f(0);
  let s = sweat(); let k = max(s.z, 1e-3);
  let r = length(q); let a = sat((1. - r) / px + .5);
  if (a > 0.) {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1)); let f = p.xy;
    var col = hot_skin(q);
    if (p.z > 0.) {
      let par = f * w.z - v.xy; let up = to_local(vec3f(0, 1, 0)).xy; let ps = px * 1.1;
      let b = (vec2f(abs(f.x), f.y) - vec2f(.600, -.20)) / vec2f(.32, .26);
      var c = mix(col, hex(0xE4200Au), exp(-dot(b, b) * 1.5) * (.42 + .3 * hot));
      let l = feat(f); c = face(c, l, f, par, up, ps);
      sway = .050 * m.warm * sin(m.time * 4.5) + .20 * m.act * sin(m.time * 13.);
      // Looking down it shortens, to stay on the head.
      tip = -.655 + .16 * max(m.look.y, 0.) + .022 * panting - .03 * hot + .05 * eased;
      if (f.y < -.25) {
        let clip = max(sat(.5 - (l + .012) / ps), sm(-.50, -.55, f.y));
        let sh = tongue(f + up * .040, 0.);
        c = mix(c, hex(0xA01C04u), sm(.070, -.05, sh) * .70 * sm(-.02, .02, l) * sm(-.42, -.56, f.y));
        c = lick(c, f, par, ps, clip);
      }
      col = mix(col, c, sm(0., .12, p.z));
    }
    // The short warm shade of the drop on the skin.
    let sh = drop(turn2(q0 - s.xy - vec2f(.0, -.045), s.w) / k) * k;
    col = mix(col, hex(0xA82404u), sm(.070, -.05, sh) * .62 * sat(s.z * 9.));
    out = vec4f(col, 1) * a;
  }
  let b = wet(q0, s);
  return mix(out, vec4f(water(b.yz, b.x / b.w), 1), sat(.5 - b.x / px) * sat(b.w * 40.));
}
