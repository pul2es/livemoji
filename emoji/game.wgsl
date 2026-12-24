//! name: Game controller
//! char: 🎮
//! kind: free
//! zoom: 1.04
//! turn: 0.34
//! poke: hop=.7 squash=-.5 flip=1.9

const STEP = .80;
const DISH = vec3f(.485, .300, .258);   // middle and radius of the two round fields
const STICK = vec3f(.232, -.050, .148);
fn pose() -> mat3x3f { return rz(.016 * m.warm * sin(m.time * 1.7) + .030 * rumble() * sin(m.flip * 190.)) * rx(.13); }
// Four buttons go down one after the other, then the motors run.
fn rumble() -> f32 { return sm(.50, .58, m.flip) * sm(.96, .70, m.flip); }
fn down(i: f32) -> f32 { let t = (m.flip - .04 - .125 * i) / .14; return sm(.0, .35, t) * sm(1., .55, t); }

const GRIP = vec4f(.570, .235, .772, -.585); const G1 = .415; const G2 = .178;
fn outline(p: vec2f) -> f32 {
  let x = abs(p.x);
  let core = box2(vec2f(x, p.y - .205), vec2f(.66, .450), .28);
  // A grip: a drop with two round ends.
  let u = vec2f(.2392, -.9710); let l = .8445; let s = (G1 - G2) / l; let c = .9598;
  let q = vec2f(x, p.y) - GRIP.xy; let y = dot(q, u); let w = abs(q.x * u.y - q.y * u.x);
  let k = clamp(y * c - w * s, 0., c * l) / c;
  let side = w * c + y * s - G1;
  let d = select(select(side, length(vec2f(w, y - l)) - G2, k >= l), length(q) - G1, k <= 0.);
  return smin(core, d, .18);
}
fn slab(d: f32, z: f32, e: f32) -> f32 {
  let w = vec2f(d, z) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
// The shell; its front swells at the grips and is sunk under the pads and the sticks.
fn body(p: vec3f) -> f32 {
  let q = vec2f(abs(p.x), p.y);
  let h = .150 + .08 * sm(.10, -.45, p.y) * sm(.25, .7, q.x)
    - .040 * sm(.014, -.014, length(q - DISH.xy) - DISH.z) - .085 * sm(.014, -.014, length(q - STICK.xy) - STICK.z);
  return slab(outline(p.xy), abs(p.z) - h, .140);
}
fn shoulder(p: vec3f) -> f32 { return slab(box2(vec2f(abs(p.x) - .550, p.y - .560), vec2f(.235, .150), .10), abs(p.z + .06) - .09, .05); }
// On a stick: from its pivot, leaning after the mouse.
fn on_stick(p: vec3f) -> vec3f {
  let q = p - vec3f(select(-STICK.x, STICK.x, p.x > 0.), STICK.y, .02);
  let a = vec2f(.9, -.9) * m.look + .10 * m.warm * vec2f(sin(m.time * 1.9), sin(m.time * 1.4));
  return vec3f(q.xy - a * q.z, q.z + dot(a, q.xy));
}
fn stick(q: vec3f) -> f32 {
  let r = length(q.xy);
  let cap = smax(slab(r - .122 - .012 * m.small, abs(q.z - .215) - .034, .020), .30 - length(vec2f(r, q.z - .518)), .012);
  return min(cap, length(vec2f(r, q.z - .05)) - .110);
}
fn cross_(p: vec3f) -> f32 {
  let q = p.xy - vec2f(-DISH.x, DISH.y); let a = abs(q);
  let arm = box2(vec2f(max(a.x, a.y), min(a.x, a.y)), vec2f(.176, .058 + .012 * m.small), .016);
  return slab(arm, abs(p.z - .100) - .062 + .16 * max(.13 - length(q), 0.), .016);
}
// The nearest of the four buttons: 0 top, 1 right, 2 below, 3 left.
fn which(q: vec2f) -> f32 { return select(select(3., 1., q.x > 0.), select(2., 0., q.y > 0.), abs(q.y) > abs(q.x)); }
fn on_button(q: vec2f) -> vec2f { let a = abs(q); return select(vec2f(a.x - .125, q.y), vec2f(q.x, a.y - .125), a.y > a.x); }
fn button(p: vec3f) -> f32 {
  let q = p.xy - DISH.xy; let r = length(on_button(q)); 
  return slab(r - .073 - .010 * m.small, abs(p.z - .100 + .035 * down(which(q))) - .066 + 4. * r * r, .016);
}
fn map(p: vec3f) -> f32 {
  let k = select(cross_(p), button(p), p.x > 0.);
  return min(min(body(p), shoulder(p)), min(stick(on_stick(p)), k));
}
struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32 }
const KEY = vec3f(-.40, .76, .51);
// How far a beam of radius r is free.
fn way(o: vec3f, d: vec3f, t0: f32, r: f32, steps: i32) -> vec2f {
  var t = t0; var h = 0.;
  for (var i = 0; i < steps; i++) {
    h = map(o + d * t); if (h * STEP - r < .0005 + r * .5) { break; }
    t += h * STEP - r; if (t > 3.5) { break; }
  }
  return vec2f(t, h);
}
// The same as kind `march`, but with the field written out only three times, for the compiler.
fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let o = to_local(vec3f(q, 1.6)); let d = to_local(vec3f(0, 0, -1));
  if (spot.start < 0.) {
    let s = m.squash; let mid = vec2f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1.);
    spot.start = way(to_local(vec3f(mid, 1.6)), d, 0., spot.r * max(sqrt(s), 1. / s), 50).x;
  }
  if (spot.start > 3.5) { return vec4f(0); }
  let w = way(o, d, spot.start, 0., 100);
  if (w.x > 3.5 || w.y > .01) { return vec4f(0); }
  // Four looks around for the slope, five outwards for the shade in corners.
  let p = o + d * w.x; var nl = vec3f(0); var shut = 0.; var k = 1.;
  for (var i = 0; i < 9 + min(i32(m.res), 0); i++) {
    if (i < 4) {
      let e = vec3f(select(-1., 1., i == 0 || i == 3), select(-1., 1., i == 2 || i == 3), select(-1., 1., i == 1 || i == 3));
      nl += e * map(p + e * .0007); if (i == 3) { nl = normalize(nl); }
    } else {
      let l = .0096 * sq(f32(i - 3)) + .01; shut += max(l - map(p + nl * l), 0.) * k; k *= .65;
    }
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.2 * shut), 1. - sat(n.z));
  return vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
