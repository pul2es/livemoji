//! name: Turtle
//! char: 🐢
//! kind: free
//! zoom: 1.08
//! turn: 0.34
//! poke: squash=-.5 flip=2.3

// It looks to the left. x runs along the body, y up, z towards the viewer.
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// How far it is drawn in: at once, then half out for a look, then all the way.
fn inside(late: f32) -> f32 {
  let f = m.flip - late;
  return sm(.01, .13, f) * (1. - .42 * sm(.48, .60, f) - .58 * sm(.70, .94, f));
}
fn rock() -> f32 { return .13 * hold(.12, .20, .26, .56) * sin((m.flip - .14) * 34.); }
fn pose() -> mat3x3f { return rx(.20) * ry(.36) * rz(rock() + .018 * m.warm * sin(m.time * 2.6)); }

// Worked out once a sample: head, front pair, hind pair; and the steps of the legs.
var<private> tuck: vec3f;
var<private> gait: vec4f;
var<private> nod: f32;
const DROP = .33;
fn ready() {
  tuck = vec3f(inside(.0), inside(.02), inside(.035));
  let t = m.time * 2.6; let w = m.warm * (1. - min(tuck.y * 2., 1.));
  gait = w * sin(t + vec4f(0., 3.1416, 3.7, .56));
  nod = m.warm * .5 * sin(m.time * 2.6 + .6);
}

// ---- The shell.
const MID = vec3f(.150, -.175, 0.);
const DOME = vec3f(.645, .580, .530);
// Distance to the nearest seam, over the unit ball: five plates along the back, four
// down each side, and the row of the rim.
const PITCH = .43;
fn seams(d: vec3f) -> f32 {
  let z = abs(d.z); let x = d.x + .02;
  let k = x / (.42 + z) ; let a = abs(k / PITCH - round(k / PITCH)) * PITCH * (.42 + z) * .92;
  let side = select(a, 1., abs(k) > PITCH * 1.5);
  // The edge of the middle row goes in and out, so that three seams meet in each corner.
  let u = d.x / .36; let saw = abs(fract(u) - .5) * 2.;
  let edge = .47 + .13 * saw - .16 * d.x * d.x; let e = (z - edge) * .94;
  let v = u - .5; let b = abs(v - round(v)) * .36;
  return select(min(b, -e), min(side, e), e > 0.);
}
// The rim is a flared ring, higher over the neck and the tail.
fn rim_at(x: f32) -> f32 { let u = x - .16; return -.275 + u * u * (.24 + .42 * sm(-.15, -.62, u)); }
// What `map` found last: dome, rim, head with neck, limbs; and the seams there.
var<private> part: vec4f;
var<private> gap: f32;
var<private> face_at: vec3f;
fn shell(p: vec3f) -> vec2f {
  let v = p - MID; let k = v / DOME; let l = length(k); let y = (p.y - rim_at(p.x)) * (1. - .25 * sm(-.25, -.45, p.x) * sm(-.72, -.55, p.x));
  let dome = l * (l - 1.) / max(length(k / DOME), 1e-3);
  gap = seams(k / max(l, .2));
  var d = max(dome + .026 * exp(-gap / .030) - .010, -y);
  // Belly.
  d = smin(d, ellipsoid(p - vec3f(.155, -.300, 0), vec3f(.575, .175, .460)), .02);
  let e = v.xz / vec2f(.660, .550); let r = length(e); let out = (r - 1.) * .60;
  let ring = length(max(abs(vec2f(out, y + .55 * out)) - vec2f(.046, .008), vec2f(0))) - .029;
  let a = atan2(e.y, e.x) * 22. / TAU; let g = abs(a - round(a)) * .17;
  return vec2f(d, ring + .009 * exp(-g / .012));
}

