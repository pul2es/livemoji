//! name: Flashlight
//! char: 🔦
//! kind: free
//! zoom: 1.055
//! turn: 0.32
//! poke: flip=2.0

const KEY = vec3f(-.40, .76, .51);
const TIP = -1.005;                 // front of the bezel
const PANE = -.965;                 // the glass
const TUBE = .262;
const SLOT = .075;                  // middle of the switch
// A click: it draws back, the switch slides, light, one flicker, dark again.
fn trip() -> f32 { let f = m.flip; return sm(.0, .14, f) * sm(1., .84, f); }
fn far() -> f32 { return 1. + .30 * trip() + .20 * length(m.look); }
fn aside() -> vec2f { return vec2f(.195) * trip(); }
fn slid() -> f32 { let f = m.flip; return sm(.08, .16, f) * sm(.86, .79, f); }
fn power() -> f32 {
  let f = m.flip; let dip = .85 * bump(f - .52, .018) + .55 * bump(f - .585, .014);
  return sm(.15, .19, f) * sm(.87, .80, f) * (1. - dip);
}
fn glow() -> f32 { return max(.30 + .40 * m.warm * (1. + .10 * sin(m.time * 4.)), 1.15 * power()); }
fn pose() -> mat3x3f { return rz(-.785 + .030 * m.warm * sin(m.time * 2.)) * rx(-.52) * ry(-.42 + .16 * m.warm * sin(m.time * 1.4)); }

