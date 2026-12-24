//! name: Battery
//! char: 🔋
//! kind: free
//! zoom: 1.06
//! turn: 0.40
//! idle: 1.0
//! poke: squash=-.7 flip=2.1

const RAD = .580;
const TOP = .745;                   // the rolled edge of the sleeve
const FOOT = -.800;
fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 2.)) * rx(.33) * ry(-.20); }

// All of it is turned: c is (distance from the axis, height).
fn sleeve(c: vec2f) -> f32 {
  let wall = box2(c - vec2f(0, .5 * (TOP + FOOT) + .045), vec2f(RAD, .5 * (TOP - FOOT) - .045), .045);
  return smax(wall, -box2(c - vec2f(0, TOP), vec2f(RAD - .062, .070), .010), .014);
}
// Steel below the sleeve: a groove, then the rounded ring it stands on.
fn can(c: vec2f) -> f32 {
  let ring = box2(c - vec2f(0, FOOT + .035), vec2f(RAD - .008, .048), .030);
  return min(ring, box2(c - vec2f(0, -.40), vec2f(RAD - .030, .40), .010));
}
fn knob(c: vec2f) -> f32 {
  let plate = box2(c - vec2f(0, .62), vec2f(RAD - .120, .078), .022);
  let peak = box2(c - vec2f(0, .75), vec2f(.200, .145), .040);
  return smin(plate, peak, .040);
}
fn map2(c: vec2f) -> f32 { return min(sleeve(c), min(can(c), knob(c))); }
fn map(p: vec3f) -> f32 { return map2(vec2f(length(p.xz), p.y)); }

fn ramp(v: f32) -> vec3f {
  var c = mix(hex(0x05301Au), hex(0x0B6A2Au), sm(.0, .30, v)); c = mix(c, hex(0x25A03Au), sm(.22, .52, v));
  c = mix(c, hex(0x6FCB52u), sm(.48, .78, v)); return mix(c, hex(0xCFF5A6u), sm(.74, 1.05, v));
}
fn metal(v: f32) -> vec3f {
  var c = mix(hex(0x33383Fu), hex(0x6E757Eu), sm(.0, .30, v)); c = mix(c, hex(0xB4BBC3u), sm(.25, .58, v));
  return mix(c, hex(0xF6F8FAu), sm(.55, 1., v));
}
// Light across an upright round wall; u runs from left to right.
fn round_(u: f32) -> f32 {
  let box = sm(-.665, -.625, u) * sm(-.36, -.56, u);
  return .47 + .27 * box + .20 * bump(u + .48, .30) - .27 * bump(u - .42, .26) + .19 * bump(u - .82, .09) - .36 * sm(.80, 1., -u) - .22 * sm(.91, 1., u);
}
fn bolt(p: vec2f) -> f32 {
  var v = array<vec2f, 6>(vec2f(.105, .335), vec2f(-.215, -.045), vec2f(-.020, -.045), vec2f(-.105, -.335), vec2f(.215, .045), vec2f(.020, .045));
  var d = 9.; var s = 1.; var j = 5;
  for (var i = 0; i < 6; i++) {
    let e = v[j] - v[i]; let w = p - v[i]; let b = w - e * sat(dot(w, e) / dot(e, e)); d = min(d, dot(b, b));
    let c1 = p.y >= v[i].y; let c2 = p.y < v[j].y; let c3 = e.x * w.y > e.y * w.x;
    if ((c1 && c2 && c3) || (!c1 && !c2 && !c3)) { s = -s; }
    j = i;
  }
  return s * sqrt(d);
}
fn bar(p: vec2f, half: vec2f) -> f32 { return box2(p, half, .004); }
// A click: 1 while the charge is shown in steps, how many of the four are full, the spark.
fn shown() -> f32 { let f = m.flip; return sm(.0, .05, f) * sm(1., .90, f); }
fn level() -> f32 { let f = m.flip; return 4.2 - 4.4 * sm(.02, .26, f) + 4.4 * sat((f - .34) / .44); }
fn flash() -> f32 { let f = m.flip; return sm(.78, .80, f) * sm(.94, .85, f); }

