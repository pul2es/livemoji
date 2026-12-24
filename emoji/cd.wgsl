//! name: Optical disc
//! char: 💿
//! kind: free
//! zoom: 1.045
//! turn: 0.42
//! poke: squash=-.7 flip=2.1

const T = .013;       // half the thickness
const HOLE = .148;
const CLEAR = .300;   // here the clear hub ends and the silver begins
const DATA = .405;    // here the tracks begin
const END = .962;     // and here the silver ends
// A click: one push, then it runs out. Four whole turns.
fn speed() -> f32 { let f = m.flip; return sm(.0, .10, f) * sq(1. - f) * 1.2; }
fn turned() -> f32 { let f = 1. - m.flip; return TAU * 4. * (1. - f * f * f * mix(1., f, .3)); }
fn pose() -> mat3x3f {
  let w = speed();
  return rx(.055 * m.warm * sin(m.time * 1.7) + .10 * w * sin(m.flip * 26.)) * ry(.075 * m.warm * sin(m.time * 1.25) + .10 * w * cos(m.flip * 26.));
}
// The colours of light, pale, from violet (0) to rose (1).
fn spectrum(u: f32) -> vec3f {
  var c = mix(hex(0xC9A6DEu), hex(0x9FA9EBu), sm(.02, .24, u)); c = mix(c, hex(0x93D9E4u), sm(.20, .40, u));
  c = mix(c, hex(0x9CE8A0u), sm(.34, .52, u)); c = mix(c, hex(0xFCF8A2u), sm(.52, .74, u));
  return mix(c, hex(0xF29C9Au), sm(.74, .98, u));
}
// Tracks around the middle throw light back as rays: k is the angle off the ray's axis.
fn ray(a: f32, at: f32, wide: f32) -> f32 { return exp(-sq(sin((a - at) * .5) * 2. / wide)); }
fn fan(a: f32, r: f32, at: f32, half: f32) -> vec4f {
  let d = a - at; let k = (d - TAU * round(d / TAU)) / half + .42 * (r - .68);
  return vec4f(spectrum(.5 + .5 * k), sm(1.12, .60, abs(k)));
}
fn silver(q: vec2f, tracks: f32) -> vec3f {
  let r = length(q);
  let a = atan2(q.y, q.x) + turned();
  let s = 2.3 * m.look.x + 1.7 * m.look.y + m.warm * .34 * sin(m.time * .9);
  // Grey silver with rays of white.
  var v = .625 + .36 * ray(a, 2.20 + .5 * s, .36) + .30 * ray(a, -.98 + .5 * s, .33) + .17 * ray(a, .98 + .7 * s, .16) + .15 * ray(a, 4.05 + .7 * s, .17);
  v -= .13 * ray(a, 1.45 + .5 * s, .22) + .13 * ray(a, 4.62 + .5 * s, .22);
  v += (noise(vec2f(r * 150., a * .7)) - .5) * .035 * tracks * (1. - m.small);
  var c = mix(hex(0x4C5058u), hex(0xA9ADB4u), sat(v / .62)); c = mix(c, hex(0xFDFDFEu), sm(.58, .98, v));
  // Two wide fans of colour across from each other, and a narrow pair.
  let f = array(fan(a, r, .30 + s, .66), fan(a, r, 3.42 + s, .66), fan(a, r, 1.72 - s, .20), fan(a, r, 4.95 - s, .20));
  for (var i = 0; i < 4; i++) { c = mix(c, f[i].rgb, f[i].w * select(.50, .88, i < 2) * tracks); }
  // At speed the rays run together, and the colours lie in rings.
  let w = min(speed(), 1.) * .52;
  return mix(c, mix(vec3f(.80, .81, .84), spectrum(1.7 * (r - .4)), .55 * tracks), w);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1));
  let e = px / abs(d.z);
  // The ray meets the front of the disc in f, the back of it in b.
  let f = o.xy + d.xy * ((T - o.z) / d.z); let b = f - d.xy * (2. * T / d.z);
  let r = length(f); let rb = length(b);
  let body = sat(.5 - (seg(vec2f(0), f, b) - 1.) / e) * sat(.5 + (max(r, rb) - HOLE) / e);
  if (body <= 0.) { return vec4f(0); }
  let up = f / max(r, 1e-3); let lit = dot(up, vec2f(-.42, .90));
  let tracks = sm(DATA - .004, DATA + .004, r);
  var c = silver(f, max(tracks, .16)); var alpha = 1.;
  // The mirror inside the tracks is one step darker.
  c = mix(c * vec3f(.74, .75, .78), c, tracks);
  c = mix(c, vec3f(.40, .41, .45), bump(r - DATA, .006) * .5);
  // The number pressed into the mirror: a short row of fine bars.
  let w = atan2(f.x, f.y) + turned(); let n = (w - TAU * floor(w / TAU)) * 26.;
  let bar = step(.26, hash(vec2f(floor(n), 5.))) * sat(.5 - (abs(fract(n) - .5) - .32) * .35 / 26. / e) * sat(.5 - (abs(r - .350) - .013) / e) * step(n, 26.) * step(5., n);
  c = mix(c, vec3f(.36, .37, .42), bar * .42 * (1. - m.small));
  // Clear plastic at the hub, with its raised ring: the ground shows through.
  let hub = sat(.5 - (r - CLEAR) / e);
  let edges = max(bump(r - HOLE, .013), .8 * bump(r - CLEAR, .008));
  let ring = lit * (bump(r - .254, .009) - bump(r - .234, .009));
  var g = mix(hex(0xA9AFB9u), hex(0xE6E9EDu), .5 + .5 * lit) + .22 * ring;
  g = mix(g, mix(hex(0x747A85u), hex(0x9BA1ABu), .5 + .5 * lit), edges);
  c = mix(c, g, hub); alpha = mix(alpha, mix(.60 + .30 * abs(ring), .95, max(edges, m.small)), hub);
  // The same plastic goes past the silver: a thin bright edge.
  let rim = sat(.5 + (r - END) / e);
  var k = mix(hex(0xB4B9C1u), hex(0xFBFBFCu), max(sm(-.2, .9, lit), .8 * sm(-.55, -1., lit)));
  k = mix(k, hex(0x7D828Bu), bump(r - END, .006) * .6);
  k = mix(k, hex(0x868C96u), sm(.984, 1., r) * .8);
  c = mix(c, k, rim);
  return vec4f(clamp(c, vec3f(0), vec3f(1)), 1.) * alpha * body;
}
