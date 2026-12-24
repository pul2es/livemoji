//! name: Clown
//! char: 🤡
//! kind: free
//! turn: 0.38
//! zoom: 1.05
//! poke: squash=-1.5 hop=.9 act=9 flip=1.5

// The head; all that sits on it is measured in its radius.
const BALL = .850;
const MID = vec2f(.0, -.085);
fn pose() -> mat3x3f { return rz(.045 * m.warm * sin(m.time * 1.7) + .04 * m.act); }
// The honk: 1 while the nose is squeezed flat, then it swings out.
fn honk() -> f32 {
  let f = m.flip; if (f >= 1.) { return 0.; }
  return sm(.0, .05, f) * exp(-4.2 * f) * cos(TAU * 3.4 * max(f - .07, 0.)) * (1. - f);
}
fn glee() -> f32 { return m.act + .22 * m.warm; }

// White paint with a warm shade.
fn cream(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let low = sm(.40, -.75, y);
  var c = mix(hex(0xF0DCB2u), hex(0xFFF3D6u), sm(-1., -.35, y));
  c = mix(c, hex(0xFFF6E0u), sm(-.30, .40, y));
  c = mix(c, hex(0xF2DDB0u), sm(.50, .96, r) * .75);
  c = mix(c, hex(0xDDBA7Eu), sm(.68, .95, r) * low * .75);
  c = mix(c, hex(0xAE8248u), sm(.85, 1.02, r) * mix(.34, .90, low));
  let k = sm(.014, -.014, r - .912) * pow(sm(.02, .98, y), 1.15);
  return mix(c, hex(0xFFFFFCu), k * .92);
}

// ---- The mouth: a sickle between two circles, and lips of even width around it.
const LIP = .080;
fn gape(p: vec2f) -> f32 {
  let j = glee(); let q = vec2f(abs(p.x), p.y);
  let deep = .400 + .05 * j; let r = (.2116 + deep * deep) / (2. * deep); let lo = vec2f(0, r - .220 - deep);
  let hi = vec2f(0, .278); let a = q - lo; let b = q - hi; let la = length(a); let lb = length(b);
  let low = la - r; let up = .678 - lb; let tip = length(q - vec2f(.460, -.220));
  // Beyond the corners the way to the corner counts.
  let pa = lo + a / la * r; let pb = hi + b / max(lb, 1e-3) * .678;
  let past = select(pb.x > .460, pa.x > .460 || pa.y > -.220, low > up);
  let d = max(low, up);
  return select(d, tip, d > 0. && past);
}

// ---- The curls: round tufts along the sides of the head. Angle from the top, distance, size, depth.
const TUFT = array<vec4f, 10>(
  vec4f(.40, .950, .125, .40), vec4f(.67, .990, .166, .28), vec4f(.98, 1.000, .182, .28), vec4f(1.30, .995, .174, .28), vec4f(1.58, .975, .140, .28),
  vec4f(.50, .905, .118, .55), vec4f(.76, .900, .148, .57), vec4f(1.06, .905, .158, .57), vec4f(1.35, .905, .140, .56), vec4f(1.60, .925, .108, .52));
struct Curl { d: f32, z: f32, n: vec3f, fold: f32, own: vec2f, id: f32, skin: f32 }
fn curls(q: vec2f, z0: f32, s: f32) -> Curl {
  var c = Curl(9., -9., vec3f(0, 0, 1), 0., vec2f(0), 0., 9.);
  let count = 10 + min(i32(m.res), 0); let f = m.flip; let fling = select(0., sm(.03, .10, f) * exp(-3. * f) * (1. - f), f < 1.);
  for (var i = 0; i < count; i++) {
    let b = TUFT[i]; let k = f32(i);
    let jump = .34 * fling * (.5 + .5 * sin(f * 26. - k * 1.3)) + m.warm * .016 * sin(m.time * 5. + k * 1.7);
    let at = to_world(vec3f(sin(b.x) * s * (b.y + jump * .5), cos(b.x) * (b.y + jump * .5) + jump * .5, b.w));
    let o = q - at.xy; let r = b.z + .012 * m.small; let l = length(o);
    c.d = min(c.d, l - r); c.skin = smin(c.skin, length(vec3f(q, z0) - at) - r, .20);
    if (l < r) {
      let h = sqrt(r * r - l * l); let z = at.z + h;
      let near = sm(.085, .0, abs(z - c.z));
      if (z > c.z) { c = Curl(c.d, z, vec3f(o, h) / r, near, o / r, k, c.skin); } else { c.fold = max(c.fold, near); }
    }
  }
  return c;
}
fn curl_colour(c: Curl, y: f32) -> vec3f {
  let k = c.n.y * .75 + c.n.z * .10 + .30 * (y - .45); 
  var col = mix(hex(0x7E0A0Cu), hex(0xC81A16u), sm(-.75, -.05, k));
  col = mix(col, hex(0xEE3424u), sm(-.15, .40, k)); col = mix(col, hex(0xFF7A5Cu), sm(.34, .90, k) * .95);
  // Each winds up once, softly.
  let a = atan2(c.own.y, c.own.x) + c.id * 2.1; let r = length(c.own);
  let w = fract(r * 1.55 - a / TAU);
  col = mix(col, col * vec3f(.80, .42, .46), sm(.25, .82, w) * sm(1., .82, w) * sm(.05, .25, r) * .62 * (1. - m.small));
  col = mix(col, hex(0x7A080Cu), sq(1. - c.n.z) * mix(.60, .10, sm(-.5, .6, c.n.y)));
  return mix(col, hex(0x6E060Au), c.fold * .55);
}