fn shade(p: vec3f, nl: vec3f, px: f32) -> vec3f {
  let side = to_world(vec3f(nl.x, 0., nl.z)); let c2 = vec2f(length(p.xz), p.y); let sl = sleeve(c2); let cn = can(c2); let kn = knob(c2);
  let u = side.x / max(length(side), .05); let hi = sm(FOOT, TOP, p.y); let spark = flash();
  if (sl < min(cn, kn)) {
    let wall = sm(.5, .85, length(nl.xz)) * step(RAD - .03, c2.x);
    var v = round_(u) + .18 * (hi - .55);
    // The rolled edge.
    let w = side; let lip = sm(.15, .75, nl.y);
    v = mix(v, .70 - .20 * w.x + .12 * bump(w.x + .5, .3), lip);
    v = mix(v, .04, sm(.0, -.5, nl.y));
    if (c2.x < RAD - .045 && nl.y < .6) { v = mix(.02, .22 + .30 * sm(.1, .9, u), sm(.675, .735, p.y)); }
    if (p.y < .69 && c2.x < RAD - .045) { return hex(0x101514u); }
    var c = ramp(v);
    // The charge: four steps that go out from the top and fill again from the foot.
    let y = (p.y - FOOT) / (TOP - FOOT) * 4.; let i = min(floor(y), 3.); let on = shown(); let l = level() - i;
    let full = mix(1., sm(.10, .40, l), on);
    let empty = mix(hex(0x0A1712u), hex(0x54655Cu), sm(.15, 1.05, v));
    c = mix(empty, c, full);
    let fresh = on * sm(.1, .4, l) * sm(1.7, .4, l) * step(.34, m.flip);
    c = mix(c, hex(0xB9FF5Cu) * (.62 + .42 * v), fresh * .75 * (1. - lip));
    c *= 1. - .6 * on * wall * sat(.5 - (abs(y - round(y)) * .386 - .009) / px) * step(.5, y) * step(y, 3.5);
    // Touched, a light climbs.
    let up = fract(m.phase * .55); let wave = m.warm * (1. - on) * sm(.0, .15, up) * sm(1., .85, up);
    let near = bump(p.y - mix(FOOT, TOP, up), .20) * wave;
    c = mix(c, hex(0xA6F85Au) * (.55 + .5 * v), near * .60);
    // The print follows the curve.
    let q = vec2f(atan2(p.x, p.z) * RAD - .10 * m.small, p.y); let k = 1. + .75 * m.small;
    var mark = bolt((q - vec2f(0, .035)) / k) * k;
    if (m.small < .5) {
      let s = q - vec2f(0, .535);
      mark = min(mark, min(bar(s, vec2f(.058, .0115)), bar(s, vec2f(.0115, .058))));
      mark = min(mark, bar(q - vec2f(0, -.560), vec2f(.058, .0115)));
    }
    let ink = mix(hex(0x86A583u), hex(0xF4F9E8u), sm(.15, .80, v));
    c = mix(c, mix(ink, hex(0xFDFFE6u), max(near, fresh) * .8), sat(.5 - mark / px) * wall * mix(.45, 1., full));
    return c + hex(0xCFE8FFu) * spark * lip * .25;
  }
  if (cn < kn && p.y < 0.) {
    let gap = sm(-.715, -.745, p.y);
    return metal(round_(u) + .04 + .10 * nl.y - .3 * sm(-.2, -.8, nl.y)) * mix(.30, 1., gap);
  }
  var c = vec3f(0);
  if (nl.y > .7) {
    // Turned steel: its light spreads in two opposite wedges.
    let w = to_world(vec3f(p.x, 0, p.z)); let a = atan2(w.y / .33, w.x);
    let v = .50 + .40 * pow(abs(cos(a - 2.5)), 5.) - .20 * pow(abs(cos(a - .9)), 3.) + .10 * step(.8, p.y);
    c = metal(v) * mix(1., .30, sm(RAD - .150, RAD - .120, c2.x) * step(p.y, .8));
    c *= mix(.50, 1., sm(.205, .300, c2.x) + step(.8, p.y));
  } else {
    c = metal(round_(u) + .10 + .5 * sm(.2, .7, nl.y) * sm(.3, -.6, u)) * mix(.45, 1., sm(.70, .78, p.y));
    c = select(c, c * .25, p.y < .69 && c2.x > .3);
    if (c2.x > .43) { c = hex(0x15181Bu) + .1 * c; }
  }
  return c + hex(0x9FD4FFu) * spark * .26 * exp(-sq(max(c2.x - .2, 0.) / .16));
}
// Small jagged arcs that leave the contact.
fn arcs(at: vec2f, px: f32) -> vec4f {
  let k = flash(); if (k <= 0.) { return vec4f(0); }
  let c = to_world(vec3f(0, .87, 0)).xy; let q = at - c; let turn = floor(m.flip * 26.);
  var d = 9.;
  for (var i = 0; i < 5; i++) {
    // Five arcs, each of three thinning pieces.
    let k = vec2f(f32(i), turn); let a = -.42 + k.x * .995 + .4 * hash(k); let e = vec2f(cos(a), sin(a) * .40); let o = vec2f(-e.y, e.x);
    let s = vec2f(cos(a), sin(a) * .33) * .19; let l = .15 + .07 * hash(k + 3.); let z = .030 + .022 * hash(k + 9.);
    let g1 = s + e * l * .34 + o * z; let g2 = s + e * l * .62 - o * z; let g3 = s + e * l;
    d = min(d, min(seg(q, s, g1) - .0075, min(seg(q, g1, g2) - .0060, seg(q, g2, g3) - .0035)));
  }
  let core = sat(.5 - d / px); let glow = sat(exp(-max(d, 0.) / .020) * .62 - .02);
  let a = max(core, glow) * k;
  return vec4f(mix(hex(0x59B8FFu), hex(0xF4FBFFu), core) * a, a);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  var t = .8; var hit = false; var h = 0.;
  for (var i = 0; i < 70; i++) {
    h = map(o + d * t); if (h < .0006) { hit = true; break; }
    t += h; if (t > 3.4) { break; }
  }
  let arc = arcs(q, px);
  if (!hit && (t > 3.4 || h > .01)) { return arc; }
  let p = o + d * t; let c = vec2f(length(p.xz), p.y); let e = vec2f(.0008, 0);
  let g = vec2f(map2(c + e.xy) - map2(c - e.xy), map2(c + e.yx) - map2(c - e.yx));
  let gn = normalize(g); let rad = p.xz / max(c.x, 1e-4);
  let col = clamp(shade(p, vec3f(rad.x * gn.x, gn.y, rad.y * gn.x), px), vec3f(0), vec3f(1));
  return vec4f(col * (1. - arc.a) + arc.rgb, 1);
}
