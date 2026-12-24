//! name: Tropical Fish
//! char: 🐠
//! kind: free
//! zoom: 1.04
//! turn: 0.40
//! poke: flip=2.2

// It looks to the left: x runs to the tail, y up, z towards the viewer. The body is a
// solid; the fins are thin sheets that let light through.
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn dart() -> f32 { return hold(.0, .14, .60, .98); }
fn beat() -> f32 { return m.time * 4.2 + m.flip * 38. * step(m.flip, .999); }
fn alive() -> f32 { return max(m.warm, 1.4 * hold(.0, .06, .70, .95)); }
// The click: ahead, once around, back.
fn pose() -> mat3x3f {
  let round_ = TAU * sm(.16, .74, m.flip) * step(m.flip, .999);
  return rz(.07 + .05 * alive() * sin(m.time * 1.6) - .10 * hold(.0, .10, .14, .30)) * ry(.16 + round_ + .06 * alive() * sin(beat() + 1.));
}
fn place() -> vec4f { return vec4f(-.05 - .13 * hold(.0, .12, .20, .60), -.01, 0., 1. - .16 * dart()); }

fn body(p: vec3f) -> f32 {
  var d = ellipsoid(p - vec3f(-.110, .0, 0), vec3f(.555, .470, .205));
  // Brow and snout.
  let j = clamp((p.x + .770) / .42, 0., 1.);
  d = smin(d, length(vec3f(p.x + .770 - .42 * j, p.y + .065 - .080 * j, p.z * 1.25)) - mix(.050, .215, j), .13);
  // The root of the tail.
  let h = clamp((p.x - .20) / .46, 0., 1.);
  return smin(d, length(vec3f(p.x - .20 - .46 * h, p.y - .010, p.z * 1.7)) - mix(.20, .040, h), .16);
}

fn blue(v: f32) -> vec3f {
  var c = mix(hex(0x0A2478u), hex(0x0F49B8u), sm(.0, .30, v)); c = mix(c, hex(0x1580E8u), sm(.22, .56, v));
  c = mix(c, hex(0x35B4FBu), sm(.48, .82, v)); return mix(c, hex(0x9BE4FFu), sm(.80, 1.10, v));
}
fn yellow(v: f32) -> vec3f {
  var c = mix(hex(0x9A5200u), hex(0xD98A00u), sm(.0, .30, v)); c = mix(c, hex(0xF6B90Cu), sm(.22, .54, v));
  c = mix(c, hex(0xFFDA30u), sm(.46, .80, v)); return mix(c, hex(0xFFF08Cu), sm(.78, 1.08, v));
}
// Bands bend with the body, like the edge of the gill cover: the place across them.
fn across(p: vec2f) -> f32 { return p.x + .50 * p.y * p.y - .06 * p.y; }
// Scales lie over each other like tiles; 0 under the edge of the one before, 1 far from it.
fn scale(p: vec2f) -> f32 {
  let q = p * vec2f(15.5, 11.5); let i = floor(q.x); let f = q.x - i; let odd = .5 * (i - 2. * floor(i * .5));
  let a = fract(q.y + odd) - .5; let b = fract(q.y + odd + .5) - .5;
  let t = f - .5 + 2. * b * b; return select(t, f + .5 + 2. * a * a, t < 0.);
}
fn paint(p: vec3f, nl: vec3f, px: f32) -> vec3f {
  let n = to_world(nl); let edge = 1. - sat(n.z); let fine = 1. - m.small; let q = p.xy; let s = across(q);
  // Scales behind the gills, finer in tone than in size.
  let t = scale(q + vec2f(0, .02)); let on = sm(-.24, -.10, s) * sm(.60, .45, s) * fine * sm(1., .55, edge);
  var v = .46 * n.y + .30 * n.z - .16 * n.x + .22 + .16 * p.y;
  let vb = v + .85 * on * (.10 * sm(.0, .9, t) - .055 - .10 * exp(-t / .10));
  // Pattern: a golden head, two golden bands on blue, a golden tail.
  let y2 = q.y * q.y; let d0 = s + .270;
  let d1 = abs(s - .045) - .060 * (1. - 1.9 * y2) - .012 * m.small; let d2 = abs(s - .315) - .046 * (1. - 2.4 * y2) - .016 * m.small;
  let d3 = .560 - s; let gold_ = min(min(d0, d3), min(d1, d2));
  var c = blue(vb);
  c = mix(c, hex(0x081D66u), .78 * sm(.034, .012, gold_) * (1. - .5 * m.small));
  c = mix(c, yellow(v + .10 + .4 * (vb - v)), sat(.5 - gold_ / (px + .003)));
  // The gill cover throws a narrow shade.
  let g = s + .325; c = mix(c, hex(0xB26A00u), .50 * exp(-abs(g) / .018) * sm(.30, .16, abs(q.y + .02)) * fine);
  c = mix(c, mix(hex(0x0A2478u), hex(0xA85C00u), sat(.5 - gold_ / px)), .62 * pow(edge, 2.6) * sm(1., -.1, n.y));
  // Wet: one soft window along the back.
  let shine = lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.22, .86, .46)), vec2f(.34, .05), .30);
  c = mix(c, mix(hex(0xC4F0FFu), hex(0xFFF7C0u), sat(.5 - gold_ / px)), .60 * shine);
  // Mouth: a short line between two lips.
  let x = q.x + .83; let l = max(abs(q.y + .068 + .42 * x - 2.6 * x * x) - (.0075 + .006 * m.small) * sm(.16, .06, x) - .001, x - .150);
  c = mix(c, hex(0x7A3A00u), sat(.5 - l / px) * .85);
  // The eye: a dark wet ball in a golden ring.
  let e = q - vec2f(-.515, .085); let d = length(e) - .078 - .014 * m.small;
  c = mix(c, hex(0xB86E00u), .60 * exp(-max(d, 0.) / .016));
  var ec = mix(hex(0x05060Cu), hex(0x24406Eu), sm(-.005, -.070, e.y) * sm(.0, -.028, d));
  ec = mix(ec, hex(0x2A1C10u), .7 * sm(-.012, .0, d));
  ec = mix(ec, vec3f(1), sm(1.12, .86, length((e - vec2f(-.020, .030)) / vec2f(.020, .024))));
  return mix(c, ec, sat(.5 - d / px));
}

