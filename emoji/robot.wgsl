//! name: Robot
//! char: 🤖
//! kind: march
//! zoom: 1.04
//! turn: 0.44
//! idle: 5
//! poke: squash=-1.6 hop=1.4 act=9 flip=0.8

const STEP = .85;
const HEAD = vec3f(.700, .560, .470);
const MID = -.205;                     // height of its middle
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.3)) * rx(.10) * ry(-.24); }
// The head swells a little on all sides, so that light runs over it.
fn head(p: vec3f) -> f32 {
  let q = p - vec3f(0, MID, 0);
  let s = q * q / (HEAD * HEAD);
  // Its corners begin without a jump in the bend: cubes instead of squares.
  let d = max(abs(q) - HEAD + .46 - .055 * exp(-.9 * (s.yzx + s.zxy)), vec3f(.001));
  return (pow(dot(d * d, d), 1. / 3.) - .44) * .95;
}
fn ear(p: vec3f) -> f32 {
  let q = vec3f(p.y - MID, abs(p.x) - .755, p.z);
  return min(cyl(q, .200, .080, .035), cyl(q - vec3f(0, .085, 0), .125, .055, .040));
}
// The panel lies on the front and stands a little proud of it.
fn panel(p: vec3f) -> f32 { return box2(p.xy - vec2f(0, MID + .095), vec2f(.490, .250), .215); }
fn visor(p: vec3f) -> f32 {
  let w = vec2f(panel(p), abs(p.z - .43) - .085) + .035;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .035;
}
// The antenna bends like a spring.
fn sway() -> f32 { return .95 * m.act + .10 * m.warm * sin(m.time * 5.); }
fn bent(p: vec3f) -> vec3f { let t = max(p.y - .36, 0.); return p - vec3f(sway() * t * t, 0, 0); }
fn stem(q: vec3f) -> f32 { return min(capsule(q, vec3f(0, .3, 0), vec3f(0, .72, 0), .038 + .02 * m.small), cyl(q - vec3f(0, .375, 0), .150, .060, .035)); }
const BALL = .155;
fn ball(p: vec3f) -> f32 { return length(p - vec3f(sway() * .185, .790, 0)) - BALL; }
fn map(p: vec3f) -> f32 {
  let q = bent(p);
  return min(min(head(p), ear(p)), min(visor(p), min(stem(q) * .85, ball(p))));
}
fn mouth(p: vec2f) -> f32 { return box2(p - vec2f(0, MID - .335), vec2f(.250, .072), .07); }
fn blink() -> f32 { return sq(sin(m.flip * TAU)) * step(m.flip, .9999); }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = bent(p); let w = sm(-.75, 1., h.key); let px = 2. * m.zoom / (m.res * m.grid);
  let hd = head(p); let ed = ear(p); let vd = visor(p); let sd = stem(q); let bd = ball(p);
  let lo = min(min(hd, ed), min(vd, min(sd, bd)));
  let top = lamp(h.r, normalize(vec3f(-.50, .68, .54)), vec2f(.75, .08), .18);
  if (lo == bd) {
    let g = .5 + .5 * sin(m.phase); let on = m.warm * g * .5 + max(m.act, 0.);
    var c = mix(lin(0x6E0410u), lin(0xE81C24u), sm(.02, .62, w)); c = mix(c, lin(0xFF5A4Cu), sm(.6, 1., w));
    c = mix(c, lin(0x8A0612u), pow(h.edge, 3.) * .5); c = mix(c, lin(0xF03A34u), sm(.55, 1., -h.key) * sm(.9, .5, h.edge) * .5);
    c = mix(c, lin(0xFF8A78u), sm(.2, 1., 1. - h.edge) * on);
    return mix(c, lin(0xFFE2DCu), sm(.88, .98, dot(h.r, normalize(vec3f(-.50, .68, .54)))) * .92);
  }
  if (lo == vd) {
    let rim = sm(.75, .35, h.nl.z);
    var c = mix(lin(0x060A1Au), lin(0x1B2B52u), sm(-.45, .35, -(p.y - MID - .1) * 2.));
    let e0 = p.xy - vec2f(0, MID + .095) - vec2f(m.look.x, -m.look.y) * .16;
    let b = blink(); let e = vec2f(abs(e0.x) - .225, e0.y);
    let r = .118 + .02 * m.small; let d = box2(e, vec2f(r, r * (1. - .82 * b)), r * (1. - .82 * b));
    let on = 1. + .5 * max(m.act, 0.);
    c += lin(0x18B8FFu) * (exp(-max(d, 0.) * 14.) + exp(-max(d + 2. * abs(e0.x), 0.) * 14.)) * .42 * on;
    var ec = mix(lin(0x12C4F8u), lin(0xB8FFFFu), sm(.0, -.10, d));
    ec = mix(ec, vec3f(1), sat(b + m.act * .8));
    c = mix(c, ec, sat(.5 - d / px));
    // One soft pane of light across the glass.
    c += vec3f(.35, .62, 1.) * sm(-.02, -.03, panel(p)) * sm(MID + .16, MID + .33, p.y + .12 * p.x) * .16;
    c = mix(c, lin(0x0A1430u), rim * .85);
    // The turned edge catches the sky above.
    c = mix(c, lin(0x8FB0D8u), rim * sm(.15, .8, h.nl.y) * .40);
    return c + top * vec3f(.6, .8, 1.) * .35;
  }
  let cool = lamp(h.r, normalize(vec3f(.75, -.35, .35)), vec2f(.7, .3), .5);
  if (lo == ed || lo == sd) {
    // Turned steel: dark foot, one dull band of light, a thin bright edge.
    var c = mix(lin(0x20283Cu), lin(0x66728Au), sm(.05, .60, w)); c = mix(c, lin(0xC6D2E4u), sm(.55, .95, w));
    c = mix(c, lin(0x3A4152u), pow(h.edge, 3.) * .5);
    return (c + top * .55 + cool * vec3f(.3, .45, .7) * .12) * mix(vec3f(.25, .27, .36), vec3f(1), h.ao);
  }
  // Lacquered shell: sky blue on top, deep slate at the foot.
  let v = p.y - MID + .35 * h.nl.y * .5;
  var c = mix(lin(0x50648Eu), lin(0x90A6CAu), sm(-.66, -.34, v)); c = mix(c, lin(0xC2D1E7u), sm(-.46, .02, v));
  c = mix(c, lin(0xEAF1FBu), sm(.02, .55, v)); c *= mix(.62, 1.04, sm(.10, .70, w));
  c = mix(c, lin(0x405A92u), pow(h.edge, 3.) * mix(.65, .35, sm(-.3, .5, v)));
  // On the head the lamp shines on the brow, clear of the glass.
  c += lamp(h.r, normalize(vec3f(-.42, .86, .28)), vec2f(.50, .02), .42) * .50 + cool * vec3f(.4, .6, 1.) * .06;
  if (p.z > 0.) {
    let d = mouth(p.xy); let f = p.xy;
    c = mix(c, lin(0xD6E4F8u), sm(.022, .0, abs(d - .010)) * sm(.0, -.06, f.y - MID + .335) * .6);
    var g = mix(lin(0x0C1326u), lin(0x2C3C62u), sm(.06, -.07, f.y - MID + .335));
    let bar = abs(fract(f.x / .1 + .5) - .5) * .1 - .018;
    // Round steel bars, lit from above, shaded by the lip.
    g = mix(g, mix(lin(0x5F7094u), lin(0xC9D6EAu), sm(.016, -.012, bar + .012)) * mix(.45, 1., sm(.07, .03, f.y - MID + .335)), sat(.5 - (bar - .008 * m.small) / px) );
    c = mix(c, g, sat(.5 - d / px));
  }
  return c * mix(vec3f(.36, .40, .55), vec3f(1), h.ao);
}
