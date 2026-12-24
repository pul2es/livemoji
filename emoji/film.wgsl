//! name: Clapper board
//! char: 🎬
//! kind: free
//! zoom: 1.05
//! turn: 0.40
//! poke: flip=1.5

const STEP = .95;
const PIVOT = vec2f(-.715, .270);
const TALL = .125;                    // half the height of a stick
const DEEP = .105;                    // and half its thickness
const FOOT = -.905;
const SHUT = .43;                     // the moment of the clap
fn pose() -> mat3x3f { return rx(.17) * ry(-.26); }
// Opens wide, snaps shut, trembles, comes back to rest.
fn wide() -> f32 { let f = m.flip; return sm(.0, .27, f) * sm(SHUT, .33, f); }
fn after() -> f32 { return max(m.flip - SHUT, 0.) * step(m.flip, .9999); }
fn angle() -> f32 {
  let f = m.flip; let rest = .275 + .055 * m.warm * sin(m.time * 2.7);
  let gone = 1. - sm(.0, .20, f) * sm(.98, .66, f); let a = after();
  return rest * gone + .66 * wide() + .05 * abs(sin(a * 34.)) * exp(-a * 22.) * step(1e-5, a);
}
var<private> TURN: vec2f;
var<private> PX: f32;
fn in_arm(p: vec3f) -> vec3f { let q = p.xy - PIVOT; return vec3f(q.x * TURN.x + q.y * TURN.y, q.y * TURN.x - q.x * TURN.y, p.z); }
fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }

fn board(p: vec3f) -> f32 { return slab(box2(p.xy - vec2f(0, (FOOT + .12) * .5), vec2f(.795, (.12 - FOOT) * .5), .060), abs(p.z) - .050, .014); }
fn stick(p: vec3f) -> f32 { return slab(box2(p.xy - vec2f(0, PIVOT.y - TALL - .004), vec2f(.830, TALL), .022), abs(p.z) - DEEP, .014); }
// Its lower corner behind the pivot is cut off, so that it can turn.
fn arm(q: vec3f) -> f32 {
  let b = box2(q.xy - vec2f(.715, TALL + .004), vec2f(.830, TALL), .022);
  return slab(smax(b, (-q.x - q.y - .035) * .7071, .03), abs(q.z) - DEEP, .014);
}
// One leaf of the hinge: it runs from the pivot into the middle of its stick.
fn leaf(q: vec2f) -> f32 {
  let b = vec2f(.330, .118); let k = sat(dot(q, b) / dot(b, b));
  return length(q - b * k) - mix(.074, .056, k) - .012 * m.small;
}
fn plate(d: f32, z: f32, top: f32) -> f32 { return slab(d, abs(z - DEEP) - top, .008); }
fn hinge(p: vec3f, q: vec3f) -> f32 {
  let low = plate(leaf(vec2f(p.x - PIVOT.x, PIVOT.y - p.y)), p.z, .016);
  let high = plate(leaf(q.xy), p.z, .026);
  return min(min(low, high), plate(length(p.xy - PIVOT) - .050, p.z, .046));
}
fn map(p: vec3f) -> f32 {
  let q = in_arm(p); return min(min(board(p), stick(p)), min(arm(q), hinge(p, q)));
}
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);