fn bezel(c: vec2f) -> f32 {
  let d = box2(c - vec2f(0, TIP + .055), vec2f(.480, .055), .020);
  return max(d, min(.428 - c.x, PANE - c.y));
}
fn ribs(p: vec3f) -> f32 { let a = atan2(p.z, p.x) / TAU * 26.; return sm(.10, .22, abs(fract(a) - .5)); }
fn grip(p: vec3f, c: vec2f) -> f32 {
  let ends = sm(-.880, -.850, c.y) * sm(-.530, -.560, c.y);
  return box2(c - vec2f(.018 * ends * (ribs(p) - 1.), -.705), vec2f(.462, .195), .028) * .9;
}
fn neck(c: vec2f) -> f32 {
  let cone = max((c.x - TUBE - (-.285 - c.y) * .80) * .78, -.54 - c.y);
  return max(max(cone, c.x - .430), c.y + .10);
}
fn knurl(p: vec3f, y: f32) -> f32 {
  let a = atan2(p.z, p.x) * 13.; let b = p.y * 46.;
  return abs(sin(a + b)) * abs(sin(a - b)) * sm(.430, .445, y) * sm(.925, .910, y) * (1. - m.small);
}
fn tube(p: vec3f, c: vec2f) -> f32 {
  var d = box2(c - vec2f(0, .39), vec2f(TUBE, .83), .03);
  d = max(d, c.x - TUBE + .010 * (1. - knurl(p, c.y)) * sm(.418, .426, c.y) * sm(.937, .929, c.y));
  // The joint of the tail cap.
  return max(d, min(TUBE - .016 - c.x, .007 - abs(c.y - .995)));
}
fn stadium(p: vec2f, w: f32, h: f32) -> f32 { return length(vec2f(p.x, max(abs(p.y) - h, 0.))) - w; }
fn frame(p: vec3f) -> f32 {
  let q = vec2f(p.x, p.y - SLOT); let e = vec2f(stadium(q, .108, .135), p.z - .278) + .012;
  let out = length(max(e, vec2f(0))) + min(max(e.x, e.y), 0.) - .012;
  return max(max(out, .1 - p.z), -max(stadium(q, .078, .135), .250 - p.z));
}
fn slide(p: vec3f) -> f32 {
  let q = vec2f(p.x, p.y - SLOT - mix(.072, -.072, slid()));
  let teeth = .010 * (.5 + .5 * cos(q.y * 125.)) * sm(.066, .055, abs(q.y));
  let e = vec2f(stadium(q, .068, .062), p.z - .322 + teeth - .012 * sq(q.y / .12)) + .014;
  return max(length(max(e, vec2f(0))) + min(max(e.x, e.y), 0.) - .014, .1 - p.z) * .9;
}
// The distances to the parts, kept for the colours: bezel, grip, tube; frame, slide.
var<private> parts: vec3f; var<private> more: vec2f; var<private> here: vec3f; var<private> switch_: vec2f;
fn map(p: vec3f) -> f32 {
  let c = vec2f(length(p.xz), p.y);
  parts = vec3f(bezel(c), grip(p, c), smin(neck(c), tube(p, c), .05)); more = vec2f(frame(p), slide(p));
  return min(min(parts.x, min(parts.y, parts.z)), min(more.x, more.y));
}
// The slope from four looks around the point, then the open air above it from four more.
fn feel(p: vec3f) -> vec4f {
  var g = vec3f(0); var n = vec3f(0); var o = 0.; var k = 1.; let l = 8 + min(i32(m.res), 0);
  for (var i = 0; i < l; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let up = .012 * f32((i - 3) * (i - 3)) + .008;
    let h = map(p + select(n * up, e * .0008, i < 4));
    if (i == 0) { here = parts; switch_ = more; }
    if (i < 4) { g += e * h; } else { o += max(up - h, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 3.6 * o));
}
// Anodised metal by the normal across the tube: a wide light, a dark band, a weak return.
fn metal(u: f32) -> vec3f {
  var c = mix(lin(0x3A3E47u), lin(0x5B606Bu), sm(-.55, -.95, u));
  c = mix(c, lin(0x7D838Eu), sm(-.45, .10, u)); c = mix(c, lin(0xB4BAC4u), sm(.0, .42, u));
  c = mix(c, lin(0xE9ECF0u), bump(u - .46, .15) * .72);
  return mix(c, lin(0x6A707Cu), sm(.66, 1., u));
}
// The bright bowl behind the glass, seen in its true depth.
fn bowl(p: vec3f, d: vec3f) -> vec3f {
  let w = glow(); let on = sat(power());
  // y = PANE + DEEP (1 - r2 / R2)
  let R2 = .428 * .428; let deep = .34; let k = deep / R2;
  let a = k * dot(d.xz, d.xz); let b = d.y + 2. * k * dot(p.xz, d.xz); let e = p.y - PANE - deep + k * dot(p.xz, p.xz);
  let t = (-b + sqrt(max(b * b - 4. * a * e, 0.))) / (2. * a); let h = p + d * t;
  let r = length(h.xz) / .428; let n = to_world(normalize(vec3f(-2. * k * h.x, -1., -2. * k * h.z)));
  let v = dot(n, normalize(vec3f(-.35, .75, .55)));
  // Silver that mirrors the lamp in the middle: warm, brighter towards it.
  var c = mix(lin(0x8E7A4Cu), lin(0xE8D9A4u), sm(-.35, .55, v));
  c = mix(c, lin(0xFFF3C4u), sm(.40, .85, v));
  c *= 1. + .10 * cos(r * 34.) * sm(.25, .45, r) * (1. - m.small);
  c = mix(c, lin(0xFFDA6Au), exp(-sq(r / .55)) * w);
  c = mix(c, lin(0xFFFBE6u), exp(-sq(r / .30)) * sat(w * 1.4));
  c = mix(c, lin(0xFFFDF0u), on * sm(1.1, .1, r) * .95);
  c *= mix(vec3f(.80, .76, .66), vec3f(1), sm(.30, .75, w));
  // The bulb stands in the middle: a little glass drop with a hot heart.
  let m0 = p - vec3f(0, PANE + .105, 0); let far_ = dot(m0, d); let l = length(m0 - d * far_) / (.080 + .02 * m.small);
  let hot = mix(mix(lin(0xF8DC92u), lin(0xFFF6CEu), sm(1., .70, l)), vec3f(1.), sm(.75, .20, l));
  c = mix(c, lin(0xFFF9DAu), exp(-sq(l / 2.6)) * .8);
  c = mix(c, hot, sm(1.03, .95, l));
  return c;
}
fn matter(p: vec3f, nl: vec3f, ao: f32, d: vec3f) -> vec3f {
  let c2 = vec2f(length(p.xz), p.y); let n = to_world(nl); let key = dot(n, normalize(KEY)); let edge = 1. - sat(n.z);
  if (c2.y < -.93 && c2.x < .4285 && nl.y < -.9) {
    var c = bowl(p, d); let v = to_world(p - vec3f(0, PANE, 0)).xy;
    // The pane: its rim gathers dark, one sheet of light with a hard diagonal end.
    c *= mix(vec3f(.42, .34, .20), vec3f(1), sm(.0, .055, .428 - c2.x));
    let l = dot(v, vec2f(.80, .60)) + .4 * to_world(vec3f(0, -1, 0)).x;
    c = mix(c, vec3f(1.), sm(.010, -.004, l + .28) * sm(.036, .046, .428 - c2.x) * .42);
    return c;
  }
  let bz = here.x; let gp = here.y; let fr = switch_.x; let sl = switch_.y;
  let lo = min(min(bz, min(gp, here.z)), min(fr, sl));
  // Across and along the axis, as the eye sees it.
  let axis = normalize(to_world(vec3f(0, 1, 0)).xy); let u = dot(n.xy, vec2f(-axis.y, axis.x)); let f = dot(n.xy, axis);
  var c = vec3f(0);
  if (lo == gp) {
    c = mix(lin(0x0E0F12u), lin(0x2A2D33u), sm(-.6, .3, u)); c = mix(c, lin(0x6B717Bu), bump(u - .48, .24) * .9);
    c = mix(c, lin(0x4A4F58u), sm(-.80, -1., u) * .7);
    c *= mix(.42, 1., sm(.436, .458, c2.x)) + .5 * m.small;
    c = mix(c, lin(0x8A8E94u), sm(.35, .75, abs(nl.y)) * sm(-.4, .8, key) * .55);
  } else if (lo == sl) {
    c = mix(lin(0x101114u), lin(0x4B4F57u), sm(-.2, .95, key)); c += lin(0x8A8E94u) * pow(sat(key), 8.) * .25;
  } else if (lo == fr) {
    c = mix(lin(0x3C4049u), lin(0xDFE3E8u), sm(-.1, .95, key));
  } else if (lo == bz) {
    c = metal(u * .9); c = mix(c, lin(0xE4E7EBu), sm(.3, .9, key) * .5);
    // The face of the ring looks at us.
    c = mix(c, mix(lin(0x7C828Cu), lin(0xDDE0E5u), sm(-.40, .42, dot(to_world(vec3f(p.x, 0, p.z)).xy, vec2f(-.5, .86)))), sm(-.3, -.8, nl.y));
    c = mix(c, lin(0xFAFBFCu), sm(-.25, -.5, nl.y) * sm(-.98, -.85, nl.y) * sm(.2, .8, key) * .8);
  } else {
    c = metal(u);
    // Faces that look along the axis take the light of the whole.
    c = mix(c, c * mix(.55, 1.08, sm(-.6, .7, key)), sm(.25, .85, abs(nl.y)));
    let y = p.y;
    if (y > .426 && y < .929) { c *= mix(.62, 1.10, knurl(p, y)) + .3 * m.small; }
    let cut = min(abs(y - .995) - .007, min(abs(y - .422), abs(y - .933)) - .002);
    c *= mix(.45, 1., sm(.0, .008, cut));
    // The floor of the slot, and the orange mark that shows when it is on.
    let slot = vec2f(p.x, y - SLOT);
    if (p.z > .1) {
      let mark = sm(.046, .038, length(slot - vec2f(0, .115))) * sm(.3, .8, slid());
      c = mix(c, mix(lin(0x141518u), lin(0xFF7A26u), mark), sm(.082, .076, stadium(slot, 0., .135)));
    }
    // Shade of the wide head on the neck.
    c *= mix(vec3f(.42, .42, .46), vec3f(1), sm(-.515, -.430, y));
  }
  return c * mix(vec3f(.30, .30, .34), vec3f(1), ao);
}
// Light in the air: a cone from the glass, premultiplied.
fn beam(q: vec2f, edge: f32) -> vec4f {
  let on = power(); if (on < .002) { return vec4f(0); }
  let start = to_world(vec3f(0, PANE, 0)).xy; let axis = normalize(-to_world(vec3f(0, 1, 0)).xy);
  let v = q - start; let x = dot(v, axis); let y = abs(dot(v, vec2f(-axis.y, axis.x)));
  let wide = .395 + .42 * max(x, 0.); let k = y / wide;
  let a = sm(1.04, .60, k) * sm(-.05, .02, x) * sm(.98, .10, x) * on * edge;
  let c = mix(hex(0xFFCF2Eu), hex(0xFFF3A6u), sm(1., .1, k) * sm(.95, .0, x));
  return vec4f(c, 1.) * a * .88;
}
fn render(at: vec2f, px0: f32) -> vec4f {
  let k = far(); let s = aside();
  let q = (at - s) * k; let mid = (spot.at - s) * k;
  let o = to_local(vec3f(q, 1.7)); let d = to_local(vec3f(0, 0, -1)); let b = to_local(vec3f(mid, 1.7));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var wide = spot.start < 0.; var t = max(spot.start, 0.); let r = spot.r * k; var near = false; var last = 1.;
  let steps = 100 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    if (t > 3.4) { if (wide) { spot.start = 9.; } break; }
    let h = map(select(o, b, wide) + d * t) * .92;
    if (wide) { if (h - r < .002) { wide = false; spot.start = t; } else { t += h - r; } continue; }
    last = h; if (h < .0006) { near = true; break; }
    t += max(h, .0010);
  }
  near = near || (last < .006 && t < 3.4);
  let border = m.zoom - max(abs(at.x), abs(at.y));
  let light = beam(q, sm(.0, .22, border));
  if (!near) { return light; }
  let p = o + d * t; let e = feel(p);
  return vec4f(pow(clamp(matter(p, e.xyz, e.w, d), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1.);
}
