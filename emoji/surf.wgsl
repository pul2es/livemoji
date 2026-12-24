//! name: Wave of water
//! char: 🌊
//! kind: free
//! zoom: 1.07
//! turn: 0.30
//! idle: 1.4
//! poke: flip=2.1

// The wave is told in turns around the middle of its curl: for each angle where the water
// begins and where it ends. So all lines of its flow follow the curl by themselves.
fn pose() -> mat3x3f { return rz(0.); }   // it turns by layers, see `render`
const EYE = vec2f(.20, .07);
const STEP_ = .3490659;      // 20 degrees; the first entry stands at -20
const RIM = array<vec2f, 20>(
  vec2f(.545, .36), vec2f(.490, .440), vec2f(.430, .570), vec2f(.385, .690), vec2f(.362, .775), vec2f(.362, .830), vec2f(.380, .865), vec2f(.405, .885),
  vec2f(.430, .890), vec2f(.455, .895), vec2f(.478, .935), vec2f(.500, 1.080), vec2f(.530, 1.420), vec2f(.570, 1.80), vec2f(.620, 1.80), vec2f(.695, 1.80),
  vec2f(.810, 1.80), vec2f(1.080, 1.80), vec2f(1.500, 1.80), vec2f(1.500, 1.80));
fn rim(a: f32) -> vec2f {
  let s = clamp(a / STEP_ + 1., 0., 18.99); let i = i32(floor(s)); let f = s - floor(s);
  let e0 = RIM[max(i - 1, 0)]; let e1 = RIM[i]; let e2 = RIM[min(i + 1, 19)]; let e3 = RIM[min(i + 2, 19)];
  return e1 + .5 * f * (e2 - e0 + f * (2. * e0 - 5. * e1 + 4. * e2 - e3 + f * (3. * (e1 - e2) + e3 - e0)));
}
// The angle from the tip of the lip over the crest down to the foot.
fn angle(p: vec2f) -> f32 { let a = atan2(p.y, p.x); return select(a, a + TAU, a < -.30); }

// ---- The click: it rears up, breaks, and builds again.
fn high() -> f32 {
  let f = m.flip; if (f >= 1.) { return 1.; }
  return 1. + .035 * sm(.0, .16, f) * sm(.30, .18, f) - .66 * sm(.20, .38, f) * sm(.94, .50, f);
}

