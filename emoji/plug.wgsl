//! name: Plug
//! char: 🔌
//! kind: free
//! zoom: 1.055
//! turn: 0.40
//! poke: flip=1.7

const KEY = vec3f(-.40, .76, .51);
const SIZE = 1.235;                  // drawn this much larger
const PLACE = vec2f(.140, .125);
const FACE = .420;                  // the front, where the pins stand
const APART = .215;
const PIN = vec2f(.046, .915);      // radius, and where it ends
const REEL = .270;                  // radius of the bend in the cable
const LEAVE = -.690;                // where the cable begins to bend
const WIRE = .062;
const SLACK = .62;                  // the bow the other way, and how long it is
const SLACK_TURN = 1.02;
// A click: it draws back, thrusts forward, a spark, and it springs back.
fn trip() -> f32 { let f = m.flip; return sm(.0, .16, f) * sm(1., .72, f); }
fn far() -> f32 { return (1. + .22 * trip() + .085 * m.warm + .17 * length(m.look)) / SIZE; }
fn thrust() -> f32 {
  let f = m.flip; let x = max(f - .26, 0.);
  return -.20 * sm(.0, .20, f) * sm(.30, .24, f) + .17 * sm(.24, .30, f) * sm(.80, .60, f) + .05 * sin(x * 60.) * exp(-x * 14.) * step(f, .9999);
}
fn spark() -> f32 { let f = m.flip; return sm(.29, .31, f) * sm(.60, .52, f); }
fn pose() -> mat3x3f { return rz(.785 + .030 * m.warm * sin(m.time * 1.9)) * rx(.50) * ry(-.20); }
fn curl() -> f32 { return 2.75 + .15 * m.warm * sin(m.time * 2.6) - 1.1 * thrust(); }