// A fin so far: colour (premultiplied) from its distance, its rays (whole numbers lie
// on them), how far out (0 at the body, 1 at its edge).
fn sheet(d: f32, ray: f32, out: f32, light: f32, root: vec3f, end: vec3f, thin: f32, px: f32) -> vec4f {
  let k = 1. - abs(fract(ray) - .5) * 2.; let fine = 1. - m.small;   // 0 on a ray
  var c = mix(root, end, sm(.10, 1., out)) * light;
  let line = sm(.30, .06, k) * sm(1.05, .55, out) * sm(.03, .22, out) * fine;
  c = mix(c, root * .58, .42 * line) + vec3f(.07) * sm(.4, 1., k) * fine;
  c = mix(c, root * .62, .60 * exp(min(d, 0.) / .007) * fine);
  let a = sat(.5 - d / px) * (1. - thin * sm(.10, .80, out) * sm(.05, .5, k) * fine);
  return vec4f(clamp(c, vec3f(0), vec3f(1)) * a, a);
}
fn over(a: vec4f, b: vec4f) -> vec4f { return a + b * (1. - a.a); }

// Fins in the middle plane: back, belly, tail.
fn middle(q: vec2f, px: f32) -> vec4f {
  let w = alive(); let b = beat(); var o = vec4f(0);
  // The tail swings to and fro, and is seen shorter then.
  let a = w * .52 * sin(b); let u = (q.x - .56) / cos(a); let y = q.y - .010 + .05 * w * u * sin(b * .5);
  let ay = abs(y);
  let td = smax((ay - .062 - 1.10 * u + .75 * u * u) * .72, (u - .235 - .30 * ay - .75 * ay * ay) * .88, .030);
  o = sheet(max(td, -.05 - u), atan2(y, u + .16) * 12. + .5, u / .44, .98 - .20 * a + .10 * y, hex(0xFFC414u), hex(0xFFDF6Au), .18, px);
  // Back fin: it rises behind the head and ends in a swept point.
  let s = q.x + .035 * w * sin(b * .7 - q.x * 5.) * sm(.40, .75, q.y); let h = q.y; let f = s + .42;
  let bd = smax((h - .27 - 1.18 * f + .78 * f * f) * .72, (s - .35 - select(.5, 2.5, h > .40) * sq(h - .40)) * .85, .030);
  let bl = hex(0x1779E0u); let be = hex(0x6CC8FFu);
  o = over(o, sheet(max(bd, .1 - h), (s - .50 * (h - .3)) * 19., (h - .43) / .32, .88 + .30 * (h - .4), bl, be, .20, px));
  // Belly fins.
  let s2 = q.x + .035 * w * sin(b * .7 - q.x * 5. + 1.) * sm(.40, .75, -q.y); let g = -q.y; let f2 = s2 + .20;
  let ad = smax((g - .25 - 1.18 * f2 + .92 * f2 * f2) * .72, (s2 - .33 - select(.5, 2.1, g > .38) * sq(g - .38)) * .85, .030);
  o = over(o, sheet(max(ad, .1 - g), (s2 - .50 * (g - .3)) * 19., (g - .42) / .26, .80, bl, be, .20, px));
  let v = turn2(q - vec2f(-.24, -.38), .70 + .10 * w * sin(b * .7)); let l = -v.y / .37;
  let vd = (abs(v.x + .055 - .30 * v.y * v.y * 2.) - .070 * sqrt(sat(1. - l)) * (1. + .25 * l)) * .9;
  o = over(o, sheet(max(max(vd, v.y - .10), (l - 1.) * .37), (v.x + .055) / (1.05 - .6 * l) * 42., l, .92, hex(0xF8B40Cu), hex(0xFFE070u), .18, px));
  return o;
}
fn breast(q: vec2f, light: f32, px: f32) -> vec4f {
  // A fan from its root.
  let r = length(q); let a = atan2(q.y, q.x) + .35; let far = .325 * (1. - .62 * a * a) - .02 * a;
  let d = smax(r - far, (abs(a) - .60) * r, .05) - .018;
  return sheet(d, a * 9. + .5, r / .32, light, hex(0xFFC414u), hex(0xFFE478u), .0, px);
}