// Foam: a cap of billows along a crest, and round fingers that hang from it over the water.
// x runs along the crest, y from it into the water; `cap` is how thick, `drip` how long.
fn froth(x: f32, y: f32, cap: f32, drip: f32, big: f32, slant: f32) -> f32 {
  let thin = sat(cap / .045); var d = abs(y - cap * .4) - cap * .6; let b = .098 * big;
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) {
    let w = .180 * big; let u = x + slant * y * (1. + 1.6 * y / big); let id = floor(u / w) + f32(i) - 1.; let h = hash(vec2f(id, 3.7)); let g = hash(vec2f(id, 9.1));
    let j = floor(x / b) + f32(i) - 1.; let t = hash(vec2f(j, 5.3));
    d = smin(d, length(vec2f(x - (j + .5) * b, y - cap * (.15 + .75 * t))) - big * thin * (.050 + .030 * hash(vec2f(j, 1.9))), .024 * big);
    let long = drip * (.22 + .52 * h + .10 * m.warm * sin(m.time * 2.3 + id * 2.4));
    let c = vec2f(u - (id + .5 + .30 * (g - .5)) * w, y); let k = clamp(c.y / max(cap + long, .001), 0., 1.);
    // A thin neck and a round end.
    d = smin(d, length(c - vec2f(0, k * (cap + long))) - big * thin * mix(.046, .029 + .010 * g, sqrt(k)), .045 * big);
  }
  return d;
}
const TIP = vec2f(.440, .165);
// The lip breaks into billows.
const PUFF = array<vec3f, 8>(vec3f(.060, .085, .080), vec3f(-.020, -.010, .066), vec3f(.085, -.025, .070), vec3f(.150, .035, .046), vec3f(.030, -.105, .056), vec3f(-.070, -.075, .040), vec3f(.115, -.115, .036), vec3f(-.015, -.175, .030));
fn foam(p: vec2f) -> f32 {
  let r = length(p); let a = angle(p); let e = rim(a); let far = a * .74;
  let fade = sm(3.9, 2.0, a);
  var d = froth(far, e.y - r, (.038 + .080 * sm(2.2, .5, a)) * sm(3.12, 2.55, a), .25 * fade * sm(.45, 1.1, a), 1., .60 - .85 * sm(1.4, 3.0, a));
  d = smax(max(d, (.24 - a) * r), (a - 3.02) * r, .06);
  let q = p - TIP;
  for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
    let c = PUFF[i]; let o = c.xy + .012 * m.warm * vec2f(sin(m.time * 2.7 + f32(i) * 1.9), cos(m.time * 2.1 + f32(i)));
    d = smin(d, length(q - o) - c.z, .022);
  }
  return d;
}
// The swell before it.
fn swell(x: f32) -> f32 { return -.665 + .235 * bump(x + .50, .34) + .150 * bump(x - .70, .40) - .05 * sm(-.75, -1.05, x); }
fn near_foam(q: vec2f) -> f32 {
  let y = swell(q.x) - q.y; let t = sm(.55, -.45, q.x);
  return smax(max(q.x - .42, -.94 - q.x) + .02, froth(q.x * 1.1 + .35, y * .93, (.018 + .030 * t) * sm(.46, .10, q.x) * sm(-.98, -.70, q.x), .17 * t * sm(-.95, -.62, q.x), .62, .55), .10);
}
fn sea(v: f32) -> vec3f {
  var c = mix(hex(0x062A6Eu), hex(0x0B4FB0u), sm(.0, .30, v)); c = mix(c, hex(0x1580D8u), sm(.22, .52, v));
  c = mix(c, hex(0x25B9E6u), sm(.44, .74, v)); c = mix(c, hex(0x63E6E6u), sm(.68, .92, v)); return mix(c, hex(0xB6FAEEu), sm(.90, 1.10, v));
}
fn white(v: f32) -> vec3f {
  var c = mix(hex(0x5D93C9u), hex(0x9CC6E8u), sm(.0, .30, v)); c = mix(c, hex(0xD3EAF7u), sm(.24, .54, v)); return mix(c, hex(0xFCFEFFu), sm(.48, .82, v));
}
const DROP = array<vec3f, 13>(
  vec3f(.870, .420, .046), vec3f(.800, .610, .030), vec3f(.945, .235, .026), vec3f(.690, -.215, .034), vec3f(.590, -.390, .020),
  vec3f(-.30, 1.55, .040), vec3f(.05, 1.90, .052), vec3f(.12, 1.80, .036), vec3f(.20, 1.55, .044), vec3f(-.62, 1.30, .034), vec3f(.18, 1.30, .030), vec3f(-.12, 1.15, .030), vec3f(-.45, .95, .042));
fn over(under: vec4f, c: vec3f, a: f32) -> vec4f { return vec4f(mix(under.rgb, c, a), mix(under.a, 1., a)); }

