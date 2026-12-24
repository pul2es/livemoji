//! name: Camera
//! char: 📷
//! kind: march
//! zoom: 1.06
//! turn: 0.42
//! poke: squash=-.9 flip=1.1

const STEP = .95;
const MID = vec3f(0, -.13, 0);
const SIZE = vec3f(.95, .56, .27);
const PLATE = .175;                 // the silver starts here
const LENS = vec2f(.02, -.155);
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 2.)) * rx(.24) * ry(-.36); }
// The button goes down, the flash fires, the lens runs out and back.
fn dip() -> f32 { let f = m.flip; return .055 * sm(0., .08, f) * sm(.34, .18, f); }
fn fire() -> f32 { let f = m.flip; return sm(.10, .13, f) * exp(-max(f - .15, 0.) * 6.5) * sm(1., .7, f); }
fn run() -> f32 { let f = m.flip; return sm(.05, .30, f) * sm(.95, .58, f) + .22 * m.warm * (.5 - .5 * cos(m.time * 2.4)); }
fn slab(d: f32, z: f32, e: f32) -> f32 { let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e; }
fn case_(p: vec3f) -> f32 {
  let q = p - MID; let b = box2(q.xy, SIZE.xy, .20);
  // The plate stands a little proud of the dark skin.
  let silver = sm(PLATE - .006, PLATE + .006, p.y);
  let skin = slab(b, abs(q.z) - SIZE.z, .09) + .016 * (1. - silver);
  // The hump with the flash.
  let h = p - vec3f(LENS.x, .47, 0);
  let hump = slab(box2(vec2f(max(abs(h.x) - .10 * sat(.2 - h.y), 0.), h.y), vec2f(.31, .23), .10), abs(h.z) - .235, .07);
  return smin(skin, hump, .07);
}
fn button(p: vec3f) -> f32 { return cyl(p - vec3f(-.62, .455 - dip(), 0), .125 + .03 * m.small, .085, .035); }
fn collar(p: vec3f) -> f32 { return cyl(p - vec3f(-.62, .43, 0), .180, .035, .02); }
fn dial(p: vec3f) -> f32 { return cyl(p - vec3f(.64, .455, 0), .170, .070, .025); }
fn rz2(p: vec3f) -> vec2f { return vec2f(length(p.xy - LENS), p.z); }
fn base(c: vec2f) -> f32 { return box2(c - vec2f(0, .30), vec2f(.505, .09), .035); }
fn tube(c: vec2f) -> f32 {
  let z = c.y - .10 * run(); let d = box2(vec2f(c.x, z - .36), vec2f(.430, .175), .035);
  // Hollow in front, a cone that ends at the glass.
  return smax(d, -max(c.x - .315 - .25 * (z - .46), .40 - z), .02);
}
fn glass(c: vec2f) -> f32 { return max(length(c - vec2f(0, -.12 + .10 * run())) - .60, c.x - .33); }
fn eye(p: vec3f) -> vec3f { return vec3f(abs(p.xy - vec2f(LENS.x, .49)), p.z - .235); }
fn map(p: vec3f) -> f32 {
  let c = rz2(p); let lens = min(min(base(c), tube(c)), glass(c));
  return min(min(case_(p), lens), min(min(button(p), collar(p)), dial(p)));
}
fn three(w: f32, a: vec3f, b: vec3f, c: vec3f) -> vec3f { return mix(mix(a, b, sm(.0, .60, w)), c, sm(.60, 1., w)); }
// Satin silver: bright towards the lamp, a dark band where it mirrors the horizon.
fn silver(n: vec3f, w: f32) -> vec3f {
  let r = reflect(vec3f(0, 0, -1), n);
  var c = three(w, lin(0x586069u), lin(0xC4CAD2u), lin(0xEFF2F4u));
  c = mix(c, lin(0x7B828Au), exp(-sq((r.y + .24) / .20)) * .60);
  c = mix(c, lin(0xFCFDFDu), lamp(r, normalize(vec3f(-.50, .62, .60)), vec2f(.7, .06), .16) * .85);
  // Seen flat it mirrors the grey of the room, so that it stands out from white.
  return mix(c, lin(0x868D96u), pow(1. - sat(n.z), 2.5) * .75);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let c2 = rz2(p); let bs = base(c2); let tb = tube(c2); let gl = glass(c2);
  let cs = case_(p); let bt = button(p); let cl = collar(p); let dl = dial(p);
  let lo = min(min(min(bs, tb), min(gl, cs)), min(bt, min(cl, dl)));
  let q = p - MID; let n = normalize(h.n + to_world(q * vec3f(1., 1., .4)) * .28 * f32(lo == cs));
  let w = sm(-.65, 1., dot(n, normalize(KEY)));
  let top = lamp(h.r, normalize(vec3f(-.50, .62, .60)), vec2f(.55, .07), .20);
  let f = fire(); let dark = vec3f(.30, .30, .34); var c = silver(n, w);
  let v = p.xy - LENS; let up = to_local(vec3f(-.50, .866, 0)).xy;
  if (lo == gl) {
    // Dark glass with the coloured mirror images of its coating, over the rings of the depth.
    let e = v / .325; let r = length(e); let y = dot(e, normalize(up)); let x = dot(e, normalize(vec2f(up.y, -up.x)));
    c = mix(lin(0x0A0D24u), lin(0x25357Cu), sm(.35, .90, r));
    c = mix(c, lin(0x2AA4DAu), sm(.05, -1., y) * sm(.36, .85, r) * .85);
    c = mix(c, lin(0x6A3CB4u), sm(.05, 1., y) * sm(.45, .95, r) * .60);
    c *= 1. - .45 * bump(r - .74, .035) * (1. - m.small);
    c = mix(c, lin(0x04050Cu), sm(.45, .37, r));
    c = mix(c, lin(0x5C78C4u), bump(r - .50, .030) * mix(.70, .25, sm(-.4, .4, y)));
    c = mix(c, lin(0x02030Au), sm(.80, 1., r) * .85);
    // The sky as one bow that follows the glass, crisp above, melting below; its echo far below.
    let bow = length(e - normalize(up) * -.10); let side = sm(.62, .18, abs(x + .05));
    c = mix(c, lin(0xE4ECFFu), sm(.90, .85, bow) * sm(.50, .90, bow) * side * sm(.1, .3, y) * .92);
    c += lin(0x36D29Au) * exp(-(sq(x - .06) + sq(y + .30)) / .010) * .42;
    c += lin(0xF070B4u) * exp(-(sq(x + .04) + sq(y + .56)) / .006) * .42;
    // The flash comes back from the depth as a clear spark, not as a veil.
    return c * (1. + 1.6 * f) + vec3f(.55, .75, 1.) * f * exp(-(sq(x + .25) + sq(y - .15)) / .07) * .8;
  }
  if (lo == tb) {
    c = three(w, lin(0x08090Cu), lin(0x25282Eu), lin(0x5A5F68u)) + top * .35;
    let a = atan2(v.y, v.x) + 1.1 * run();
    if (c2.x > .428) {
      // Grip.
      c *= mix(.40, 1.25, sm(-.4, .5, cos(a * 44.)) ) ;
    } else if (h.nl.z > .6 && c2.x > .33) {
      // A turned lip, and white marks that tell how it turns.
      c += lin(0x7A8088u) * bump(c2.x - .420, .006) * sm(-.6, .9, dot(v, up) / c2.x) * .8;
      let k = abs(fract(a / TAU * 12.) - .5) * TAU / 12. * c2.x;
      c = mix(c, lin(0xE4E6E8u), sm(.010, .005, max(k, abs(c2.x - .375) - .014)) * (1. - m.small));
    } else if (h.nl.z <= .6 && c2.x < .33) { c = mix(c, vec3f(.006), .5); }
  } else if (lo == bt) {
    c = three(w, lin(0x7E0A12u), lin(0xE3262Au), lin(0xFF6A5Cu)); c = mix(c, lin(0xFFC0B4u), top * .55);
  } else if (lo == dl) {
    if (h.nl.y < .5) { c *= mix(.48, 1.08, sm(-.5, .5, cos(atan2(p.z, p.x - .64) * 30.))); }
  } else if (lo == cs) {
    let skin = sat(.5 - (p.y - PLATE) / .006);
    // The cut edge of the plate catches a line of light and shades the leather below.
    c = mix(c, lin(0xF4F6F6u), bump(p.y - PLATE - .016, .008) * .7 * sat(h.nl.z));
    // Fine pebbles, lit from above: the slope of a rough height.
    let at = select(p.xy, p.zy, abs(h.nl.x) > .7) * 105.;
    let grain = noise(at) - noise(at + vec2f(-.35, .60));
    var hide = three(w, lin(0x0F1118u), lin(0x333945u), lin(0x727B8Du));
    hide *= mix(.52, 1.12, sm(-.72, .12, p.y)) * (1. + .50 * grain * (1. - m.small));
    hide *= 1. - .60 * exp(-(PLATE - p.y) / .035);
    // Black things keep a faint light line, and are lifted a little when tiny.
    hide = hide * (1. + .6 * m.small) + lin(0x8A8E94u) * pow(h.edge, 4.) * .12;
    c = mix(c, hide + lin(0xB8BEC8u) * top * .16, skin);
    // The flash: ribbed glass in a dark frame.
    let g = eye(p); let d = box2(g.xy, vec2f(.215, .105), .045);
    if (h.nl.z > .5 && d < .03) {
      let y = p.y - .49; let rib = .5 + .5 * cos(p.x * 150.);
      var l = mix(lin(0x8FA3BEu), lin(0xF3F8FCu), sm(-.10, .10, y + (p.x - LENS.x) * -.25));
      l *= mix(1., .84 + .16 * rib, 1. - m.small);
      l *= mix(1., .62, sm(-.030, .0, d) * sm(-.02, .08, y));
      l = mix(l, vec3f(1., 1., .96), f);
      c = mix(c, lin(0x1E2126u), sat(.5 - (d - .022) / .006)); c = mix(c, l, sat(.5 - d / .006));
    }
    // The red lamp of the self-timer.
    let t = length(p.xy - vec2f(.74, .02)) - .045;
    if (h.nl.z > .5) {
      c *= mix(1., .45, sm(.022, .0, t)); let g2 = length(p.xy - vec2f(.728, .034));
      c = mix(c, mix(lin(0xFF7A5Au), lin(0xA80C16u), sm(.0, .055, g2)), sat(.5 - t / .006));
    }
    c += vec3f(1., .98, .9) * f * exp(-max(d, 0.) / .11) * .45 * sm(.3, .8, h.nl.z);
  }
  return c * mix(dark, vec3f(1), h.ao);
}