// ---- Skin.
fn at_head(p: vec3f) -> vec3f {
  // Down first, then back under the rim.
  let k = tuck.x; let v = p - HEAD - vec3f(.62 * sm(.15, 1., k), -.70 * sm(.0, .75, k), 0);
  let s = 1. - .22 * k; let a = -.04 - .10 * nod;
  return vec3f(turn2(v.xy / s, a), v.z / s);
}
const HEAD = vec3f(-.780, .400, 0.);
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(.035, .065, 0), vec3f(.225, .185, .182));
  // The beak comes down a little in front.
  let snout = ellipsoid(q - vec3f(-.140, -.002, 0), vec3f(.128, .112, .128));
  let jaw = ellipsoid(q - vec3f(-.005, -.082, 0), vec3f(.185, .085, .145));
  return smin(smin(skull, snout, .11), jaw, .05);
}
fn neck(p: vec3f) -> f32 {
  let k = tuck.x; let c = vec2f(-.290, .248) + vec2f(.50, -.12) * k; let v = p.xy - c;
  let a = clamp(atan2(v.x, -v.y), -1.72 * (1. - sm(.0, .65, k)), .25); let t = sat(-a / 1.6); let r = .500 * (1. - .42 * k);
  return length(vec3f(v - r * vec2f(sin(a), -cos(a)), p.z)) - mix(.172, .112, t) * (1. - .25 * k) - .0035 * sin(a * 30.) * sm(.75, .1, t);
}
// Fore and hind leg at once; the near pair where z > 0.
fn legs(p: vec3f) -> f32 {
  let s = select(gait.yw, gait.xz, p.z > 0.); let k = tuck.yz;
  let x = p.x - vec2f(-.240, .500) - vec2f(.14, -.04) * k; let y = p.y + .365 - vec2f(.46, .43) * k; let z = abs(p.z) - vec2f(.285, .275) + .12 * k;
  let h = clamp(-y / .46, vec2f(-.2), vec2f(1.2)); let low = smoothstep(vec2f(.55), vec2f(.95), h);
  // The knee goes forward, the foot back under the body.
  let bend = vec2f(.050, -.050) * sin(h * 3.0);
  let u = x + (vec2f(.050, -.060) + .10 * s) * h * h + bend + .030 * low; let w = y - max(s, vec2f(0)) * .055 * h;
  let f = z - .04 * h; let reach = sqrt(u * u + f * f) + 1e-4;
  // Six waves around the foot, in front only.
  let c = max(-u / reach, vec2f(0)); let c2 = c * c; let toe = low * .010 * (((32. * c2 - 48.) * c2 + 18.) * c2 - 1.);
  let thick = (mix(vec2f(.170), vec2f(.112), smoothstep(vec2f(-.1), vec2f(.62), h)) + .040 * low) * (1. - .30 * k) + toe;
  let side = reach - thick;
  let ends = max(-w - .475, y - .12 + .12 * k); let m0 = max(side, ends); let q = max(.10 - abs(side - ends), vec2f(0));
  let d = m0 + q * q * 2.5;
  toes = select(vec3f(-u.x, f.x, w.x), vec3f(-u.y, f.y, w.y), d.y < d.x);
  return min(d.x, d.y) * .85;
}
var<private> toes: vec3f;
fn tail(p: vec3f) -> f32 {
  let v = p - vec3f(.74 - .34 * tuck.z, -.30, 0); let k = sat(v.x / .21);
  return length(vec3f(v.x - .21 * k, v.y + .10 * k * k, v.z)) - mix(.080, .004, k);
}
fn map(p: vec3f) -> f32 {
  let s = shell(p); face_at = at_head(p); let h = smin(head(face_at) * (1. - .22 * tuck.x), neck(p), .08);
  part = vec4f(s, h, min(legs(p), tail(p)));
  return min(min(s.x, s.y), min(part.z, part.w));
}