// Folds of glass: each has one crisp light edge and falls off softly.
fn glass(v0: f32, s: f32, along: f32) -> vec3f {
  let u = fract(s); let id = floor(s); let v = v0 + .20 * (u - .45) * (.6 + .4 * sin(along + id * 2.1));
  let line = sm(.80, .94, u) * sm(1.0, .96, u) * sm(-.2, .7, sin(along + id * 1.9));
  return mix(sea(v), sea(v + .42), line * .8 * (1. - m.small));
}
fn froths(under: vec4f, d: f32, beside: vec2f, px: f32, big: f32) -> vec4f {
  var out = vec4f(mix(under.rgb, hex(0x073A86u), .60 * exp(-max(d, 0.) / (.045 * big)) * under.a), under.a);
  let t = sat(1. + d / (.060 * big)); let g = (beside - d) / .012 * t; let n = normalize(vec3f(g, sqrt(max(1.06 - t * t, .02))));
  var c = white(.54 - .20 * m.small + .44 * dot(n, normalize(vec3f(-.40, .80, .45))));
  c = mix(c, hex(0x7FB2DEu), .80 * pow(t, 4.) * sm(1.3, -.3, n.y));
  return over(out, c, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let h = high(); let lean = .35 * (1. - h);
  // Only what stands above the swell sinks when it breaks.
  var q = vec2f(at.x, at.y + max(at.y + .52, 0.) * (1. / h - 1.));
  q.x -= (.24 * m.look.x + lean * .5) * (q.y + .6);
  let p = q - EYE; let r = length(p); let a = angle(p); let e = rim(a);
  let foot = ellipse(vec2f(q.x, q.y + .62), vec2f(1.02, select(.235, .34, q.y < -.62)));
  let w = (r - e.x) / max(e.y - e.x, .02);
  var out = vec4f(0);
  // The body.
  let d = smax(max(e.x - r, r - e.y) * .9, select(ellipse(vec2f(q.x, q.y + .62), vec2f(1.02, 1.9)), foot, q.y < -.62), .08); let up = sm(-.75, .75, q.y); let k = .012;
  if (d < px) {
    let flow = w + .018 * sin(a * 5. - m.phase * 2.) + .02 * sin(a * 2.3 + 1.);
    var v = .14 + .34 * up + .38 * sm(.70, .0, w) * sm(-.5, .5, q.y) + .10 * sm(.4, .0, w);
    out = over(out, glass(v, flow * 6.5, a * 1.8), sat(.5 - d / px));
  }
  // Both foams, each looked at three times for its slope.
  let n = q + vec2f(-.14 * m.look.x, 0.); var far_f = vec3f(0); var near_f = vec3f(0);
  for (var i = 0; i < 3 + min(i32(m.res), 0); i++) { let o = vec2f(f32(i == 0), f32(i == 1)); far_f += foam(p + o * k) * vec3f(o, 1. - o.x - o.y); near_f += near_foam(n + o * k) * vec3f(o, 1. - o.x - o.y); }
  out = froths(out, far_f.z, far_f.xy, px, 1.);
  // The swell in front.
  let y = swell(n.x) - n.y; let dn = smax(-y * .9, foot, .08);
  out = vec4f(mix(out.rgb, hex(0x052560u), .55 * exp(-max(dn, 0.) / .05) * out.a), out.a);
  if (dn < px) {
    let v = .30 + .26 * sm(.22, .0, y) - .30 * sm(-.65, -.95, n.y) + .10 * n.x;
    out = over(out, glass(v, (y + .03 * sin(n.x * 5. + m.phase * 2.) + .10 * n.x) * 15., n.x * 4. + 2.), sat(.5 - dn / px));
  }
  out = froths(out, near_f.z, near_f.xy, px, .6);
  // Drops of spray, and those that fly up when it breaks.
  let f = m.flip; let fly = f > .30 && f < .86;
  for (var i = 0; i < select(5, 13, fly) + min(i32(m.res), 0); i++) {
    let x = f32(i); var o = DROP[i].xy; var s = DROP[i].z;
    if (i < 5) { o += .014 * m.warm * vec2f(sin(m.time * 1.7 + x * 2.), cos(m.time * 2.1 + x)); s *= select(sm(.80, .98, f) + sm(.30, .20, f), 1., f >= 1.); }
    else { let t = (f - .30) / .56; o = vec2f(.72, -.52) + o * t * 1.15 - vec2f(0., 1.75 * t * t); s *= 1.2 * sm(.0, .12, t) * sm(1., .75, t); }
    if (i > 1) { s *= 1. - m.small; }
    let e = (at - o) / max(s, .001); let l = length(e);
    var c = mix(hex(0x1484D6u), hex(0x59D7F6u), sm(.75, -.75, e.y - .3 * e.x)); 
    c = mix(c, hex(0xE6FCFFu), sm(.50, .10, length(e - vec2f(-.30, .38))) * .9);
    c = mix(c, hex(0x0C6CC4u), sm(.70, 1., l) * .8);
    out = over(out, c, sat(.5 - (l - 1.) * s / px) * step(.004, s));
  }
  return vec4f(clamp(out.rgb, vec3f(0), vec3f(1)) * out.a, out.a);
}
