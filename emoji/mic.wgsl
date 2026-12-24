//! name: Microphone
//! char: 🎤
//! kind: free
//! zoom: 1.055
//! turn: 0.30
//! poke: squash=-1.2 flip=1.7

fn pose() -> mat3x3f { return rz(-.785 + .03 * m.warm * sin(m.time * 2.6)) * rx(.30) * ry(-.16); }
const HEAD = .70;       // the middle of the ball on the axis
const DIR = vec2f(.7071);
// Turned on a lathe: the way from the axis, and the height.
fn dome(q: vec2f) -> f32 { return max(length(q - vec2f(0, HEAD)) - .470, HEAD - .1 - q.y); }
fn cup(q: vec2f) -> f32 {
  let k = (HEAD - q.y) / .40;
  return max((q.x - .462 + .115 * k * k) * .90, max(q.y - HEAD, .26 - q.y));
}
fn band(q: vec2f) -> f32 { return box2(q - vec2f(0, HEAD - .045), vec2f(.490, .066), .030); }
fn collar(q: vec2f) -> f32 { return box2(q - vec2f(0, .262), vec2f(.366, .050), .034); }
fn wide(y: f32) -> f32 { return .205 + .03 * m.small + .125 * sat((y + 1.22) / 1.44) + .020 * sq(sat((y + .1) / .32)); }
fn stem(p: vec3f, q: vec2f) -> f32 {
  let d = vec2f(q.x - wide(q.y) + .010 * bump(q.y + 1.075, .014) * (1. - m.small), abs(q.y + .50) - .72) + .035;
  return length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - .035;
}
// A slot in the front, and the slide in the upper half of it.
fn slot(p: vec3f) -> f32 { return box3(p - vec3f(0, -.10, .330), vec3f(.092, .178, .085), .022); }
fn slide(p: vec3f) -> f32 {
  let q = p - vec3f(0, -.020, .245);
  return box3(q, vec3f(.080, .086, .078 + .10 * q.y), .014);
}
fn map(p: vec3f) -> f32 {
  let q = vec2f(length(p.xz), p.y);
  let body = min(smax(stem(p, q), -slot(p), .012), slide(p));
  return min(min(dome(q), cup(q)), min(min(band(q), collar(q)), body));
}
fn slope(p: vec3f) -> vec3f {
  var n = vec3f(0); let c = 4 + min(i32(m.res), 0);
  for (var i = 0; i < c; i++) { let e = vec3f(f32((i + 3) >> 1u & 1), f32(i >> 1u & 1), f32(i & 1)) * 2. - 1.; n += e * map(p + e * .0008); }
  return normalize(n);
}
// Woven wire: x and y of the lean of the wire on top, z its height, w how much wire there is.
fn weave(at: vec2f) -> vec4f {
  let W = .255; let i = round(at); let f = at - i;
  let s = 1. - 2. * abs(fract((i.x + i.y) * .5) * 2.);
  let up = s * cos(f.y * 3.1415927); let lean = s * sin(f.y * 3.1415927);
  let up2 = s * cos(f.x * 3.1415927); let lean2 = -s * sin(f.x * 3.1415927);
  // One runs along y at every whole x, the other along x; where one is up, the other is down.
  let a = select(-1., sqrt(max(W * W - f.x * f.x, 0.)) + .13 * up, abs(f.x) < W);
  let b = select(-1., sqrt(max(W * W - f.y * f.y, 0.)) - .13 * up2, abs(f.y) < W);
  if (a > b) { return vec4f(f.x / W, .45 * lean, a, 1); }
  return vec4f(.45 * lean2, f.y / W, b, step(-.5, b));
}
fn shade(p: vec3f, nl: vec3f, px: f32) -> vec3f {
  let q = vec2f(length(p.xz), p.y); let n = to_world(nl);
  let K = normalize(vec3f(-.40, .76, .51)); let key = dot(n, K);
  let across = dot(n.xy, vec2f(-.7071, .7071)); let edge = 1. - sat(n.z);
  let ds = dome(q); let dc = cup(q); let db = band(q); let dl = collar(q); let dt = smax(stem(p, q), -slot(p), .012); let dw = slide(p);
  let lo = min(min(min(ds, dc), min(db, dl)), min(dt, dw));
  let glide = m.warm * sin(m.time * 2.2);
  var c = vec3f(0);
  if (lo == ds || lo == dc) {
    // The mesh lies on the ball like a cloth from its top, below it is rolled round.
    let r = max(q.x, 1e-4); let t = vec2f(p.x, p.z) / r;
    let cell = mix(.066, .19, m.small);
    var uv = t * acos(clamp((p.y - HEAD) / .47, -1., 1.)) * .47;
    var ax = to_world(normalize(vec3f(1, 0, 0) - nl * nl.x)); var ay = to_world(normalize(vec3f(0, 0, 1) - nl * nl.z));
    if (lo == dc) {
      uv = vec2f(atan2(p.x, p.z) * .44, p.y * 1.03);
      ax = to_world(vec3f(t.y, 0, -t.x)); ay = to_world(normalize(vec3f(0, 1, 0) - nl * nl.y));
    }
    uv = turn2(uv, .785) / cell; let bx = (ax - ay) * .7071; let by = (ax + ay) * .7071;
    let w = weave(uv);
    let wn = normalize(n * (1.05 - .4 * length(w.xy)) + (bx * w.x + by * w.y) * .85);
    let ball = mix(key, dot(normalize(vec3f(n.x + glide * .55, n.yz)), K), 1.);
    // Wire: the light of the whole ball, and a glint along each bend.
    var wire = mix(lin(0x3E4045u), lin(0x9C9EA3u), sm(-.5, .35, ball)); wire = mix(wire, lin(0xD4D7DBu), sm(.2, .95, ball));
    wire *= mix(.26, 1.12, sm(-.30, .95, dot(wn, K)));
    wire += vec3f(.42) * pow(sat(dot(wn, normalize(K + vec3f(glide * .6, 0, 1)))), 24.) * sm(-.2, .6, ball);
    let hole = mix(lin(0x0E0F11u), lin(0x2C2E33u), sm(-.2, .9, ball));
    let mean = mix(hole, wire, .52 + .22 * m.small);
    let fine = sm(.62, .30, 2. * m.zoom / m.res / cell) * sm(.06, .30, n.z);
    c = mix(mean, mix(hole, wire, w.w), fine * mix(1., .28, m.small));
    // The band and the collar throw a short shade.
    let gap = select(p.y - HEAD - .02, HEAD - .11 - p.y, lo == dc);
    c *= mix(.42, 1., sm(.0, .035, gap)); c *= mix(.8, 1., sm(-.2, .5, key));
  } else if (lo == db || lo == dl) {
    let u = across + glide * .12;
    c = mix(lin(0x4A4C51u), lin(0x8D9096u), sm(-.95, -.35, u)); c = mix(c, lin(0xB9BCC2u), sm(-.35, .10, u));
    c = mix(c, lin(0xF4F5F6u), bump(u - .46, .24)); c = mix(c, lin(0x7C828Cu), sm(.66, 1., u) * .8);
    c = mix(c, lin(0x6D7076u), bump(u + .02, .16) * .5);
    c *= 1. + .34 * nl.y; c = mix(c, c * .55, sm(.35, .9, -nl.y));
  } else if (lo == dw) {
    c = mix(lin(0x5E6066u), lin(0xC9CBD0u), sm(-.2, .75, key));
    let v = (p.y + .02) / .086;
    // Three grooves for the thumb.
    let g = abs(v) * 1.7; c *= 1. - (.45 * bump(fract(v * 2.2 + .5) - .5, .16) - .25 * bump(fract(v * 2.2 + .72) - .5, .14)) * step(g, 1.1) * sm(.7, .95, nl.z) * (1. - m.small);
    c *= mix(.72, 1.18, sm(-1., 1., v)); c *= mix(.5, 1., sm(.0, .9, nl.z));
  } else {
    let u = across;
    c = mix(lin(0x101114u), lin(0x26272Au), sm(-1., -.3, u)); c = mix(c, lin(0x3A3B3Fu), sm(-.35, .25, u));
    c = mix(c, lin(0x77797Eu), bump(u - .52, .20)); c = mix(c, lin(0x26272Au), sm(.72, 1., u) * .7);
    c = mix(c, lin(0x5A5C62u), bump(u + .80, .10) * .6); c = mix(c, c * 1.5 + .02, m.small);
    c *= mix(1., .72, sm(.2, -1.2, p.y));
    c *= mix(.45, 1., sm(.0, .06, .215 - p.y));
    if (slot(p) < .004) { c = lin(0x0C0C0Eu) + lin(0x4A4C50u) * sm(.3, .95, nl.z) * sm(-.10, -.28, p.y) * .5; }
    c *= mix(.5, 1., sm(.0, .012, abs(p.y + 1.075)));
  }
  return c;
}
fn ring(q: vec2f, r: f32, a: f32, px: f32) -> f32 {
  let k = atan2(q.y - q.x, q.x + q.y) / .62;
  let c = vec2f(max(abs(k) - .86, 0.) * .62 * r, length(q) - r);
  return sat(.5 + (.024 + .012 * m.small - length(c)) / px) * a * step(.0, q.x + q.y);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let f = m.flip; let on = sm(.0, .10, f) * sm(1., .78, f);
  // Three beats: it springs up on each.
  let beat = abs(sin(f * 3. * 3.14159265)) * on;
  let size = 1. - .24 * on; let lean = .10 * on * sin(f * 3. * TAU * .5);
  let foot = vec2f(-.98, -.98);
  var q = turn2(at - foot - vec2f(.02, .10) * beat, lean) / size + foot;
  q = vec2f(q.x * sqrt(m.squash), (q.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.6)); let d = to_local(vec3f(0, 0, -1));
  // The ball as it hides what is behind it: nothing far from the axis is tried.
  let ax = to_world(vec3f(0, 1, 0)).xy;
  var col = vec4f(0);
  if (seg(q, ax * -1.2, ax * HEAD) < .53) {
    var t = .6; var h = 1.; let n = 44 + min(i32(m.res), 0);
    for (var i = 0; i < n; i++) { h = map(o + d * t); if (h < .0008 || t > 3.) { break; } t += h * .95; }
    if (h < .004) { let p = o + d * t; col = vec4f(pow(clamp(shade(p, slope(p), px), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1); }
  }
  if (f < 1. && col.a < .5) {
    let mid = (turn2((ax * HEAD - foot) * size, -lean)) + foot + vec2f(.02, .10) * beat; var a = 0.;
    for (var i = 0; i < 3; i++) {
      let s = (f - .08 - f32(i) * .22) / .40;
      if (s > 0. && s < 1.) { a = max(a, ring(at - mid, mix(.36, .80, s), sm(.0, .12, s) * sm(1., .45, s), px)); }
    }
    col = vec4f(mix(hex(0x2E8BEFu), hex(0x69C2FFu), sat(at.y)), 1) * a;
  }
  return col;
}
