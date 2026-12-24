//! name: Computer mouse
//! char: 🖱️
//! kind: free
//! zoom: .945
//! turn: 0.34
//! idle: 4.0
//! poke: squash=-.4 flip=1.7

const EYE = 6.;
const SIZE = vec2f(.585, .985);     // half width, half length; the buttons lie towards -z
const HIGH = .345;                  // the back above the widest line
const LOW = .165;                   // the belly below it
const HUB = vec3f(0., .185, -.500); // the wheel
const WHEEL = .168;
const HINGE = -.105;                // where the buttons end
fn pulse(a: f32, b: f32) -> f32 { let f = m.flip; return sm(a, a + .05, f) * sm(b, b - .07, f); }
// It darts to the side and comes back.
fn dart() -> f32 { let f = m.flip; return sm(.46, .62, f) * sm(.96, .70, f); }
fn pose() -> mat3x3f { return rz(.015 * m.warm * sin(m.time * 2.)) * rx(1.02) * ry(-.46 - .16 * dart()); }

// The outer form: steep flanks, a long back that falls to the front.
fn hull(p: vec3f) -> f32 {
  let press = .034 * sm(HINGE, -.95, p.z) * mix(pulse(.0, .20), pulse(.20, .42), sm(-.012, .012, p.x));
  let y = p.y + press * step(0., p.y); let z = clamp(p.z, -1.2, 1.2); let top = HIGH * (1. - .16 * z * z + .13 * z);
  let waist = SIZE.x * (1. - .070 * bump(p.z + .10, .42));
  let k = vec3f(waist, select(LOW, top, y > 0.), SIZE.y); let q = abs(vec3f(p.x, y, p.z)) / k;
  let e = vec3f(2.5, 2.1, 2.5); let w = pow(q + 1e-4, e - 1.);
  return (dot(w, q) - 1.) / max(length(w * e / k), 1e-3);
}
// Where the pale shell ends above the dark flank.
fn split(z: f32) -> f32 { return .030 + .075 * sm(-.75, .75, z) + .05 * z * z; }
fn slot(p: vec2f) -> f32 { let q = p - HUB.xz; return length(vec2f(q.x, max(abs(q.y) - .145, 0.))) - .082 - .045 * m.small; }
fn wheel(p: vec3f) -> f32 {
  let q = p - HUB; let r = length(q.yz); let a = atan2(q.y, q.z) + m.phase + 5. * dart();
  let rib = .0055 * cos(a * 30.) * sm(.056, .036, abs(q.x)) * (1. - m.small);
  let d = vec2f(r - WHEEL + rib, abs(q.x) - .056 - .014 * m.small) + .018;
  return length(max(d, vec2f(0))) + min(max(d.x, d.y), 0.) - .018;
}
fn map(p: vec3f) -> f32 {
  let shell = p.y - split(p.z);
  // The flank lies a little deeper than the shell.
  let body = hull(p) + .010 * sm(.004, -.004, shell);
  return min(smax(body, -max(slot(p.xz), .02 - p.y), .012), wheel(p)) ;
}
fn three(w: f32, a: vec3f, b: vec3f, c: vec3f) -> vec3f { return mix(mix(a, b, sm(.0, .55, w)), c, sm(.50, 1., w)); }