fn render(at0: vec2f, px: f32) -> vec4f {
  let g = angle(); TURN = vec2f(cos(g), sin(g)); PX = px;
  // It leans back to have room for the wide open arm, and is jolted by the clap.
  let a = after(); let jolt = exp(-a * 16.) * step(1e-5, a); let w = wide();
  let lean = -.17 * w + .035 * jolt * sin(a * 60.); let size = 1. - .17 * w;
  let shift = vec2f(-.01, -.07 * w - .045 * jolt * sin(a * 40.));
  let mid = turn2(spot.at - shift, -lean) / size; let at = turn2(at0 - shift, -lean) / size;
  let d = to_local(vec3f(0, 0, -1));
  var o = vec3f(0); var t = 0.; var h0 = 0.; var out = vec4f(0);
  // First a beam as wide as the pixel, once for all its rays, then the ray.
  for (var j = select(1, 0, spot.start < 0.); j < 2; j++) {
    let r = select(0., spot.r / size, j == 0);
    o = to_local(vec3f(select(at, mid, j == 0), 2.)); t = max(spot.start, 0.);
    for (var i = 0; i < 90; i++) {
      h0 = map(o + d * t); if (h0 * STEP - r < .0005 + r * .5) { break; }
      t += h0 * STEP - r; if (t > 4.) { break; }
    }
    if (j == 0) { spot.start = t; }
    if (t > 4.) { break; }
  }
  if (t < 4. && h0 < .01) {
    let p = o + d * t; var nl = vec3f(0); var shut = 0.; var k = 1.;
    for (var i = 0; i < 9 + min(i32(m.res), 0); i++) {
      if (i == 4) { nl = normalize(nl); }
      let e = vec3f(select(-1., 1., i == 0 || i == 3), select(-1., 1., i == 2 || i == 3), select(-1., 1., i == 1 || i == 3));
      let l = .0096 * sq(f32(i - 3)) + .01; let v = map(p + select(nl * l, e * .0007, i < 4));
      if (i < 4) { nl += e * v; } else { shut += max(l - v, 0.) * k; k *= .65; }
    }
    let n = to_world(nl);
    let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z));
    out = vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  }
  if (a > 0.) { out = dust(out, at, a); }
  return out;
}
// Chalk dust that the clap drives out of the gap.
fn dust(under: vec4f, at: vec2f, a: f32) -> vec4f {
  let t = a / (1. - SHUT); let gone = sm(.0, .05, t) * sm(.95, .15, t); let run = 1. - exp(-t * 4.);
  let q = at - vec2f(0, PIVOT.y - .045 * at.x + .05 * t); var thick = 0.;
  // A veil along the gap, and small clouds at the open end.
  let wisp = noise(vec2f(at.x * 7., t * 3.)) + noise(vec2f(at.x * 15., 9. - t * 3.));
  thick = .75 * exp(-sq(q.y / (.02 + .11 * run * wisp))) * sm(-.62, -.35, q.x) * sm(.95, .75, q.x) * wisp;
  for (var i = 0; i < 9 + min(i32(m.res), 0); i++) {
    let x = f32(i); let c = hash(vec2f(x, 3.7)); let c2 = hash(vec2f(x * 1.7, 9.1));
    let o = vec2f(.80 + (.13 * c - .02) * run, (x - 4.) * .075 * run);
    thick += 1.9 * exp(-dot(q - o, q - o) / sq((.030 + .030 * c2) * (.5 + run)));
  }
  let k = (1. - exp(-thick)) * gone * .85; let o = mix(under.a, 1., k);
  return vec4f(under.rgb * under.a * (1. - k) + hex(0xD3CCC2u) * k, o);
}

