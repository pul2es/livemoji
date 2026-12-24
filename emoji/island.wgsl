//! name: Desert island
//! char: 🏝️
//! kind: free
//! zoom: 1.075
//! turn: 0.25
//! poke: flip=2.0

// Hill and water are cut by rays; the palm is drawn along bent lines that stand in space.
fn pose() -> mat3x3f { return rx(.27); }
const KEY = vec3f(-.42, .76, .50);
const SEA = vec3f(0, -.695, 0);
const SEA_R = vec3f(.985, .150, .985);
const HILL = vec3f(0, -.720, -.02);
const HILL_R = vec3f(.760, .420, .700);
const ROOT = vec3f(-.13, -.335, .0);
const CROWN = vec3f(.060, .550, .0);

// The gust: it bends the palm to the right, which then swings out.
fn gust() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  return sm(.0, .16, f) * sm(.36, .22, f) + sm(.24, .36, f) * sm(1., .55, f) * sin((f - .335) * 34.) * -.42 * exp(-(f - .3) * 4.);
}
fn wind(x: f32) -> f32 { return m.warm * (sin(m.time * 2.0 + x) + .45 * sin(m.time * 4.3 + x * 2.3)); }
fn flat_(p: vec3f) -> vec2f { return to_world(p).xy; }

// ---- A bent line a + b k + d k k: where on it the point is nearest (k), how far aside, and how far past its ends.
fn along(q: vec2f, a: vec2f, b: vec2f, d: vec2f) -> vec3f {
  var k = 0.; var best = 9.;
  for (var i = 0; i < 9 + min(i32(m.res), 0); i++) {
    let j = select(k, f32(i) * .25, i < 5); let e = a + j * (b + j * d) - q; let g = b + 2. * j * d;
    if (i < 5) { let l = dot(e, e); if (l < best) { best = l; k = j; } }
    else { k = clamp(k - dot(e, g) / max(dot(g, g) + 2. * dot(e, d), .35 * dot(g, g)), 0., 1.); }
  }
  let g = normalize(b + 2. * k * d); let e = q - a - k * (b + k * d);
  return vec3f(k, g.x * e.y - g.y * e.x, abs(dot(e, g)));
}

// ---- Fronds.
fn green(v: f32) -> vec3f {
  var c = mix(hex(0x0B3D12u), hex(0x1F7A18u), sm(.0, .32, v)); c = mix(c, hex(0x4DAA1Eu), sm(.26, .58, v));
  c = mix(c, hex(0x8FD42Eu), sm(.52, .84, v)); return mix(c, hex(0xD3F07Au), sm(.82, 1.08, v));
}
// From the back to the front: its direction, length, rise, fall.
// 5 is the trunk, 6 to 8 the nuts (their place under the crown and size), 13 the nut that comes down.
const FROND = array<vec4f, 14>(
  vec4f(-1.52, .52, .88, .42), vec4f(-.86, .68, .92, .78), vec4f(-2.24, .68, .90, .80), vec4f(-.32, .77, .66, .98), vec4f(-2.84, .77, .66, 1.00),
  vec4f(0.), vec4f(-.092, -.078, .062, 0.), vec4f(.092, -.080, .062, 0.), vec4f(.006, -.112, .066, 0.),
  vec4f(.26, .74, .40, 1.18), vec4f(2.90, .75, .40, 1.16), vec4f(.86, .70, .36, 1.26), vec4f(2.32, .70, .36, 1.28), vec4f(0.));
