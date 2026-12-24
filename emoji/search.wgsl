//! name: Magnifying glass
//! char: 🔍
//! kind: free
//! zoom: 1.06
//! turn: 0.40
//! poke: flip=1.7

const KEY = vec3f(-.40, .76, .51);
const EYE = vec2f(0, .435);     // middle of the lens
const RIM = .640;
const END = -1.255;             // where the handle ends
fn pose() -> mat3x3f { return rz(.785 + .04 * m.warm * sin(m.time * 2.1)) * rx(.12) * ry(-.24); }
// A click leads it once around in a small circle, a little further away.
fn trip() -> f32 { let f = m.flip; return sm(.0, .16, f) * sm(.96, .66, f); }
fn wander() -> vec2f { let a = TAU * sm(.02, .86, m.flip); return trip() * .125 * vec2f(cos(a + .8), sin(a + .8)); }

// q is the way from the lens middle in its plane, c the way from the axis of the handle and the height.
fn ring(p: vec3f) -> f32 {
  let r = length(p.xy - EYE) - RIM;
  let w = .016 * m.small;
  return min(box2(vec2f(r, p.z), vec2f(.052 + w, .092), .040), box2(vec2f(r + .058, p.z), vec2f(.018 + w, .050), .012));
}
fn collar(c: vec2f) -> f32 {
  let y = c.y + .385;
  let stem = max(c.x - .078, abs(c.y + .29) - .10);
  let cup = box2(vec2f(c.x, y + .045), vec2f(.120 + .02 * m.small, .070), .018);
  return min(smin(stem, cup, .03), length(vec2f(c.x - .118, y - .010)) - .022);
}
fn grip(c: vec2f) -> f32 {
  let l = -.44 - END; let y = c.y - (END - .44) * .5;
  let wide = .150 + .028 * m.small + .020 * cos((y + .10) * 2.9);
  return box2(vec2f(c.x, y), vec2f(wide, l * .5), .085) * .97;
}
fn whole(p: vec3f) -> f32 {
  let c = vec2f(length(p.xz), p.y);
  return min(smin(ring(p), collar(c), .035), grip(c));
}
fn normal(p: vec3f) -> vec3f {
  var g = vec3f(0); let n = 4 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    g += e * whole(p + e * .0008);
  }
  return normalize(g);
}
// Polished steel: a pale sky, a dark horizon, a grey floor.
fn bright(r: vec3f) -> vec3f {
  let y = r.y - .60 * r.x;
  var c = mix(lin(0x6B6460u), lin(0xD9D4CEu), sm(-.50, -1.1, y));
  c = mix(c, lin(0x1E2127u), bump(y + .42, .20) * .92);
  c = mix(c, lin(0xB4BCC8u), sm(-.30, .02, y)); c = mix(c, vec3f(1), sm(.05, .42, y));
  c = mix(c, lin(0x9DBCE4u), sm(.55, .95, y)); c = mix(c, lin(0x6E8CB4u), sm(.95, 1.25, y));
  return mix(c, lin(0xA9B2BEu), .55 * m.small);
}
fn matter(p: vec3f, n: vec3f) -> vec3f {
  let c0 = vec2f(length(p.xz), p.y); let r = reflect(vec3f(0, 0, -1), n);
  let key = dot(n, normalize(KEY)); let edge = 1. - sat(n.z);
  if (grip(c0) < min(ring(p), collar(c0))) {
    // Black lacquer: deep, with one long light and a weak return.
    let u = dot(n.xy, vec2f(.7071, .7071));
    let v = dot(n.xy, vec2f(.7071, -.7071));
    var c = mix(lin(0x07080Au), lin(0x2F3237u), sm(-.5, .9, key)) + .035 * m.small;
    let ends = sm(.62, .10, abs(v));
    c = mix(c, lin(0xC9D2DEu), bump(u - .50, .13) * ends * .72);
    c = mix(c, lin(0x8A94A2u), pow(edge, 4.) * sm(-.35, .4, key) * .85);
    c = mix(c, lin(0x59616Eu), bump(u + .82, .11) * ends * .7);
    return c * mix(.25, 1., sm(-.44, -.50, p.y));
  }
  var c = bright(r);
  c = mix(c, lin(0x5C7392u), sm(.50, 1., edge) * sm(-.5, .3, key) * .75);
  // Dark where the inner step meets the outer one, and under the ring.
  let q = length(p.xy - EYE) - RIM;
  c *= mix(1., .55, sm(-.045, -.056, q) * sm(-.35, -.25, p.y));
  return c * mix(.45, 1., sat(whole(p + n * .06) / .05));
}
// The lens: nearly clear, denser towards the rim. Premultiplied, in screen colours.
fn lens(q: vec2f) -> vec4f {
  let r = length(q) / (RIM - .06);
  let w = to_world(normalize(vec3f(q * 1.1, .8)));
  var c = mix(hex(0xB7CAD8u), hex(0x8DA5B8u), sm(-.5, .5, -dot(w.xy, vec2f(-.6, .8))));
  var a = mix(.36 + .14 * m.small, .52, sm(.3, 1., r));
  c = mix(c, hex(0x4A5C6Eu), sm(.80, 1., r) * .8); a = mix(a, .85, sm(.82, 1., r));
  // The window in the curved glass: crisp where the glass ends, melting inwards. The
  // light goes around it under the hand, and once over all of it after a click.
  let f = m.flip; let go = .55 * m.warm * sin(m.time * 1.5) + .9 * w.x * m.warm;
  let e = turn2(q, .10 + go + 1.2 * trip()) / (RIM - .06); let l = length(e);
  let up = sm(.845, .815, l) * sm(-.10, .22, length(e + vec2f(0., .62)) - 1.17) * sm(.72, .22, abs(e.x));
  let low = sm(.86, .82, l) * sm(-.02, .12, length(e - vec2f(0., .40)) - 1.05) * sm(.55, .10, abs(e.x));
  let sweep = bump(dot(q, vec2f(.62, -.55)) + .1 * dot(q, q) - mix(-1.3, 1.3, sm(.30, .85, f)), .24) * step(f, .9999) * sm(.90, .84, r);
  let light = sat(up * .85 + low * .38 + sweep * .95);
  return vec4f(mix(c, hex(0xFFFFFFu), light), mix(a, .96, light));
}
fn render(at: vec2f, px: f32) -> vec4f {
  let far = 1. + .13 * trip();
  let q = (squashed(at) - wander()) * far;
  let o = to_local(vec3f(q, 1.2)); let d = to_local(vec3f(0, 0, -1));
  // The rays of a pixel go the first part of the way together.
  if (spot.start < 0.) {
    spot.start = 0.; let b = (squashed(spot.at) - wander()) * far; let ob = to_local(vec3f(b, 1.2));
    for (var i = 0; i < 40; i++) {
      let h = whole(ob + d * spot.start) * .95 - spot.r * 1.2 * far;
      if (h < .002 || spot.start > 2.4) { break; }
      spot.start += h;
    }
  }
  var t = spot.start; var near = false;
  for (var i = 0; i < 70; i++) {
    if (t > 2.4) { break; }
    let h = whole(o + d * t);
    if (h < .0006) { near = true; break; }
    t += h * .95;
  }
  var out = vec4f(0);
  if (near) { let p = o + d * t; out = vec4f(pow(clamp(matter(p, to_world(normal(p))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1.); }
  let tl = -o.z / d.z; let pl = (o + d * tl).xy - EYE;
  if (length(pl) < RIM && (!near || tl < t)) { let g = lens(pl); out = vec4f(mix(out.rgb * out.a, g.rgb, g.a), g.a + out.a * (1. - g.a)); }
  return out;
}
