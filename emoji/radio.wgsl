//! name: Radio
//! char: 📻
//! kind: free
//! zoom: 1.05
//! turn: 0.40
//! poke: flip=2.0

const STEP = .92;
const MID = vec2f(0, -.375);
const SIZE = vec3f(.835, .520, .215);
const RIM = .058;                      // the cabinet around the front
const SPLIT = -.190;                   // dial above, cloth below
const KNOB = vec2f(.632, -.055);
const GRIP = .440;
const HORN = vec2f(0, -.505);          // middle of the speaker
const ROOT = vec3f(-.560, .175, -.110);
const ROD = 1.300;
fn pose() -> mat3x3f { return rx(.16) * ry(-.27); }
// The beat of the dance: how loud, and where in the bar.
fn loud() -> f32 { let f = m.flip; return sm(.03, .14, f) * sm(1., .72, f); }
fn bar_() -> f32 { return m.flip * TAU * 4.; }
fn pulse() -> f32 { return .55 * m.warm * sin(m.time * 7.) + loud() * cos(bar_() * 2.); }
fn needle() -> f32 { return .115 + .16 * m.warm * sin(m.time * 1.1) + .30 * sm(.0, .35, m.flip) * sm(.95, .55, m.flip) * sin(m.flip * 13.); }
var<private> PX: f32;
var<private> TILT: vec2f;             // the grip on its pivots
var<private> AIM: vec3f;              // the aerial

fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn front(p: vec2f) -> f32 { return box2(p - MID, SIZE.xy - RIM, .075); }
// Its front is sunk behind the rim.
fn cabinet(p: vec3f) -> f32 {
  let sunk = .020 * sm(.006, -.006, front(p.xy));
  return slab(box2(p.xy - MID, SIZE.xy, .125), abs(p.z) - SIZE.z + select(0., sunk, p.z > 0.), .030);
}
fn knob(p: vec3f) -> f32 {
  let r = length(vec2f(abs(p.x), p.y) - KNOB);
  let skirt = slab(r - .104 - .03 * m.small, abs(p.z - SIZE.z) - .012, .008);
  return min(skirt, slab(r - .085 - .03 * m.small, abs(p.z - SIZE.z) - .082 + .5 * sq(max(r - .02, 0.)), .012));
}
fn hold(p: vec3f) -> vec3f { let y = p.y; return vec3f(p.x, y * TILT.x + p.z * TILT.y, p.z * TILT.x - y * TILT.y); }
// A brass bow with a turned grip of walnut.
fn bow(q: vec3f) -> f32 {
  let ring = abs(box2(q.xy - vec2f(0, GRIP - .5), vec2f(.888, .5), .150));
  return max(length(vec2f(ring, q.z)) - .0215 - .016 * m.small, -q.y);
}
fn wood(q: vec3f) -> f32 {
  let r = length(q.yz - vec2f(GRIP, 0)); return slab(r - .054 - .012 * m.small + .020 * sq(q.x / .56), abs(q.x) - .560, .022);
}
fn ferrule(q: vec3f) -> f32 { return slab(length(q.yz - vec2f(GRIP, 0)) - .044, abs(abs(q.x) - .578) - .022, .008); }
fn pivots(p: vec3f) -> f32 {
  let r = length(p.yz); return min(slab(r - .062, abs(abs(p.x) - .870) - .044, .012), slab(r - .036, abs(abs(p.x) - .900) - .034, .010));
}
// Four tubes, each thinner than the last, and a small head.
fn aerial(p: vec3f) -> f32 {
  let q = p - ROOT; let y = clamp(dot(q, AIM), 0., ROD); let r = length(q - AIM * y); let k = y / ROD;
  let thick = .0235 - .0050 * (step(.30, k) + step(.55, k) + step(.78, k)) + .012 * m.small;
  return min((r - thick) * .9, min(length(q - AIM * ROD) - .024 - .014 * m.small, min(length(q) - .037, cyl(q + vec3f(0, .026, 0), .056, .012, .006))));
}
// Notes which part is the nearest: 0 cabinet, 1 knob, 2 brass, 3 wood, 4 aerial.
var<private> PART: i32;
fn map(p: vec3f) -> f32 {
  let q = hold(p); let kn = knob(p); let br = min(bow(q), min(ferrule(q), pivots(p))); let wd = wood(q); let ae = aerial(p);
  var d = cabinet(p); PART = 0;
  if (kn < d) { d = kn; PART = 1; } if (br < d) { d = br; PART = 2; } if (wd < d) { d = wd; PART = 3; } if (ae < d) { d = ae; PART = 4; }
  return d;
}
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);

