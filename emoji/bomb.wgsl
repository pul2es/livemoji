//! name: Bomb
//! char: 💣
//! kind: free
//! zoom: 1.04
//! turn: 0.30
//! poke: flip=2.1

fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 1.2)) * rx(-.3 * m.look.y); }

// ---- The click: the fuse burns down, the iron swells and shakes, a puff, whole again.
fn burnt() -> f32 { return select(0., sm(0., .34, m.flip) * sm(.98, .74, m.flip), m.flip < 1.); }
fn swell() -> f32 { return sm(.30, .50, m.flip) * sm(.60, .52, m.flip) - .25 * bump(m.flip - .62, .03); }
fn blast() -> f32 { return sat((m.flip - .50) / .42); }
fn lit() -> f32 { return max(sm(.40, .34, m.flip), sm(.95, .99, m.flip)); }

const BALL = vec3f(-.185, -.190, 0);
const RAD = .755;
const AXIS = vec3f(.5030, .7847, .3622);     // where the neck points
const SIDE = vec3f(.8194, -.5718, .1008);    // the fuse bends this way
const TOP = 1.000;                            // from the middle of the ball to the end of the neck
const NECK = .295;
const BEND = .225;                           // radius of the bow of the cord
const STEM = .120;
const LONG = 2.60;                           // its length in radians
fn reach() -> f32 { return mix(LONG, -.55, burnt()); }
// Middle line of the cord; a below 0 is the straight piece in the neck.
fn cord_at(a: f32) -> vec3f {
  let b = max(a, 0.);
  return BALL + AXIS * (TOP + STEM + BEND * sin(b) + min(a, 0.) * BEND) + SIDE * BEND * (1. - cos(b));
}
fn thick() -> f32 { return .040 + .022 * m.small; }
// Distance to the cord, place along it.
fn cord(p: vec3f) -> vec2f {
  let c = p - BALL - AXIS * (TOP + STEM); let u = vec3f(dot(c, SIDE) - BEND, dot(c, AXIS), dot(c, cross(SIDE, AXIS)));
  var a = atan2(u.y, -u.x); if (a < -2.) { a = LONG; }
  if (u.y < 0. && u.x < 0.) { a = u.y / BEND; }
  a = clamp(a, -.6, reach());
  return vec2f(length(p - cord_at(a)) - thick(), a);
}
fn iron(p: vec3f) -> f32 {
  let c = p - BALL; let h = dot(c, AXIS); let r = sqrt(max(dot(c, c) - h * h, 0.));
  let q = vec2f(r - NECK, abs(h - TOP + .19) - .19) + .022;
  let neck = length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - .022;
  return smin(length(c) - RAD * (1. + .060 * swell()), neck, .095);
}
fn map(p: vec3f) -> f32 { return min(iron(p), cord(p).x); }
fn normal(p: vec3f) -> vec3f {
  let e = vec2f(1, -1) * .0008;
  return normalize(e.xyy * map(p + e.xyy) + e.yyx * map(p + e.yyx) + e.yxy * map(p + e.yxy) + e.xxx * map(p + e.xxx));
}

