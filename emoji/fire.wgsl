//! name: Fire
//! char: 🔥
//! kind: free
//! zoom: 1.06
//! turn: 0.45
//! idle: 5
//! poke: squash=-1.0 hop=1.2 act=16 spin=14

fn pose() -> mat3x3f { return ry(.05 * m.warm * sin(m.time * 1.1)); }

fn flare() -> f32 { return clamp(m.act, -.4, 1.); }
// How far a tongue leans at its tip.
fn lick(s: f32) -> f32 { return m.warm * .055 * sin(m.phase + s) + .05 * flare() * sin(m.phase * 1.3 + s); }

// One tongue: round at its root a, a fine point at b. Its middle line leaves the root
// straight, bows by `bow` and swings by `wave`; w is half its width at the root.
fn tongue(p: vec2f, a: vec2f, b: vec2f, w: f32, bow: f32, wave: f32) -> f32 {
  let l = length(b - a); let e = (b - a) / l; let q = p - a;
  let u = dot(q, e) / l; let v = dot(q, vec2f(e.y, -e.x)); let k = sat(u); let z = k * k;
  let sn = sin(TAU * k); let s = bow * 6.75 * z * (1. - k) + wave * 1.4 * k * sn;
  let ds = bow * 6.75 * (2. * k - 3. * z) + wave * 1.4 * (sn + TAU * k * cos(TAU * k));
  let r = w * (1. - z) * (1. - .45 * z); let dr = w * k * (1.8 * z - 2.9);
  let o = v - s; let f = 1. / sqrt(1. + sq((ds * sign(o) - dr) / l));
  return select((abs(o) - r) * f, length(vec2f((u - k) * l, o * f)) - r, u != k);
}
fn bowl(p: vec2f, c: vec2f, r: vec2f) -> f32 { return ellipse(p - c, vec2f(r.x, select(r.y, r.y * .72, p.y > c.y))); }

// Each sheet is a flame of its own, at its own depth.
fn outer(p: vec2f) -> f32 {
  let f = flare();
  var d = bowl(p, vec2f(0, -.30), vec2f(.760, .67));
  d = smin(d, tongue(p, vec2f(.0, -.40), vec2f(.10 + lick(0.), .97 + .04 * f), .46, .05, .125), .10);
  d = smin(d, tongue(p, vec2f(-.36, -.41), vec2f(-.64 + lick(2.), .29 + .12 * f), .250, -.13, -.01), .16);
  return smin(d, tongue(p, vec2f(.36, -.40), vec2f(.68 + lick(4.), .44 + .12 * f), .250, .115, .03), .16);
}
fn middle(p: vec2f) -> f32 {
  let f = flare();
  var d = bowl(p, vec2f(.0, -.45), vec2f(.54, .50));
  d = smin(d, tongue(p, vec2f(.0, -.46), vec2f(.10 + lick(.7) * 1.2, .62 + .08 * f), .33, .03, .10), .09);
  d = smin(d, tongue(p, vec2f(-.27, -.50), vec2f(-.49 + lick(2.8), -.06 + .1 * f), .20, -.09, -.01), .14);
  return smin(d, tongue(p, vec2f(.27, -.48), vec2f(.51 + lick(4.6), .06 + .1 * f), .20, .07, .02), .14);
}
fn inner(p: vec2f) -> f32 {
  let f = flare();
  var d = bowl(p, vec2f(.0, -.62), vec2f(.36, .32));
  d = smin(d, tongue(p, vec2f(-.02, -.56), vec2f(.04 + lick(1.4) * 1.3, .24 + .14 * f), .25, .03, .07), .08);
  return smin(d, tongue(p, vec2f(.18, -.62), vec2f(.33 + lick(5.), -.16 + .1 * f), .16, .05, .01), .08);
}
// The torn off flame. It rises, dwindles, and the next one comes.
fn spark(p: vec2f) -> f32 {
  let t = fract(m.phase / TAU * .5 + .42); let s = max(sm(0., .3, t) * sm(1., .60, t), .01);
  let q = turn2(p - vec2f(-.47 - .06 * sin(t * 5.), .39 + .40 * t), .42) / s;
  // Two arcs, a point at each end, bent.
  let k = q.y / .19; let bend = .040 * k * (1. - k * k) ; let w = .066 * (1. - k * k) * (1. - .45 * k);
  return max((abs(q.x - bend) - w) * .85, abs(q.y) - .19) * s + .012 * sm(.12, .0, s);
}

fn over(a: vec4f, c: vec3f, k: f32) -> vec4f { return vec4f(mix(a.rgb, c, k), max(a.a, k)); }

fn render(at: vec2f, px: f32) -> vec4f {
  let p = vec2f(at.x * sqrt(m.squash), (at.y + .97) / m.squash - .97);
  // The turn slides the sheets over each other and narrows them.
  let x = R[2].xy; let nar = vec2f(1. / mix(1., R[0].x, .5), 1.);
  let p0 = p * nar; let p1 = (p - x * .10) * nar; let p2 = (p - x * .20) * nar;
  let d = outer(p0); let ds = spark((p + x * .15) * nar);
  let a = sat(.5 - d / px); let b = sat(.5 - ds / px);
  if (a + b <= 0.) { return vec4f(0); }
  let e = .004;
  let g = vec2f(outer(p0 + vec2f(e, 0)) - d, outer(p0 + vec2f(0, e)) - d) / e;
  // Red body: a rounded sheet, deep at the rim, light where it faces the lamp.
  let h = p.y;
  var c = mix(hex(0xF03A10u), hex(0xFF5A24u), sm(-.9, .7, h));
  let rim = exp(-sq(max(-d, 0.) / .055)); let lit = dot(g, normalize(vec2f(-.6, .8)));
  c = mix(c, hex(0xE01208u), sm(.17, .0, -d) * .75);
  c = mix(c, hex(0xB80804u), rim * sm(.2, -1., lit) * .55);
  c = mix(c, hex(0xFF9A70u), exp(-sq((-d - .050) / .026)) * sm(.15, 1., lit) * .75);
  let d1 = middle(p1);
  c = mix(c, hex(0xFF7A20u), sm(.10, -.02, d1) * .55);
  let c1 = mix(hex(0xFFB01Eu), hex(0xFF8A32u), sm(-.6, .55, h));
  c = mix(c, c1, sm(.012, -.012, d1));
  c = mix(c, hex(0xFFC060u), exp(-sq((-d1 - .022) / .016)) * .6);
  let d2 = inner(p2);
  c = mix(c, hex(0xFFD23Au), sm(.13, -.02, d2) * .6);
  c = mix(c, mix(hex(0xFFE84Eu), hex(0xFFCB34u), sm(-.55, .2, h)), sm(.014, -.014, d2));
  // The white heat at the foot shines through all of it.
  let q = p2 - vec2f(0, -.72); let r = length(vec2f(q.x * (1. + .9 * max(q.y, 0.)), q.y * select(1., .62, q.y > 0.)));
  c = mix(c, hex(0xFFF08Au), sm(.50, .10, r) * .75);
  c = mix(c, hex(0xFFFDEAu), sm(.29, .02, r));
  var o = mix(hex(0xFF8246u), hex(0xE42410u), sm(.034, .004, -ds));
  return vec4f(mix(o, c, a), max(a, b));
}