fn render(at0: vec2f, px: f32) -> vec4f {
  PX = px;
  // It dances: from one foot to the other, low on the beat.
  let l = loud(); let b = bar_(); let sy = 1. - .035 * l * (1. + cos(b * 2.)); let lean = .055 * l * sin(b) + .012 * m.warm * sin(m.time * 3.5);
  let g = .10 * m.warm * (.5 + .5 * sin(m.time * 2.3)) + .20 * l * (.5 + .5 * sin(b * 2.)); TILT = vec2f(cos(g), sin(g));
  let sway = .05 * m.warm * sin(m.time * 2.9) - .05 * l * (1. + sin(b * 2. + 1.)); let up = .635 + sway;
  AIM = normalize(vec3f(cos(up), sin(up), .02));
  let foot = vec2f(0, -.93); let form = vec2f(1. / sqrt(sy), sy);
  let mid = (turn2(spot.at - foot, -lean)) / form + foot; let at = (turn2(at0 - foot, -lean)) / form + foot;
  let d = to_local(vec3f(0, 0, -1));
  // One loop does it all, so that the compiler meets the field only once: a beam as wide
  // as the pixel for all its rays, the ray, four looks around for the slope, five outwards
  // for the shade in corners, and a last one that tells the part.
  var step_ = select(1, 0, spot.start < 0.); var t = max(spot.start, 0.); let wide = spot.r * 1.06;
  var o = to_local(vec3f(select(at, mid, step_ == 0), 2.)); let o1 = to_local(vec3f(at, 2.));
  var nl = vec3f(0); var shut = 0.; var k = 1.; var p = o + d * t; var ask = p; var out = vec4f(0);
  if (t > 4.) { step_ = 99; }
  for (var i = 0; i < 180; i++) {
    if (step_ > 11) { break; }
    let v = map(ask);
    if (step_ < 2) {
      let r = select(0., wide, step_ == 0);
      if (v * STEP - r < .0005 + r * .5) {
        if (step_ == 0) { spot.start = t; o = o1; }
        step_ += 1;
      } else { t += v * STEP - r; if (t > 4.) { if (step_ == 0) { spot.start = t; } step_ = 99; } }
      p = o + d * t; ask = p;
    } else {
      let j = step_ - 2;
      let e = vec3f(select(-1., 1., j == 0 || j == 3), select(-1., 1., j == 2 || j == 3), select(-1., 1., j == 1 || j == 3));
      if (j < 4) { nl += e * v; if (j == 3) { nl = normalize(nl); } }
      else if (j < 9) { shut += max(.0096 * sq(f32(j - 3)) + .01 - v, 0.) * k; k *= .65; }
      step_ += 1; ask = p;
    }
    let j = step_ - 2;
    if (j >= 0 && j < 4) {
      ask = p + .0007 * vec3f(select(-1., 1., j == 0 || j == 3), select(-1., 1., j == 2 || j == 3), select(-1., 1., j == 1 || j == 3));
    } else if (j >= 4 && j < 9) { ask = p + nl * (.0096 * sq(f32(j - 3)) + .01); }
  }
  if (step_ == 12) {
    let n = to_world(nl);
    let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z));
    out = vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  }
  // Two rings of sound that leave the speaker.
  if (m.flip < 1.) {
    let c = to_world(vec3f(HORN, SIZE.z)).xy; let r = length(at - c); 
    for (var i = 0; i < 2; i++) {
      let u = sat((m.flip - .08 - .24 * f32(i)) / .48); let big = .15 + .27 * u;
      let k = sat(.5 - (abs(r - big) - .014 * (1. - .4 * u)) / px) * sm(.0, .15, u) * sm(1., .4, u) * .85;
      out = vec4f(mix(out.rgb, hex(0x128A88u), k), mix(out.a, 1., k));
    }
  }
  return vec4f(out.rgb * out.a, out.a);
}