// Colour, and the distance to its outline.
fn frond(p: vec3f, x: f32, f: vec4f, b: vec2f, d: vec2f) -> vec4f {
  let k = p.x; let t0 = normalize(b + 2. * k * d);
  // The half that hangs is broader than the one on top.
  let over = sign(p.y) * t0.x; let v = abs(p.y);
  let size = length(b + d * k);
  let s = k - v / max(size, .25) * .95;
  var w = (.205 - .040 * over + .02 * m.small) * pow(sat(s * 1.05 + .10), .60) * pow(sat(1.02 - s), .72) * 1.12 * mix(.7, 1., sm(.25, .6, length(b + d)));

  let n = mix(11., 6., m.small); let at = s * n + .5 * step(0., p.y); let u = fract(at) - .5;
  let r = sat(v / max(w, .004));
  let blade = (abs(u) - .5 * (1. - r * sqrt(r)) - .012) * size / n * .62;
  var o = max(max(blade, (v - w) * .7), p.z - .010);
  // It ends in one blade of its own.
  o = max(o, (at - n + 1.) * size / n * .6); let j = sat((k - .80) * 5.);
  let last = max(v - (.085 + .05 * m.small) * min(size * 1.5, 1.) * sqrt(j) * (1. - j), p.z - .002); let own = sm(.004, -.004, last);
  o = min(o, last);
  o = min(o, length(vec2f(max(v - .013 * (1.3 - k), 0.), p.z)));
  // Light falls on the upper half; each blade is hollow, dark where the next one covers it.
  var t = .56 + .15 * over + .20 * dot(t0, vec2f(-.40, .80)) - .22 * k * k;
  t += mix((.30 * u - .16 * r + .08) * (1. - .5 * m.small) + .06 * (hash(vec2f(floor(at), x)) - .5), .02, own);
  t -= .36 * exp(-k / .11) + .14 * sm(5., .0, x);
  let c = mix(green(t), green(t + .40), sm(.012, .003, v) * sm(1., .7, k) * (1. - .6 * m.small));
  return vec4f(c, o);
}

// ---- Ground.
struct Cut { t: f32, p: vec3f, n: vec3f, m: f32 }
fn cut(o: vec3f, d: vec3f, c: vec3f, r: vec3f) -> Cut {
  let e = (o - c) / r; let f = d / r; let a = dot(f, f); let b = dot(e, f); let near = sqrt(max(dot(e, e) - b * b / a, 0.));
  let t = (-b - sqrt(max(b * b - a * (dot(e, e) - 1.), 0.))) / a; let p = o + d * t - c;
  return Cut(t, p, normalize(p / (r * r)), near);
}
fn coast(p: vec3f) -> f32 { let a = atan2(p.x, p.z); return 1. + .045 * sin(a * 3. + .8) + .030 * sin(a * 5. + 2.4) + m.warm * .022 * sin(a * 4. + m.time * 1.7) + .02 * m.warm * sin(m.time * 1.3); }
fn sand(v: f32) -> vec3f {
  var c = mix(hex(0xA65312u), hex(0xD9861Eu), sm(.0, .34, v)); c = mix(c, hex(0xF2B235u), sm(.28, .62, v));
  c = mix(c, hex(0xFBD364u), sm(.56, .86, v)); return mix(c, hex(0xFFEBA2u), sm(.84, 1.08, v));
}
fn over(under: vec4f, c: vec3f, a: f32) -> vec4f { return vec4f(mix(under.rgb, c, a), mix(under.a, 1., a)); }