fn horn(v: f32) -> vec3f {
  var c = mix(hex(0x0D3320u), hex(0x1E5A35u), sm(.0, .30, v)); c = mix(c, hex(0x378048u), sm(.22, .55, v));
  c = mix(c, hex(0x67AA5Eu), sm(.48, .80, v)); return mix(c, hex(0xA6D585u), sm(.76, 1.05, v));
}
fn hide(v: f32) -> vec3f {
  var c = mix(hex(0x3E4F0Fu), hex(0x67801Eu), sm(.0, .30, v)); c = mix(c, hex(0x8FA93Au), sm(.22, .56, v));
  c = mix(c, hex(0xB3C95Au), sm(.50, .82, v)); return mix(c, hex(0xD6E48Cu), sm(.78, 1.06, v));
}
fn paint(p: vec3f, nl: vec3f, ao: f32, px: f32) -> vec3f {
  let n = to_world(nl); let edge = 1. - sat(n.z);
  let fine = 1. - m.small; let g = gap;
  let v = .50 * n.y + .30 * n.z - .16 * n.x + .22;
  if (min(part.x, part.y) < min(part.z, part.w)) {
    var c = horn(v + .04);
    if (part.x < part.y) {
      // One broad soft light lies over all plates.
      c = horn(v * 1.02 - .10 + .12 * sm(.0, .13, g) + .30 * p.y);
      let shine = lamp(reflect(vec3f(0, 0, -1), n), normalize(vec3f(-.30, .80, .52)), vec2f(.34, .14), .34);
      c = mix(c, hex(0xD3EFB0u), .50 * shine);
      c = mix(c, hex(0x123B22u), .80 * sm(.022 + .02 * m.small, .005, g) * step(rim_at(p.x), p.y));
    }
    // Under the shell it is dark.
    let below = rim_at(p.x) - p.y;
    c = mix(c, hex(0x0B2817u), .80 * sm(-.01, .02, below) * exp(-max(below, 0.) / .10) * step(part.x, part.y));
    c = mix(c, hex(0x0D3320u), max(.55 * pow(edge, 3.), .75 * sm(-.2, -.8, nl.y)));
    return mix(c * vec3f(.42, .50, .40), c, ao);
  }
  let q = face_at; let on_head = part.z < part.w;
  var c = hide(v + .04 + .035 * (noise(p.xy * 34. + p.z * 21.) - .5) * fine);
  c = mix(c, hex(0x44580Fu), .60 * pow(edge, 2.6) * mix(1., .6, sm(-.3, .7, n.y)));
  c = mix(c * vec3f(.46, .46, .30), c, ao);
  if (!on_head) {
    // Three blunt nails on each foot.
    let a = atan2(toes.y, toes.x); let k = clamp(round(a / 1.047), -1., 1.); let u = vec2f((a - k * 1.047) * .15, toes.z + .438);
    let nail = ellipse(u, vec2f(.040, .042));
    c = mix(c, mix(hex(0x8E8A4Au), hex(0xE9E6B4u), sm(-.3, .8, n.y + .5 * n.z)), sat(.5 - nail / (px + .003)) * fine);
    c = mix(c, hex(0x44580Fu), .5 * bump(nail - .005, .006) * step(-.1, u.y) * fine);
    return c;
  }
  // The mouth runs from the tip of the snout back and up into the cheek.
  let x = q.x + .29; let line = abs(q.y + .060 - 2.4 * x * x * x) - (.0070 + .006 * m.small) * sm(.26, .14, x) - .0015;
  c = mix(c, hex(0x36430Au), sat(.5 - max(line, x - .262) / px) * .85 * step(q.z, 9.));
  c = mix(c, hex(0x3E4C0Cu), sm(1.3, .7, length((q.xy - vec2f(-.232, .022)) / vec2f(.013, .009))) * .8 * fine);
  let blink = sm(.62, .95, tuck.x);
  // A dark wet eye with a soft lid.
  let e = q.xy - vec2f(-.075, .090); let big = .030 * m.small;
  let d = ellipse(e, vec2f(.052, .062) + big);
  c = mix(c, hex(0x4E6414u), exp(-max(d, 0.) / .016) * .75 * (1. - blink));
  c = mix(c, hex(0xE2EDA6u), .6 * bump(d - .022, .008) * sm(.0, .05, e.y) * fine);
  var ec = mix(hex(0x0C0A08u), hex(0x4A3416u), sm(.01, -.055, e.y) * sm(.0, -.022, d));
  ec = mix(ec, vec3f(1), sm(1.15, .85, length((e - vec2f(-.014, .024)) / vec2f(.015, .018))));
  
  return mix(c, ec, sat(.5 - d / px) * (1. - blink));
}

fn render(at: vec2f, px: f32) -> vec4f {
  ready();
  let s = m.squash; let q = vec2f((at.x - .045) * sqrt(s), (at.y + 1.) / s - 1.); let mid = vec2f((spot.at.x - .045) * sqrt(s), (spot.at.y + 1.) / s - 1.);
  // It sinks when the legs are gone.
  let low = vec3f(0, DROP * tuck.y - .17, 0);
  let o = to_local(vec3f(q, 1.6)) + low; let d = to_local(vec3f(0, 0, -1));
  let c = to_local(vec3f(mid, 1.6)) + low;
  // One loop, for a single call of `map` compiles faster. The first round goes as a beam
  // as wide as the pixel (stage 0), its samples start where that ends (1); then come the
  // slope, from four looks, and how open the point lies, from four more (2). The last
  // look is at the point itself, for `part`.
  var t = max(spot.start, .55); var stage = select(1, 0, spot.start < 0.); var j = 0; var near = 9.;
  var p = vec3f(0); var n = vec3f(0); var shut = 0.; var k = 1.;
  for (var i = 0; i < 120 + min(i32(m.res), 0); i++) {
    if (stage < 2 && t > 2.6) { if (stage == 0) { spot.start = 9.; } return vec4f(0); }
    let e = vec3f(vec3i(((j + 3) >> 1u) & 1, (j >> 1u) & 1, j & 1)) * 2. - 1.; let far = .014 * f32((j - 3) * (j - 3)) + .01;
    var look = select(o, c, stage == 0) + d * t;
    if (stage == 2) { look = p + select(select(n * far, vec3f(0), j == 8), e * .0012, j < 4); }
    let h = map(look);
    if (stage == 0) { let g = h * .90 - spot.r * 1.1; if (g < .003) { stage = 1; spot.start = t; } else { t += g; } }
    else if (stage == 1) { near = h; if (h < clamp(px * .15, .0006, .002)) { stage = 2; p = look; } else { t += h * .90; } }
    else {
      if (j < 4) { n += e * h; if (j == 3) { n = normalize(n); } }
      else if (j < 8) { shut += max(far - h, 0.) * k; k *= .62; } else { break; }
      j++;
    }
  }
  if (j < 8) { return vec4f(0); }
  return vec4f(clamp(paint(p, n, sat(1. - 2.4 * shut), px), vec3f(0), vec3f(1)), 1.);
}
