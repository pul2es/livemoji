//! name: Silly
//! char: 😜
//! kind: face
//! turn: 0.40
//! poke: squash=-2.0 hop=2 act=9

fn fun() -> f32 { return clamp(m.act, -.35, .8); }
fn pose() -> mat3x3f { return rz(-.07 - .34 * fun() + .03 * m.warm * sin(m.time * 1.2)); }

const EYE = vec2f(-.355, .165);
const WINK = vec2f(.370, .150);
fn feat(p: vec2f) -> f32 {
  let j = fun();
  if (p.y < -.06) { return mouth(p) - .008 * m.small; }
  // The brow on the left is high, the other one low over the wink; one arc draws the nearest stroke.
  let l = p.x < 0.; let low = !l && p.y < .30 + .34 * (p.x - .20) * (.40 - p.x);
  var c = select(vec2f(.385, .180 - .03 * j), vec2f(-.375, .235 + .07 * j), l); var k = select(vec4f(.300, .55, .18, .042), vec4f(.310, .52, -.10, .040), l);
  if (low) { c = WINK - vec2f(0, .190); k = vec4f(.222, 1.0 + .08 * j, -.05, .052); }
  return min(arc(p, c, k.x, k.y, k.z, k.w, select(.014, .038, low)), mouth(p)) - .008 * m.small;
}
fn mouth(p: vec2f) -> f32 {
  let j = max(fun(), 0.); let r = vec2f(.480, .405 + .05 * j);
  let o = ellipse(p - vec2f(0, -.190), r);
  return smax(o, p.y - (-.190 + .20 * p.x * p.x), .085);
}

// ---- The tongue lies on the face as a thick solid: p on the face, h above it.
var<private> sway: f32;    // how far its tip is to the side
var<private> tip: f32;     // how far down it reaches
fn swing(y: f32) -> f32 {
  let k = sat((-.34 - y) / .42);
  return k * k * sway;
}
fn teeth(p: vec2f) -> f32 { return smax(mouth(p) + .014, -(p.y - (-.312 + .20 * p.x * p.x)), .025); }
fn tongue(p: vec2f, h: f32) -> f32 {
  let x = p.x - .035 - swing(p.y); let y = clamp(p.y, tip, -.34);
  let k = sm(-.30, tip, y);
  let w = mix(.205, .240, k) + .012 * m.small;
  let q = vec3f(x, p.y - y, h * 1.45);
  // A groove down the middle that runs out before the tip.
  let groove = .030 * exp(-sq(x / .026)) * sm(tip - .10, tip + .06, p.y) * (1. - m.small);
  return length(q) - w + groove;
}
fn lick(col: vec3f, s: Skin, clip: f32) -> vec3f {
  let steps = 18 + min(i32(m.res), 0);   // not unrolled, it compiles faster
  var h = .175; var near = 1e3; var d = 0.;
  let k = .68 / sqrt(1. + dot(s.par, s.par));
  for (var i = 0; i < steps; i++) {
    d = tongue(s.f - s.par * h, h); near = min(near, d);
    if (d < .0008 || h <= 0.) { break; }
    h = max(h - d * k, 0.);
  }
  let a = sat(1. - (near - .001) / s.px) * clip;
  if (a <= 0.) { return col; }
  let f = s.f - s.par * h;
  var g = vec3f(-tongue(f, h)); let axes = 3 + min(i32(m.res), 0);
  for (var i = 0; i < axes; i++) { let k = vec3f(f32(i == 0), f32(i == 1), f32(i == 2)); g += k * tongue(f + k.xy * .003, h + k.z * .003); }
  let up = vec3f(s.f, sqrt(max(1. - dot(s.f, s.f), 0.))); let side = vec3f(g.xy, 0.);
  let n = to_world(normalize(side - up * dot(side, up) + up * max(g.z, 0.)));
  let edge = 1. - sat(n.z); let x = f.x - .035 - swing(f.y);
  // Pink, lightest on the bend, cold and deep at the sides and under the tip.
  var c = mix(hex(0xEE3F74u), hex(0xFF749Bu), sm(-.75, .30, n.y));
  c = mix(c, hex(0xFF9DBAu), bump(f.y - tip - .015, .095) * sm(.62, .15, edge) * .75);
  c = mix(c, hex(0xB80F4Au), sm(.42 - .12 * n.x, .95, edge) * .82);
  c = mix(c, hex(0xFF86ACu), sm(-.40, -.80, n.y) * sm(.95, .60, edge) * .35);
  c = mix(c, hex(0xC41C54u), exp(-sq(x / .017)) * sm(tip - .06, tip + .10, f.y) * .60 * (1. - m.small));
  // Deep in the mouth it is dark, darkest under the teeth.
  c = mix(c, hex(0x97143Au), sm(-.50, -.30, f.y) * .66);
  c = mix(c, hex(0x5A0A20u), sm(.055, .0, teeth(s.f + s.par * .022)) * .60);
  let t = vec2f(x, f.y - tip) - to_local(vec3f(-.03, .06, 0)).xy;
  let l = turn2(t - vec2f(-.112, .035), 1.05);
  c = mix(c, hex(0xFFD3E0u), sm(1.25, .0, length(vec2f(l.x, l.y + 2.6 * l.x * l.x) / vec2f(.082, .030))) * .85);
  return mix(col, c, a);
}

