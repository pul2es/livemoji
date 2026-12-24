//! name: Pig
//! char: 🐷
//! kind: free
//! zoom: 1.04
//! turn: 0.36
//! poke: squash=-1.1 hop=1.2 act=8 flip=1.4

fn pose() -> mat3x3f { return rz(.020 * m.warm * sin(m.time * 1.5)); }
// The oink: the mouth opens twice, the second time less.
fn oink() -> f32 { let f = m.flip; return sm(.10, .20, f) * sm(.42, .28, f) + .65 * sm(.42, .50, f) * sm(.72, .60, f); }

// ---- Worked out once a sample.
var<private> bend: vec2f;   // how far each ear is folded over, in radians
var<private> snout_at: vec3f;
var<private> voice: f32;
fn ready() {
  let t = m.time; let flick = vec2f(pow(max(sin(t * 2.1), 0.), 4.), pow(max(sin(t * 2.1 + 2.4), 0.), 4.));
  bend = clamp(2.55 - m.warm * (.08 + .55 * flick * (.5 + .5 * sin(t * 17.))) - 2.4 * m.act, vec2f(1.15), vec2f(2.70));
  // Sniffing: short quick lifts with a pause between them.
  let s = m.warm * (.35 + .65 * sm(-.3, .4, sin(t * 2.6))) * sin(t * 15.);
  snout_at = vec3f(.010 * m.warm * sin(t * 3.7), -.300 + .017 * s, .520 - .16 * m.act);
  voice = oink();
}

// ---- Shape. Both halves are one: x is folded, a little rounded in the middle.
fn fold(p: vec3f) -> vec3f { return vec3f(sqrt(p.x * p.x + .0004), p.yz); }
fn head(q: vec3f) -> f32 {
  let skull = ellipsoid(q - vec3f(0, .030, 0), vec3f(.700, .670, .58));
  let cheek = ellipsoid(vec3f(sqrt(q.x * q.x + .060) - .245, q.y + .330, q.z - .03), vec3f(.560, .525, .50));
  return smin(skull, cheek, .50);
}
const NOSTRIL = vec2f(.132, .010);
fn snout2(v: vec2f) -> f32 { return ellipse(vec2f(v.x * (1. + .22 * v.y), v.y), vec2f(.325, .238)); }
fn nostril(v: vec2f) -> f32 { return ellipse(turn2(v - NOSTRIL, -.10), vec2f(.050, .078)); }
fn snout(p: vec3f) -> f32 {
  let u = p - snout_at; let v = vec3f(sqrt(u.x * u.x + .0002), u.yz);
  // The disc is a little hollow between its rim and the nostrils.
  let d = smax(snout2(v.xy) - .05 * (v.z - .10), abs(v.z) - .205 + .05 * dot(v.xy, v.xy), .13);
  return smax(d, -max(nostril(v.xy), .10 - v.z), .035);
}
// An ear is a pointed sheet that is folded over forwards. Gives x across it, y along
// it from the root to the tip, z out of its front.
fn in_ear(p: vec3f) -> vec3f {
  let v = vec3f(abs(p.x), p.yz) - vec3f(.500, .400, -.06);
  let u = vec3f(turn2(v.xy, .56 + .30 * max(m.act, 0.)), v.z); let a = select(bend.x, bend.y, p.x > 0.);
  const R0 = .100; const FOLD = .40; let root = vec2f(0, .330);
  // The crease lies slantwise, so that the tip hangs outwards.
  let f = turn2(u.xy - root, -FOLD); let c = vec2f(f.y, u.z - R0); let g = atan2(c.x, -c.y);
  var s = vec2f(R0 * g, R0 - length(c));
  if (g < 0. && g > a * .5 - 3.1416) { s = vec2f(c.x, u.z); }
  else if (g < 0. || g > a) { let w = vec2f(cos(a), sin(a)); s = vec2f(R0 * a + dot(c, w), R0 - dot(c, vec2f(w.y, -w.x))); }
  // Below the crease it is hollow like a spoon.
  return vec3f(turn2(vec2f(f.x, s.x), FOLD) + root, s.y - .9 * u.x * u.x * sm(-.02, -.26, s.x));
}
fn ear2(e: vec3f) -> f32 {
  return length(vec2f(abs(e.x) + .990, e.y - .07)) - 1.260;
}
fn ear(e: vec3f) -> f32 { return smax(ear2(e), abs(e.z) - .040, .080); }
fn map(p: vec3f) -> f32 {
  let q = fold(p); let e = in_ear(p);
  return min(smin(head(q), ear(e), .05), snout(p));
}
fn feel(p: vec3f) -> vec4f {
  var n = vec3f(0); var o = 0.; var k = 1.;
  for (var i = 0; i < 8 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i(((i + 3) >> 1u) & 1, (i >> 1u) & 1, i & 1)) * 2. - 1.;
    let j = f32(i - 3); let far = .014 * j * j + .01;
    if (i == 4) { n = normalize(n); }
    let d = map(select(p + n * far, p + e * .0012, i < 4));
    if (i < 4) { n += e * d; } else { o += max(far - d, 0.) * k; k *= .62; }
  }
  return vec4f(n, sat(1. - 2.4 * o));
}

