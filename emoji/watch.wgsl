//! name: Watch
//! char: ⌚
//! kind: free
//! zoom: 1.05
//! turn: 0.36
//! idle: 1
//! poke: squash=-.6 flip=1.9

const STEP = .85;
const KEY = vec3f(-.40, .76, .51);
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const LOOP = vec2f(.925, .600);     // the closed strap from the side: half height, half depth
const BACK = -.25;                  // its middle
const FACE = .37;                   // z of the middle of the case
const BIG = .610;                   // radius of the case
const DIAL = .500;
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 1.8)) * rx(.14) * ry(-.24 + .14 * m.small); }
fn round_(q: vec2f, e: f32) -> f32 { let w = q + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn wide(y: f32) -> f32 { return mix(.365, .315, sm(.62, .98, abs(y))) + .02 * m.small; }
// The strap as a closed oval: distance from its middle line, and half its width.
fn line_(p: vec3f) -> f32 { return ellipse(vec2f(p.y, p.z - BACK), LOOP); }
fn strap(p: vec3f) -> f32 { return round_(vec2f(abs(p.x) - wide(p.y), abs(line_(p)) - .034), .026) * .9; }
// Case, bezel and glass are turned on one lathe: c = (radius, height).
fn turned(c: vec2f) -> f32 {
  let mid = round_(vec2f(c.x - BIG, abs(c.y) - .085), .030);
  let bezel = round_(vec2f(c.x - (BIG - .012) + max(c.y - .10, 0.) * .85, abs(c.y - .10) - .060), .018) * .76;
  // Hollow down to the dial; the wall inside leans.
  return smax(min(mid, bezel), -max(c.x - DIAL - .25 * (c.y - .09), .095 - c.y), .010);
}
fn lugs(p: vec3f) -> f32 {
  // Four horns that bend back along the wrist.
  let a = abs(p.xy); let y = a.y - .475; let z = p.z - FACE + .02 + 1.7 * sq(max(a.y - .40, 0.));
  let q = vec2f(a.x - .425 + .10 * y, y);
  let d = round_(vec2f(box2(q, vec2f(.052 - .10 * y, .185), .030), abs(z) - .070), .026) * .85;
  // They grow out of the flank, none of them reaches into the case.
  return max(d, .575 - length(p.xy));
}
fn crown(p: vec3f) -> f32 {
  let q = p - vec3f(BIG + .055, 0, FACE + .0); let r = length(q.yz);
  let knob = round_(vec2f(r - .078 - .02 * m.small, abs(q.x - .012) - .042), .016);
  return min(knob, max(r - .040, abs(q.x + .03) - .05));
}
var<private> part: vec4f;           // how far each part is from the point asked last
fn map(p: vec3f) -> f32 {
  let c = vec2f(length(p.xy), p.z - FACE);
  part = vec4f(turned(c), strap(p), lugs(p), crown(p));
  return min(min(part.x, part.y), min(part.z, part.w));
}
// How far the hands have raced round.
fn race() -> f32 { let f = m.flip; return TAU * sm(.02, .80, f); }
// A bevelled hand: distance, and which side of its ridge (-1..1).
fn hand(p: vec2f, a: f32, l: f32, w: f32) -> vec2f {
  let q = vec2f(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a));
  let t = sat(q.y / l); let half = w * min(.50 + 1.9 * t, 1.10 - .98 * t);
  return vec2f(max(abs(q.x) - half, max(q.y - l, -q.y - .03)), q.x / max(half, 1e-3));
}
// Polished steel in a photographer's tent.
fn bright(r: vec3f) -> vec3f {
  let y = r.y - .30 * r.x;
  var c = mix(lin(0x4A4E56u), lin(0xC2C7CEu), sm(-.30, -.80, y)); c = mix(c, lin(0x6C727Bu), sm(-.86, -1.12, y));
  c = mix(c, lin(0x2A2D34u), bump(y + .20, .16) * .85);
  c = mix(c, lin(0xE3E8EEu), sm(-.04, .28, y)); c = mix(c, lin(0x8A95A4u), sm(.48, .90, y));
  return mix(c, lin(0xFDFEFFu), lamp(r, normalize(vec3f(-.55, .55, .62)), vec2f(.60, .10), .16) * .95);
}
fn dial(p: vec3f, h: Hit) -> vec3f {
  let f = p.xy; let r = length(f); let px = .005; let big = 1. - m.small;
  // Sunburst blue: two soft fans of light turn with the watch.
  let a = atan2(f.x, f.y); let to = m.look.x * 1.2 - .75;
  let fan = pow(sat(.5 + .5 * cos(2. * (a - to))), 3.);
  var c = mix(lin(0x0B1836u), lin(0x1C3F7Eu), .25 + .55 * fan * sm(.0, .3, r) + .18 * f.y);
  c = mix(c, lin(0x4F83C8u), fan * fan * sm(.02, .34, r) * .42 * big);
  c *= mix(1., .45, sm(.40, .50, r));
  // Shade of the bezel falls on the upper edge.
  c *= mix(1., .35, sm(.09, -.02, DIAL - length(f + vec2f(-.03, .045))));
  // Minute track.
  let n60 = round(a / TAU * 60.); let t60 = turn2(f, n60 / 60. * TAU);
  c = mix(c, lin(0xC9D3E2u), sat(.5 - box2(t60 - vec2f(0, .462), vec2f(.0030, .012), .001) / px) * .75 * big);
  // Applied marks: small steel bars with a bevel and a shade.
  let n = round(a / TAU * 12.); let quarter = abs(n) % 3. < .5; let twelve = abs(n) < .5;
  let at = n / 12. * TAU; var t = turn2(f, at); let mid = vec2f(0, .378);
  let half = vec2f(select(.0125, .0175, quarter) * (1. + .9 * m.small), select(.048, .054, quarter));
  let s = turn2(f + vec2f(-.008, .013), at);
  if (twelve) { t.x = abs(t.x) - .024; }
  let sx = select(s.x, abs(s.x) - .024, twelve);
  c *= mix(1., .45, sm(.014, -.006, box2(vec2f(sx, s.y) - mid, half, .003)));
  let lit = .5 + .5 * sin(at + .9) ;
  let bar = mix(lin(0x8C97A6u), lin(0xFFFFFFu), sm(-.5, .5, (t.x * cos(at + .6) * 60.) + lit - .1));
  c = mix(c, bar, sat(.5 - box2(t - mid, half, .003) / px) * select(big, 1. - .5 * m.small, quarter));
  // Ten past ten.
  let go = race(); let k = 1. + .9 * m.small;
  let am = TAU * (8.6 / 60.) + go + m.phase / 60.; let ah = -TAU * (111.4 / 720.) + go + m.phase / 720.;
  let as_ = TAU * (37. / 60.) + m.phase + go;
  let g = f + vec2f(-.012, .022);
  // The hour hand first, the minute hand over it, each with its shade.
  let two = 2 + min(i32(m.res), 0);
  for (var i = 0; i < two; i++) {
    let v = select(vec3f(ah, .250, .036 * k), vec3f(am, .372, .028 * k), i > 0);
    c *= mix(1., .42, sm(.022, -.010, hand(g, v.x, v.y, v.z).x));
    let e = hand(f, v.x, v.y, v.z); let ridge = sat(.5 + e.y * .030 / px * sign(cos(v.x + .75)));
    c = mix(c, mix(lin(0xFDFEFFu), lin(0x98A4B5u), ridge * big), sat(.5 - e.x / px));
  }

  // Second hand with its counterweight.
  let w = vec2f(f.x * cos(as_) - f.y * sin(as_), f.x * sin(as_) + f.y * cos(as_));
  let v = vec2f(g.x * cos(as_) - g.y * sin(as_), g.x * sin(as_) + g.y * cos(as_));
  let sec = min(box2(w - vec2f(0, .150), vec2f(.0050, .285), .003), length(w - vec2f(0, -.115)) - .022);
  let secs = min(box2(v - vec2f(0, .150), vec2f(.0050, .285), .003), length(v - vec2f(0, -.115)) - .022);
  c *= mix(1., .6, sm(.014, -.008, secs) * big);
  c = mix(c, lin(0xF2683Cu), sat(.5 - sec / px) * big);
  c = mix(c, mix(lin(0xFFFFFFu), lin(0x8D98A8u), sm(-.02, .02, f.x - f.y)), sat(.5 - (r - .026 * k) / px));
  // Domed glass: a bow of sky along the upper left, and the glint of a click.
  let up = dot(f, normalize(vec2f(-.55, .84)));
  let bow = smax(r - .478, .60 - length(f - vec2f(.20, -.30)), .02);
  c += lin(0xAFC4E0u) * sm(.006, -.006, bow) * sm(.12, .52, up) * .42;
  let x = dot(f, vec2f(.85, .53)) - mix(-.9, .9, sm(.55, .95, m.flip));
  c += lin(0xDCE8FFu) * (bump(x, .07) * .42 + bump(x - .15, .02) * .35) * step(m.flip, .999);
  return c;
}
fn hide(p: vec3f, h: Hit) -> vec3f {
  // Along the oval, for grain and stitches.
  let s = atan2(p.y / LOOP.x, (p.z - BACK) / LOOP.y); let y = s * .80; let inner = line_(p) < 0.;
  let g = vec2f(p.x, y) * 60.; let big = 1. - m.small;
  let grain = 1.4 * (noise(g * 1.4) - noise(g * 1.4 + vec2f(-.4, .6)));
  let w = wide(p.y); let e = w - abs(p.x);
  // Padded in the middle, thin at the seams.
  let pad = -sign(p.x) * bump(e - .075, .035) * .35;
  let n = normalize(h.n + vec3f(-pad, 0, 0) * .8 + vec3f(grain, grain, 0) * .17 * big);
  let k = dot(n, normalize(KEY));
  var c = mix(lin(0x3A190Au), lin(0x8A4520u), sm(-.45, .45, k)); c = mix(c, lin(0xC4763Eu), sm(.25, 1., k));
  c += lin(0xE8B48Au) * pow(sat(dot(n, normalize(vec3f(-.25, .50, .85)))), 14.) * .16;
  c = mix(c, lin(0x2A1006u), pow(h.edge, 3.) * .45);
  if (inner) { return mix(lin(0x6B4026u), lin(0xB98258u), sm(-.5, .8, k)) * mix(.35, 1., h.ao); }
  // Cut edge, darker.
  c = mix(c, lin(0x2E1408u), sm(.55, .9, abs(h.nl.x)) * .7);
  // Stitches in a pressed furrow.
  c *= 1. - .35 * bump(e - .052, .013) * big;
  let cell = .072; let v = (fract(y / cell) - .5) * cell;
  let st = box2(vec2f(e - .052, v), vec2f(.0085, .024), .008);
  let sh = box2(vec2f(e - .052 , v + .008), vec2f(.012, .026), .010);
  c *= mix(1., .55, sm(.006, -.004, sh) * big);
  c = mix(c, mix(lin(0xB79A72u), lin(0xF3E3C4u), sm(-.2, .8, k + .3)), sat(.5 - st / .005) * big);
  return c;
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let c2 = vec2f(length(p.xy), p.z - FACE);
  let tn = part.x; let st = part.y; let cr = part.w; let lo = min(min(tn, st), min(part.z, cr));
  let ao = mix(vec3f(.24, .24, .28), vec3f(1), h.ao);
  if (lo == st) {
    // The case and the horns throw a short shade on the leather.
    let gap = max(c2.x - BIG, 0.);
    return hide(p, h) * mix(vec3f(.40, .30, .26), vec3f(1), h.ao) * mix(.45, 1., sm(.0, .10, gap));
  }
  if (lo == tn && c2.x < DIAL + .02 && h.nl.z > .7 && c2.y < .11) { return dial(p, h); }
  var c = bright(h.r);
  if (lo == cr) {
    let a = atan2(p.z - FACE, p.y);
    if (abs(h.nl.x) < .6) { c *= mix(.45, 1.1, sm(-.5, .5, cos(a * 26.))); }
    return c * ao;
  }
  if (lo == tn) {
    let around = dot(p.xy / max(c2.x, .01), normalize(vec2f(-.5, .85)));
    if (abs(h.nl.z) < .35) {
      // The flank is brushed.
      let l = noise(vec2f(atan2(p.y, p.x) * 3., p.z * 330.)) - .5;
      c = mix(lin(0x5C6168u), lin(0xD9DDE2u), sm(-.8, .9, h.key + l * .3 * (1. - m.small)));
    }
    let wall = sm(DIAL + .045, DIAL + .035, c2.x) * sm(.60, .35, h.nl.z);
    c = mix(c, mix(lin(0x20242Cu), lin(0x9AA3AFu), sm(-.6, .9, -around)), wall);
    c = mix(c, lin(0x3A3D44u), bump(c2.y - .062, .006) * .6 * step(BIG - .03, c2.x) * (1. - m.small));
  }
  return c * ao;
}
// A lean marcher: the field is written out once for the way and once for the looks.
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, 0.); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  let steps = 130 + none;
  for (var i = 0; i < steps; i++) {
    if (t > 4.) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * STEP;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    near = h; if (h < .0005) { break; }
    t += h;
  }
  if (near > .01) { return vec4f(0); }
  let p = o + d * t;
  // The slope from four looks around the point, then the open air above it from five.
  // The last look, at the point itself, leaves behind which part it is.
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let looks = 10 + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0007, i < 4) * f32(i < 9));
    if (i < 4) { g += c * h; } else if (i < 9) { ao += max(far - h, 0.) * k; k *= .65; }
  }
  let w = to_world(n);
  let h = Hit(p, n, w, reflect(vec3f(0, 0, -1), w), dot(w, normalize(KEY)), sat(1. - 3.2 * ao), 1. - sat(w.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