fn render(where_: vec2f, px: f32) -> vec4f {
  let at = vec2f(where_.x, where_.y - .235 * max(m.look.y, 0.));
  let o = to_local(vec3f(at, 2.)); let d = to_local(vec3f(0, 0, -1)); let g = gust(); var out = vec4f(0);
  let top = flat_(CROWN + vec3f(.13 * g + .012 * wind(0.), -.07 * abs(g), 0.)); let root = flat_(ROOT);
  // Water, a low lens; the hill stands in it.
  var sea = Cut(0., vec3f(0), vec3f(0), 0.); var hill = sea; var k = 1.;
  for (var i = 0; i < 4 + min(i32(m.res), 0); i++) {
    hill = cut(o, d, select(HILL, SEA, i == 0), select(HILL_R * vec3f(k, 1., k), SEA_R, i == 0)); k = mix(coast(hill.p), 1., sm(.12, .24, hill.p.y));
    if (i == 0) { sea = hill; k = 1.; }
  }
  let kw = coast(sea.p);
  let sea_a = sat(.5 - (sea.m - 1.) * mix(.30, .98, abs(at.x)) / px);
  let dry = step(hill.m, 1.) * step(SEA.y + .06, hill.p.y + HILL.y) * max(step(hill.t, sea.t), step(1., sea.m));
  if (sea_a + dry > 0.) {
    let level = (SEA.y + .120 - HILL.y) / HILL_R.y; let turn = atan2(sea.p.x, sea.p.z);
    let e = (length(sea.p.xz / HILL_R.xz) / kw - sqrt(1. - level * level)) * .70;
    // Sand shows through where it is shallow.
    var c = mix(hex(0xF0F7CBu), hex(0xA6F5E4u), sm(.0, .12, e)); c = mix(c, hex(0x4FE0E6u), sm(.07, .22, e)); c = mix(c, hex(0x21C0DFu), sm(.18, .40, e));
    let foot = sm(-.45, -.90, at.y);
    c = mix(c, hex(0x0E8FC6u), sm(.80, 1.0, sea.m) * mix(.30, .85, foot));
    c = mix(c, hex(0x0A5F9Cu), sm(.93, 1.0, sea.m) * foot * .85);
    // Ripples: a few pale lines that follow the coast.
    let run = e + .010 * sin(turn * 7. + 1.) - .010 * m.warm * sin(m.time * 1.7);
    c = mix(c, hex(0xF2FFFBu), bump(run - .100, .0085) * .75 * (1. - m.small) * sm(-.7, .4, sin(turn * 4. + .5)));
    c = mix(c, hex(0xD8FBF6u), bump(run - .185, .007) * .55 * (1. - m.small) * sm(-.2, .7, sin(turn * 5. + 2.5)));
    c = mix(c, mix(hex(0xFFFFFFu), hex(0xCDEDF0u), sm(.018, .048, e)), sm(.050, .040, e + .010 * sin(turn * 11.)));
    if (dry > 0.) {
      let n = to_world(hill.n); let up = hill.p.y / HILL_R.y - level; let key = dot(n, normalize(KEY));
      let grain = noise(at * 95.) - .5;
      c = sand(.24 + .60 * key + .03 * grain * (1. - m.small));
      // Wet at the edge of the water.
      c = mix(c, hex(0xC98432u), .60 * sm(.12, .02, up));
      c = mix(c, hex(0xB86A1Eu), .5 * sm(.86, 1., hill.m) * sm(.3, .0, up));
      // The palm throws its shade down on the hill, to the side away from the light.
      let f = hill.p + HILL - ROOT; let fall = ellipse(f.xz - vec2f(.16 + .25 * g, .02), vec2f(.40, .24));
      c = mix(c, hex(0xA35A18u), .52 * sm(.10, -.18, fall));
      c = mix(c, hex(0x5E2E0Eu), .75 * exp(-max(length(f.xz * vec2f(1., 1.3)) - .080, 0.) / .045));
    }
    out = vec4f(c, max(sea_a, dry));
  }
  // The nut that comes down: it falls, hops on the sand, rolls into the water and sinks.
  let f = m.flip; let loose = f > .24 && f < .80; let t = (f - .24) / .12; let s = max(t - 1., 0.) * .316;
  let start = flat_(CROWN) - vec2f(0, .112); let away = select(1., sm(.86, .98, f), f > .24 && f < 1.);
  let nut = select(vec2f(start.x + .07 * sq(sat(t)), mix(start.y, -.290, sq(sat(t)))), vec2f(.13 + .745 * s, -.290 - .50 * s * s + .15 * abs(sin(min(s * 6.5, 6.2832))) * exp(-s * 4.)), t > 1.);
  if (loose && s > .90) {
    // A ring runs out on the water where it goes under.
    let w = s - .90; let ring = ellipse(at - vec2f(.80, -.700), vec2f(.05, .016) + w * vec2f(.45, .15));
    out = vec4f(mix(out.rgb, hex(0xF4FFFCu), sat(.5 - (abs(ring) - .007) / px) * sm(.25, .08, w) * out.a), out.a);
  }
  // From behind to before: five fronds, the trunk, the nuts, four fronds.
  let mid = flat_(mix(ROOT, CROWN, .5) + vec3f(-.070 + .04 * g, .0, .0));
  let a0 = root - vec2f(0, .02); let bend = 2. * (a0 + top - 2. * mid);
  for (var i = 0; i < 14 + min(i32(m.res), 0); i++) {
    let x = f32(i); let F = FROND[i]; var a = top; var b = top - a0 - bend; var dd = bend;
    if ((i > 5 && i < 9) || i == 13) {
      var o = top + F.xy; var r = F.z * select(1., max(away, .001), i == 8);
      if (i == 13) { o = nut; r = .066 * sm(1.12, .96, s); if (!loose || (s > .90 && at.y < -.715)) { break; } }
      let e = (at - o) / r; let l = length(e); let v = dot(vec3f(e, sqrt(max(1. - l * l, 0.))), normalize(KEY));
      var c = mix(hex(0x2B1208u), hex(0x6B3A1Au), sm(-.4, .5, v)); c = mix(c, hex(0xB27A45u), sm(.45, 1., v));
      if (i < 13) { c *= mix(.45, 1., sm(-.02, -.13, at.y - top.y)); }
      out = over(vec4f(out.rgb * (1. - .5 * exp(-max(l - 1., 0.) * r / .015) * out.a), out.a), c, sat(.5 - (l - 1.) * r / px));
      continue;
    }
    if (i == 5) { a = a0; } else {
      let w0 = wind(x * 1.3); let dir = vec3f(cos(F.x) + .30 * g, 0., sin(F.x)) / (1. + .30 * abs(g));
      b = flat_(vec3f(dir.x, F.z + .06 * w0, dir.z) * F.y); dd = flat_(vec3f(.12 * g + .02 * w0, -F.w + .10 * w0 + .22 * abs(g), 0.) * F.y);
    }
    let p = along(at, a, b, dd);
    if (i == 5) {
      let k = p.x; let w = mix(.082, .044, sm(.0, 1., k)) + .032 * exp(-k / .07) + .016 * m.small;
      let x = p.y / w; let n = mix(11., 6., m.small);
      // Old leaf scars: each ring is a cup that stands out over the one below.
      let ring = k * n + .32 * (1. - x * x) + .10 * x; let u = fract(ring);
      let edge = max(abs(p.y) - w * (1. + .07 * (u - .5) * (1. - m.small)), p.z - .034 * (1. - x * x));
      var v = .62 + .40 * x - .42 * x * x + .26 * (u - .5);
      v -= .42 * exp(-u / .10) * (1. - .4 * m.small) + .34 * sm(.66, 1., k) + .10 * exp(-k / .05);
      v += .10 * (noise(vec2f(x * 7., ring * 2.)) - .5) * (1. - m.small);
      var c = mix(hex(0x351A0Au), hex(0x6E431Fu), sm(.0, .38, v)); c = mix(c, hex(0xA87743u), sm(.32, .68, v)); c = mix(c, hex(0xDDB37Au), sm(.64, 1., v));
      out = over(out, c, sat(.5 - edge / px));
      continue;
    }
    let l = frond(p, x, F, b, dd);
    // What lies before throws a short shade on what is behind.
    out = vec4f(out.rgb * mix(vec3f(1), vec3f(.42, .50, .34), .75 * exp(-max(l.w, 0.) / .020) * out.a), out.a);
    out = over(out, l.rgb, sat(.5 - l.w / px));
  }
  return vec4f(clamp(out.rgb, vec3f(0), vec3f(1)) * out.a, out.a);
}
