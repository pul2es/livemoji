//! name: Balloon
//! char: 🎈
//! kind: free
//! zoom: 1.09
//! turn: 0.40
//! poke: hop=1.2 flip=1.9

// Thin red rubber turned on a lathe, a tied foot, and a string that is a flat curve.
fn beat() -> f32 { return select(m.flip, 0., m.flip >= 1.); }
// The poke: a wave through the rubber that dies away.
fn wobble() -> f32 { let f = beat(); return exp(-3.6 * f) * sin(f * TAU * 4.); }
fn rise() -> f32 { let f = beat(); return -.11 * sm(0., .07, f) * sm(.22, .08, f) + .015 * sm(.12, .30, f) * sm(.75, .34, f); }
fn lean() -> f32 { let f = beat(); return .10 + .050 * m.warm * sin(m.time * 1.5) + .16 * exp(-3. * f) * sin(f * TAU * 2.); }
fn pose() -> mat3x3f { return rz(lean()); }
fn middle() -> vec2f { return vec2f(-.10 - .040 * m.warm * sin(m.time * 1.5 + .4), .335 + .030 * m.warm * sin(m.time * 2.3) + rise()); }

const WIDE = .665;
const LONG = .930;
const NECK = -.965;
// q: way from the axis, height. A ball above; below, a cosine drawn out to the neck.
fn skin2(q: vec2f) -> f32 {
  let t = clamp(-q.y / LONG, 0., 1.); let c = cos(t * TAU * .25); let s = sin(t * TAU * .25);
  let w = WIDE * c * (1. + .36 * t * t);
  let k = WIDE * (s * 1.5708 * (1. + .36 * t * t) - c * .72 * t) / LONG;
  let low = max((q.x - w) / sqrt(1. + k * k), -q.y - LONG);
  return select(low, ellipse(q, vec2f(WIDE)), q.y > 0.);
}
// The lip below the knot opens like a small skirt with a rolled hem.
fn lip(q: vec2f) -> f32 {
  let y = q.y - NECK; let r = .030 + 4.6 * y * y;
  let d = max((q.x - r) * .75, abs(y + .046) - .050);
  return smax(smin(d, length(vec2f(q.x - .056, y + .084)) - .022, .03), .030 - length(vec2f(q.x, (y + .122) * .7)), .012);
}
fn map(p: vec3f) -> f32 {
  let q = vec2f(length(p.xz), p.y);
  let neck = max(q.x - .034 - .012 * m.small, abs(q.y - NECK - .02) - .07);
  return min(smin(skin2(q), neck, .055), lip(q));
}
fn thread(q: vec2f) -> f32 { return length(vec2f(q.x - .040, abs(q.y - NECK - .004) - .011)) - .0125; }

fn bend(t: f32, a: vec2f, b: vec2f, c: vec2f, d: vec2f) -> vec2f { let u = 1. - t; return u * u * u * a + 3. * u * t * (u * b + t * c) + t * t * t * d; }

fn render(at: vec2f, px: f32) -> vec4f {
  let mid = middle(); let v = 1. - .13 * wobble(); let size = vec3f(1. / sqrt(v), v, 1. / sqrt(v));
  let o = to_local(vec3f(at - mid, 1.2)) / size; let d = to_local(vec3f(0, 0, -1)) / size; let none = min(i32(m.res), 0);
  // The string: from the knot to a loose end that lags behind.
  let foot = mid + (to_world(vec3f(0, NECK * size.y, 0))).xy; let down = -normalize(foot - mid + vec2f(0, 1e-3));
  let sway = .05 * m.warm * sin(m.time * 1.5 - 1.1); let end = vec2f(.62 + sway, -1.010);
  let b = foot - down * .36; let c = vec2f(.36 - sway, -.70 + .5 * rise());
  var out = vec4f(0);
  if (at.y < foot.y + .05) {
    var best = 9.; var t = 0.;
    for (var i = 0; i <= 10 + none; i++) { let u = f32(i) * .1; let g = at - bend(u, foot, b, c, end); let l = dot(g, g); if (l < best) { best = l; t = u; } }
    var step = .05;
    for (var i = 0; i < 7 + none; i++) {
      let g = at - bend(sat(t - step), foot, b, c, end); let h = at - bend(sat(t + step), foot, b, c, end);
      let lg = dot(g, g); let lh = dot(h, h);
      if (min(lg, lh) < best) { if (lg < lh) { best = lg; t = sat(t - step); } else { best = lh; t = sat(t + step); } }
      step *= .5;
    }
    let side = at.y - bend(t, foot, b, c, end).y;
    let w = .0105 + .022 * m.small;
    out = vec4f(mix(hex(0x6E6A70u), hex(0xB9B5B8u), sm(-.004, .010, side)), 1.) * sat(.5 - (sqrt(best) - w) / px);
  }
  var t = 0.; var near = false; var tie = false;
  for (var i = 0; i < 48 + none; i++) {
    let p = o + d * t; let k = thread(vec2f(length(p.xz), p.y)); let h = min(map(p), k);
    if (h < .0008) { near = true; tie = k <= h; break; }
    t += h * .85; if (t > 2.4) { break; }
  }
  if (!near) { return out; }
  let p = o + d * t; var g = vec3f(0);
  for (var i = 0; i < 4 + none; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    let s = p + e * .001; g += e * min(map(s), thread(vec2f(length(s.xz), s.y)));
  }
  let n = to_world(normalize(g / size)); let edge = 1. - sat(n.z); let k = dot(n, normalize(vec3f(-.42, .70, .58)));
  if (tie) { return vec4f(mix(hex(0x5E5A60u), hex(0xC6C2C4u), sm(-.3, .9, k)), 1.); }
  var col = mix(hex(0x860A20u), hex(0xB81026u), sm(-.90, -.30, k));
  col = mix(col, hex(0xE92638u), sm(-.42, .26, k)); col = mix(col, hex(0xF94652u), sm(.15, .72, k)); col = mix(col, hex(0xFF7078u), sm(.62, 1.02, k)); col = mix(col, hex(0xFF9A9Cu), .45 * sm(.90, 1.01, k));
  // Light that went through the rubber comes out on the far side.
  let out_at = length(n.xy); let dir = n.xy / max(out_at, 1e-3);
  col = mix(col, hex(0xFF5058u), bump(out_at - .84, .13) * sm(.35, 1., dot(dir, vec2f(.80, -.60))) * .62);
  // Looking along the skin there is more rubber in the way.
  col = mix(col, mix(hex(0x98102Au), hex(0xD21F38u), sm(-.5, .8, n.y)), pow(edge, 3.5) * .75);
  // One soft window: it follows the outline and fades inwards.
  let turn = atan2(dir.x, dir.y) + .80; let pane = box2(vec2f(turn * .66, out_at - .625 - .10 * turn * turn), vec2f(.38, .150), .14);
  col = mix(col, hex(0xFFC2C0u), .60 * sm(.045, -.085, pane) * sm(.40, .80, out_at) * step(-.7, p.y));
  // The foot is thick rubber, dark where it is tied.
  let y = p.y - NECK;
  col = mix(col, hex(0x7E0A1Cu), .62 * max(bump(y - .035, .040), bump(y + .026, .022)));
  // It is gathered there: soft pleats that run out upwards.
  let gather = sm(.30, .03, y) * step(.0, y) * (1. - m.small); col *= 1. + .13 * gather * cos(atan2(p.z, p.x) * 13. + 1.);
  col = mix(col, hex(0xF0505Au), .5 * bump(y + .092, .016) * sm(.0, .8, k));
  return vec4f(col, 1.);
}