// ---- What is painted on.
const EYE = vec2f(.325, .180);
fn face(col0: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  var col = col0; let j = glee(); let sx = select(1., -1., f.x < 0.); let q = vec2f(abs(f.x), f.y);
  let ch = (q - vec2f(.660, -.130)) / vec2f(.270, .230);
  col = mix(col, hex(0xFF8C86u), exp(-dot(ch, ch) * 1.5) * .62);
  // Brows, thin and high.
  let brow = arc(q, vec2f(.340, .350 + .055 * j), .235, .66, .04, .024 + .012 * m.small, .010 + .008 * m.small);
  col = mix(col, mix(hex(0x2A1408u), hex(0x5A3418u), sm(.52, .62, f.y)), sat(.5 - brow / px));
  // Blue round the eyes, wider above.
  let e = q - EYE; let wide = 1. + .10 * j;
  let er = vec2f(.150, .196) * wide * (1. + .06 * m.small);
  let ball = ellipse(e, er); let ring = ellipse(e - vec2f(0, .012), er + vec2f(.046, .054) + .010 * m.small);
  if (ring < .05) {
    var b = mix(hex(0x0A4FB0u), hex(0x1E86E8u), sm(-.22, .10, e.y)); b = mix(b, hex(0x4DAAF8u), sm(.08, .27, e.y));
    col = mix(col, b, sat(.5 - ring / px));
    var c = mix(hex(0xFFFFFFu), hex(0xAEBBD0u), sm(-.050, .004, ball) * mix(.35, .95, sm(-.10, .18, e.y)));
    let o = vec2f(e.x * sx, e.y); let gaze = vec2f(sin(m.look.x), -sin(m.look.y)) * vec2f(.13, .15) + vec2f(-.030 * sx, -.022);
    let i = o - gaze; let ie = ellipse(i, vec2f(.086, .106));
    var ic = mix(hex(0x9A5A28u), hex(0x3A1A0Cu), sm(-.10, .05, i.y));
    ic = mix(ic, hex(0x1C0B06u), sat(.5 - ellipse(i, vec2f(.052, .066) + .034 * m.small) / px));
    ic = mix(ic, hex(0x220E06u), sm(-.022, -.004, ie) * .85);
    ic = mix(ic, vec3f(1), sat(.5 - ellipse(i - vec2f(-.030, .042), vec2f(.023, .028)) / px) * (1. - .6 * m.small));
    ic = mix(ic, hex(0xE0A878u), sat(.5 - (length(i - vec2f(.030, -.048)) - .010) / px) * .6 * (1. - m.small));
    c = mix(c, ic, sat(.5 - ie / px));
    c = mix(c, c * vec3f(.62, .68, .82), sm(.060, .0, -ball) * sm(.02, .17, e.y) * .8);
    col = mix(col, c, sat(.5 - ball / px));
  }
  // The mouth.
  let g = gape(f); let lip = g - LIP - .010 * m.small;
  if (lip < .10) {
    let h = vec2f(.004, 0); let grad = normalize(vec2f(gape(f + h.xy) - gape(f - h.xy), gape(f + h.yx) - gape(f - h.yx)) + 1e-6);
    let gy = dot(grad, up);
    // Thick paint: it shades the skin below it, and lies round.
    col = mix(col, hex(0xB07A50u), sm(.040, -.01, gape(f + up * .022) - LIP) * .55);
    let x = clamp(g / LIP * 2. - 1., -1., 1.); let ny = gy * x;
    var c = mix(hex(0xAE0A10u), hex(0xE81C1Cu), sm(-.95, -.10, ny)); c = mix(c, hex(0xFA3A30u), sm(-.10, .65, ny));
    c = mix(c, hex(0xFF8A78u), bump(ny - .62, .22) * .70 * (1. - .6 * m.small));
    c = mix(c, hex(0xC01014u), sm(-.45, -.72, f.y) * .35);
    col = mix(col, c, sat(.5 - lip / px));
    if (g < .02) {
      let t = f + par * .022; let inner = gape(t);
      var w = mix(hex(0x3E0608u), hex(0x861418u), sm(-.44, -.62, f.y));
      let tongue = ellipse(t - vec2f(0, -.690 - .03 * j), vec2f(.210, .110));
      w = mix(w, mix(hex(0xD23A50u), hex(0xFF8A90u), sm(-.64, -.58, t.y)), sat(.5 - tongue / px));
      // Teeth: one band of even height under the upper lip.
      let b = t - vec2f(0, .278); let down = length(b) - .678; let te = max(down - .098 - .10 * m.small, inner + .004);
      w = mix(w, w * .5, sm(.040, .0, te));
      let part = abs(fract(asin(clamp(t.x / .62, -1., 1.)) / .158 + .5) - .5);
      var tc = mix(hex(0xC2BCB8u), hex(0xFFFEFAu), sm(.0, .040, down)); tc = mix(tc, hex(0xD8D4CEu), sm(.072, .100, down) * .7 + sm(.25, .46, abs(t.x)) * .55);
      tc *= 1. - .13 * sm(.055, .0, part) * (1. - m.small);
      w = mix(w, tc, sat(.5 - te / px));
      col = mix(col, w, sat(.5 - g / px));
    }
  }
  return col;
}

