// Shared by every emoji. Space: the picture spans -zoom..zoom, x to the right,
// y up, z towards the viewer; the view is straight, without perspective.

struct Motion {
  look: vec2f,    // turn to the right and downwards, in radians
  time: f32,      // seconds it has been moving, 0 in the still picture
  phase: f32,     // its own endless motion (header `idle`, and clicks through `spin`)
  spin: f32,      // speed left from clicks, 0 at rest
  act: f32,       // its own action, a spring: 0 at rest, overshoots below 0
  squash: f32,    // height against rest, 1 at rest
  warm: f32,      // 1 while touched, 0 at rest
  flip: f32,      // a move that runs once from 0 to 1; 1 at rest
  small: f32,     // 1 when drawn for the size of text: fewer, bolder details
  res: f32,
  zoom: f32,
  grid: f32,      // samples along each side of a pixel
  pad0: f32, pad1: f32, pad2: f32,
}
@group(0) @binding(0) var<uniform> m: Motion;

// Turns local directions into world ones. `to_local` is the way back.
var<private> R: mat3x3f;
fn to_world(v: vec3f) -> vec3f { return R * v; }
fn to_local(v: vec3f) -> vec3f { return v * R; }

// The pixel being drawn: its middle, how far its corners are, and what its first
// sample found out for the others (-1 until then).
struct Spot { at: vec2f, r: f32, start: f32 }
var<private> spot: Spot;

const TAU = 6.2831853;

