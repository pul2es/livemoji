//! name: Skull
//! char: 💀
//! kind: free
//! zoom: 1.07
//! turn: 0.42
//! poke: squash=-1.2 hop=.6 act=6 flip=1.7

// A solid like those of `march`, with a marcher of its own that compiles faster.
// The laugh: how loud, and how wide the jaw stands open.
fn laugh() -> f32 { return select(0., sm(0., .06, m.flip) * sm(1., .55, m.flip), m.flip < 1.); }
fn gape() -> f32 { return laugh() * (.5 - .5 * cos(m.flip * TAU * 8.)); }
fn pose() -> mat3x3f {
  let l = laugh();
  return rz(.075 * l * sin(m.flip * TAU * 4.) + .055 * m.warm * sin(m.time * 1.3)) * rx(-.16 * l + .05 * l * cos(m.flip * TAU * 8.) - .35 * m.look.y);
}
const HINGE = vec2f(-.16, -.06);   // y, z of the joint below the ear
fn in_jaw(q: vec3f) -> vec3f { return vec3f(q.x, turn2(q.yz - HINGE, -.30 * gape()) + HINGE); }

// ---- Teeth stand on an arch, and the ends of the rows rise a little. Place: along
// the arch, up from the bite, outwards.
const ARCH = .400;
const BITE = -.568;
fn on_arch(p: vec3f, wide: f32) -> vec3f {
  let o = vec2f(p.x / wide, p.z - .20); let a = atan2(o.x, o.y) * ARCH; return vec3f(a, p.y - BITE - .28 * a * a, length(o) - ARCH);
}
// Two rows at once: the upper one in x, the lower one in y. The second pair of numbers
// is the gum of bone they stand in: it ends in a small bow over each tooth, and the
// roots show through it.
fn rows(a: vec3f, b: vec3f) -> vec4f {
  let x = vec2f(a.x, b.x); let y = vec2f(a.y, -b.y); let z = vec2f(a.z, b.z);
  let w = .1180; let id = clamp(floor(x / w) + .5, vec2f(-3.5), vec2f(3.5));
  let up = y - .083; let half = .0592 - .010 * smoothstep(vec2f(.04), vec2f(.160), y);
  let own = x - id * w; let dx = abs(own) - half + .024; let dy = abs(up) - .0810 + .024; let dz = abs(z + .040 + 2.2 * y * y + 4. * own * own) - .050 + .024;
  let ox = max(dx, vec2f(0)); let oy = max(dy, vec2f(0)); let oz = max(dz, vec2f(0));
  let tooth = sqrt(ox * ox + oy * oy + oz * oz) + min(max(dx, max(dy, dz)), vec2f(0)) - .024;
  // A plate behind them closes the gaps.
  let plate = max(max(abs(x) - .455, abs(up) - .085), abs(z + .078) - .016);
  let bow = .5 - .5 * cos(x * (TAU / w)); let root = bow * smoothstep(vec2f(.30, .22), vec2f(.15), y);
  let gx = max(abs(x) - vec2f(.440, .310), vec2f(0)); let gy = max(max(vec2f(.200, .212) + .018 * bow - y, y - vec2f(.300, .232)), vec2f(0)); let gz = z + vec2f(.072, .084) - vec2f(.014, .003) * root;
  return vec4f(min(tooth, plate), sqrt(gx * gx + gy * gy + gz * gz) - .062);
}

// ---- Bone. q.x is already folded to the right half.
fn upper(q: vec3f) -> f32 {
  var d = ellipsoid(q - vec3f(0, .350, -.08), vec3f(.835, .630, .800));
  // Middle of the face, cheekbones.
  d = smin(d, ellipsoid(q - vec3f(0, -.08, .25), vec3f(.500, .375, .460)), .20);
  d = smin(d, capsule(q, vec3f(.400, -.200, .500), vec3f(.620, -.030, .160), .110), .32);
  // The brow over each eye.
  return smin(d, capsule(q, vec3f(.040, .245, .690), vec3f(.570, .125, .350), .052), .28);
}
// Both hollows are cut in, a little narrower inwards, down to a floor.
fn socket(q: vec3f) -> f32 {
  let o = turn2(q.xy - vec2f(.335, .008), .17);
  return smax(box2(o, vec2f(.226, .198) * (1. + .08 * m.small) + .06 * (q.z - .55), .178) * .95, .10 - q.z, .10);
}
// A heart upside down: two lobes that meet in a point above.
fn nose(q: vec3f) -> f32 {
  let o = turn2(q.xy - vec2f(.043, -.262), -.42);
  return smax(ellipse(o, vec2f(.052, .100) * (1. + .20 * m.small) + .09 * (q.z - .70)), .36 - q.z, .06);
}
// One egg from the ear to the chin, leaning forwards; where the teeth stand it is cut
// open in a wide curve.
fn jaw(q: vec3f) -> f32 {
  let v = (q.y + .30) / .675; let u = vec3f(q.x / .490, v, (q.z - .04 + .45 * (q.y + .30)) / .500); let v2 = v * v;
  let a = sqrt(u.x * u.x + u.z * u.z + v2 * (.40 + .60 * v2));
  let e = a * (a - 1.) / max(length(vec3f(u.x / .490, v * (.40 + 1.2 * v2) / .675, u.z / .500)), 1e-4) * .85;
  return smax(e, smin(q.y + .765, q.z - .18 + .30 * (q.y + .30), .25), .08);
}
// The dark behind the teeth.
fn gulf(q: vec3f) -> f32 { return ellipsoid(q - vec3f(0, -.47, .02), vec3f(.335, .27, .36)); }
// The two halves of the bone meet without a crease.
fn even(q: vec3f) -> vec3f { return vec3f(sqrt(q.x * q.x + .0025), q.yz); }
fn map(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x), p.yz); let j = in_jaw(q); let t = rows(on_arch(q, 1.10), on_arch(j, .98));
  var d = smin(upper(even(q)), t.z, .13);
  d = smax(d, -socket(q), .060); d = smax(d, -nose(q), .030);
  return min(smin(min(d, smin(jaw(even(j)), t.w, .13)), min(t.x, t.y), .014), gulf(q));
}

