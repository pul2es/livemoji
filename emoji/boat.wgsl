//! name: Sailboat
//! char: ⛵
//! kind: free
//! zoom: .92
//! turn: 0.30
//! idle: 1.6
//! poke: squash=-.4 act=1 flip=2

// The hull is a solid the rays walk to. Sails are curved sheets, spars and lines are bars in space.
const HUB = vec3f(0., -.60, 0.);      // it rocks about this point
const MAST = -.125;
const SUN = vec3f(-.42, .75, .51);
fn pose() -> mat3x3f { return ry(.52) * rx(.17); }

var<private> Q: mat3x3f;
var<private> size: f32;
var<private> here: vec2f;
var<private> sheet: vec4f;
var<private> blow: f32;
fn over(c: vec3f, a: f32) { sheet = vec4f(mix(sheet.rgb, c, a), a + sheet.a * (1. - a)); }
fn fill(d: f32) -> f32 { return sat(.5 - d / size); }
fn on(p: vec3f) -> vec2f { return (Q * (p - HUB)).xy + HUB.xy; }

fn gust() -> f32 { let f = m.flip; return sm(.02, .28, f) * sm(.74, .40, f) - .22 * sin(3.1416 * sat((f - .64) / .20)) + .08 * sin(3.1416 * sat((f - .84) / .16)); }

// ---- The hull. The bow is at the left.
fn sheer(x: f32) -> f32 { let t = x - .22; return -.475 + .115 * t * t + .05 * sq(max(-x - .2, 0.)); }
fn beam(x: f32) -> f32 { let t = sat((x + .84) / 1.02); let e = 1. - t; return .285 * (1. - e * e * e * (.35 + .65 * e)) * (1. - .28 * sq(max(x - .12, 0.) / .66)) + .006; }
fn depth(x: f32) -> f32 { let e = 1. - sat((x + .84) / .62); return .295 * (1. - e * e * e) * (1. - .22 * sq(max(x, 0.) / .78)) + .010; }
fn hull(p: vec3f) -> f32 {
  let s = sheer(p.x); let b = beam(p.x); let h = depth(p.x); let q = vec2f(p.y - s, p.z);
  let stern = p.x - .765 + .16 * (p.y + .47);
  var d = max(max(ellipse(q, vec2f(h, b)), p.y - s), stern);
  d = max(d, -.835 - p.x);
  // Open behind the small foredeck.
  let hold = max(ellipse(q, vec2f(max(h - .09, .02), max(b - .030, .02))), max(stern + .035, -.40 - p.x));
  d = max(d, -hold);
  // The rail.
  return min(d, max(length(vec2f(abs(p.z) - b, p.y - s)) - .0185, max(stern - .008, -.835 - p.x)));
}
fn wood(v: f32) -> vec3f {
  var c = mix(lin(0x35140Au), lin(0x74330Fu), sm(.0, .34, v)); c = mix(c, lin(0xAC5A1Eu), sm(.28, .60, v));
  c = mix(c, lin(0xD88B3Cu), sm(.56, .84, v)); return mix(c, lin(0xF7CB88u), sm(.84, 1.05, v));
}
fn hull_tone(p: vec3f, nl: vec3f) -> vec3f {
  let n = Q * nl; let s = sheer(p.x); let b = beam(p.x); let h = depth(p.x);
  let q = vec2f(p.y - s, abs(p.z)); let key = dot(n, SUN);
  let grain = (noise(vec2f(p.x * 7., p.y * 60. + 9. * p.z)) - .5) * (1. - m.small);
  let rail = length(vec2f(q.y - b, q.x)) < .0195;
  let outside = ellipse(q, vec2f(h, b)) > -.012;
  if (rail) { return wood(.60 + .42 * key + .05 * grain); }
  if (!outside) {
    // Inside: deck, floor and the far wall with its planks.
    let deck = f32(p.x < -.398 && nl.y > .6);
    return mix(wood(.16 + .30 * sm(-.12, .0, q.x) + .10 * key + .06 * grain), wood(.42 + .24 * key + .10 * grain) * (1. - .5 * bump(fract(p.z * 16.) - .5, .07)), deck);
  }
  // Planks lie over each other like tiles: each has a lit back and a shaded lower edge.
  let a = atan2(-q.x / h, q.y / b) / 1.5708 * 6.; let f = fract(a);
  var c = wood(.44 + .40 * key - .10 * f + .10 * grain + .035 * (hash(vec2f(floor(a), 3.)) - .5) * 2.);
  let fine = 1. - m.small;
  c *= 1. - .55 * fine * sm(.80, 1., f) * step(a, 5.5);
  c = mix(c, wood(1.), .42 * fine * bump(f - .10, .07) * step(1., a) * sm(.1, .7, key));
  c += lin(0xE08A48u) * .38 * bump(q.x + .062, .012) * sm(-.80, -.55, p.x) * sm(.78, .3, p.x) * fine;
  // A soft shade below the rail.
  return c * mix(.45, 1., sm(.012, .055, -q.x));
}

