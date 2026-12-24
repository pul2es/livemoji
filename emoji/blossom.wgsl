//! name: Cherry Blossom
//! char: 🌸
//! kind: free
//! zoom: 1.08
//! turn: 0.50
//! poke: squash=-.8 hop=1.2 act=6 flip=1.9

const KEY = vec3f(-.40, .76, .51);
const STEP = .82;
const FIFTH = 1.2566371;
// 0 open, 1 a bud. Each petal comes a little after the last.
fn shut(id: vec3f) -> vec3f {
  let f = vec3f(m.flip) - .022 * id * (1. - m.flip); let t = saturate(min(f / .36, (.94 - f) / .48));
  return t * t * (3. - 2. * t);
}
fn pose() -> mat3x3f { let c = shut(vec3f(2.)).x; return rx(.16 - 1.05 * c) * ry(-.16 * (1. - c)) * rz(-.06 + .9 * c + .04 * m.act); }

// The three petals nearest to a point: distance, place along and across, distance to the outline.
struct Petals { d: vec3f, x: vec3f, y: vec3f, rim: vec3f, id: vec3f }
fn petals(p: vec3f, a: f32, r: f32) -> Petals {
  let k = round(a / FIFTH); let e = a - k * FIFTH; let side = select(-1., 1., e > 0.);
  let id = vec3f(k, k + side, k - side); let n = id - 5. * floor(id / 5.);
  let g = vec3f(e, e - side * FIFTH, e + side * FIFTH);
  let y = r * sin(g); let x0 = r * cos(g) - .05;
  let sh = shut(n);
  let lift = .15 + 1.02 * sh + m.warm * .075 * sin(m.time * 2.6 - n * .5) - .10 * m.act;
  let c = cos(lift); let s = sin(lift);
  let x = c * x0 + s * p.z; let z0 = c * p.z - s * x0;
  // Cupped along and across, and turned a little so that each lies over the next.
  let yy = clamp(y, vec3f(-.6), vec3f(.6)); let xx = clamp(x, vec3f(-.1), vec3f(1.1)); let v = abs(y) * (1. + .75 * sh);
  let dent = saturate(1. - v * v * 90.);
  let bend = (.05 + .42 * sh) * xx * xx + (.30 + .60 * sh) * yy * yy + ((.20 + .20 * sh) * yy + .020 * dent * dent + .024 * sin(yy * 12. + n * 2.1) * xx) * -xx;
  let z = z0 - bend;
  let gx = (.10 + .84 * sh) * xx; let gy = (.60 + 1.2 * sh) * yy - (.20 + .20 * sh) * xx;
  // The outline: two drops side by side, that part at the tip.
  let q = x - .03; let t = q * .9771 + v * .2126; let w = abs(v * .9771 - q * .2126);
  let kk = t * .9455 + w * .3257; let j = saturate(t / .70);
  var o = select(select(w * .9455 - t * .3257 - .040, length3(t - .70, w) - .268, kk > vec3f(.6618)), length3(t, w) - .040, kk < vec3f(0));
  o -= .25 * j * (1. - j) * (1. - j);
  let cut = (x - .895 - 1.15 * sqrt(v * v + .0001)) * .656; let near = max(vec3f(.05) - abs(o - cut), vec3f(0)); o = max(o, cut) + near * near * 5.;
  let h = abs(z) / sqrt(1. + gx * gx + gy * gy) - .008 - .010 * smoothstep(vec3f(0), vec3f(.12), -o);
  let d = length3(max(o, vec3f(0)), max(h, vec3f(0))) + min(max(o, h), vec3f(0)) - .006;
  return Petals(d * .88, x, y, o, n);
}
fn length3(x: vec3f, y: vec3f) -> vec3f { return sqrt(x * x + y * y); }
fn length2(x: vec2f, y: vec2f) -> vec2f { return sqrt(x * x + y * y); }
// Stamens, the two nearest of fifteen: x the thread, y the tip.
const PART = .41887902;
fn stamens(p: vec3f, a: f32, r: f32) -> vec2f {
  let b = a + .13; let k = round(b / PART); let e = b - k * PART; let side = select(-1., 1., e > 0.);
  let id = vec2f(k, k + side); let n = fract(id * vec2f(.4)) ;
  let u = abs(fract(id / 3. + .1) - .5) * 2.;
  let g = vec2f(e, e - side * PART) + .16 * (n - .4) * u; let x = r * cos(g); let y = r * sin(g);
  let c = shut(vec3f(2.)).x;
  let l = (.27 + .11 * n + .09 * u) * (1. - .82 * c); let top = .19 + .06 * u + .14 * c;
  let i = saturate(x / l); let z = p.z - .03 - .26 * i * (1. - i);
  let t = saturate((x * l + z * top) / (l * l + top * top));
  let thread = length2(length2(x - l * t, z - top * t), y) - .0095;
  let knob = length2(length2((x - l) * 1.12, y * .86), z - top) - .031 * (1. - .5 * c);
  return vec2f(min(thread.x, thread.y), min(knob.x, knob.y)) + .5 * m.small;
}
// Where the petals grow together.
fn heart_of(p: vec3f) -> f32 { let w = .105 - .060 * shut(vec3f(2.)).x; return ellipsoid(p + vec3f(0., 0., .012), vec3f(w, w, .034)); }
fn pistil(p: vec3f) -> f32 { return length((p - vec3f(0, 0, .05)) * vec3f(1, 1, .8)) - .050 - .15 * m.small; }
struct Parts { l: Petals, s: vec2f, e: f32 }
fn parts(p: vec3f) -> Parts { let a = atan2(p.x, p.y); let r = length(p.xy); var l = petals(p, a, r); l.d.x = min(l.d.x, heart_of(p)); return Parts(l, stamens(p, a, r), pistil(p)); }
fn near(t: Parts) -> f32 { return min(min(t.l.d.x, min(t.l.d.y, t.l.d.z)), min(min(t.s.x, t.s.y), t.e)); }

