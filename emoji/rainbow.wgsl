//! name: Rainbow
//! char: 🌈
//! kind: march
//! zoom: 1.07
//! turn: 0.42
//! idle: 1
//! poke: flip=1.7

const STEP = .9;
const OUTER = .875;     // middle of the red tube
const WIDE = .094;      // from tube to tube
const DEEP = array<u32, 6>(0xB4001Cu, 0xE05400u, 0xEE9E00u, 0x048A20u, 0x0846D0u, 0x400CACu);
const BODY = array<u32, 6>(0xFF1E2Eu, 0xFF8A08u, 0xFFDA10u, 0x1CCB34u, 0x1488FFu, 0x7D2CF2u);
const PALE = array<u32, 6>(0xFFA09Au, 0xFFD592u, 0xFFF9B0u, 0xB0F7A6u, 0xA4DCFFu, 0xCFACFFu);

fn pose() -> mat3x3f { return rz(.018 * m.warm * sin(m.time * 1.2)) * rx(.10) * ry(-.16 + .05 * m.warm * sin(m.time * .8)); }
// A swing that starts when `t` is 0 and dies away.
fn ring(t: f32) -> f32 { return select(0., exp(-t * 5.) * sin(t * 17.), t > 0.) * sat((1. - m.flip) * 6.); }
// The arch stands with its feet a little below the middle and gives when it lands.
fn arch(p: vec3f) -> vec3f { return vec3f(p.x, (p.y + .20) / (1. + .075 * ring((m.flip - .46) * 1.7)), p.z); }
fn across(q: vec3f) -> f32 { return select(abs(q.x), length(q.xy), q.y > 0.); }
fn band(across: f32) -> f32 { return clamp(round((OUTER - across) / WIDE), 0., 5.); }
fn tubes(p: vec3f) -> f32 {
  let q = arch(p); let a = across(q); let i = band(a);
  // The old arch runs off into the right cloud, and close behind it the new one
  // is drawn from the left, the outer bands first.
  let f = sat((m.flip - .022 * i) / .52); let reach = mix(-1.55, 3.75, f * (1.5 - .5 * f * f)) + step(1., f) * 9.;
  let way = select(select(3.1416, 0., q.x < 0.) - q.y * sign(-q.x), atan2(q.y, -q.x), q.y > 0.);
  let past = min(max(way - reach, 0.), max(reach + 1.1 - way, 0.)) * max(a, .3);
  let foot = max(-.30 - q.y, 0.);
  let off = a - OUTER + i * WIDE;
  let d = length(vec3f(off, max(abs(q.z) - .022, 0.), length(vec2f(past, foot)))) - .0505;
  // The next tube may stand where this one is not yet.
  let next = length(vec2f(max(.5 * WIDE - abs(off), 0.) + .015, max(abs(q.z) - .07, 0.)));
  return select(d, min(d, next), m.flip < 1.);
}
// Both clouds at once, folded over the middle; the right one is a little larger.
fn cloud(p: vec3f, k: f32) -> vec2f {
  let side = step(0., p.x); let hit = mix(ring(m.flip * 1.7), ring((m.flip - .40) * 1.7), side);
  let grow = 1. + .04 * side + .10 * hit + .02 * m.warm * sin(m.phase * 1.8 + side * 2.);
  let q = vec3f(abs(p.x) - .665, p.y + .47, p.z - .06);
  let a = q.x - vec4f(-.205, .03, .18, -.01); let b = q.y - vec4f(-.03, .10, -.03, -.09); let c = q.z - vec4f(.03, .02, .0, .10);
  let d = sqrt(a * a + b * b + c * c) - vec4f(.175, .205, .155, .170) * grow;
  let near = min(min(d.x, d.y), min(d.z, d.w));
  return vec2f(near, dot(exp((near - d) / k), vec4f(1.)));
}
fn clouds(p: vec3f) -> f32 {
  let k = mix(.003, .035, sm(-.38, -.62, p.y)); let c = cloud(p, k);
  return smax(c.x - k * log(c.y), -.655 - p.y + .10 * p.z, .10);
}
fn map(p: vec3f) -> f32 { return min(tubes(p), clouds(p)); }

fn shade(h: Hit) -> vec3f {
  let p = h.p;
  if (clouds(p) < tubes(p)) {
    var c = mix(lin(0x92A5BBu), lin(0xC6D2DFu), sm(-.75, -.05, h.key));
    c = mix(c, lin(0xE9EFF6u), sm(-.15, .40, h.key)); c = mix(c, lin(0xFCFDFFu), sm(.32, .88, h.key));
    c = mix(c, c * lin(0xD2DCE7u), sm(-.45, -.68, p.y));
    c = mix(c, lin(0xA3B5C9u), pow(h.edge, 2.5 - 1.2 * m.small) * .7);
    c = mix(c, lin(0x9DB0C6u), sat(cloud(p, .03).y - 1.) * sm(-.58, -.42, p.y) * sm(.75, .20, h.key) * .5);
    return c * mix(lin(0x7F96B2u), vec3f(1), mix(pow(h.ao, 1.2), 1., .5 * m.small));
  }
  let q = arch(p); let a = across(q); let i = i32(band(a));
  let deep = lin(DEEP[i]); let body = lin(BODY[i]); let pale = lin(PALE[i]);
  let out = select(vec3f(sign(q.x), 0., 0.), vec3f(q.xy / max(length(q.xy), .01), 0.), q.y > 0.);
  // u runs over a tube, from its inner side to its outer one.
  let u = dot(h.nl, out); let sky = dot(to_world(out), normalize(vec3f(-.45, .85, .2)));
  // Glass: deep where it turns away, a glow inside on the far side, one long light.
  var c = mix(body, deep, sm(.45, 1., abs(u)) * .85);
  c = mix(c, mix(body, pale, .45), bump(u + .42, .24) * .6);
  let light = mix(.30, 1., sm(-.7, .9, sky));
  c = mix(c, pale, bump(u - .30, .15) * light * (.85 - .35 * m.small));
  c *= mix(.84, 1.04, sm(-.6, .8, q.y));
  let way = atan2(q.y, -q.x); let run = mix(-.7, 3.9, fract(m.phase * .42));
  c = mix(c, mix(pale, vec3f(1), .4), bump(way - run, .26) * m.warm * (.30 + .5 * bump(u - .2, .4)));
  return mix(c * deep / max(body, vec3f(.05)) * .9, c, sat(h.ao * 1.1));
}
