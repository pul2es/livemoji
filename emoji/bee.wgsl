//! name: Honeybee
//! char: 🐝
//! kind: free
//! zoom: 1.11
//! turn: 0.36
//! poke: flip=1.9

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// In flight: hovering while touched, and round the loop of the click.
fn air() -> f32 { return max(m.warm, hold(.0, .06, .90, 1.)); }
fn pose() -> mat3x3f { return rz(.05 * m.warm * sin(m.time * 2.1)) * rx(.16) * ry(.40); }
// A place in the picture, seen by the bee: it hovers, and flies one loop.
struct Fly { off: vec2f, turn: f32, size: f32 }
fn fly() -> Fly {
  let k = hold(.0, .22, .72, .98); let a = TAU * sm(.06, .90, m.flip);
  return Fly(k * .40 * vec2f(-sin(a), -cos(a)) + vec2f(.09, -.035) + vec2f(0, .022 * m.warm * sin(m.time * 4.3)), -a, (1. + .05 * m.small) * (1. - .46 * k));
}
fn seen(at: vec2f, f: Fly) -> vec2f { return turn2(at - f.off, -f.turn) / f.size; }

// ---- The body lies along x, its head at the left; both sides are one (z is folded).
const CHEST = vec3f(-.27, .055, 0.);
fn belly_at(p: vec3f) -> vec3f { let v = turn2(p.xy - vec2f(-.10, .02), .36); return vec3f(v.x, v.y + .24 * v.x * v.x, p.z); }
fn belly(p: vec3f) -> f32 {
  let v = belly_at(p); let x = v.x - .34; let u = x / select(.40, .60, x > 0.);
  let r = .335 * pow(max(1. - u * u, 0.), select(.60, .78, x > 0.)) - max(abs(u) - 1., 0.) * .5;
  return (length(vec2f(v.y, v.z)) - r) * .78;
}
fn head(q: vec3f) -> f32 {
  let v = q - vec3f(-.690, .010, 0); return ellipsoid(vec3f(v.x + .10 * v.y, v.yz), vec3f(.190, .235, .225));
}
fn eye(q: vec3f) -> f32 {
  let v = q - vec3f(-.738, .035, .130); return ellipsoid(vec3f(turn2(v.xy, -.12), v.z + .25 * v.x), vec3f(.104, .160, .105));
}
fn chest(q: vec3f) -> f32 { return ellipsoid(q - CHEST, vec3f(.255)); }
// Three legs and a feeler at once, each a chain of three.
fn chain(q: vec3f, ax: vec4f, ay: vec4f, az: vec4f, bx: vec4f, by: vec4f, bz: vec4f, r0: vec4f, r1: vec4f) -> vec4f {
  let dx = bx - ax; let dy = by - ay; let dz = bz - az; let px = q.x - ax; let py = q.y - ay; let pz = q.z - az;
  let t = clamp((px * dx + py * dy + pz * dz) / (dx * dx + dy * dy + dz * dz), vec4f(0), vec4f(1));
  let x = px - t * dx; let y = py - t * dy; let z = pz - t * dz;
  return sqrt(x * x + y * y + z * z) - mix(r0, r1, t);
}
var<private> sway: vec4f;
// The hind legs carry a lump of pollen.
fn pollen(q: vec3f) -> f32 { let v = q - vec3f(.045 + sway.z * .8, -.485, .285); return ellipsoid(vec3f(turn2(v.xy, -.52), v.z), vec3f(.056, .092, .050) * (1. + .3 * m.small)); }
fn limbs(q: vec3f) -> f32 {
  let b = m.small * .010;
  let x1 = vec4f(-.520, -.330, -.040, -.775) + sway * .4; let y1 = vec4f(-.300, -.370, -.330, .330); let z1 = vec4f(.230, .280, .250, .140);
  let x2 = vec4f(-.620, -.330, .110, -.850) + sway; let y2 = vec4f(-.470, -.610, -.590, .465); let z2 = vec4f(.250, .300, .270, .190);
  let x3 = vec4f(-.715, -.410, .200, -.945) + sway * 1.5; let y3 = vec4f(-.545, -.730, -.755, .515); let z3 = vec4f(.260, .310, .280, .230);
  let a = chain(q, vec4f(-.400, -.290, -.150, -.735), vec4f(-.120, -.160, -.140, .170), vec4f(.120, .130, .120, .095), x1, y1, z1, vec4f(.034, .036, .040, .014) + b, vec4f(.022, .023, .028, .011) + b);
  let c = chain(q, x1, y1, z1, x2, y2, z2, vec4f(.021, .022, .027, .011) + b, vec4f(.014, .015, .022, .012) + b);
  let d = chain(q, x2, y2, z2, x3, y3, z3, vec4f(.013, .013, .016, .012) + b, vec4f(.009, .009, .010, .017) + b);
  // The joints are round.
  let h = max(vec4f(.024) - abs(a - c), vec4f(0)); let k = min(min(a, c) - h * h * vec4f(6., 6., 6., 0.), d); return min(min(k.x, k.y), min(k.z, k.w));
}
fn fold(p: vec3f) -> vec3f { return vec3f(p.xy, sqrt(p.z * p.z + .0002)); }
// How far the parts are: belly, chest, head, eye; and the limbs.
var<private> parts: vec4f;
var<private> limb: f32;
fn map(p: vec3f) -> f32 {
  let q = fold(p); parts = vec4f(belly(q), chest(q), head(q), eye(q)); limb = min(limbs(q), pollen(q) + step(p.z, 0.));
  return min(min(min(parts.x, parts.y), min(parts.z, parts.w)), limb);
}
// ---- Light.
fn amber(v: f32) -> vec3f {
  var c = mix(hex(0x84420Au), hex(0xCC7C10u), sm(.0, .32, v)); c = mix(c, hex(0xF4AC1Eu), sm(.24, .58, v));
  c = mix(c, hex(0xFFC93Eu), sm(.50, .82, v)); return mix(c, hex(0xFFE37Au), sm(.78, 1.05, v));
}
fn dark(v: f32) -> vec3f {
  var c = mix(hex(0x120B07u), hex(0x2A1C12u), sm(.0, .40, v)); c = mix(c, hex(0x4E3823u), sm(.34, .74, v));
  return mix(c, hex(0x8A6A48u), sm(.72, 1.1, v));
}
fn fur(v: f32) -> vec3f {
  var c = mix(hex(0x6E3C08u), hex(0xB5720Eu), sm(.0, .32, v)); c = mix(c, hex(0xE09C1Cu), sm(.24, .56, v));
  c = mix(c, hex(0xF7C244u), sm(.48, .80, v)); return mix(c, hex(0xFFE38Eu), sm(.76, 1.05, v));
}
fn paint(p: vec3f, nl: vec3f, ao: f32, parts: vec4f, limb: f32, px: f32) -> vec3f {
  let n = to_world(nl); let q = fold(p); let edge = 1. - sat(n.z);
  let v = .42 * n.y + .32 * n.z + .22 - .08 * n.x; let back = reflect(vec3f(0, 0, -1), n);
  let db = parts.x; let dc = parts.y; let dh = parts.z; let de = parts.w; let dl = limb;
  let shine = lamp(back, normalize(vec3f(-.30, .85, .50)), vec2f(.34, .14), .34);
  if (de < min(min(db, dc), min(dh, dl))) {
    // The glassy eye.
    var c = mix(hex(0x080506u), hex(0x4A3120u), sm(-.10, -1.0, n.y + .2 * n.x));
    c = mix(c, hex(0x9A7A5Cu), pow(edge, 3.) * .5);
    let g = (q.xy - vec2f(-.790, .100)) / vec2f(.028, .038);
    return mix(c, vec3f(1), sm(1.15, .82, length(g)));
  }
  var c: vec3f;
  if (dl < min(min(db, dc), dh)) {
    c = dark(v + .06 + .10 * edge + .22 * m.small);
    let g = pollen(q) + step(p.z, 0.); if (g < dl + .001) { c = amber(v + .10 + .10 * (noise(p.xy * 60.) - .5)); }
  } else if (dh < min(db, dc)) {
    c = dark(v + .06); c = mix(c, hex(0xB08A5Cu), .30 * shine);
    c = mix(c, fur(v + .22 * (noise(vec2f(atan2(p.x + .69, p.y + .3) * 60., p.y * 12.)) - .5)), .74 * sm(.02, .24, p.y + .25 * (p.x + .70)));
    c = mix(c, hex(0x9A7238u), .70 * pow(edge, 2.6));
  } else {
    let x = belly_at(q).x; let from0 = .330; let step0 = .205 + .085 * m.small;
    let u = (x - from0) / step0; let k = fract(u); let w = px * 1.4 / step0 + .02;
    let band = sm(.52 - w, .52 + w, abs(k - .5) * 2.);
    let a = amber(v); let b = dark(v - .02);
    c = mix(a, b, max(band, step(from0 + step0 * 2.5, x)));
    // Each ring slides under the one before it.
    c *= 1. - .30 * sm(.46, .22, k) * step(0., u) * step(u, 2.5) * (1. - band) * (1. - m.small);
    c = mix(c, mix(hex(0xFFE9A0u), hex(0x9A8066u), band), .60 * shine);
    c = mix(c, mix(hex(0xA04E04u), hex(0x6E5238u), band), pow(edge, 3.) * .6);
  }
  return mix(c * vec3f(.46, .34, .30), c, ao);
}

