//! name: Frog
//! char: 🐸
//! kind: march
//! zoom: 1.03
//! turn: 0.40
//! idle: 3.4
//! poke: squash=-1.2 hop=.6 flip=1.7

const STEP = .8;
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// The throat beats gently while touched and blows up like a bubble on a click.
fn croak() -> f32 { return hold(.06, .34, .52, .92); }
fn beat() -> f32 { return m.warm * (.5 - .5 * cos(m.phase * 2.)); }
fn blink() -> f32 { return hold(.16, .24, .34, .46); }
fn pose() -> mat3x3f { return rz(.025 * m.warm * sin(m.time * 1.3)); }

const EYE = vec2f(.520, .375);
fn eye(p: vec2f) -> vec2f { return turn2(vec2f(abs(p.x), p.y) - EYE, .07); }
fn skull(p: vec3f) -> f32 {
  let a = vec3f(abs(p.x), p.yz);
  let low = ellipsoid(p - vec3f(0, -.250, 0), vec3f(.985, .540, .62));
  let top = ellipsoid(p - vec3f(0, .070, .0), vec3f(.76, .44, .54));
  let dome = ellipsoid(a - vec3f(.515, .390, .04), vec3f(.290, .390, .36));
  return smin(smin(low, top, .24), dome, .15);
}
// The middle of the mouth, and how far it stands open.
fn lip(x: f32) -> f32 { return -.345 + .235 * x * x + .06 * x * x * x * x; }
fn gape(x: f32) -> f32 { return .056 * max(1. - x * x * 1.417, 0.) * (1. - .55 * croak()); }
fn sac(p: vec3f) -> f32 {
  let k = croak(); let b = .30 * beat() + k;
  return ellipsoid(p - vec3f(0, -.555 - .06 * k, .20 + .16 * k), vec3f(.32 + .23 * b, .18 + .17 * b, .34 + .20 * b));
}
fn map(p: vec3f) -> f32 {
  let y = p.y - lip(p.x); let g = gape(p.x);
  let e = length((vec2f(abs(p.x), p.y) - EYE) / vec2f(.155, .222));
  // Lips are a soft swelling around the slit, and the lid stands out around the eye.
  let ridge = sm(.02, .2, p.z) * (.016 * exp(-sq(e - 1.20) * 20.) + sm(.92, .74, abs(p.x)) * (.013 * bump(y + g + .055, .055) - .030 * bump(y, g + .010)));
  return smin(skull(p) - ridge, sac(p), mix(.10, .14, croak()));
}

fn shade(h: Hit) -> vec3f {
  let p = h.p; let px = 2. * m.zoom / (m.res * m.grid) * 1.1; let x = abs(p.x);
  let lit = dot(h.n, vec3f(-.06, .78, .62)); let q = eye(p.xy); let e = ellipse(q, vec2f(.155, .222));
  var c = mix(lin(0x0E4A1Cu), lin(0x237F27u), sm(-.45, .22, lit)); c = mix(c, lin(0x3FA535u), sm(.12, .62, lit));
  c = mix(c, lin(0x6CCB4Cu), sm(.50, .92, lit)); c = mix(c, lin(0x9BE272u), sm(.86, 1.02, lit) * .8);
  // Pale throat.
  var t = mix(lin(0x6E9020u), lin(0xA9CC3Cu), sm(-.80, -.28, lit)); t = mix(t, lin(0xD9EC6Eu), sm(-.36, .32, lit));
  t = mix(t, lin(0xF2F8AAu), sm(.25, .85, lit));
  let y = p.y - lip(p.x);
  c = mix(c, t, sm(.02, -.11, y + .10 * sm(.6, 1., x)));
  c = mix(c, mix(lin(0x0C431Au), lin(0x6C901Cu), sm(0., -.12, y)), pow(h.edge, 2.6) * mix(.75, .40, sm(-.5, .6, h.n.y)));
  // Wet: a soft window on the brow, a small one on each dome.
  let wet = lamp(h.r, normalize(vec3f(-.05, .93, .36)), vec2f(.60, .10), .30) * sm(.40, .0, x) + .62 * exp(-sq((x - .500) / .13) - sq((p.y - .675) / .055));
  c = mix(c, lin(0xD2F8B4u), wet * .58);
  c *= mix(vec3f(.26, .46, .20), vec3f(1), h.ao);
  if (p.z > 0.) {
    let v = to_local(vec3f(0, 0, 1)); let par = -v.xy / max(v.z, .3);
    let n = ellipse(turn2(vec2f(x - .150, p.y - .060), -.45), vec2f(.024, .040) * (1. + .3 * m.small));
    c = mix(c, lin(0xA5E878u), bump(n - .018, .014) * sm(.07, .02, p.y) * .55);
    c = mix(c, lin(0x0A260Eu), sat(.5 - n / px));
    let g = gape(p.x) + .012 * m.small; let d = smax(abs(y) - g, x - .84, .03);
    let f = p.xy + par * .06; let fy = f.y - lip(f.x);
    var mc = mix(lin(0x34050Au), lin(0x74100Fu), sm(g, -g, y));
    // The tongue: a red line along the lower lip, lit on its back.
    let tongue = fy + .012 + .13 * f.x * f.x;
    mc = mix(mc, mix(lin(0xE8504Au), lin(0xB81D20u), sm(-.002, -.045, tongue)), sat(.5 + -tongue / px) * sm(.60, .52, x));
    c = mix(c, mc, sat(.5 - d / px));
    // Eyes: a golden ring around a dark wet ball.
    let c0 = c;
    c = mix(c, lin(0x0A3A16u), exp(-max(e, 0.) / .026) * .75 * (1. - blink()));
    let s = sign(p.x);
    let look = vec2f(sin(m.look.x) * .055 * s, -sin(m.look.y) * .065);
    var ec = mix(lin(0xB06A04u), lin(0xF2B414u), sm(-.20, .02, q.y)); ec = mix(ec, lin(0xFFE25Au), sm(.0, .20, q.y));
    ec = mix(ec, lin(0x5A3602u), sm(-.012, .003, e));
    let i = q - look; let pu = ellipse(i, vec2f(.112, .176));
    var ink = mix(lin(0x101012u), lin(0x5A5A5Eu), sm(.08, -.19, i.y) * sm(.0, -.05, pu));
    ec = mix(ec, ink, sat(.5 - pu / px));
    let w = (vec2f(q.x * s, q.y) - vec2f(-.018, .098)) / vec2f(.026, .042);
    ec = mix(ec, vec3f(.97, 1., .95), sm(1.15, .85, length(w)));
    let bend = 1.1 * q.x * q.x; let lid = q.y - mix(.26, -.150, blink()) - bend; let under = mix(-.26, -.150, blink()) + bend - q.y;
    let lc = mix(c0 * 1.06, lin(0x0C401Au), bump(lid, .016 + .01 * m.small));
    ec = mix(ec, ec * .35, sm(.05, 0., -lid) * step(.01, blink()));
    ec = mix(ec, lc, sat(.5 + max(lid, under) / px));
    c = mix(c, ec, sat(.5 - e / px) * mix(1., sm(0., -.03, e), blink()));
  }
  return c;
}
