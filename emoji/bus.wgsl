//! name: Bus
//! char: 🚌
//! kind: free
//! zoom: 1.15
//! turn: 0.36
//! idle: 5
//! poke: squash=-1.1 hop=.5 act=2.6 flip=2.2

const STEP = .88;
const AXLE = vec2f(.555, -.505);
const TYRE = .205;
fn pose() -> mat3x3f { return ry(.40) * rx(.05); }

// The click: it dips back, drives a little forward (to the left), waits with the door open, rolls home.
fn leap() -> f32 { let f = m.flip; return .02 * sm(0., .08, f) - .07 * sm(.08, .30, f) + .05 * sm(.74, 1., f); }
fn flash() -> f32 { let f = m.flip; return sm(.06, .09, f) * sm(.19, .16, f) + sm(.22, .25, f) * sm(.38, .33, f); }
fn ajar() -> f32 { let f = m.flip; return sm(.30, .44, f) * sm(.76, .62, f); }
var<private> ride: vec3f;
// The body rides on springs above the wheels.
fn sprung(p: vec3f) -> vec3f {
  if (ride.z == 0.) {
    ride = vec3f(.008 * m.warm * sin(m.time * 8.3), .010 * m.warm * sin(m.time * 5.7) - .022 * m.act, 1.);
  }
  let y = p.y + .5 - ride.x;
  return vec3f(p.x - ride.y * y, y + ride.y * p.x - .5, p.z);
}
// The body from the side: a box with a raked screen and a rounded roof.
fn side(p: vec2f) -> f32 {
  let lean = .14 * max(p.y + .02, 0.) + .05 * sq(min(p.y + .1, 0.));
  let x = select(p.x, p.x + .0 - lean, p.x < 0.);
  let q = abs(vec2f(x, p.y - .035)) - vec2f(.925, .605) + .15;
  return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - .15;
}
fn wide(y: f32) -> f32 { return .434 - .062 * max(y + .095, 0.) - .10 * max(-.095 - y, 0.); }
fn lamp_at(p: vec3f) -> vec3f { return vec3f(abs(p.z) - .285, p.y + .205, p.x + .915); }
fn mirror(p: vec3f) -> f32 {
  return min(box3(p + vec3f(.925, -.21, -.465), vec3f(.028, .085, .038), .022), capsule(p, vec3f(-.80, .34, .37), vec3f(-.92, .28, .465), .012));
}
fn map(at: vec3f) -> f32 {
  let p = sprung(at); let z = abs(p.z);
  let w = vec2f(abs(at.x) - AXLE.x, at.y - AXLE.y); let r = length(w);
  var body = smax(side(p.xy), z - wide(p.y), .13);
  // Lips round the wheels.
  body = min(body, smax(body - .012, abs(r - .240) - .015, .012));
  body = min(body, box3(p - vec3f(.22, .64, 0.), vec3f(.36, .055, .24), .035));
  // Bumpers.
  body = min(body, box3(vec3f(abs(p.x) - .90, p.y + .415, p.z), vec3f(.065, .055, .40), .035));
  let l = lamp_at(p);
  body = min(body, cyl(l.xzy, .078, .036, .018));
  let hole = max(r - TYRE - select(-.02, .020, p.z > 0.), .12 - z);
  body = smax(body, -hole, .012);
  // Mirrors on short arms.
  body = min(body, mirror(vec3f(p.xy, z)));
  let t = vec2f(r - TYRE, abs(z - .30) - .10 + .03 * sm(.140, .125, r)) + .035;
  return min(body, length(max(t, vec2f(0))) + min(max(t.x, t.y), 0.) - .035);
}