fn metal(p: vec3f, n: vec3f, spark: vec3f) -> vec3f {
  let w = to_world(p); let e = 1. - sat(n.z); let c = p - BALL; let h = dot(c, AXIS); let r = sqrt(max(dot(c, c) - h * h, 0.));
  // Cast iron: blue-black, dull. One broad lamp from the upper left.
  let k = dot(n, normalize(vec3f(-.42, .74, .52)));
  var col = mix(hex(0x101113u), hex(0x25282Cu), sm(-.55, .20, k));
  col = mix(col, hex(0x434B55u), sm(.02, .72, k));
  col = mix(col, hex(0x8D959Cu), pow(sat(dot(n, normalize(vec3f(-.34, .42, .84)))), 9.) * .78);
  // The skin of a casting, felt more than seen.
  col *= 1. + .055 * (noise(p.xy * 34. + p.z * 21.) + noise(p.yx * 71. - p.z * 47.) - 1.) * (1. - m.small) * sat(n.z * 1.6);
  // The lighter line along its edge, brighter above.
  col = mix(col, hex(0x76828Fu), sm(.55 - .15 * m.small, .97, e) * mix(.30 + .35 * m.small, .80, sm(-.5, .7, n.y)));
  // The end of the neck is one flat tone, with a light turned edge and a hole.
  let flat_ = sm(.93, .99, dot(to_local(n), AXIS)) * step(TOP - .05, h);
  col = mix(col, mix(hex(0x4C5661u), hex(0x39414Au), sm(-.2, .2, dot(c, SIDE))), flat_);
  col = mix(col, hex(0x8794A0u), bump(r - NECK + .012, .012) * step(TOP - .06, h) * .75);
  col = mix(col, hex(0x08080Au), sm(.088, .074, r) * flat_);
  // The neck shades the ball below it.
  col *= 1. - .45 * exp(-max(h - .72, 0.) / .035) * sm(.60, .72, h) * (1. - flat_);
  // The spark throws its warm light on what lies near.
  let to = spark - w; let l2 = dot(to, to);
  col += hex(0xFF8A1Cu) * sat(dot(n, normalize(to)) + .10) * .050 / (l2 + .05) * lit();
  col += hex(0xFF3206u) * max(swell(), 0.) * (.02 + .42 * pow(e, 2.) + .6 * sm(.12, .0, r) * step(.5, h));
  return col;
}
fn rope(p: vec3f, n: vec3f, a: f32) -> vec3f {
  let mid = cord_at(a); let o = normalize(p - mid); let along = max(a, 0.); let x = SIDE * -cos(along) + AXIS * sin(along);
  let phi = atan2(dot(o, x), dot(o, cross(SIDE, AXIS)));
  // Two strands wound around each other.
  let turn_ = abs(fract((phi + a * BEND * 42.) / TAU * 2.) - .5) * 2.;
  let k = dot(n, normalize(vec3f(-.42, .74, .52)));
  var c = mix(hex(0x7A4A1Eu), hex(0xC48E4Bu), sm(-.6, .15, k)); c = mix(c, hex(0xF0D09Au), sm(.05, .85, k));
  c *= mix(vec3f(1), mix(vec3f(.62, .50, .38), vec3f(1.04), sm(.0, .62, turn_)), 1. - m.small);
  c = mix(c, hex(0xB9782Cu), .80 * m.small);
  c *= mix(vec3f(.10, .07, .05), vec3f(1), sm(-.46, .06, a));
  // Its end is charred and glows.
  let end = reach() - a;
  c = mix(c, hex(0x2A1408u), sm(.55, .12, end) * lit()); 
  return mix(c, hex(0xFF7A12u), sm(.34, .05, end) * lit());
}
// Premultiplied.
fn over(under: vec4f, c: vec3f, a: f32) -> vec4f { return vec4f(c * a, a) + under * (1. - a); }