struct Hit { p: vec3f, key: f32, ao: f32, over: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let l = h.t.l; let s = h.t.s; let e = h.t.e; let r = length(p.xy);
  let w = sm(-.5, 1., h.key); let lo = near(h.t);
  if (lo == s.y || lo == e) {
    var c = mix(lin(0x9A4208u), lin(0xEE9A12u), sm(.0, .45, w)); c = mix(c, lin(0xFFCB2Eu), sm(.35, .75, w)); c = mix(c, lin(0xFFEE88u), sm(.8, 1., w) * .8);
    if (lo == e) { c = mix(mix(lin(0x7A9A20u), lin(0xE4F08Cu), w), c, m.small); }
    return c * mix(vec3f(.5, .3, .25), vec3f(1), h.ao);
  }
  if (lo == s.x) { return mix(lin(0xD04880u), mix(lin(0xE884ACu), lin(0xFFF0F4u), w), sm(.03, .16, r)); }
  let one = min(l.d.y, l.d.z) < l.d.x; let i = select(0, select(1, 2, l.d.z < l.d.y), one);
  let x = l.x[i]; let y = l.y[i]; let o = l.rim[i]; let n = l.id[i];
  let t = sat(x / .95);
  var c = mix(lin(0xC01058u), lin(0xF0489Au), sm(.02, .20, t));
  c = mix(c, lin(0xFC82BCu), sm(.12, .42, t)); c = mix(c, lin(0xFFC2E2u), sm(.32, .85, t));
  // Veins fan out from the base.
  let v = y / (.10 + .62 * x); let fan = v * 8.5 + .5 * noise(vec2f(x * 5., v * 3. + n * 7.));
  let vein = sm(.34, .5, abs(fract(fan) - .5)) * sm(.10, .28, t) * sm(-.02, -.16, o) * (1. - m.small);
  c = mix(c, c * vec3f(.95, .66, .80), vein * .42);
  // A fold along the middle, silk that shines on the slopes towards the lamp, a deeper rim.
  c *= 1. - vec3f(.02, .16, .08) * bump(y, .020) * sm(.95, .3, t);
  c = mix(c * vec3f(.92, .46, .66), c, sm(-.35, .50, h.key));
  c = mix(c, lin(0xFFECF6u), sm(.42, .92, h.key) * .70 * sm(.15, .5, t));
  c = mix(c, lin(0xEE62A6u), exp(-max(-o, 0.) / .020) * .42);
  // The stamens throw a soft shade.
  c *= mix(vec3f(.80, .42, .58), vec3f(1), h.over);
  return c * mix(vec3f(.66, .22, .40), vec3f(1), h.ao);
}

// Like kind `march`, with the slope and the shades in one loop, for it is long to compile.
fn render(on: vec2f, px: f32) -> vec4f {
  // The bud sinks to the middle of the picture.
  let sink = vec2f(0., .34 * shut(vec3f(2.)).x); let at = on + sink; let mid = spot.at + sink;
  let s = m.squash; let wide = spot.r * max(sqrt(s), 1. / s); let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(at.x * sqrt(s), (at.y + 1.) / s - 1., 2.));
  let o0 = to_local(vec3f(mid.x * sqrt(s), (mid.y + 1.) / s - 1., 2.));
  // Steep petals are gone along in shorter steps, or their edges tear.
  let pace = STEP * (1. - .55 * sqrt(max(shut(vec3f(0.)).x, shut(vec3f(4.)).x)));
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); var hit = false;
  for (var i = 0; i < 240; i++) {
    if (t > 4.) { break; }
    let h = near(parts(select(o, o0, beam) + d * t)) * pace - select(0., wide, beam);
    if (beam && h < .002) { beam = false; spot.start = t; continue; }
    if (h < .0005) { hit = true; break; }
    t += h;
  }
  if (beam) { spot.start = 9.; }
  if (!hit) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var nl = vec3f(0); var dim = 0.; var k = 1.; var own = Parts(); var over = 1.;
  let up = to_local(vec3f(-.03, .07, .08));
  // Four for the slope, five for the shade, one towards the lamp, the last for the point itself.
  // A count the compiler does not know keeps it from unrolling.
  for (var i = 0; i < 11 + min(i32(m.res) - 1, 0); i++) {
    let j = f32(i - 3); let far = .0096 * j * j + .01;
    let e = (vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.) * .0007;
    own = parts(p + select(select(select(nl * far, e, i < 4), up, i == 9), vec3f(0), i == 10)); let v = near(own);
    if (i < 4) { g += e * v; if (i == 3) { nl = normalize(g); } }
    else if (i < 9) { dim += max(far - v, 0.) * k; k *= .65; }
    else if (i == 9) { over = sm(.0, .035, min(own.s.x + .012, own.s.y)); }
  }
  let n = to_world(nl);
  let h = Hit(p, dot(n, normalize(KEY)), sat(1. - 3.2 * dim), over, own);
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