// ---- Wings: clear, flat, each from its root. x along it, y towards its front edge.
struct Wing { c: vec4f, t: f32 }
fn wing(o: vec3f, d: vec3f, i: i32, px: f32) -> Wing {
  let side = select(-1., 1., i >= 2); let hind = (i & 1) == 0;
  let beat = air() * sin(m.time * 47. + m.flip * 260. + select(0., .5, hind)) * .40;
  let a = select(.42, .50, hind) + beat; let lean = select(.86, .36, hind);
  // The span leans back; beating swings it to the side and up again.
  let u = vec3f(cos(lean), sin(lean) * cos(a), side * sin(a));
  let n = normalize(cross(u, vec3f(-sin(lean), cos(lean) * cos(a), side * .30))); let w = cross(n, u);
  let root = select(vec3f(-.330, .270, side * .10), vec3f(-.235, .250, side * .11), hind);
  let t = dot(root - o, n) / dot(d, n); let p = o + d * t - root;
  let size = select(1.00, .77, hind); let q = vec2f(dot(p, u), dot(p, w) * sign(w.y)) / size;
  let x = q.x * 2. - 1.; let half = .190 * (1. + .46 * x - .12 * x * x);
  let y = q.y + .07 * (1. - x * x) - .03;
  let dd = ellipse(vec2f(q.x - .5, y * .190 / half), vec2f(.5, .190)) * size; let h = y / half;
  // Veins run out from the root and end before the rim; short ones join them to cells.
  let x2 = max(x - .55, 0.); 
  let l1 = abs(h - .66 - .06 * x) * half; let l2 = abs(h - .22 + .20 * x * x) * half + x2; let l3 = abs(h + .30 + .22 * x) * half + max(x - .30, 0.);
  let l4 = max(abs(q.x - .50 - .30 * y), abs(h - .42) * half - .040); let l5 = max(abs(q.x - .40 + .4 * y), abs(h + .06) * half - .045); let l6 = max(abs(q.x - .70 - .2 * y), abs(h - .42) * half - .046);
  let wide = mix(.0042, .0018, q.x) / size;
  let vein = sat(.5 - (min(min(min(l1, l2), l3), min(min(l4, l5), l6)) - wide) / (px * 1.2)) * (1. - m.small);
  let nw = to_world(n); let film = 4.6 * h + 3.6 * q.x + 6. * nw.x;
  var c = mix(hex(0x98AAC2u), hex(0xE2EAF4u), sm(-1., 1., h + .6 * x));
  c = mix(c, .76 + .24 * cos(vec3f(film) + vec3f(0., 2.1, 4.2)), .22);
  let rim = sm(-.018, -.003, dd); c = mix(c, hex(0x86705Au), max(vein * .75, rim * .75));
  let k = max(.44 + .16 * m.small + .14 * sm(.2, .9, h), max(vein * .62, rim * .80)) * sat(.5 - dd / px);
  return Wing(vec4f(c, 1.) * k, t);
}