fn four(v: f32, a: vec4f, b: vec4f) -> vec4f { let t = clamp((v - a) / (b - a), vec4f(0), vec4f(1)); return t * t * (3. - 2. * t); }
// Yellow lacquer from its deep foot (0) to its light (1).
fn lacquer(v: f32) -> vec3f {
  let k = four(v, vec4f(.0, .20, .46, .74), vec4f(.28, .52, .78, 1.05));
  return mix(mix(mix(mix(lin(0x7A3202u), lin(0xC46A02u), k.x), lin(0xF3A406u), k.y), lin(0xFFC81Eu), k.z), lin(0xFFE77Au), k.w);
}
fn cream(v: f32) -> vec3f { return mix(mix(lin(0xA08A5Eu), lin(0xE6D9B4u), sm(.1, .55, v)), lin(0xFBF5E0u), sm(.5, 1., v)); }
fn bright(u: f32) -> vec3f {
  let k = four(u, vec4f(-1.1, -.35, .55, 0.), vec4f(-.1, .45, 1.1, 1.));
  return mix(mix(mix(lin(0x5A6068u), lin(0xB9C0C8u), k.x), lin(0xF8FAFBu), k.y), lin(0xC3CBD4u), k.z);
}
fn pane(p: vec2f, x0: f32, x1: f32, y0: f32, y1: f32) -> f32 { return box2(p - .5 * vec2f(x0 + x1, y0 + y1), .5 * vec2f(x1 - x0, y1 - y0), .045); }
fn shade(at: vec3f, nl: vec3f, n: vec3f, ao: f32, e: f32) -> vec3f {
  let p = sprung(at); let z = abs(p.z); let fine = 1. - m.small;
  let w = vec2f(abs(at.x) - AXLE.x, at.y - AXLE.y); let r = length(w); let wheel = r < TYRE + .004;
  let flank = sm(.6, .8, abs(nl.z)); let front = sm(.6, .8, -nl.x); let rear = sm(.6, .8, nl.x);
  // What is screwed on stands out of the body.
  let l = lamp_at(p); let lr = length(l.xy);
  let added = smax(side(p.xy), z - wide(p.y), .13) > .002 && p.y < .5; let lamp_on = added && lr < .0795;
  // Lacquer: the crease parts a lighter upper plane from a deeper lower one.
  let crease = p.y + .095;
  let v = .60 + .38 * n.y + .10 * front - .12 * rear + .16 * p.y + .10 * sm(-.004, .004, crease) - .55 * (1. - ao) - .28 * sm(.45, .95, n.x) - .22 * sm(-.25, -.5, p.y);
  var c = lacquer(v);
  c = mix(c, lin(0xFFEFA0u), .75 * bump(crease - .006, .008) * max(flank, front * .6) * fine);
  // The roof is cream, parted by a gutter.
  let gutter = p.y - .485;
  c = mix(c, cream(.62 + .45 * n.y - .3 * sm(.4, .95, n.x) - .5 * (1. - ao)), sat(.5 + gutter / e));
  c *= 1. - .45 * bump(gutter + .010, .010) * step(gutter, 0.);
  c = mix(c, lin(0xFFFDF0u), .6 * bump(gutter - .012, .007) * fine);

  // The door: two leaves that slide into the wall.
  let q = p.xy; let little = m.small > .5; let slide = ajar();
  let door = select(1., box2(q - vec2f(-.08, -.005), vec2f(.195, .430), .05), flank > .5 && !little);
  let gap = abs(q.x + .08) - .170 * slide;
  c = mix(c, lin(0x15171Au), sat(.5 - (abs(door - .006) - .008) / e));
  // Glass: windows of the side, the door, the screens.
  var g = min(min(pane(q, -.79 + .14 * max(q.y, 0.), -.335, .06, .425), pane(q, .175, .475, .06, .425)), pane(q, .515, .815, .06, .425));
  g = min(g, select(max(pane(vec2f(gap, q.y), .035, .159, -.265, .365), door + .017), pane(q, -.255, .095, .06, .425), little));
  g = select(1., g, flank > .5);
  g = select(g, box2(vec2f(p.z, q.y - .225), vec2f(.325, .20), .07), front > .5);
  g = select(g, box2(vec2f(p.z, q.y - .26), vec2f(.28, .15), .06), rear > .5);
  let k = four(q.y, vec4f(.02 - .27 * step(door, 0.), .26, 0., 0.), vec4f(.30, .46, 1., 1.));
  var glass = mix(mix(lin(0x12303Eu), lin(0x2B6478u), k.x), lin(0x6FA9B6u), k.y);
  // One sky mirrored in all of them.
  let one = select(p.x, p.z * 1.1, front > .5) - .55 * q.y;
  let sky = abs(vec4f(one) + vec4f(.60, -.20, -.54, .22)) - vec4f(.07, .055, .055, .05);
  glass = mix(glass, lin(0xCFEDEFu), .24 * sat(.5 - min(min(sky.x, sky.y), min(sky.z, sky.w)) / e));
  glass *= 1. - .45 * sm(-.04, .0, g) * sm(.28, .44, q.y);
  c = mix(mix(c, lin(0x15171Au), sat(.5 - (g - .017) / e)), glass, sat(.5 - g / e));
  if (door < .0) {
    // A steel grip on each leaf, and behind them two steps and a yellow pole.
    c = mix(c, bright((gap - .017) * 130.), sat(.5 - (seg(vec2f(gap, q.y), vec2f(.017, -.14), vec2f(.017, .06)) - .0065) / e));
    c = mix(c, lin(0x120C0Au), .8 * bump(gap, .006) * step(slide, .02));
    let s = p + to_local(vec3f(0, 0, -1)) * .10; let step_at = (s.y + .44) / .10;
    var room = mix(lin(0x2A2320u), lin(0x6A5238u), sm(.45, -.1, s.y));
    room = mix(room, mix(lin(0x3A3A3Cu), lin(0x9A9A98u), sm(.25, .95, fract(step_at))), step(step_at, 2.));
    room = mix(room, lin(0xF0C52Cu), sat(.5 - (abs(s.x + .08) - .008) / e) * step(2., step_at));
    c = mix(c, room * mix(.5, 1., sm(0., .05, -door)), sat(.5 + (gap - .003) / -e));
  }

  // Lamps: amber above, red behind.
  let mark = box2(vec2f(abs(p.x) - .72, q.y - .545), vec2f(.05, .022), .012);
  c = mix(mix(c, lin(0x6A3A08u), sat(.5 - (mark - .008) / e) * flank), mix(lin(0xE86A04u), lin(0xFFB43Au), sm(.52, .565, q.y)), sat(.5 - mark / e) * flank);
  let tail = box2(vec2f(z - .33, q.y + .16), vec2f(.045, .09), .03);
  c = mix(c, mix(lin(0x8A0612u), lin(0xF0402Cu), sm(-.25, -.07, q.y)), sat(.5 - tail / e) * rear);
  // The sign above the screen.
  let sign_at = box2(vec2f(p.z, q.y - .55), vec2f(.24, .052), .02);
  c = mix(c, lin(0x14161Au), sat(.5 - sign_at / e) * step(nl.x, -.4));
  // Line 24, seven dots wide and five high.
  let cell = vec2f(p.z, .55 - q.y) / vec2f(.026, .0155) + vec2f(3.5, 2.5); let at_dot = vec2u(clamp(cell, vec2f(0), vec2f(6., 4.)));
  let rows = array<u32, 5>(0x75u, 0x15u, 0x77u, 0x41u, 0x71u);
  let dot_on = f32((rows[at_dot.y] >> (6u - at_dot.x)) & 1u) * step(box2(cell - vec2f(3.5, 2.5), vec2f(3.5, 2.5), 0.), 0.) * step(nl.x, -.4);
  c = mix(c, lin(0xFFB03Au), sat(.5 - (length(fract(cell) - .5) - .44) * .0165 / e) * dot_on * fine);

  // Rubber: bumpers, skirt, lips of the wheel arches, mirrors.
  let arch = max(sat(.5 - (r - .257) / e), sat(.5 - (q.y + .505) / e));
  let well = max(step(r, TYRE + .018), sm(-.5, -.8, nl.y));
  let dark = mix(mix(lin(0x1B1C1Fu), lin(0x6A6E75u), sm(-.1, .95, n.y + .3 * n.z - .1)), lin(0x0E0E10u), well * arch);
  c = mix(c, dark, max(f32(added && !lamp_on), arch));

  // Tyres.
  let lit = dot(vec2f(at.x - AXLE.x * sign(at.x), w.y), vec2f(-.47, .88));
  let rubber = mix(lin(0x17181Au), lin(0x3E4044u), sm(-.11, .22, w.y)) + lin(0x7A7E84u) * .8 * sm(.04, .18, lit) * bump(r - .180, .011);
  c = select(c, rubber * mix(.45, 1., sm(TYRE, TYRE - .026, r)), wheel);
  // Steel wheels with eight nuts and a domed cap; rings of the lamps.
  let disc = sat(.5 - (r - .128 + .012 * m.small) / e) * step(.30, abs(at.z));
  let cap = sat(.5 - (r - .050) / e);
  var u = mix(-lit * 10. - .1, lit * 10., sm(.100, .108, r)); u = mix(u, lit * 16., cap);
  u = select(u, l.y * 14., lamp_on);
  let metal = select(f32(lamp_on), disc, wheel);
  c = mix(c, bright(u), metal);
  let a = turn2(vec2f(at.x - AXLE.x * sign(at.x), w.y), leap() / TYRE - m.phase);
  var o = abs(a); o = select(o, o.yx, o.y > o.x); 
  let nut = length(o - .076 * vec2f(.9239, .3827)) - .0115;
  c = select(c, mix(c, lin(0x3A3E44u), sat(.5 - nut / e) * fine) * (1. - .5 * disc * bump(r - .054, .006)), wheel);
  var lens = mix(lin(0x9DB2BEu), lin(0xEAF2F5u), sm(-.05, .05, l.y));
  lens = mix(lens, mix(lin(0xFFC93Cu), lin(0xFFF6C0u), sm(.06, .0, lr)), sat(flash()));
  return mix(c, lens, sat(.5 - (lr - .058) / e) * f32(lamp_on)) * (1. - .35 * f32(lamp_on) * bump(lr - .059, .005));
}