fn draw_hull() -> f32 {
  let o = transpose(Q) * (vec3f(here, 1.5) - HUB) + HUB; let d = transpose(Q) * vec3f(0, 0, -1);
  var t = .5; var h = 1.;
  for (var i = 0; i < 100 + i32(m.grid); i++) {
    h = hull(o + d * t);
    if (h < .0008 || t > 2.6) { break; }
    t += max(h * .62, .003);
  }
  if (t > 2.6 || h > .008) { return -9.; }
  let p = o + d * t; var g = vec3f(0);
  for (var i = 0; i < 3 + min(i32(m.grid), 1); i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += c * hull(p + c * .0009);
  }
  over(pow(clamp(hull_tone(p, normalize(g)), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1.);
  return p.z;
}

// ---- Spars and lines.
fn bar(a3: vec3f, b3: vec3f, w0: f32, w1: f32) -> vec2f {
  let a = on(a3); let d = on(b3) - a; let long = length(d); let dir = d / long; let p = here - a;
  let k = sat(dot(p, dir) / long); let w = mix(w0, w1, k) * mix(1., 1.5, m.small);
  var n = vec2f(-dir.y, dir.x); n *= sign(dot(n, vec2f(-.93, .36)));
  let q = vec2f(max(-dot(p, dir), dot(p, dir) - long), abs(dot(p, n)) - w);
  return vec2f(sat(.5 - max(q.x, q.y) / size) * min(1., 2. * w / size + .1), dot(p, n) / w);
}
fn spar(b: vec2f) {
  var c = mix(hex(0x5A2E12u), hex(0xB06A2Cu), sm(-1., .1, b.y)); c = mix(c, hex(0xDDA05Au), sm(-.1, .7, b.y));
  c = mix(c, hex(0xFBE0ACu), .8 * bump(b.y - .42, .16)); over(c, b.x);
}

// ---- Sails: how far a point of the cloth stands out towards the viewer.
struct Sail { luff_a: vec2f, luff_b: vec2f, clew: vec2f, out: f32, belly: f32 }
fn chord(s: Sail, p: vec2f) -> vec2f {
  // Along the foot from luff to leech 0..1, and up from foot to head 0..1.
  let up = sat((p.y - s.luff_a.y) / (s.luff_b.y - s.luff_a.y));
  let l = mix(s.luff_a.x, s.luff_b.x, up); let r = mix(s.clew.x, s.luff_b.x, up);
  return vec2f((p.x - l) / max(r - l, .03), up);
}
fn stand(s: Sail, p: vec2f) -> f32 {
  let c = chord(s, p); let u = max(c.x, 0.); let wide = 1. - c.y;
  let b = 3.5 * u * exp(-1.65 * u);
  return (s.out * (p.x - mix(s.luff_a.x, s.luff_b.x, c.y)) + s.belly * blow * b * wide * (2. - wide) * mix(.55, 1., sm(-.05, .35, c.y)));
}
fn cloth(s: Sail) -> vec4f {
  // Where the ray meets the sheet; it comes nearer with each step.
  let M = mat2x2f(Q[0].xy, Q[1].xy); let back = mat2x2f(M[1].y, -M[0].y, -M[1].x, M[0].x) * (1. / determinant(M));
  var p = back * (here - HUB.xy) + HUB.xy; let at = p; let way = back * Q[2].xy;
  for (var i = 0; i < 7 + min(i32(m.grid), 1); i++) { p = at - way * stand(s, p); }
  let z = stand(s, p); let e = .004;
  let n = normalize(vec3f(z - stand(s, p + vec2f(e, 0.)), z - stand(s, p + vec2f(0., e)), e));
  return vec4f(p, dot(Q * n, SUN), (Q * n).z);
}
// Spray at the bow while the gust drives it: drops drawn out along their way.
fn spray() {
  let now = m.flip * 2.; if (now > 1.5) { return; }
  for (var i = 0; i < 24 * i32(min(m.grid, 1.)); i++) {
    let a = hash(vec2f(f32(i), 1.7)); let b = hash(vec2f(f32(i), 5.3)); let t = now - .26 - .50 * f32(i) / 24.;
    if (t < 0. || t > .60) { continue; }
    let go = vec2f(-.46 + .40 * b, 1.10 + .60 * a) - vec2f(0., 4.6) * t;
    let q = vec2f(-.72 + .26 * b, -.60 - .10 * b) + vec2f(go.x, go.y + 2.3 * t) * t;
    let r = (.013 + .017 * sq(fract(a * 7.))) * sm(.0, .08, t) * sm(.60, .34, t) * mix(1., 1.8, m.small);
    let dir = normalize(go); let e = here - q; let along = dot(e, dir); let side = dot(e, vec2f(-dir.y, dir.x));
    let l = length(vec2f(side, along / 1.7)) / max(r, 1e-3);
    let c = mix(mix(hex(0xE2FBFFu), hex(0x8ADDFBu), sm(.0, .75, l)), hex(0x2FA8E8u), sm(.6, 1.05, l) * .8);
    over(c, sat(.5 - (l - 1.) * r / size) * step(.002, r));
  }
}
fn line_to(p: vec2f, a: vec2f, b: vec2f) -> f32 { let d = b - a; return (d.x * (p.y - a.y) - d.y * (p.x - a.x)) / length(d); }

fn render(at: vec2f, px: f32) -> vec4f {
  size = px; let fine = 1. - m.small; let g = gust();
  here = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let w = m.warm; let t = m.time;
  here += vec2f(.036 - .10 * max(g, 0.), .024); here.y -= .016 * w * sin(m.phase * 1.7);
  Q = R * rz(.035 * w * sin(m.phase) + .13 * g) * rx(.05 * w * sin(m.phase * .8 + 1.) - .42 * g);
  blow = 1. + .22 * w * sin(m.phase * 1.3) + .5 * g;
  sheet = vec4f(0);

  let near = draw_hull(); let under = sheet;
  // The mast stands in the hull, behind the near side.
  let top = vec3f(MAST - .012, .90, 0.);
  let mast = bar(vec3f(MAST, -.60, 0.), top, .0215, .0140); spar(mast);
  if (near > 0.) { sheet = under; }

  let rope = bar(vec3f(.655, -.315, .28), vec3f(.700, sheer(.700), .0), .0050, .0050); over(mix(hex(0x8E8168u), hex(0xE6DCC6u), sm(-.8, .6, rope.y)), rope.x * fine);
  spar(bar(vec3f(MAST + .01, -.325, .01), vec3f(.690, -.315, .30), .0165, .0140));
  // The main sail on its boom, then the fore sail on its stay.
  for (var i = 0; i < 1 + min(i32(m.grid), 1); i++) {
    let fore = i == 1; var s = Sail(vec2f(MAST + .012, -.300), vec2f(MAST - .008, .860), vec2f(.640, -.285), .36, .150);
    if (fore) { s = Sail(vec2f(-.775, -.345), vec2f(MAST - .030, .640), vec2f(-.075, -.300), .20, .130); }
    let c = cloth(s); let q = c.xy; let u = chord(s, q); let arch = 4. * u.y * (1. - u.y);
    let foot = 4. * sat(u.x) * (1. - sat(u.x)) * .033;
    // The leech of the main stands out in a bow, that of the fore sail is hollow.
    var d = line_to(q, s.luff_b, s.clew) + arch * select(-.125 * (1. - .25 * u.y), .035, fore);
    d = max(max(d, line_to(q, s.luff_a, s.luff_b)), line_to(q, s.clew, s.luff_a) - foot);
    let v = select(.22 + .72 * c.z, .10 + .85 * c.z, fore);
    var k = mix(mix(hex(0xA9A19Cu), hex(0xE3DCD0u), sm(.05, .42, v)), hex(0xFBF8F0u), sm(.36, .60, v));
    if (fore) { k = mix(mix(mix(hex(0x7E1420u), hex(0xC8252Cu), sm(-.05, .42, v)), hex(0xF0503Fu), sm(.36, .74, v)), hex(0xFF9A7Cu), sm(.74, 1., v)); }
    let deep = select(hex(0x958B82u), hex(0x7A101Cu), fore);
    // Panels are sewn across with a double seam, and there is a hem all round.
    let row = (q.y + select(.22, -.30, fore) * q.x) / .172 + select(.35, 0., fore); let seam = (.5 - abs(fract(row) - .5)) * .172;
    k = mix(k, deep, fine * min(.40 * bump(seam, .0035) + .16 * bump(seam - .012, .004) + .42 * bump(d + .018, .003), .5));
    k = mix(k, deep, .32 * sat(1. + d / .020) + .40 * bump(q.x - MAST, .05) * f32(!fore));
    over(k, fill(d));
  }
  let line = bar(vec3f(-.080, -.292, .13), vec3f(.13, sheer(.13), beam(.13)), .0050, .0050); over(mix(hex(0x8E8168u), hex(0xE6DCC6u), sm(-.8, .6, line.y)), line.x * fine);
  spray();
  return vec4f(sheet.rgb * sheet.a, sheet.a);
}