fn paint(s: Skin) -> vec3f {
  sway = .085 * m.warm * sin(m.time * 7.) + .22 * m.act * sin(m.time * 15.);
  // Looking down it shortens, to stay on the head.
  tip = -.585 + .20 * max(m.look.y, 0.) - .10 * clamp(m.act, -.5, .6) - .02 * m.warm * sin(m.time * 3.5);
  let f = s.f; let j = fun();
  // Thin strokes are shallower than the mouth.
  var t = s; t.par *= mix(.3, 1., sm(-.04, -.12, f.y));
  let hole = press(blush(s.col, f, .45 + .2 * j), t); var col = hole.col * (1. - .24 * m.small * hole.inside);
  if (hole.inside > 0. && f.y < .0) {
    var c = mix(hex(0x451005u), hex(0x8A3412u), sm(-.28, -.62, f.y));
    let tf = f + s.par * .022;
    let te = teeth(tf);
    c = mix(c, c * .50, sm(.060, 0., te));
    // Enamel: shaded by the lip above and towards the corners, a cool edge below.
    var w = mix(hex(0xCDD0D4u), hex(0xFBFBFAu), sm(.0, .055, -mouth(tf + s.up * .018)));
    w = mix(hex(0xD3D6DAu), w, sat(sm(.0, .030, -te) * .75 + .25 + .5 * m.small));
    c = mix(c, w, sat(.5 - te / s.px));
    col = mix(col, c, hole.inside * sat(.5 - (mouth(f) + .010) / s.px));
  }

  // The wide eye: a white ball in the skin.
  let e = f - EYE; let er = (.236 + .03 * m.small) * (1. + .16 * j);
  let ball = length(e) - er;
  if (ball < .10) {
    col = mix(col, hex(0xC76A08u), sm(.075, -.01, ball) * mix(.25, .65, sm(-.15, .15, dot(e, s.up))));
    col = mix(col, hex(0xFFF06Au), sm(.035, .0, ball) * sm(.0, -.2, dot(e, s.up)) * .7);
    var c = mix(hex(0xFCFCFBu), hex(0x9A9CA6u), pow(sm(-.105, .004, ball), 1.4) * mix(.55, 1., sm(-.12, .2, e.y)));
    let gaze = vec2f(sin(m.look.x), -sin(m.look.y)) * .17 + vec2f(.030, -.022);
    let i = (e - gaze) / (1. - .14 * j); let ir = length(i);
    var ic = mix(hex(0x9A4E1Cu), hex(0x4A2009u), sm(-.10, .09, i.y));
    ic = mix(ic, hex(0x2A1005u), sm(.095, .128, ir) * .85);
    ic = mix(ic, hex(0x160803u), sat(.5 - (ir - .074 - .04 * m.small) / s.px));
    c = mix(c, ic, sat(.5 - (ir - .128 - .012 * m.small) / s.px));
    c = mix(c, vec3f(1), sat(.5 - (length(i - vec2f(-.040, .048)) - .034) / s.px) * (1. - .8 * m.small));
    c = mix(c, hex(0xE9A873u), sat(.5 - (length(i - vec2f(.040, -.050)) - .016) / s.px) * .8 * (1. - m.small));
    col = mix(col, c, sat(.5 - ball / s.px));
  }

  // The tongue comes from under the teeth and throws a shadow on the chin.
  let clip = max(sat(.5 - (mouth(f) + .010) / s.px), sm(-.40, -.45, f.y)) * sat(.5 + teeth(f + s.par * .022) / s.px);
  let sh = tongue(f + s.up * .040, 0.);
  col = mix(col, hex(0xC85E08u), sm(.065, -.05, sh) * .62 * sm(-.02, .02, mouth(f)) * sm(-.30, -.42, f.y));
  return lick(col, s, clip);
}
