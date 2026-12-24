//! name: Floppy disk
//! char: 💾
//! kind: free
//! zoom: 1.03
//! turn: 0.36
//! poke: squash=-.6 flip=1.9

// A solid like those of `march`, but its rays start at the front plane, and its shade is
// told by the drawing: that compiles much faster.
struct Hit { p: vec3f, nl: vec3f, n: vec3f, key: f32 }
const KEY = vec3f(-.40, .76, .51);
const W = .920;
const H = .945;
const Z = .042;        // half the thickness
const LOW = .013;      // how deep the shutter's track and the label lie
const SLIDE = .340;    // way of the shutter
const SHUT = vec4f(.030, .640, .435, .325);   // middle and half size of the shutter
const SLOT = vec4f(.225, .640, .108, .215);   // its window; the case is open one SLIDE to the left
const PAPER = vec4f(.0, -.420, .670, .560);   // the label; it runs over the lower edge
const TAB = vec4f(.795, -.760, .050, .085);
// It is pulled aside, waits, and is let go: the spring throws it back.
fn slide() -> f32 {
  let f = m.flip; let t = sat((f - .72) / .07); let u = sat((f - .79) / .16);
  return SLIDE * sm(.03, .20, f) * (1. - t * t) + .035 * abs(sin(u * TAU)) * sq(1. - u) * step(f, .999);
}
fn pose() -> mat3x3f {
  let u = sat((m.flip - .79) / .20); let hit = sin(u * TAU * 1.5) * sq(1. - u);
  return rz(.020 * hit + .014 * m.warm * sin(m.time * 1.9)) * rx(.10 + .06 * m.warm * sin(m.time * 1.3)) * ry(.13 * m.warm * sin(m.time * 1.7));
}
fn slab(d: f32, z: f32, half: f32, e: f32) -> f32 {
  let w = vec2f(d, abs(z) - half) + e; return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - e;
}
// Small round corners, and one cut off.
fn plan(q: vec2f) -> f32 { return smax(box2(q, vec2f(W, H), .035), dot(q, vec2f(.70711)) - .70711 * (W + H - .125), .010); }
fn track(q: vec2f) -> f32 { return box2(q - vec2f(-.150, SHUT.y + .10), vec2f(.655, SHUT.w + .125), .030); }
fn label(q: vec2f) -> f32 { return box2(q - PAPER.xy, PAPER.zw, .045); }
fn gate(q: vec2f) -> f32 { return box2(q - SLOT.xy + vec2f(SLIDE, 0), SLOT.zw, .030); }
fn catch_(q: vec2f) -> f32 { return box2(q - TAB.xy, TAB.zw * (1. + .3 * m.small), .012); }
fn hole(q: vec2f) -> f32 { return box2(q - vec2f(-TAB.x, TAB.y + .035), vec2f(.050) * (1. + .3 * m.small), .012); }
fn step2(d: f32) -> f32 { return sm(.006, -.006, d); }
// The case: its front is pressed in where something lies in it.
fn body(p: vec3f) -> f32 {
  let q = p.xy;
  let deep = LOW * max(step2(track(q)), step2(label(q) - .024)) + .030 * step2(gate(q)) * step2(track(q)) + .016 * step2(catch_(q));
  let d = slab(plan(q), p.z, Z, .010);
  return max(max(d, p.z - Z + deep), -hole(q));
}
// Thin steel, folded over the upper edge.
fn shutter(p: vec3f) -> f32 {
  let q = vec3f(p.x + slide(), p.y, p.z); let d = box2(q.xy - SHUT.xy, SHUT.zw, .030);
  let s = smax(d, -box2(q.xy - SLOT.xy, SLOT.zw, .030), .006);
  let front = slab(s, q.z - Z + LOW - .009, .008, .005);
  return min(front, slab(max(d, H - .004 - q.y), q.z, Z + .004, .005));
}
fn map(p: vec3f) -> f32 { return min(body(p), shutter(p)); }