// What the first sample of a pixel found open above it, and how deep it lay.
var<private> air: vec2f = vec2f(0, -9);
struct Hit { p: vec3f, n: vec3f, ao: f32, edge: f32 }
fn shade(h: Hit) -> vec3f {
  let q = vec3f(abs(h.p.x), h.p.yz); let j = in_jaw(q);
  // Matt bone, one lamp above; the shade is cool.
  let w = dot(h.n, normalize(vec3f(-.26, .80, .54))) + .16 * h.p.y;
  var c = mix(lin(0x6F7688u), lin(0xBDC1CAu), sm(-.70, .05, w));
  c = mix(c, lin(0xE2E1DEu), sm(-.10, .52, w)); c = mix(c, lin(0xFBF9F3u), sm(.44, 1., w));
  c = mix(c, lin(0x7F8799u), pow(h.edge, 2.2) * mix(.85, .55, sm(-.2, .8, h.n.y)));
  c *= mix(vec3f(.40, .39, .46), vec3f(1), h.ao);
  // Teeth: enamel, whiter than bone, darker towards the neck.
  let t = rows(on_arch(q, 1.10), on_arch(j, .98)); 
  let tooth = sm(.009, .001, min(t.x, t.y));
  if (tooth > 0.) {
    let y = select(BITE - j.y, q.y - BITE, t.x < t.y);
    var e = mix(lin(0xB4BAC6u), lin(0xF4F5F6u), sm(-.45, .40, w)); e = mix(e, vec3f(1), sm(.35, .85, w));
    e = mix(e, lin(0xB9A98Cu), sm(.070, .150, y) * .50);
    e = mix(e, lin(0x8A90A0u), sm(.25, .85, h.edge) * .55);
    // The slits between them are deep.
    let a = select(on_arch(j, .98), on_arch(q, 1.10), t.x < t.y);
    e *= mix(1., .16, sm(-.028, -.056, a.z + 2.2 * a.y * a.y) * step(a.x, .45));
    // In text one dark line parts the rows.
    e = mix(e, lin(0x3A3840u), sm(.050, .015, y) * m.small);
    c = mix(c, e * mix(vec3f(.34, .31, .34), vec3f(1), h.ao), tooth);
  }
  // Hollows: how deep the point lies under the whole bone.
  let e = socket(q); let hole = min(e, nose(q));
  let inside = sm(.010, .060, -smin(upper(even(q)), t.z, .13)) * sm(.16, .08, hole);
  var dark = mix(lin(0x121116u), lin(0x4C4A55u), sm(.17, -.24, q.y) * step(e, nose(q)));
  // A small light in each socket looks at the mouse.
  let g = h.p.xy - vec2f(.330 * sign(h.p.x), .010) - vec2f(sin(m.look.x), -sin(m.look.y)) * .13; let l = dot(g, g);
  dark += (lin(0x3FB4FFu) * exp(-l / .0035) * .5 + vec3f(.75, .95, 1.) * exp(-l / .0006)) * max(m.warm, laugh()) * step(e, .02);
  c = mix(c, dark, inside);
  if (gulf(q) < .003) { c = mix(lin(0x1A1418u), lin(0x686570u), sm(.24, .33, q.x) * sm(-.66, -.44, q.y)); }
  return c * (1. - .10 * m.small);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var t = max(spot.start, .8); var beam = spot.start < 0. && m.grid > 1.; var near = 1e3;
  if (beam) { t = .8; }
  let r = spot.r * max(sqrt(s), 1. / s); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 2.));
  let steps = 110 + none; var crawl = 0.; let fine = clamp(px * .2, .0004, .002);
  for (var i = 0; i < steps; i++) {
    if (t > 3.0) { if (beam) { spot.start = 9.; } return vec4f(0); }
    let h = map(select(o, mid, beam) + d * t) * .85;
    if (beam) {
      if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; }
      continue;
    }
    near = h; if (h < fine) { t += min(h, 0.); break; }
    // Never crawl along a flank.
    t += max(h, .002 + .0008 * crawl); crawl += 1.;
  }
  // Out of steps beside a long flank is a miss, but not inside a hollow.
  if (near > fine) { let q = o + d * t; if (socket(vec3f(abs(q.x), q.yz)) > .04) { return vec4f(0); } }
  let p = o + d * t;
  // The slope from four looks around the point, then the open air above it from five.
  var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.; let known = abs(t - air.y) < .015; let looks = select(9, 5, known) + none;
  for (var i = 0; i < looks; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .0096 * f32((i - 3) * (i - 3)) + .01;
    let h = map(p + select(n * far, c * .0008, i < 4));
    if (i < 4) { g += c * h; } else { ao += max(far - h, 0.) * k; k *= .65; }
  }
  if (!known) { air = vec2f(sat(1. - 3.2 * ao), t); }
  let w = to_world(n);
  return vec4f(pow(clamp(shade(Hit(p, w, air.x, 1. - sat(w.z))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