fn teal(v: f32) -> vec3f {
  var c = mix(lin(0x04242Au), lin(0x0A464Cu), sm(.0, .30, v)); c = mix(c, lin(0x167474u), sm(.22, .55, v));
  c = mix(c, lin(0x3FA39Eu), sm(.50, .82, v)); return mix(c, lin(0xA5DDD2u), sm(.80, 1.05, v));
}
fn walnut(v: f32) -> vec3f {
  var c = mix(lin(0x2A1208u), lin(0x5A2C14u), sm(.0, .32, v)); c = mix(c, lin(0x8F5228u), sm(.25, .60, v));
  c = mix(c, lin(0xBE7E46u), sm(.55, .85, v)); return mix(c, lin(0xF0C692u), sm(.82, 1.05, v));
}
// Brass a little cooler than gold.
fn brass(v: f32) -> vec3f { let c = gold(v); return mix(c, vec3f(dot(c, vec3f(.35, .5, .15))), .20); }
// Every part says how bright it is in its material; each ramp of tones is asked only
// once at the end, for the compiler.
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = hold(p); let near = 1. - m.small; let w = sat(.5 + .5 * h.key);
  let soft = lamp(h.r, normalize(vec3f(-.35, .78, .52)), vec2f(.60, .09), .16);
  let warm = mix(vec3f(.40, .27, .16), vec3f(1), h.ao);
  // The brass: tone, how much of it covers what is below, and dark marks on it.
  var bv = 0.; var bc = 0.; var c = vec3f(0); var ink = 0.; var ao = warm;
  if (PART == 4) {
    let k = dot(p - ROOT, AIM) / ROD; let e = min(abs(k - .30), min(abs(k - .55), abs(k - .78)));
    c = steel(dot(h.n.xy, vec2f(-AIM.y, AIM.x)) * 1.05 - .10) * mix(.45, 1., sm(.002, .008, e)); ao = mix(vec3f(.3), vec3f(1), h.ao);
  } else if (PART == 2) {
    // Polished: it mirrors a light sky, a dark horizon, a warm floor.
    let y = h.r.y - .30 * h.r.x; bc = 1.;
    bv = .42 + .50 * sm(-.05, .55, y) - .34 * bump(y + .12, .20) - .16 * sm(.75, 1.15, y);
  } else if (PART == 3) {
    let a = atan2(q.z, q.y - GRIP);
    let grain = noise(vec2f(p.x * 7., a * 9.)) + .5 * noise(vec2f(p.x * 16., a * 26.)) - .75;
    c = mix(walnut(.06 + .80 * w + .16 * grain * near), lin(0xFFE0B8u), soft * .55);
  } else if (PART == 1) {
    let s = vec2f(p.x - sign(p.x) * KNOB.x, p.y - KNOB.y); let r = length(s); let a = atan2(s.y, s.x); bc = 1.;
    let turned = sign(p.x) * (1.9 * sm(.0, .30, m.flip) * sm(.98, .62, m.flip)) + .35 * m.warm * sin(m.time * 1.1) + .7;
    if (h.nl.z > .8) {
      // Turned on the lathe: light stands in two fans.
      let fan = .5 + .5 * cos((a - 2.25) * 2.);
      bv = mix(.44 + .42 * sm(.25, 1., fan) + .04 * cos(r * 420.) * near * sm(.02, .04, r), .30 + .45 * fan, step(.087 + .03 * m.small, r));
      ink = sat(.5 - box2(turn2(s, turned) - vec2f(0, .053), vec2f(.0065 + .010 * m.small, .024), .003) / PX);
    } else {
      bv = (.10 + .85 * w) * mix(1., mix(.42, 1.12, sm(-.4, .4, cos((a + turned) * 34.))), near * step(r, .092));
    }
  } else {
    // ---- The cabinet: lacquered teal, one tone for each face.
    let flat_ = max(abs(h.nl.x), max(abs(h.nl.y), abs(h.nl.z)));
    let y = (p.y - MID.y) / SIZE.y; let f = front(p.xy); let on = sat(.5 - f / PX) * step(.6, h.nl.z); let up = p.y > SPLIT;
    var v = mix(.14 + .62 * w, .46 + .12 * y - .05 * p.x, sm(.8, .97, h.nl.z));
    v += .15 * (1. - sm(.93, .995, flat_)) * sm(.45, .9, w); ao = mix(vec3f(.30, .34, .36), vec3f(1), h.ao);
    let g = p.xy - vec2f(0, KNOB.y); let d = box2(g, vec2f(.425, .086), .030);
    let sunk = (.30 + .10 * sm(SPLIT, .1, p.y)) * mix(.70, 1., sm(.0, .05, -f - .016)) * mix(.80, 1., sm(.012, .05, d));
    c = teal(mix(v, sunk, on)) + lin(0xBFF0E6u) * soft * .40 * (1. - on);
    if (on > 0. && up) { c = mix(c, dial(g, d), sat(.5 - d / PX)); }
    if (on > 0. && !up) { c = mix(c, cloth(p.xy, f), on); }
    // A brass bead around both fields, and the bezel of the dial.
    let bead = min(abs(f + .008) - .008, abs(p.y - SPLIT) - .010); let bezel = max(d - .013, -d);
    bv = select(.62 + .30 * y, .60 + 3. * g.y, bezel < bead) - .10 * p.x; bc = sat(.5 - min(bead, bezel) / PX) * on;
  }
  c = mix(c, brass(bv), bc); return mix(c, lin(0x3A1E0Au), ink) * ao;
}
// A lit scale under glass.
fn dial(g: vec2f, d: f32) -> vec3f {
  let near = 1. - m.small;
  var s = mix(lin(0xE9B95Cu), lin(0xFFF0C4u), sm(-.10, .07, g.y)); s = mix(s, lin(0xFFF8DEu), .5 * exp(-sq(g.x / .30) - sq((g.y - .02) / .08)));
  let u = g.x / .034; let i = round(u); let x = abs(u - i) * .034; let five = step(abs(i - 5. * round(i / 5.)), .1);
  // Ticks above the upper rule and below the lower one.
  let tick = max(x - .0036, abs(abs(g.y - .003) - .031 - .008 * five) - .010 - .008 * five) + 9. * step(10.5, abs(i));
  let rule = max(abs(abs(g.y - .003) - .020) - .0038, abs(g.x) - .36);
  s = mix(s, lin(0x4A2A14u), sat(.5 - min(rule, tick) / PX) * near * .88);
  let n = g.x - needle(); s *= 1. - .30 * sm(.014, .0, abs(n - .012)) * near;
  s = mix(s, lin(0xD8260Fu), sat(.5 - max(abs(n) - .0062 - .016 * m.small, abs(g.y) - .072) / PX));
  // The bezel throws its shade on it; one slanting sheet of light on the glass.
  s *= mix(.50, 1., sm(.0, .028, -d) * sm(.105, .065, g.y));
  return mix(s, vec3f(1., .98, .92), .20 * sat(.5 - (g.x + .9 * g.y + .13) / .004) * sm(.30, -.1, g.x + .5));
}
// Woven cloth over a round speaker, that moves it.
fn cloth(p: vec2f, f: f32) -> vec3f {
  let near = 1. - m.small; let e = p - HORN; let r = length(e); let wave = pulse();
  let t = p * 58. * (1. - .025 * wave * sm(.27, .0, r)); let id = floor(t); let o = fract(t) - .5; let sum = id.x + id.y;
  let over = sum - 2. * floor(sum * .5);
  let thread = select(o.yx, o.xy, over > .5); let round_ = 1. - 2.6 * thread.x * thread.x - 1.1 * thread.y * thread.y;
  let fine = near * sm(1.0, .5, 58. * PX * m.grid);
  var k = .56 + .14 * sm(-.9, -.2, p.y) - .07 * p.x + .10 * (hash(id * vec2f(.37, 1.) + over * 7.) - .5) * near;
  k += (.30 * (round_ - .72) + .05 * (over - .5)) * fine;
  k -= .11 * sm(.272, .235, r) * (1. - .6 * sm(.25, .0, r));
  k += .16 * wave * dot(e, vec2f(-.45, .85)) / .25 * sm(.27, .2, r) * sm(.0, .1, r);
  var c = mix(lin(0x5A3E20u), lin(0xA98350u), sm(.05, .42, k)); c = mix(c, lin(0xDDBF8Cu), sm(.32, .66, k)); c = mix(c, lin(0xF6E6C2u), sm(.62, .95, k));
  return c * mix(vec3f(.42, .34, .28), vec3f(1), sm(.0, .05, -f - .016) * sm(.0, .05, SPLIT - .010 - p.y));
}