fn shade(p: vec3f, nl: vec3f, open: f32, px: f32) -> vec3f {
  let n = to_world(nl); let r = reflect(normalize(vec3f(to_world(p).xy, -EYE)), n); let key = dot(n, normalize(vec3f(-.40, .76, .51)));
  let w = sm(-.45, 1.02, key + .10 * to_world(p).y - .06); let edge = 1. - sat(n.z); let ao = mix(vec3f(.18, .19, .24), vec3f(1), open);
  let sl = slot(p.xz);
  if (wheel(p) < .002) {
    let q = p - HUB; let a = atan2(q.y, q.z);
    let u = dot(normalize(vec2f(q.y, q.z)), normalize(to_local(vec3f(-.2, .55, .80)).yz));
    var c = mix(lin(0x3A3F47u), lin(0xB9C0C9u), sm(.30, .80, u)); c = mix(c, lin(0xF7F9FAu), bump(u - .97, .10));
    let rib = .5 + .5 * cos((a + m.phase + 5. * dart()) * 30.);
    c *= mix(1., mix(1.12, .30, rib), sm(.050, .040, abs(q.x)) * (1. - m.small));
    return c * mix(.5, 1., sm(.02, .09, length(q.yz) * sat(nl.y + .6))) * ao;
  }
  if (sl < .0) { return lin(0x14161Au) * mix(.6, 1., open); }
  let top = p.y - split(p.z);
  if (top < 0.) {
    // Dark rubber: a wide grey sheen, a faint line of light on its turn.
    var c = three(w, lin(0x15171Bu), lin(0x343941u), lin(0x6A717Cu));
    c += lin(0x8A8E94u) * pow(edge, 4.) * .10;
    let g = vec2f(atan2(p.x, p.z) * 60., p.y * 80.);
    c *= 1. + .30 * (noise(g) - noise(g + vec2f(-.35, .6))) * (1. - m.small);
    return c * mix(.30, 1., sm(.0, -.028, top)) * ao;
  }
  // Satin shell.
  var c = three(w, lin(0x485160u), lin(0x9DA6B2u), lin(0xE2E6EBu));
  c = mix(c, lin(0xFBFCFDu), lamp(r, normalize(vec3f(-.66, .50, .56)), vec2f(.080, 1.7), .13) * sm(-.46, -.12, p.z) * .85);
  c = mix(c, lin(0x657184u), pow(edge, 3.) * .70);
  // Its lower lip, a thin line of light.
  c = mix(c, lin(0xF4F7FAu), bump(top - .008, .006) * sm(.9, .2, edge) * .6);
  // Seams: between the buttons and behind them.
  let front = abs(p.x); let back = p.z - HINGE + .10 * p.x * p.x;
  let seam = min(max(front, back), abs(back)) - .0065 - .016 * m.small;
  c = mix(c, lin(0xFFFFFFu), .45 * sm(.008, .003, abs(back - .011)));
  c = mix(c, lin(0x2A2F38u), sat(.5 - seam / px));
  c *= mix(.55, 1., sm(.0, .030, sl)) ;
  return c * ao;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let g0 = at - vec2f(.07, .02) * dart(); let q = vec2f(g0.x * sqrt(s), (g0.y + 1.) / s - 1.) + vec2f(-.012, -.045);
  let o = to_local(vec3f(0, 0, EYE)); let d = to_local(normalize(vec3f(q, -EYE)));
  var t = (HIGH + .06 - o.y) / d.y; let end = (-LOW - .01 - o.y) / d.y; let none = min(i32(m.res), 0);
  var h = 0.; var hit = false;
  for (var i = 0; i < 64 + none; i++) {
    h = map(o + d * t); if (h < .0006) { hit = true; break; }
    t += h * .9; if (t > end) { break; }
  }
  if (!hit || max(abs((o + d * t).x) - SIZE.x, abs((o + d * t).z) - SIZE.y) > .05) { return vec4f(0); }
  let p = o + d * t; var g = vec3f(0); var n = vec3f(0); var ao = 0.; var k = 1.;
  for (var i = 0; i < 8 + none; i++) {
    let c = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    if (i == 4) { n = normalize(g); }
    let far = .008 * f32((i - 3) * (i - 3)) + .004;
    let e = map(p + select(n * far, c * .0007, i < 4));
    if (i < 4) { g += c * e; } else { ao += max(far * .85 - e, 0.) * k; k *= .65; }
  }
  return vec4f(pow(clamp(shade(p, n, sat(1. - 5. * ao), px), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