fn render(at: vec2f, px0: f32) -> vec4f {
  let f = fly(); let px = px0 / f.size; let none = min(i32(m.res), 0);
  let v = seen(at, f); let o = to_local(vec3f(v, 1.5)); let d = to_local(vec3f(0, 0, -1));
  sway = vec4f(.018, .022, .026, .012) * m.warm * sin(m.time * 5. + vec4f(0, 1, 2, 3)) + vec4f(.05, .06, .07, .03) * hold(.05, .25, .70, .95);
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  // After the hit eight looks around the place find its slope and how open it lies.
  let mid_ = to_local(vec3f(seen(spot.at, f), 1.5)); var beam = spot.start < 0.;
  var t = max(spot.start, 0.); var look = -1; var p = o; var n = vec3f(0); var dim = 0.; var k = 1.; var at_hit = vec4f(0); var limb_hit = 0.; var c = vec4f(0);
  for (var i = 0; i < 120 + none; i++) {
    let e = vec3f(vec3i(((look + 3) >> 1u) & 1, (look >> 1u) & 1, look & 1)) * 2. - 1.;
    let j = f32(look - 3); let far = .012 * j * j + .01;
    let place = select(p + n * far, p + e * .0012, look < 4);
    let h = map(select(select(o, mid_, beam) + d * t, place, look >= 0));
    if (look >= 0) {
      if (look < 4) { n += e * h; } else { dim += max(far - h, 0.) * k; k *= .62; }
      if (look == 3) { n = normalize(n); }
      look++; if (look > 7) { break; }
      continue;
    }
    if (beam) {
      let w = h * .9 - spot.r / f.size * 1.1;
      if (w < .003 || t > 2.4) { beam = false; spot.start = t; } else { t += w; }
      continue;
    }
    if (t > 2.4) { break; }
    if (h < .0008 || (i > 100 && h < .008)) { look = 0; p = o + d * t; at_hit = parts; limb_hit = limb; continue; }
    t += h * .9;
  }
  if (look > 7) { c = vec4f(clamp(paint(p, n, sat(1. - 2.6 * dim), at_hit, limb_hit, px), vec3f(0), vec3f(1)), 1.); } else { t = 9.; }
  // The chest is a ball of golden hair. It covers what touches it, with a ragged edge.
  let mid = to_world(CHEST); let g = (v - mid.xy) / .290; let l = length(g);
  let part = g - vec2f(.12, .62); let a = atan2(-part.x, -part.y); let far = length(part);
  let hair = noise(vec2f(a * 15. + 80., far * 5.)) * .55 + noise(vec2f(a * 37. + 170., far * 8.)) * .45;
  let deep = 1.5 - mid.z - .29 * sqrt(max(1. - l * l, 0.));
  let tuft = sat((1.02 + .24 * (hair - .5) - l) / .09) * sat((t - deep + .10 * hair + .015) / .035);
  if (tuft > 0.) {
    let up = .98 * g / max(l, 1.);
    let w = .46 * up.y - .10 * up.x + .36 * sqrt(max(1. - dot(up, up), 0.)) + .20;
    c = vec4f(fur(w + .30 * (hair - .5) * (1. - m.small)), 1.) * tuft + c * (1. - tuft);
  }
  var behind = vec4f(0);
  for (var i = 0; i < 4 + none; i++) {
    let w = wing(o, d, i, px);
    if (w.t < t && i > 1) { c = w.c + c * (1. - w.c.a); } else { behind = w.c + behind * (1. - w.c.a); }
  }
  c += behind * (1. - c.a);
  return c;
}