fn start_at(q: vec2f) -> vec3f { return to_local(vec3f(q.x * sqrt(m.squash), (q.y + 1.) / m.squash - 1., 1.6)) - vec3f(leap(), 0., 0.); }
fn render(at: vec2f, px: f32) -> vec4f {
  let d = to_local(vec3f(0, 0, -1)); let n = i32(m.grid);
  var t = spot.start; var q = 1.;
  // The rays of one pixel share most of their way: the first goes it once as a beam (0), then each its own (1).
  for (var k = select(1, 0, t < 0.); k < 2; k++) {
    let beam = k == 0; let o = start_at(select(at, spot.at, beam)); let r = select(0., spot.r * 1.1, beam);
    t = max(t, .3);
    for (var i = 0; i < 90 + n; i++) {
      q = map(o + d * t) - r;
      if (q < .0006 || t > 3.) { break; }
      t += max(q * STEP, .0025);
    }
    if (beam) { spot.start = t; }
  }
  if (t > 3. || q > .008) { return vec4f(0); }
  let p = start_at(at) + d * t;
  // Four looks around for the slope, then four outwards for the shade of corners.
  var g = vec3f(0); var nl = g; var ao = 0.;
  for (var i = 0; i < 7 + min(n, 1); i++) {
    if (i == 4) { nl = normalize(g); }
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    let l = .013 * sq(f32(i) - 3.) + .01;
    let h = map(p + select(nl * l, c * .0007, i < 4));
    g += c * h * f32(i < 4); ao += max(l - h, 0.) * f32(i > 3) * (1.35 - .27 * f32(i - 3));
  }
  let c = shade(p, nl, to_world(nl), sat(1. - 3.4 * ao), px * f32(n));
  return vec4f(pow(clamp(c, vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
