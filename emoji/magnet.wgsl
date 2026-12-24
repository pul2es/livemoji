//! name: Magnet
//! char: 🧲
//! kind: free
//! zoom: 1.055
//! turn: 0.42
//! poke: squash=-.7 flip=2.1

const KEY = vec3f(-.40, .76, .51);
const RING = .650;                  // radius of the bend, along the middle of the bar
const TOP = .055;                   // height of its centre
const LEAN = vec2f(.98007, .19867); // the legs close in a little below the bend
const HALF = vec2f(.285, .185);     // half width and half depth of the bar
const FOOT = -.965;
const PAINT = -.520;                // the lacquer ends here
const BALL = .082;
// A click: it rises, iron balls leap to the poles, hang there and drop.
fn trip() -> f32 { let f = m.flip; return sm(.0, .13, f) * sm(1., .82, f); }
fn far() -> f32 { return 1. + .09 * m.warm + .25 * trip(); }
fn lift() -> f32 { return .075 * m.warm + .175 * trip(); }
fn pose() -> mat3x3f {
  let f = m.flip; let hit = exp(-sq((f - .34) / .07)) * sin((f - .34) * 95.);
  return rz(.030 * m.warm * sin(m.time * 2.1) + .022 * hit) * rx(.15) * ry(-.33);
}

// Across the bar (x) and along a leg (y, negative within the bend).
fn along(p: vec2f) -> vec2f {
  let q = vec2f(abs(p.x), p.y - TOP); let t = dot(q, vec2f(-LEAN.y, -LEAN.x));
  return vec2f(select(length(q), dot(q, vec2f(LEAN.x, -LEAN.y)), t > 0.) - RING, t);
}
fn map(p: vec3f) -> f32 {
  let s = along(p.xy).x; let wide = HALF.x + .012 * m.small;
  // The bare ends stand back by the thickness of the lacquer.
  let bare = .009 * sm(PAINT + .004, PAINT - .004, p.y);
  let w = vec2f(abs(s) - wide, abs(p.z) - HALF.y) + bare;
  let e = .030; let u = w + e;
  let bar = length(max(u, vec2f(0))) + min(max(u.x, u.y), 0.) - e;
  return smax(bar, FOOT - p.y, .022);
}
fn slope(p: vec3f) -> vec3f {
  var g = vec3f(0); let n = 4 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * map(p + e * .0008);
  }
  return normalize(g);
}
fn matter(p: vec3f, nl: vec3f) -> vec3f {
  let a = along(p.xy); let front = sm(.90, .99, abs(nl.z));
  // The faces are crowned a little, so that a light can run around the bend.
  let q = vec2f(p.x, p.y - TOP); let out = select(normalize(q), vec2f(sign(p.x) * LEAN.x, -LEAN.y), a.y > 0.);
  let k = a.x / HALF.x;
  let n = to_world(normalize(nl + vec3f(out * k * .30, 0.) * front));
  let r = reflect(vec3f(0, 0, -1), n); let key = dot(n, normalize(KEY)); let edge = 1. - sat(n.z);
  let inner = sm(.3, .8, -dot(nl.xy, out));
  if (p.y > PAINT) {
    var c = mix(lin(0x5C0410u), lin(0xB20D1Au), sm(-.70, .10, key));
    c = mix(c, lin(0xDE1F26u), sm(.0, .50, key)); c = mix(c, lin(0xF4433Du), sm(.45, .95, key));
    c *= mix(.80, 1.04, sm(-.6, .9, p.y));
    // One long lamp above: it follows the bend, crisp towards the edge and melting inwards.
    let tilt = to_world(vec3f(0, 0, 1)).xy; let w = to_world(vec3f(out, 0.)).xy;
    let g = k - .5 * dot(tilt - vec2f(-.32, .15), w);
    let round = sm(.50, .99, dot(normalize(w), normalize(vec2f(-.52, .85))));
    c = mix(c, lin(0xFF9C94u), sm(.80, .72, g) * (.70 * sm(.30, .70, g) + .30 * sm(-.70, .75, g)) * round * front * .72);
    // Edges that face the light carry a thin line of it.
    let turned = sm(.99, .90, nl.z) * sm(.35, .62, nl.z);
    c = mix(c, lin(0xFFB4ACu), turned * sm(.35, .95, key) * .85);
    // Inside the bend it lies in its own shade.
    c = mix(c, c * vec3f(.62, .45, .50), inner * sm(-.5, .5, p.y));
    // It thins to a fine dark edge where it ends.
    return c * mix(1., .55, bump(p.y - PAINT, .010));
  }
  // Ground steel: across the bar, with the light in broad bands.
  let brush = (noise(vec2f(p.x * 5. + p.z * 3., p.y * 150.)) - .5) * (1. - m.small);
  let u = p.x * sign(p.x) - .5;
  var v = .62 + .24 * bump(k + .30, .55) - .20 * sm(.2, 1., k) + .06 * brush + .9 * (n.y);
  v = mix(.30 + .55 * sm(-.2, .9, key), v, front);
  var c = mix(lin(0x4B4D54u), lin(0x9C9FA6u), sm(.1, .5, v)); c = mix(c, lin(0xD3D6DAu), sm(.42, .80, v));
  c = mix(c, lin(0xF6F7F8u), sm(.78, 1.05, v));
  c = mix(c, lin(0x5E6068u), inner * .55);
  // Its edges are broken with a file: bright towards the lamp, dark at the foot.
  let turned = sm(.985, .90, max(max(abs(nl.z), abs(dot(nl.xy, out))), -nl.y));
  c = mix(c, mix(lin(0x565962u), lin(0xFCFDFDu), sm(-.1, .75, key)), turned * .8);
  return c * mix(.50, 1., sm(.0, .045, PAINT - p.y));
}

