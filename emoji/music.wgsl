//! name: Musical notes
//! char: 🎵
//! kind: march
//! zoom: 1.07
//! turn: 0.42
//! idle: 1
//! poke: squash=-1.0 flip=1.5

const STEP = .85;
const LEFT = -.36;      // the stems
const RIGHT = .72;
const LOW = -.72;       // middle of the left head
const RISE = .20;       // the beam climbs by this for each unit to the right
fn pose() -> mat3x3f {
  // Two sways to the bar, with a short rest at each end.
  let b = sin(m.time * 4.4); let beat = b * (1.5 - .5 * b * b);
  return rz(.10 * m.warm * beat) * rx(.16) * ry(-.20 + .10 * m.warm * beat);
}
// The heads hop one after the other and pull their stem along.
fn hop(k: f32) -> f32 {
  let t = m.flip * 2. - k; let u = fract(t); let on = step(0., t) * step(t, .999);
  let two = u * 2.; let v = fract(two);
  return on * 4. * v * (1. - v) * mix(.25, .11, step(1., two));
}
fn thick() -> f32 { return .056 + .024 * m.small; }
fn high(side: f32) -> f32 { return LOW + select(hop(0.), RISE * (RIGHT - LEFT) + hop(1.), side > 0.); }
// A head from its middle: an egg on a slant.
fn at_head(p: vec3f) -> vec3f {
  let s = p.x - .5 * (LEFT + RIGHT) + .10;
  return vec3f(turn2(p.xy - vec2f(select(LEFT, RIGHT, s > 0.) - .224, high(s)), -.38), p.z);
}
fn egg() -> vec3f { return vec3f(.330, .238, .215) * (1. + .10 * m.small); }
fn head(p: vec3f) -> f32 { return ellipsoid(at_head(p), egg()); }
// Stems and beam are one frame: a slanted board with a round-cornered window that is open below.
fn frame(p: vec3f) -> f32 {
  let r = thick(); let x = p.x - .5 * (LEFT + RIGHT); let half = .5 * (RIGHT - LEFT); let y = p.y - RISE * p.x;
  let out = max(abs(x) - half - r, (y - .83) * .98);
  let win = box2(vec2f(x, y - .52 + 1.5 + .03 * m.small), vec2f(half - r, 1.5), .09) * .97;
  let e = .050; let w = vec2f(smax(smax(out, -win, .02), high(x) + .10 - p.y, .14), abs(p.z) - r) + e;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
fn map(p: vec3f) -> f32 { return smin(head(p), frame(p), .10); }
fn shade(h: Hit) -> vec3f {
  let p = h.p; let up = h.n.y;
  // Black lacquer: a cool sky fades down into black, a dim warm floor comes back below.
  var c = mix(lin(0x0A0B0Fu), lin(0x222832u), sm(-.45, .30, up));
  c = mix(c, lin(0x56616Fu), sm(.10, .75, up)); c = mix(c, lin(0x9AA7B8u), sm(.62, .98, up) * .7);
  c = mix(c, lin(0x574B48u), bump(up + .72, .20) * .55);
  let a = head(p); let b = frame(p); let ball = sm(.03, -.03, a - b);
  if (ball > .0) {
    let q = at_head(p); let g = q / (egg() * egg()); let n = to_world(normalize(vec3f(turn2(g.xy, .38), g.z)));
    let win = lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.40, .74, .55)), vec2f(.60, .13), .20);
    c = mix(c, lin(0xC3D0DEu), win * .9 * ball);
  }
  // The board is dark, with the sky lying along its upper edge and a sheet of light across it.
  let y = p.y - RISE * p.x; let plain = sm(.70, .97, h.nl.z) * (1. - ball);
  var flat_ = mix(lin(0x0E0F13u), lin(0x1E232Bu), sm(-.6, .3, y));
  flat_ = mix(flat_, lin(0x5C6878u), sq(sm(.56, .84, y)));
  let slide = p.x + .02 - .45 * (y - .7) + 1.4 * (to_world(vec3f(0, 0, 1)).x + .2);
  flat_ = mix(flat_, lin(0x7D8B9Eu), sm(.0, .015, slide) * sm(.42, .05, slide) * sm(.44, .80, y) * .42);
  c = mix(c, flat_, plain);
  c = mix(c, lin(0x8E9BABu), bump(h.n.x + .60, .20) * (1. - ball) * (1. - plain) * .8);
  c = mix(c, lin(0xD3DCE7u), bump(h.nl.y - .62, .26) * sm(.78, .82, y) * .85);
  // Lighter at the rim, or it would vanish on a dark ground.
  c = mix(c, lin(0xB4C0CEu), pow(h.edge, 2.5) * mix(.45, .95, sm(-.5, .6, up)));
  c = mix(c, lin(0x5F6A78u), .47 * m.small);
  return c * mix(.5, 1., h.ao);
}
