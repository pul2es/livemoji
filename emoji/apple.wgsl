//! name: Red Apple
//! char: 🍎
//! kind: march
//! zoom: 1.055
//! turn: 0.40
//! poke: squash=-1.6 hop=2.8 act=9 flip=1.1

const STEP = 1.;
const MID = -.225;
const ROOT = vec3f(.035, .43, .02);   // where the leaf leaves the stem
fn pose() -> mat3x3f { return rz(-.03) * rx(.17); }
fn sway() -> f32 { return m.warm * (.05 * sin(m.time * 2.6) + .03 * sin(m.time * 4.3)) + .16 * clamp(m.act, -.6, .8) * cos(m.time * 21.); }
// A ring so thick that it closes: that gives the shoulders and both hollows in one formula.
fn body(p: vec3f) -> f32 {
  let y = (p.y - MID) / 1.40; let r2 = dot(p.xz, p.xz); let r = sqrt(r2 + .0016);
  // Five soft ribs, that show at the foot.
  let c = p.z / r; let five = -c * (5. + c * c * (16. * c * c - 20.));
  let low = sm(.45, -.60, y);
  let s = 1.00 + .20 * y - .16 * y * y + five * .006 * min(r * 2.2, 1.);
  let q = vec2f(r / s - .395, y);
  let l = length(q);
  return (l - .535 - (.006 + .008 * c) * five * low * min(r * 2.2, 1.)) * l / max(length(q / vec2f(s, 1.40)), .1) * .93;
}
fn mid(y: f32) -> vec2f { let k = max(y - .10, 0.); return vec2f(-.005 + .02 * k - .36 * k * k, -.02 + .05 * k); }
fn stem(p: vec3f) -> f32 {
  let y = clamp(p.y, .05, .985); let k = sat((y - .1) / .88);
  let d = length(p - vec3f(mid(y).x, y, mid(y).y)) * .88 - (.025 + .034 * k * k * k * k * k + .010 * (1. - k) * (1. - k) + .020 * m.small);
  return smax(d, (p.y - .945) * .86 - .45 * p.x - .06, .02);
}
struct Leaf { d: f32, along: f32, across: f32, rim: f32 }
fn leaf(p: vec3f) -> Leaf {
  let q = p - ROOT; let a = .86 + sway(); let c = cos(a); let s = sin(a);
  let len = .735; let x = c * q.x + s * q.y; let t = c * q.y - s * q.x;
  let u = x / len; let k = sat(u);
  let v = t + .20 * k * k - .155 * k; let z0 = q.z - .30 * k + .16 * k * k;
  let y = .90 * v - .43 * z0; let z = .43 * v + .90 * z0 - .75 * y * y + .10 * k * k * k;
  let j = sat((u - .05) / .95);
  let w = (.170 + .03 * m.small) * 3.70 * j * (1. - max(u, j)) * (1.22 - .30 * j * j) + .018 * (1. - k);
  let e = (abs(y) - w) * .80; let far = max(e, max(-x, x - len - .02));
  let thick = .016 * sm(-.01, .11, -far) + .010 * exp(-900. * y * y) * (1. - k);
  let h = abs(z) - thick; let o = max(vec2f(far, h), vec2f(0));
  return Leaf((length(o) + min(max(far, h), 0.) - .007 + .005 * k * k * k) * .72, u, y / max(w, .01), far);
}
const UP = vec3f(0, .045, 0);
fn map(at: vec3f) -> f32 { let p = at - UP; return min(body(p), min(stem(p), leaf(p).d)); }
fn shade(h: Hit) -> vec3f {
  let p = h.p - UP; let b = body(p); let st = stem(p); let l = leaf(p); let lo = min(b, min(st, l.d));
  let f = m.flip; let run = bump(h.p.x * .85 + h.p.y * .5 - mix(-1.7, 1.7, f), .13);
  if (lo == l.d) {
    let w = sm(-.7, 1., h.key); let u = l.along; let v = l.across;
    let fl = u * 7.5 - abs(v) * 1.7; let r = abs(fract(fl) - .5);
    let on = sm(.04, .16, u) * sm(1., .80, u) * sm(1.02, .75, abs(v)) * (1. - m.small);
    let vein = sm(.43, .5, r) * on; let swell = (fract(fl) - .5) * sm(.5, .40, r) * on;
    let t = w + swell * .30 + v * .16 - .12 * u;
    var g = mix(lin(0x1E5A08u), lin(0x4A9212u), sm(.15, .52, t));
    g = mix(g, lin(0x80CC28u), sm(.45, 1.0, t)); g = mix(g, lin(0xA2DA58u), vein * .32);
    g = mix(g, lin(0xC2EC80u), exp(-sq(v / .075)) * sm(1., .5, u) * .75);
    g += vec3f(.75, 1., .45) * (sm(.55, 1., dot(h.r, normalize(vec3f(-.35, .60, .70)))) * .09 + run * .22);
    return g * mix(vec3f(.35, .45, .2), vec3f(1), h.ao);
  }
  if (lo == st) {
    let w = sm(-.6, .95, h.key); let k = sat((p.y - .25) / .7);
    var c = mix(lin(0x2A1208u), lin(0x6E3A1Cu), sm(.1, .6, w)); c = mix(c, lin(0xB4774Au), sm(.6, 1., w));
    c *= 1. + .10 * sin(p.x * 90. + 3. * sin(p.y * 9.)) * (1. - m.small);
    // The cut end is paler; the foot lies deep in the hollow.
    c = mix(c, lin(0xA8784Au), sm(.6, .9, h.nl.y) * sm(.80, .84, p.y));
    return c * mix(.45, 1., sm(.0, .30, k)) * mix(.4, 1., h.ao);
  }
  let r = length(p.xz); let a = atan2(p.x, p.z); let dir = p.xz / max(r, .02);
  let y = (p.y - MID) / .75; let top = sm(.62, .10, r) * sm(.2, .6, y);
  let v = h.key;
  // Skin: deep below and on the far side, crimson in the middle, warm where the light falls.
  var c = mix(lin(0x40020Cu), lin(0x8C0612u), sm(-.85, -.10, v));
  c = mix(c, lin(0xC4121Cu), sm(-.30, .40, v)); c = mix(c, lin(0xE42A30u), sm(.25, .85, v));
  // Fine streaks run from the hollow down the sides.
  let grain = noise(dir * 15. + 3.) * .6 + noise(dir * 34. + 9.) * .4;
  let streak = sm(.46, .80, grain + .16 * sm(.0, .9, y)) * sm(-.5, .75, y) * (1. - .8 * m.small);
  c = mix(c, c * vec3f(1.15, 3.2, 1.6) + lin(0x2A1000u), streak * .38 * sm(-.5, .5, v));
  let gold = sm(.52, .10, r + .22 * (grain - .5)) * sm(.1, .5, y);
  c = mix(c, mix(lin(0x7A3A08u), lin(0xD89A30u), sm(-.2, .7, v)), gold * .75);
  // Pale dots, each in its own cell.
  if (m.small < .5) {
    let g = vec2f(a * 7.5, y * 5.2 + a * .7); let id = floor(g); let j = vec2f(hash(id), hash(id + 17.));
    let d = length((fract(g) - .28 - .44 * j) * vec2f(max(r, .2) / 7.5, .75 / 5.2));
    c = mix(c, c * 1.3 + lin(0xB87848u) * .45, sm(.0068, .0025, d - .0030 * j.x) * step(.56, hash(id + 5.)) * sm(-.55, .2, v) * .75 * (1. - gold));
  }
  // Wax: one broad soft window on the shoulder, a weak return on the far side.
  let win = lamp(h.r, normalize(vec3f(-.52, .62, .60)), vec2f(.20, .15), .42);
  c = mix(c, lin(0xFF8E80u), win * .88);
  c += lin(0xB0222Au) * sm(.55, 1., dot(h.r, normalize(vec3f(.80, -.25, .35)))) * .22;
  c = mix(c, lin(0x5A020Eu), pow(h.edge, 2.6) * .55);
  c += vec3f(.52, .13, .10) * run * sm(-.6, .4, v);
  // The leaf and the stem shade the skin beneath them.
  c *= mix(vec3f(.42, .25, .25), vec3f(1), sm(.0, .11, min(st, l.d)));
  return c * mix(vec3f(.34, .16, .16), vec3f(1), h.ao);
}