fn sat(x: f32) -> f32 { return clamp(x, 0., 1.); }
// smoothstep that also runs downwards, when a > b.
fn sm(a: f32, b: f32, x: f32) -> f32 { let t = clamp((x - a) / (b - a), 0., 1.); return t * t * (3. - 2. * t); }
fn smin(a: f32, b: f32, k: f32) -> f32 { let h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
fn smax(a: f32, b: f32, k: f32) -> f32 { return -smin(-a, -b, k); }
fn sq(x: f32) -> f32 { return x * x; }
fn hash(p: vec2f) -> f32 { var q = fract(p.xyx * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
fn noise(p: vec2f) -> f32 {
  let i = floor(p); var f = fract(p); f = f * f * (3. - 2. * f);
  return mix(mix(hash(i), hash(i + vec2f(1, 0)), f.x), mix(hash(i + vec2f(0, 1)), hash(i + 1.), f.x), f.y);
}
fn hex(c: u32) -> vec3f { return vec3f(f32((c >> 16u) & 255u), f32((c >> 8u) & 255u), f32(c & 255u)) / 255.; }
// The same colour as light, for `march` emoji, which are lit in linear light.
fn lin(c: u32) -> vec3f { return pow(hex(c), vec3f(2.2)); }

fn rx(a: f32) -> mat3x3f { let c = cos(a); let s = sin(a); return mat3x3f(1., 0., 0., 0., c, s, 0., -s, c); }
fn ry(a: f32) -> mat3x3f { let c = cos(a); let s = sin(a); return mat3x3f(c, 0., -s, 0., 1., 0., s, 0., c); }
fn rz(a: f32) -> mat3x3f { let c = cos(a); let s = sin(a); return mat3x3f(c, s, 0., -s, c, 0., 0., 0., 1.); }
fn turn2(p: vec2f, a: f32) -> vec2f { let c = cos(a); let s = sin(a); return vec2f(c * p.x - s * p.y, s * p.x + c * p.y); }

// ---- Distances in the plane, negative inside.
fn seg(p: vec2f, a: vec2f, b: vec2f) -> f32 { let d = b - a; return length(p - a - d * sat(dot(p - a, d) / dot(d, d))); }
fn box2(p: vec2f, b: vec2f, r: f32) -> f32 { let q = abs(p) - b + r; return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - r; }
// An arc that opens downwards around its top, w0 thick in the middle and w1 at the ends.
fn arc(at: vec2f, c: vec2f, r: f32, half: f32, tilt: f32, w0: f32, w1: f32) -> f32 {
  let p = at - c; var a = clamp(atan2(p.x, p.y) - tilt, -half, half); let k = a / half; a += tilt;
  return length(p - r * vec2f(sin(a), cos(a))) - mix(w0, w1, k * k);
}
fn ellipse(p: vec2f, r: vec2f) -> f32 { let a = length(p / r); let b = length(p / (r * r)); return a * (a - 1.) / max(b, 1e-4); }
// The heart of the whole set, 2 wide and 2 high around the origin: `deep` is half its
// depth. A ball whose middle line rises into two round lobes, with the lower half drawn
// out to the tip. One formula for all of it, so there are no joints.
// The distance is right near the surface only.
fn heart3(p: vec3f, deep: f32) -> f32 {
  let w = min(sqrt(p.x * p.x + .002 + .10 * p.z * p.z), 1.05);
  let y = p.y - (w * (1.5295 + w * (.4071 * w - 1.4184)) - .0214);
  let h = select(1.0222 + .1855 * w - .2489 * w * w, .65, y > 0.);
  let q = vec3f(p.x, y / h, p.z / deep); let k = length(q);
  let g = vec3f(q.x - q.y / h * (1.5295 + w * (1.2213 * w - 2.8368)) * p.x / w, q.y / h, q.z / deep);
  return k * (k - 1.) / max(length(g), 1e-3);
}
fn heart2(p: vec2f) -> f32 { return heart3(vec3f(p, 0.), 1.); }

// ---- Matter. LAWS.md says how to light it.
// The skin of every yellow face.
fn skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let u = y / max(r, 1e-3); let low = sm(.35, -.75, y);
  var c = mix(hex(0xFFB800u), hex(0xFFC33Au), sm(-1., -.45, y));
  c = mix(c, hex(0xFFDA32u), sm(-.62, .05, y)); c = mix(c, hex(0xFFFC20u), sm(.0, .5, y));
  c = mix(c, hex(0xFF960Du), sm(.40, .96, r) * .57);
  c = mix(c, hex(0xEA9C0Eu), sm(.67, .92, r) * low); c = mix(c, hex(0xD07203u), sm(.84, 1., r) * low);
  let rim = mix(mix(hex(0xF28E02u), hex(0xFFB301u), sm(0., .7, u)), hex(0xFFDB0Cu), sm(.7, 1., u));
  c = mix(c, rim, sm(.86, .94, r) * sm(-.35, .15, u)) * (1. - .05 * sm(.92, 1., r));
  return mix(c, mix(hex(0xFFFFECu), hex(0xFFFFB8u), sm(.05, .90, abs(q.x))), sm(.016, -.016, r - .915) * sm(.0, .98, y));
}
// Gold and brass from dark (0) to light (1).
fn gold(v: f32) -> vec3f {
  var c = mix(lin(0x4A2C08u), lin(0x8C5A12u), sm(.0, .28, v)); c = mix(c, lin(0xCB942Bu), sm(.20, .50, v));
  c = mix(c, lin(0xF2C341u), sm(.44, .70, v)); c = mix(c, lin(0xFFE05Au), sm(.66, .88, v));
  return mix(c, lin(0xFFF6A0u), sm(.86, 1.04, v));
}
// Polished steel; u is the normal across the bar, towards the light.
fn steel(u: f32) -> vec3f {
  var c = mix(lin(0x46484Au), lin(0x6A5A5Cu), sm(-.95, -.45, u)); c = mix(c, vec3f(1), sm(-.25, .15, u));
  return mix(mix(c, lin(0xA8C8EDu), sm(.25, .60, u)), lin(0x7896B8u), sm(.70, 1., u));
}
fn bump(x: f32, w: f32) -> f32 { return exp(-sq(x / w)); }

// ---- Distances in space.
fn box3(p: vec3f, b: vec3f, r: f32) -> f32 { let q = abs(p) - b + r; return length(max(q, vec3f(0))) + min(max(q.x, max(q.y, q.z)), 0.) - r; }
// Around the y axis: radius, half height, rounding.
fn cyl(p: vec3f, r: f32, h: f32, e: f32) -> f32 { let d = vec2f(length(p.xz), abs(p.y)) - vec2f(r, h) + e; return length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - e; }
fn capsule(p: vec3f, a: vec3f, b: vec3f, r: f32) -> f32 { let d = b - a; return length(p - a - d * sat(dot(p - a, d) / dot(d, d))) - r; }
fn ellipsoid(p: vec3f, r: vec3f) -> f32 { let a = length(p / r); let b = length(p / (r * r)); return a * (a - 1.) / max(b, 1e-4); }

// A soft rectangular studio lamp seen in the reflection r: direction, half size, blur.
fn lamp(r: vec3f, c: vec3f, s: vec2f, blur: f32) -> f32 {
  let u = normalize(cross(vec3f(0, 1, 0), c)); let v = cross(c, u); let f = dot(r, c);
  if (f <= 0.) { return 0.; }
  let q = abs(vec2f(dot(r, u), dot(r, v)) / f) - s;
  return sm(blur, -blur, length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.));
}

struct Turned { @builtin(position) at: vec4f, @location(0) @interpolate(flat) x: vec3f, @location(1) @interpolate(flat) y: vec3f, @location(2) @interpolate(flat) z: vec3f }
@vertex fn vs(@builtin(vertex_index) i: u32) -> Turned {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  let r = ry(m.look.x) * rx(m.look.y) * pose();
  return Turned(vec4f(p * 2. - 1., 0, 1), r[0], r[1], r[2]);
}
@fragment fn fs(t: Turned) -> @location(0) vec4f {
  R = mat3x3f(t.x, t.y, t.z);
  let n = i32(m.grid); let px = 2. * m.zoom / (m.res * m.grid);
  let mid = (t.at.xy * 2. - m.res) / m.res * m.zoom;
  spot = Spot(vec2f(mid.x, -mid.y), 1.4143 * m.zoom / m.res, -1.);
  var sum = vec4f(0);
  for (var i = 0; i < n * n; i++) {
    let o = (vec2f(f32(i % n), f32(i / n)) + .5) / m.grid - .5;
    let q = ((t.at.xy + o) * 2. - m.res) / m.res * m.zoom;
    sum += render(vec2f(q.x, -q.y), px);
  }
  return vec4f(sum.rgb / max(sum.a, 1e-4), sum.a / f32(n * n));
}

// A ball of radius 1 that squashes around its lowest point.
fn squashed(q: vec2f) -> vec2f { return vec2f(q.x * sqrt(m.squash), (q.y + 1.) / m.squash - 1.); }