fn pins(p: vec3f) -> f32 {
  let q = vec3f(abs(p.x) - APART, p.y, p.z); let r = length(q.xz); let w = PIN.x + .014 * m.small;
  // Round tips.
  return max(length(vec2f(r, max(q.y - PIN.y + w, 0.))) - w, .38 - p.y);
}
fn round_box(d: f32, y: f32, e: f32) -> f32 { let w = vec2f(d, y) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn housing(p: vec3f) -> f32 {
  let flange = round_box(box2(p.xz, vec2f(.452, .272), .262), abs(p.y - .355) - .065, .028);
  // The grip narrows in a slow curve towards the cable; ribs lie across its flanks.
  let t = sat((p.y + .36) / .66); let half = vec2f(.200 + .175 * t * t, .150 + .070 * t);
  var grip = round_box(box2(p.xz, half, .140 + .03 * t), abs(p.y + .02) - .34, .050);
  // Four grooves run all the way round.
  let y = clamp(p.y, -.24, .13); let off = abs(p.y - (.100 - .1035 * round((.100 - y) / .1035)));
  grip = smax(grip, min(grip + .020, .0135 - off) - m.small, .009);
  return smin(flange, grip * .92, .045);
}
fn sleeve(p: vec3f) -> f32 {
  let y = p.y; let r = length(p.xz); let t = sat((-.34 - y) / .36);
  let ring = sm(-.95, .75, cos((y + .427) * TAU / .088)) * sm(-.67, -.65, y) * sm(-.375, -.385, y) * (1. - .6 * m.small);
  return round_box(r - mix(.132, .098, t) - .020 * ring, abs(y + .50) - .195, .012) * .9;
}
// The cable: down from the sleeve, round a bend, then a slack bow the other way.
fn cable(p: vec3f) -> f32 {
  let c = p.xy - vec2f(-REEL, LEAVE); let a = curl(); let turn_ = vec2f(cos(a), -sin(a));
  let straight = length(vec2f(c.x - REEL, max(abs(c.y - .15) - .15, 0.)));
  // Within an arc it is the way to the circle, else to its ends, which the next part holds.
  let g = atan2(-c.y, c.x); let g2 = select(g, g + TAU, g < -1.);
  let first = select(9., abs(length(c) - REEL), g2 > 0. && g2 < a);
  let e = c - turn_ * (REEL + SLACK); let far_ = SLACK_TURN;
  let way = vec2f(turn_.y, -turn_.x);
  let hold = clamp(atan2(dot(e, way), -dot(e, turn_)), 0., far_);
  let on = way * sin(hold) - turn_ * cos(hold);
  let last = length(e - on * SLACK);
  let tube_ = length(vec2f(min(min(straight, first), last), p.z)) - WIRE - .012 * m.small;
  // Cut off straight.
  let stop = way * sin(far_) - turn_ * cos(far_); let ahead = turn_ * sin(far_) + way * cos(far_);
  return select(tube_, smax(tube_, dot(e - stop * SLACK, ahead), .02), last < min(first, straight));
}
// The distances to the four parts, kept for the colours.
var<private> parts: vec4f; var<private> here: vec4f;
fn map(p: vec3f) -> f32 {
  parts = vec4f(pins(p), housing(p), sleeve(p), cable(p));
  return min(min(parts.x, parts.y), min(parts.z, parts.w));
}
fn feel(p: vec3f) -> vec4f {
  var g = vec3f(0); var n = vec3f(0); var o = 0.; var k = 1.; let l = 8 + min(i32(m.res), 0);
  for (var i = 0; i < l; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let up = .012 * f32((i - 3) * (i - 3)) + .008;
    let h = map(p + select(n * up, e * .0008, i < 4));
    if (i == 0) { here = parts; }
    if (i < 4) { g += e * h; } else { o += max(up - h, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 3.4 * o));
}
fn matter(p: vec3f, nl: vec3f, ao: f32) -> vec3f {
  let n = to_world(nl); let key = dot(n, normalize(KEY)); let edge = 1. - sat(n.z); let r = reflect(vec3f(0, 0, -1), n);
  let pn = here.x; let hs = here.y; let lo = min(min(pn, hs), min(here.z, here.w));
  let lit = spark();
  if (lo == pn) {
    // Turned brass: one light, one dark band, a weak return.
    let axis = normalize(to_world(vec3f(0, 1, 0)).xy); let u = dot(n.xy, vec2f(axis.y, -axis.x));
    var v = .46 + .42 * bump(u - .30, .28) - .34 * bump(u + .42, .26) + .10 * bump(u + .92, .16) - .20 * sm(.70, 1., u);
    v = mix(v, .55 + .45 * key, sm(.35, .8, nl.y));
    var c = brass(v);
    c *= mix(vec3f(.30, .24, .18), vec3f(1), sm(-.01, .085, p.y - FACE));
    return c + vec3f(.35, .6, 1.) * lit * sm(.6, 1., p.y) * .5;
  }
  // Satin rubber: near black, a wide grey sheen, a light line where an edge turns up.
  let w = sm(-.75, 1., key);
  var c = mix(lin(0x0B0C0Eu), lin(0x25272Bu), sm(.0, .62, w)); c = mix(c, lin(0x45484Eu), sm(.55, 1., w));
  c += lin(0x9A9EA6u) * lamp(r, normalize(vec3f(-.40, .66, .64)), vec2f(.55, .16), .55) * .26;
  // The wide sheen lies along the plug, on the side that looks up.
  let axis = normalize(to_world(vec3f(0, 1, 0)).xy); let u = dot(n.xy, vec2f(axis.y, -axis.x));
  c += lin(0x9AA0A9u) * bump(u - .50, .34) * sm(.75, .3, nl.y) * .34;
  c += lin(0x8A8E94u) * pow(edge, 3.) * sm(-.45, .5, key) * .95;
  c += lin(0x8A8E94u) * pow(edge, 4.) * sm(-.2, -.9, key) * .34;
  // The front edge of the flange carries the clearest line.
  if (lo == hs) {
    let ring = bump(p.y - FACE + .012, .011) * sm(.985, .90, nl.y) * sm(.30, .60, nl.y);
    c += lin(0xB4B9C1u) * ring * sm(-.1, .8, key) * .55;
    // Close around each pin it is dark.
    c *= 1. - .62 * exp(-max(pn, 0.) / .022) * step(.40, p.y);
  }
  c *= mix(vec3f(.22), vec3f(1), ao);
  if (lo == hs) { c += vec3f(.03, .10, .26) * lit * sm(.36, .42, p.y) * exp(-dot(p.xz, p.xz) / .05); }
  c *= vec3f(.92, .905, .88);
  return c * (1. + .8 * m.small) + .012 * m.small;
}
fn brass(v: f32) -> vec3f {
  var c = mix(lin(0x3A260Cu), lin(0x80601Eu), sm(.0, .28, v));
  c = mix(c, lin(0xB9923Au), sm(.20, .50, v)); c = mix(c, lin(0xDDBC62u), sm(.42, .70, v));
  c = mix(c, lin(0xF5E19Cu), sm(.66, .88, v)); return mix(c, lin(0xFFF6CCu), sm(.86, 1.06, v));
}
// The spark: a ragged thread between the tips, blue around a white heart.
fn arc_(q: vec2f, px: f32) -> vec4f {
  let on = spark(); if (on < .002) { return vec4f(0); }
  let y = PIN.y - .045; let a = to_world(vec3f(-APART, y, 0)).xy; let b = to_world(vec3f(APART, y, 0)).xy;
  let l = length(b - a); let x = (b - a) / l; let up = vec2f(-x.y, x.x); let v = q - a;
  let beat = floor(m.flip * 44.); let s = clamp(dot(v, x) / l, 0., 1.);
  var d = 9.; var from_ = vec2f(0); let n = 7 + min(i32(m.res), 0);
  for (var i = 1; i <= n; i++) {
    let t = f32(i) / 7.; let e = sin(t * 3.1416);
    let to = vec2f(t * l, e * (.09 + .12 * (hash(vec2f(f32(i), beat)) - .5) * 2.));
    d = min(d, seg(vec2f(dot(v, x), dot(v, up)), from_, to)); from_ = to;
  }
  let live = on * (.75 + .25 * hash(vec2f(beat, 3.)));
  let halo = exp(-d / .055) * .85 * live; let core = sat(.5 - (d - .020 * live) / px);
  let heart = sat(.5 - (d - .009 * live) / px);
  let c = mix(mix(hex(0x2F86FFu), hex(0x8FD4FFu), core), vec3f(1), heart);
  return vec4f(c, 1.) * max(halo, core * live);
}
fn render(at: vec2f, px0: f32) -> vec4f {
  let k = far(); let push = to_world(vec3f(0, 1, 0)).xy * thrust();
  let shift = PLACE + vec2f(.07, -.06) * trip();
  let q = (at - shift) * k - push; let mid = (spot.at - shift) * k - push;
  let o = to_local(vec3f(q, 1.6)); let d = to_local(vec3f(0, 0, -1)); let b = to_local(vec3f(mid, 1.6));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var wide = spot.start < 0.; var t = max(spot.start, 0.); let r = spot.r * k; var near = false; var last = 1.;
  let steps = 100 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    if (t > 3.2) { if (wide) { spot.start = 9.; } break; }
    let h = map(select(o, b, wide) + d * t) * .92;
    if (wide) { if (h - r < .002) { wide = false; spot.start = t; } else { t += h - r; } continue; }
    last = h; if (h < .0005) { near = true; break; }
    t += max(h, .0008);
  }
  near = near || (last < .005 && t < 3.2);
  var c = vec4f(0);
  if (near) {
    let p = o + d * t; let e = feel(p);
    c = vec4f(pow(clamp(matter(p, e.xyz, e.w), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1.);
  }
  let s = arc_(q, px0 * k);
  return s + c * (1. - s.a);
}