// Field lines are circles through both poles; pulses run along them.
fn field(p: vec2f, px: f32) -> f32 {
  let a = .475; let q = p - vec2f(0, FOOT + .05);
  let r1 = length(q + vec2f(a, 0)); let r2 = length(q - vec2f(a, 0));
  let t = atan2(2. * a * q.y, dot(q, q) - a * a) / TAU * 18.;
  let d = abs(fract(t) - .5) * r1 * r2 / (2. * a) * TAU / 18.;
  let run = .5 + .5 * cos(log(r1 / r2) * 3.2 - m.time * 5.);
  return sat(.5 - (d - .0075) / px) * sm(.60, .08, min(r1, r2)) * sm(-1.24, -1.08, p.y) * mix(.25, 1., run) * m.warm;
}
// Where a ball is: middle with depth, and size.
fn ball(i: i32) -> vec4f {
  let k = i % 3; let side = select(-1., 1., i > 2);
  let rest = vec3f(side * .462 + select(f32(k) * 2. - 1., 0., k == 2) * BALL * 1.02, FOOT - BALL * select(1., 2.73, k == 2), 0.);
  let f = m.flip; let late = .022 * f32((i * 5) % 6) + select(0., .05, k == 2);
  // Pulled in faster and faster; let go, they fall.
  let c = sat((f - .09 - late) / .20); let pull = 1. - c * c * c;
  let g = max(f - .70 - late * .45, 0.); let fall = 26. * g * g + .0;
  let way = vec2f(side * (.10 + .10 * f32(k)), -.40);
  let home = to_world(rest); let at = home.xy + way * pull - vec2f(-side * .5 * g, fall);
  let size = sm(.03, .34, c) * sm(.42, .22, fall);
  return vec4f(at, home.z, BALL * size * step(f, .9999));
}
fn render(at: vec2f, px0: f32) -> vec4f {
  let s = m.squash; let k = far(); let px = px0 * k; let up = lift();
  let q = (vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.) - vec2f(0, up)) * k;
  let mid = (vec2f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1.) - vec2f(0, up)) * k;
  let o = to_local(vec3f(q, 1.6)); let d = to_local(vec3f(0, 0, -1)); let b = to_local(vec3f(mid, 1.6));
  // The first round goes as a beam as wide as the pixel; its samples start where that ends.
  var beam = spot.start < 0.; var t = max(spot.start, 0.); let r = spot.r * k * max(sqrt(s), 1. / s); var near = false; var last = 1.;
  let steps = 90 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    if (t > 3.2) { if (beam) { spot.start = 9.; } break; }
    let h = map(select(o, b, beam) + d * t) * .97;
    if (beam) { if (h - r < .002) { beam = false; spot.start = t; } else { t += h - r; } continue; }
    last = h; if (h < .0006) { near = true; break; }
    t += max(h, .0012);
  }
  // Out of steps along a flank is a hit.
  near = near || (last < .006 && t < 3.2);
  var c = vec4f(0);
  if (near) {
    let p = o + d * t; let n = slope(p);
    c = vec4f(pow(clamp(matter(p, n), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1.);
  } else if (m.warm > .001) {
    c = vec4f(hex(0x2E9BFFu), 1.) * field((o - d * (o.z / d.z)).xy, px);
  }
  if (m.flip < 1.) {
    let n6 = 6 + min(i32(m.res), 0);
    for (var i = 0; i < n6; i++) {
      let e = ball(i); let v = (q - e.xy) / max(e.w, 1e-3); let l = length(v);
      let cover = sat(.5 - (l - 1.) * e.w / px) * step(.006, e.w);
      let n = vec3f(v, sqrt(max(1. - l * l, 0.)));
      if (cover > 0. && (!near || e.z + n.z * e.w > 1.6 - t)) {
        let w = dot(n, normalize(vec3f(-.45, .62, .64)));
        var g = mix(hex(0x34373Du), hex(0x8A9099u), sm(-.5, .35, w)); g = mix(g, hex(0xD5DAE0u), sm(.25, .85, w));
        g = mix(g, hex(0xFDFEFFu), sm(.90, .97, w)); g = mix(g, hex(0x9FA8B4u), sm(-.55, -.95, w) * .7);
        // Close under the pole it is dark.
        g *= mix(1., .55, sm(-.01, .055, to_local(vec3f(q, e.z)).y - FOOT + .045));
        c = mix(c, vec4f(g, 1.), cover);
      }
    }
  }
  return c;
}