// A lively spark: a white heart, thin tapering rays of many lengths, crumbs of fire thrown off.
fn burst(base: vec4f, q: vec2f, px: f32) -> vec4f {
  let r = length(q); let on = lit(); var out = base;
  if (r > .32 || on <= 0.) { return out; }
  let live = max(m.warm, step(m.flip, .4)); let t = m.time;
  out = over(out, hex(0xFFA514u), .62 * on * sq(sat(1. - r / .20)));
  let N = mix(17., 9., m.small); var d = 1e3;
  let a = atan2(q.y, q.x) / TAU * N + .35 + live * .6 * sin(t * 2.3); let id = floor(a);
  for (var i = -1.; i <= 1.; i += 1.) {
    let j = fract((id + i + 20. * N) / N) * N; let rnd = fract(sin(floor(j + .5) * 12.9) * 43.7);
    let long = on * (.090 + .125 * rnd * rnd + live * .040 * sin(t * (19. + 11. * rnd) + j * 2.4)) * (1. + .25 * m.small);
    let w = (a - id - i - .5 - .5 * (rnd - .5)) / N * TAU; let o = vec2f(cos(w), sin(w)) * r;
    d = min(d, max(abs(o.y) - (.0165 + .022 * m.small) * sqrt(sat(1. - max(o.x, 0.) / long)), max(-o.x, o.x - long)) * .95);
    // A crumb on the way out.
    let far = .128 + .115 * fract(rnd * 37. + live * t * 2.2);
    d = min(d, length(o - vec2f(far, (rnd - .2) * .08)) - (.0045 + .0065 * fract(rnd * 91.)) * on * step(rnd, .40) * step(-.15, q.x) + m.small);
  }
  d = min(d, r - (.056 + .040 * m.small) * on);
  var c = mix(hex(0xFFF6B0u), hex(0xFFDF2Eu), sm(.045, .080, r)); c = mix(c, hex(0xFFA60Fu), sm(.075, .125, r)); c = mix(c, hex(0xF0540Au), sm(.13, .23, r));
  c = mix(c, hex(0xFFFFFFu), sm(.056, .022, r) * (1. - .55 * m.small));
  c = mix(c, mix(hex(0xFFD21Au), hex(0xFF8A0Au), sm(.05, .13, r)), .75 * m.small);
  return over(out, c, sat(.5 - d / px) * sat(on * 3.));
}
// The puff: balls of light smoke that grow, rise and thin out, and sparks thrown from it.
fn puff(base: vec4f, q: vec2f, px: f32) -> vec4f {
  let b = blast(); var out = base; if (b <= 0. || b >= 1.) { return out; }
  let go = 1. - pow(1. - b, 3.); let mouth = to_world(BALL + AXIS * TOP).xy; let fade = sm(1., .45, b);
  for (var i = 0; i < 9; i++) {
    let x = f32(i); let w = x * .698 + .3 * sin(x * 5.); let dir = vec2f(cos(w), sin(w));
    let o = mouth + dir * go * (.46 + .08 * sin(x * 2.1)) - vec2f(0, .22 * b * b);
    let d = seg(q, clamp(o, vec2f(-.98), vec2f(.98)), clamp(o - dir * .09 * (1. - b), vec2f(-.98), vec2f(.98))) - .016 * sm(.75, .3, b);
    out = over(out, mix(hex(0xFFF0A0u), hex(0xFF7A10u), sm(.1, .6, b)), sat(.5 - d / px) * step(b, .74));
  }
  for (var i = 0; i < 7; i++) {
    let x = f32(i); let w = x * 2.4 + .4; let far = select(.30, 0., i == 6);
    let o = clamp(mouth + vec2f(cos(w), sin(w) * .8 + .15) * far * max(go, .4), vec2f(-.68), vec2f(.72));
    let r = (.150 + .045 * sin(x * 3.7)) * mix(.45, 1.30, go) * sm(1.25, .6, b) + select(0., .04, i == 6);
    let e = (q - o) / r; let l = dot(e, e); if (l > 1.) { continue; }
    let v = dot(e, normalize(vec2f(-.4, .8))) * .5 + .5;
    let c = mix(hex(0xA9AEB8u), hex(0xFBFAF8u), sm(.05, .8, v));
    out = over(out, mix(c, hex(0xFFC46Au), .8 * sm(.25, .0, b)), sm(1., .72, sqrt(l)) * fade * sm(0., .06, b));
  }
  return out;
}
fn render(at: vec2f, px: f32) -> vec4f {
  var q = squashed(at); q -= vec2f(.020 * sin(m.flip * 190.), .010 * sin(m.flip * 243.)) * max(swell(), 0.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1)); let spark = to_world(cord_at(reach()));
  var t = 0.; var near = false; var h = 1.;
  for (var i = 0; i < 70; i++) {
    h = map(o + d * t); if (h < .0007) { near = true; break; }
    t += h * .95; if (t > 2.6) { break; }
  }
  var out = vec4f(0);
  if (near || (t <= 2.6 && h < .006)) {
    let p = o + d * t; let n = to_world(normal(p)); let c = cord(p);
    var col = vec3f(0);
    if (c.x < iron(p)) { col = rope(p, n, c.y); } else { col = metal(p, n, spark); }
    out = vec4f(clamp(col, vec3f(0), vec3f(1)), 1.);
  }
  out = burst(out, q - spark.xy, px);
  out = puff(out, q, px);
  return out;
}