const BUBBLES = 5;
fn render(at: vec2f, px0: f32) -> vec4f {
  let at0 = place(); let px = px0 / at0.w;
  let o = to_local(vec3f((at - at0.xy) / at0.w, 1.6)); let c = to_local(vec3f((spot.at - at0.xy) / at0.w, 1.6)); let d = to_local(vec3f(0, 0, -1));
  // One loop: a beam as wide as the pixel (stage 0), the samples (1), the slope (2).
  var t = max(spot.start, .5); var stage = select(1, 0, spot.start < 0.); var j = 0; var p = vec3f(0); var n = vec3f(0);
  for (var i = 0; i < 80 + min(i32(m.res), 0); i++) {
    if (stage < 2 && t > 2.7) { if (stage == 0) { spot.start = 9.; } break; }
    let e = vec3f(vec3i(((j + 3) >> 1u) & 1, (j >> 1u) & 1, j & 1)) * 2. - 1.;
    let h = body(select(select(o, c, stage == 0) + d * t, p + e * .0012, stage == 2));
    if (stage == 0) { let g = h * .9 - spot.r * 1.2; if (g < .003) { stage = 1; spot.start = t; } else { t += g; } }
    else if (stage == 1) { if (h < clamp(px * .15, .0006, .002)) { stage = 2; p = o + d * t; } else { t += h * .9; } }
    else { n += e * h; j++; if (j == 4) { break; } }
  }
  var out = vec4f(0); let hit = j == 4; let up = max(abs(d.z), .05);
  // Middle plane: before or behind the body.
  let tm = -o.z / (d.z + select(1e-4, -1e-4, d.z < 0.)); let mid = middle((o + d * tm).xy, px / up);
  if (hit) {
    let c0 = clamp(paint(p, normalize(n), px), vec3f(0), vec3f(1));
    // The root of the tail runs out into the fin.
    out = mix(vec4f(c0, 1.), mid, sm(.56, .69, p.x) * sm(.0, .5, mid.a));
    if (tm < t && p.x < .56) { out = over(mid, out); }
  } else { out = mid; }
  // Both breast fins: the near one over all, the far one behind.
  let near = select(1., -1., d.z > 0.); let w = alive();
  for (var i = 0; i < 2 + min(i32(m.res), 0); i++) {
    let side = near * f32(1 - 2 * i); let a = .42 + .34 * w * sin(beat() * .8 + side);
    let e1 = vec3f(cos(a), 0., side * sin(a)); let nn = vec3f(-side * sin(a), 0., cos(a));
    let root = vec3f(-.215, -.095, side * .175); let k = dot(d, nn);
    if (abs(k) < .06) { continue; }
    let tt = dot(root - o, nn) / k; let v = o + d * tt - root;
    let f = breast(vec2f(dot(v, e1), v.y), .98 + .25 * (a - .42) + .4 * v.y, px / max(abs(k), .05));
    if (i == 0) {
      // Its shade on the flank.
      let g = breast(vec2f(dot(v, e1), v.y) + vec2f(.0, .035), 1., .07).a * (1. - m.small);
      out = vec4f(out.rgb * (1. - .45 * g * f32(hit) * sm(.02, .16, dot(v, e1))), out.a);
      out = over(f * (1. - m.small), out);
    } else { out = over(out, f); }
  }
  if (m.flip < 1.) {
    for (var i = 0; i < BUBBLES + min(i32(m.res), 0); i++) {
      let h = vec2f(hash(vec2f(f32(i), 5.)), hash(vec2f(f32(i), 9.))); let s = (m.flip - .10 - .085 * f32(i)) / .48;
      if (s <= 0. || s >= 1.) { continue; }
      let b = at - vec2f(-.80 + .10 * (h.x - .4) + .035 * sin(s * 9. + h.y * 6.), -.08 + 1.05 * s * (.75 + .25 * h.y));
      let r = (.034 + .038 * h.y) * sm(.0, .25, s) * sm(1., .92, s) * (1. + .4 * m.small) + 1e-4; let q = b / r; let l = length(q);
      var k = mix(hex(0xBDEFFFu), hex(0x35B6F2u), sm(.45, 1., l)); var a = mix(.28, .95, sm(.55, .95, l));
      let glint = sm(.34, .16, length(q - vec2f(-.34, .40))); k = mix(k, vec3f(1), glint); a = max(a, glint) * sat(.5 - (l - 1.) * r / px0);
      out = over(vec4f(k * a, a), out);
    }
  }
  return out;
}