fn render(at: vec2f, px0: f32) -> vec4f {
  let all = squashed(at); var q = (all - MID) / BALL; let q0 = q; let px = px0 / BALL;
  let r = length(q); let a = sat((1. - r) / px + .5); var z = -9.; var out = vec4f(0);
  if (r > .9999) { q *= .9999 / r; }
  if (a > 0.) { z = sqrt(max(1. - dot(q, q), 0.)); }
  let cu = curls(q0, z, select(1., -1., to_local(vec3f(q0, 0.)).x < 0.));
  if (a > 0.) {
    let p = to_local(vec3f(q, z)); let v = to_local(vec3f(0, 0, 1)); let up = to_local(vec3f(0, 1, 0)).xy;
    var col = cream(q);
    if (p.z > 0.) { col = mix(col, face(col, p.xy, p.xy * z - v.xy, up, px * 1.1), sm(0., .12, p.z)); }
    // The curls shade the skin beside them.
    col = mix(col, hex(0xB0643Cu), sm(.075, -.01, cu.skin) * .62);
    // Hair fills the gaps between them.
    col = mix(col, mix(hex(0x74080Au), hex(0x9C1212u), sm(.1, .8, q.y)), sat(.5 - (cu.skin + .012) / px));
    out = vec4f(col, 1) * a;
  }
  let cc = curl_colour(cu, q0.y);
  out = mix(out, vec4f(cc, 1), sat(.5 - cu.d / px) * sat(.5 + (cu.z - z) / (px * 2.)));

  // The nose: a ball of glass-hard red.
  let h = honk(); let nc = to_world(vec3f(0, -.090, 1.03)); let nr = vec2f(.158) * (1. + .10 * m.small) * vec2f(1. + .30 * h, 1. - .34 * h);
  let no = (q0 - nc.xy) / nr; let nl = length(no); let nd = (nl - 1.) * min(nr.x, nr.y);
  if (nl < 2.2) {
    let sh = (q0 - nc.xy + vec2f(0, .062)) / (nr * vec2f(1., .98));
    out = mix(out, vec4f(mix(out.rgb, hex(0x9A4A2Cu), sm(1.36, .72, length(sh)) * .62), 1), step(.5, a));
    let n = vec3f(no, sqrt(max(1. - nl * nl, 0.))) / max(nl, 1.); 
    var c = mix(hex(0x8E060Au), hex(0xDC1414u), sm(-.95, -.15, n.y)); c = mix(c, hex(0xFA3A2Cu), sm(-.25, .55, n.y));
    c = mix(c, hex(0xA0080Cu), pow(1. - n.z, 2.) * .75);
    // A return of the light from below, and one window above.
    c = mix(c, hex(0xFF6A50u), sm(.55, .95, length(no)) * sm(1.0, .86, nl) * sm(-.45, -.9, n.y) * .55);
    let w = (no - vec2f(0, .46)) / vec2f(.56, .36);
    c = mix(c, hex(0xFFC4B4u), sm(1.06, .86, length(w)) * sm(.12, .74, no.y) * .90);
    out = mix(out, vec4f(c, 1), sat(.5 - nd / px));
  }
  return out;
}