// ---- Skin: fine and a little satin, warm where the light goes into it.
fn pink(v: f32) -> vec3f {
  var c = mix(hex(0xA85A55u), hex(0xD28A7Fu), sm(-.10, .26, v)); c = mix(c, hex(0xEEAD9Fu), sm(.18, .48, v));
  c = mix(c, hex(0xFAC9BCu), sm(.40, .72, v)); return mix(c, hex(0xFFE4D8u), sm(.68, .98, v));
}
fn rose(v: f32) -> vec3f {
  var c = mix(hex(0x8E2F52u), hex(0xBE5679u), sm(.0, .28, v)); c = mix(c, hex(0xDC7D9Au), sm(.20, .54, v));
  c = mix(c, hex(0xEE9DB4u), sm(.46, .78, v)); return mix(c, hex(0xFBC3CFu), sm(.74, 1.02, v));
}
const EYE = vec2f(.370, .030);
fn eye(at: vec2f) -> f32 {
  let p = vec2f(abs(at.x), at.y) - EYE; let big = .022 * m.small;
  let shut = sm(.35, .60, voice);
  return mix(ellipse(p, vec2f(.076, .116) + big), arc(p, vec2f(0, -.080), .100, 1.08, 0., .019 + big, .006 + big), shut);
}
fn paint(p: vec3f, px: f32) -> vec3f {
  let f = feel(p); let ao = f.w; let n = to_world(f.xyz); let q = fold(p);
  let edge = 1. - sat(n.z); let dh = head(q); let e = in_ear(p); let de = ear(e); let ds = snout(p);
  let r = reflect(vec3f(0, 0, -1), n);
  let sheen = lamp(r, normalize(vec3f(-.34, .74, .60)), vec2f(.34, .16), .75);
  var v = .44 * n.z + .34 * n.y - .07 * n.x + .215 + .09 * p.y;
  let u = p - snout_at; let nn = nostril(vec2f(abs(u.x), u.y));
  if (ds < min(dh, de) || (nn < .01 && p.z > .4)) {
    var c = rose(v - .02 + .10 * sheen);
    c = mix(c, hex(0xFFD9DEu), .30 * lamp(r, normalize(vec3f(-.20, .80, .56)), vec2f(.40, .10), .32));
    c = mix(c, rose(.12), .45 * pow(edge, 2.6));
    // Nostrils: deep, darkest under the upper edge.
    let hole = mix(hex(0x3A0D1Cu), hex(0x7C2A44u), sm(.05, -.07, u.y));
    c = mix(c, hole, sat(.5 - (nn + .004 - .010 * m.small) / (px * 1.6 + .004)));
    return mix(c * vec3f(.62, .42, .48), c, ao);
  }
  var c = pink(v + .10 * sheen);
  if (de < dh) {
    // Its front is thin skin with blood behind it.
    let inner = sm(.004, .024, e.z) * sm(-.01, -.09, ear2(e));
    c = mix(c, rose(v - .12), .66 * inner);
  } else if (p.z > 0.) {
    let ch = q.xy - vec2f(.50, -.260); c = mix(c, c * vec3f(1.02, .84, .86), .45 * exp(-dot(ch, ch) * 22.));
  }
  c = mix(c, pink(.10), .55 * pow(edge, 2.8) * mix(.95, .45, sm(-.5, .7, n.y)));
  c = mix(c * vec3f(.66, .42, .40), c, ao);
  // Where the ear grows out of the head.
  let joint = exp(-sq((dh - de + .012) / .034)) * sm(.62, .54, p.y - .12 * q.x);
  c = mix(c, mix(pink(.10), rose(.22), sm(-.03, .02, dh - de)), .75 * joint);
  if (p.z < 0. || de < dh) { return c; }
  // The smile: one line with a light lip below, that opens for the oink.
  let g = p.xy - vec2f(0, -.235); let w = .012 + .008 * m.small;
  let l = arc(vec2f(g.x, -g.y), vec2f(0, .0), .440, .80, 0., w, w * .4);
  c = mix(c, pink(.98), .35 * exp(-sq((l - .020) / .016)) * sm(.435, .455, length(g)) * sm(.32, .22, abs(g.x)));
  c = mix(c, hex(0x5A1F22u), sat(.5 - l / px) * .92);
  // It hangs from the smile, with the tongue at its foot.
  let o = smax(ellipse(p.xy - vec2f(0, -.655), vec2f(.185, .012 + .135 * voice)), .440 - length(g), .02);
  var oc = mix(hex(0x3E0A14u), hex(0x7C1E32u), sm(-.66, -.76, p.y));
  let tg = ellipse(p.xy - vec2f(0, -.725 - .065 * voice), vec2f(.120, .055));
  oc = mix(oc, mix(hex(0xE8748Cu), hex(0xF79AABu), sm(.0, -.05, tg)), sat(.5 - tg / px));
  c = mix(c, oc, sat(.5 - o / px) * sm(.02, .12, voice));
  // Eyes.
  let d = eye(p.xy); let side = sign(p.x); let look = vec2f(m.look.x, -m.look.y) * .06;
  let i = p.xy - vec2f(EYE.x * side, EYE.y) - look;
  c = mix(c, pink(.16), .35 * exp(-max(d, 0.) / .022));
  var ec = mix(hex(0x0C080Au), hex(0x5C3A34u), sm(.03, -.12, i.y) * sm(-.002, -.040, d));
  ec = mix(ec, hex(0x080506u), sm(1.15, .60, length(i / vec2f(.048, .070))));
  let h = p.xy - vec2f(EYE.x * side - .020, EYE.y + .050) - look * .4;
  ec = mix(ec, vec3f(1), sm(1.12, .88, length(h / vec2f(.025, .033))) * sm(.45, .30, voice) * (1. - .4 * m.small));
  return mix(c, ec, sat(.5 - d / px));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 1.4)); let d = to_local(vec3f(0, 0, -1));
  ready();
  // The rays of a pixel share most of their way: the first sample goes it as a beam as
  // wide as the pixel. One loop for both parts, it compiles faster.
  let wide = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 1.4));
  var own = spot.start >= 0.; var t = max(spot.start, 0.); var hit = false; var c = vec4f(0);
  for (var i = 0; i < 125; i++) {
    let h = map(select(wide, o, own) + d * t);
    if (own) { hit = h < .0008; if (hit || t > 2.6) { break; } hit = h < .01; t += h * .85; }
    else { let g = h * .85 - spot.r * 1.1; own = g < .003 || t > 2.6; if (own) { spot.start = t; } else { t += g; } }
  }
  if (hit) { c = vec4f(clamp(paint(o + d * t, px), vec3f(0), vec3f(1)), 1.); }
  return c;
}