fn dark(v: f32) -> vec3f {
  var c = mix(lin(0x0C0C0Eu), lin(0x222327u), sm(.0, .30, v)); c = mix(c, lin(0x42454Au), sm(.22, .56, v));
  c = mix(c, lin(0x70747Bu), sm(.50, .80, v)); return mix(c, lin(0xB4B9C0u), sm(.78, 1.05, v));
}
const LIGHTS = array<u32, 4>(0x35E0B4u, 0xFF6A55u, 0x4FA8FFu, 0xFFC23Du);
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = vec2f(abs(p.x), p.y); let s = on_stick(p); let px = .006;
  let w = .5 + .5 * h.key; let near = 1. - m.small; var ao = mix(vec3f(.20, .20, .23), vec3f(1), h.ao);
  let soft = lamp(h.r, normalize(vec3f(-.25, .80, .50)), vec2f(.55, .16), .45);
  let field = length(q - DISH.xy) - DISH.z; let hole = length(q - STICK.xy) - STICK.z;
  // Each part gives its tone, its gloss, and a light of its own.
  var v = 0.; var gloss = .06; var own = vec3f(0); var lit = 0.;
  if (stick(s) < .002) {
    // Rubber in a hollow, a turned rim around it.
    let r = length(s.xy);
    v = mix(mix(.44, .16, sm(-.13, .13, s.y)) + .10 * w, .22 + .72 * sm(.15, .95, w), sm(.090, .098, r));
    gloss = .12 * sm(.090, .098, r); v = select(.05 + .20 * w, v, s.z > .178); ao = mix(vec3f(1), ao, .6);
  } else if (field < -.02 && p.z > .118) {
    let o = p.xy - vec2f(sign(p.x) * DISH.x, DISH.y);
    v = .16 + .62 * sm(.25, 1., w) + .5 * o.y + .25 * m.small;
    if (p.x > 0.) {
      let i = which(o); let r = length(on_button(o)); let l = lin(LIGHTS[u32(i)]);
      let on = max(.45 * m.warm * (.6 + .4 * sin(m.time * 4. - i * TAU / 4.)), max(down(i), rumble()));
      v = .08 + .60 * sm(.3, 1., w); gloss = .10; lit = sat(.5 - (r - .030 - .055 * m.small) / px);
      own = mix(l * (.10 + .6 * on) * exp(-sq(r / .048)), l * mix(.90, 1.2, on) + vec3f(.30) * on * exp(-sq(r / .020)), lit);
    }
  } else {
    // The shell: a darker plate in the middle, matt grips.
    let plate = smin(smin(field, hole, .10), box2(p.xy - vec2f(0, .175), vec2f(.40, .435), .1), .16) - .042;
    v = .02 + .50 * w + .22 * sm(-.8, .7, p.y) + .10 * exp(-dot(p.xy - vec2f(-.75, .30), p.xy - vec2f(-.75, .30)) / .14)
      - .20 * sm(.25, .9, h.edge) * sm(.5, -.3, h.n.y);
    v += .10 * m.small; v *= 1. + .035 * (noise(p.xy * 150.) - .5) * near;
    v = mix(v, v * .66 - .03, sat(.5 - plate / px)) * (1. - .8 * sm(.010, .003, abs(plate)) * near);
    // The floors of the fields.
    v = mix(v, .03 + .10 * w, sat(.5 - (min(field, hole) + .012) / px));
    own = lin(0x9AA2AEu) * pow(h.edge, 3.) * sm(-.2, .8, h.n.y) * .45;
    // A line of light, and two small keys beside it.
    let line = box2(p.xy - vec2f(0, .375), vec2f(.095, .013), .013); let glow = mix(.55, 1., m.warm);
    lit = sat(.5 - line / px) * near;
    own += mix(lin(0x7FD8FFu) * exp(-max(line, 0.) / .03) * .16 * near, mix(lin(0x9FDFFFu), vec3f(1), .5 * glow) / glow, lit) * glow;
    let key = box2(vec2f(q.x - .120, p.y - .250), vec2f(.034, .015), .015);
    v = mix(v, mix(.02, .42 + 6. * (p.y - .25), sat(.5 - key / px)), sat(.5 - (key - .007) / px) * near);
  }
  return dark(v) * ao * (1. - lit) + vec3f(gloss * soft) * (1. - lit) + own;
}