fn ink(v: f32) -> vec3f {
  var c = mix(lin(0x08080Au), lin(0x1B1C1Fu), sm(.0, .30, v)); c = mix(c, lin(0x36383Du), sm(.22, .56, v));
  c = mix(c, lin(0x65696Fu), sm(.50, .80, v)); return mix(c, lin(0xACB1B8u), sm(.78, 1.05, v));
}
fn paint(v: f32) -> vec3f {
  var c = mix(lin(0x6E6C6Bu), lin(0xA9A8A8u), sm(.0, .35, v)); c = mix(c, lin(0xDCDCDCu), sm(.28, .62, v)); return mix(c, lin(0xF7F7F5u), sm(.58, .95, v));
}
// A screw with a slot, seen from the front.
fn screw(c: vec3f, q: vec2f, r: f32, a: f32) -> vec3f {
  let l = length(q); let s = abs(turn2(q, a).y) - .16 * r; let lit = dot(q, vec2f(-.55, .83)) / r;
  let metal = mix(lin(0x6B727Cu), lin(0xF2F5F8u), sm(-1., 1., lit * (1. - .5 * sm(.8, .2, l / r)) ));
  var o = mix(c, lin(0x2A2E35u), sat(.5 - (l - r * 1.22) / PX) * .85);
  o = mix(o, mix(metal, lin(0x14171Cu), sat(.5 - s / PX)), sat(.5 - (l - r) / PX));
  return o;
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = in_arm(p); let near = 1. - m.small; let w = sat(.5 + .5 * h.key);
  let bd = board(p); let st = stick(p); let ar = arm(q); let hi = hinge(p, q); let lo = min(min(bd, st), min(ar, hi));
  let ao = mix(vec3f(.22, .20, .20), vec3f(1), h.ao);
  // One tone for each face; the narrow edges between them catch the light.
  let flat_ = max(abs(h.nl.x), max(abs(h.nl.y), abs(h.nl.z)));
  if (lo == hi) {
    let sheen = p.x * .75 + p.y * .65;
    var c = mix(lin(0x868E99u), lin(0xDDE2E8u), bump(sheen + .22, .15)); c = mix(c, lin(0xB9C0C9u), .35);
    c *= 1. + .10 * (noise(vec2f(p.x * 9., p.y * 190.)) - .5) * near;
    if (h.nl.z < .9) { c = mix(lin(0x3C424Bu), vec3f(1), sm(.10, .95, w)); }
    if (h.nl.z > .8) {
      c = screw(c, p.xy - PIVOT, .036, .6);
      if (near > .5) {
        c = screw(c, q.xy - vec2f(.300, .107), .023, 1.1); c = screw(c, q.xy - vec2f(.165, .058), .023, -.4);
        let u = vec2f(p.x - PIVOT.x, PIVOT.y - p.y);
        c = screw(c, u - vec2f(.300, .107), .023, .2); c = screw(c, u - vec2f(.165, .058), .023, 2.0);
      }
    }
    return c * ao * (1. - .45 * m.small);
  }
  if (lo == bd) {
    // Slate: matt, a broad dull light from above, a trace of wiped chalk.
    let y = p.y - FOOT;
    var v = .29 + .25 * sm(-.3, 1.2, y - .55 * p.x) + .20 * m.small;
    if (h.nl.z < .7) { v = .08 + .55 * w; }
    v += (.10 + .36 * sm(.35, .85, w)) * (1. - sm(.88, .99, flat_));
    var c = ink(v);
    if (h.nl.z > .7) {
      let wipe = noise(vec2f(p.x * 1.3 + p.y * .8, p.y * 7. - p.x * 2.) + 4.);
      c *= 1. + (.10 * wipe + .05 * noise(p.xy * 170.)) * near;
      // The printed form: three rules, and a row of three fields.
      let half = .0105 + .032 * m.small; let x = abs(p.x) - .665;
      let y3 = p.y + vec3f(.205, .455, .705) + m.small * vec3f(.085, .175, -.075);
      var d = min(abs(y3.x), min(abs(y3.y), abs(y3.z))) - half; d = max(d, x);
      let bars = max(abs(abs(p.x) - .235) - half, abs(p.y + .330) - .125); d = min(d, bars + 9. * m.small);
      c = mix(c, lin(0xEDEEF0u), sat(.5 - d / PX) * .96);
    }
    c *= mix(.35, 1., sm(-.005, .055, PIVOT.y - 2. * TALL - .004 - p.y));
    return c * ao;
  }
  // The two sticks: painted stripes that meet in arrows when they are shut.
  let up = lo == ar; let s = select(vec3f(p.x - PIVOT.x, PIVOT.y - p.y, p.z), q, up);
  let wave = .420 + .055 * m.small; let at = s.x - s.y * .80 + mix(.028, -.18, m.small);
  let k = abs(fract(at / wave) - .5) - .25; var white = sat(.5 + k * wave * .72 / PX);
  let face = sm(.6, .9, h.nl.z);
  white *= sm(.8, .6, abs(h.nl.x));
  var v = mix(.10 + .85 * w, .66 - .12 * sm(.0, 1.5, s.x) + .10 * (s.y - .12) * select(-1., 1., up), face);
  v = mix(v, .24 + .10 * s.y, sm(.6, .9, h.nl.x));
  v += .20 * (1. - sm(.93, .995, flat_)) * sm(.4, .9, w);
  v += .05 * (noise(vec2f(s.x * 7., (s.y + s.z) * 95.)) - .5) * near;
  var c = mix(ink(v * .66), paint(v + .10), white);
  // Close to the gap both are in shade.
  c *= mix(vec3f(.62, .58, .56), vec3f(1), sm(.0, .035, s.y + .02 + .3 * s.x * TURN.y));
  return c * ao;
}