fn plastic(v: f32) -> vec3f {
  var c = mix(lin(0x14181Fu), lin(0x333B47u), sm(.0, .40, v)); c = mix(c, lin(0x566070u), sm(.35, .72, v));
  return mix(c, lin(0x9AA5B5u), sm(.70, 1., v));
}
fn metal(v: f32) -> vec3f {
  var c = mix(lin(0x3F444Cu), lin(0x8D939Cu), sm(.0, .38, v)); c = mix(c, lin(0xC6CACFu), sm(.32, .68, v));
  return mix(c, lin(0xF4F6F8u), sm(.66, 1., v));
}
fn shade(h: Hit) -> vec3f {
  let p = h.p; let q = p.xy; let px = .005; let fine = 1. - m.small;
  let face = sm(.80, .97, h.nl.z);
  // Where a flat thing mirrors the lamp: it wanders as the disk is tilted.
  let turn = 1.9 * h.n.x + .9 * (h.n.y - .10);
  if (shutter(p) < body(p)) {
    let x = q.x + slide() - SHUT.x; let y = (q.y - SHUT.y) / SHUT.w;
    let u = x + .35 * y * .3 + turn;
    var v = .56 + .10 * y + .30 * bump(u + .16, .15) - .12 * bump(u - .10, .13) + .10 * bump(u - .36, .12);
    v += ((noise(vec2f(x * 210., q.y * 1.7)) + noise(vec2f(x * 90., q.y * .8))) - 1.) * .085 * fine;
    let edge = .30 + .75 * sm(-.15, .85, h.key);
    return metal(mix(edge, v, face)) ;
  }
  let s = vec2f(slide(), 0.);
  // How far below the shutter's edge: it throws a short shade.
  let near_steel = box2(q + s - SHUT.xy + vec2f(-.004, .012), SHUT.zw, .030);
  if (gate(q) < -.004 && p.z < Z - .030) {
    // The magnetic disc: brown black, with rays of dull light that turn.
    let r = length(q); let a = atan2(q.y, q.x) + m.flip * TAU * 3.;
    var c = mix(lin(0x1E1816u), lin(0x4A3D36u), .5 + .5 * sin(a * 3.));
    c = mix(c, lin(0x9A8A80u), pow(.5 + .5 * sin(a * 6. + 1.), 5.) * .9);
    c *= 1. + .25 * (noise(vec2f(r * 170., 3.)) - .5);
    return c * mix(.35, 1., sm(.0, .05, -gate(q)));
  }
  let l = label(q);
  // Paper, glued down and folded over the lower edge.
  if (l < 0. && (face > .5 || h.nl.y < -.3)) {
    let y = q.y - PAPER.y; let top = PAPER.w - y;    // from the upper edge down
    var c = mix(lin(0xD3D6DBu), lin(0xF5F6F8u), sm(-.70, .45, y - .35 * q.x + turn * .5));
    let blue = mix(lin(0x2F69B2u), lin(0x5A98D8u), sm(-1.2, 1.1, .30 - q.x * .7 + turn - 2. * top));
    c = mix(c, blue, sat(.5 - (top - .175 - .03 * m.small) / px));
    c = mix(c, blue, sat(.5 - (abs(top - .205) - .005) / px) * fine);
    // Ruled lines to write on.
    let row = (top - .355) / .135; let n = clamp(round(row), 0., 4.);
    c = mix(c, lin(0xA3ACBAu), sat(.5 - (max(abs(row - n) * .135 - .0045, abs(q.x) - .560)) / px) * fine);
    // The cut edge of the paper.
    c = mix(c, c * .62, sm(-.010, .0, l) * .8) * mix(.72, 1., face);
    return c * mix(vec3f(1), vec3f(.60, .63, .70), exp(-max(top, 0.) / .016) * .7);
  }
  // Satin plastic with the finest grain.
  let glow = bump(dot(q, vec2f(.55, .83)) + turn * 1.2 - .15, .75);
  var v = .30 + .09 * m.small + .13 * q.y / H + .16 * glow + (noise(q * 95.) + noise(q * 51.) - 1.) * .035 * fine;
  let edge = .16 + .84 * sm(-.25, .95, h.key);
  v = mix(edge, v, face);
  if (face > .5) {
    // An arrow pressed into the case shows which way it goes in.
    let a = q - vec2f(.690, .700); let tri = max(abs(a.x) * .86 + a.y * .5 - .030, -a.y - .030);
    v = mix(v, v - .15, sat(.5 - tri / px) * fine);
    v += .16 * sat(.5 - (abs(tri) - .003) / px) * step(a.y, -.026) * fine;
    // The slider for writing sits in its notch, with two ribs.
    if (catch_(q) < -.006) {
      let t = q - TAB.xy + vec2f(0, .034); let k = box2(t, vec2f(.046, .046) * (1. + .3 * m.small), .006);
      let rib = abs(abs(t.y) - .018);
      v = mix(.03, .40 + .5 * bump(t.y - .040, .008) - .22 * bump(rib, .007) * fine, sat(.5 - k / px));
    }
  }
  var c = plastic(v);
  c *= mix(vec3f(1), vec3f(.45, .47, .54), exp(-max(near_steel, 0.) / .028) * step(track(q), 0.));
  return c;
}
fn render(at: vec2f, px: f32) -> vec4f {
  let o = to_local(vec3f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1., 2.)); let d = to_local(vec3f(0, 0, -1));
  var t = (o.z - .050) / -d.z; let end = (o.z + .050) / -d.z; var near = false;
  for (var i = 0; i < 70; i++) {
    let h = map(o + d * t);
    if (h < .0004) { near = true; break; }
    t += h * .85;
    if (t > end) { break; }
  }
  if (!near) { return vec4f(0); }
  let p = o + d * t; var nl = vec3f(0); let four = 4 + i32(m.small * .1);
  for (var i = 0; i < four; i++) {
    let e = vec3f(vec3<i32>(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    nl += e * map(p + e * .0007);
  }
  nl = normalize(nl); let n = to_world(nl);
  return vec4f(pow(clamp(shade(Hit(p, nl, n, dot(n, normalize(KEY)))), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
}
