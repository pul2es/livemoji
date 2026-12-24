//! name: Flying saucer
//! char: 🛸
//! kind: free
//! zoom: 1.05
//! turn: 0.36
//! idle: 0.9
//! poke: spin=15 flip=2.2

// Spun steel, turned on a lathe, with a blue glass dome and twelve lamps below.
fn beat() -> f32 { return select(m.flip, 1., m.flip >= 1.); }
fn beaming() -> f32 { let f = beat(); return sm(.05, .20, f) * sm(.66, .54, f); }
fn rise() -> f32 { let f = beat(); return .20 * sm(.0, .22, f) * sm(.72, .60, f) + .27 * sm(.62, .74, f) * sm(1., .78, f); }
fn pose() -> mat3x3f {
  let f = beat(); let level = sm(.0, .20, f) * sm(1., .74, f);
  return rz(.27 * (1. - level) + m.warm * (.045 * sin(m.time * 1.6))) * rx(.13 + .03 * m.warm * sin(m.time * 1.1));
}
fn middle() -> vec2f { return vec2f(.012 * m.warm * sin(m.time * 1.1), -.10 + .030 * m.warm * sin(m.time * 2.1) + rise()); }

const DOME = vec2f(.385, .415);
const SILL = .262;
const LAMPS = 12.;
fn tier(q: vec2f, r: f32, h: f32) -> f32 { return smax((q.y - h + .30 * (q.x - r)) * .958, q.x - r, .014); }
fn hull(q: vec2f) -> f32 {
  let up = min(tier(q, .985, .030), min(tier(q, .800, .108), tier(q, .620, .182)));
  let low = (-q.y - .030 - .62 * (.985 - q.x)) * .850;
  var d = smax(up, max(low, -q.y - .335), .020);
  // A round polished edge, and the vent below.
  d = smin(d, length(vec2f(q.x - .975, q.y - .004)) - .030, .030);
  return min(d, length(max(vec2f(q.x - .300, abs(q.y + .345) - .030), vec2f(0))) - .020);
}
fn collar(q: vec2f) -> f32 { return length(max(vec2f(abs(q.x - .400) - .018, abs(q.y - SILL) - .012), vec2f(0))) - .020; }
fn glass(p: vec3f) -> f32 { return ellipsoid(p - vec3f(0, SILL, 0), DOME.xyx); }
// The nearest lamp: its middle lies on the lower cone.
fn lamp_at(p: vec3f) -> vec3f {
  let k = TAU / LAMPS; let a = (floor((atan2(p.x, p.z) - m.phase) / k + .5)) * k + m.phase;
  return vec3f(sin(a) * .715, -.198, cos(a) * .715);
}
fn bulb(p: vec3f) -> f32 { return length(p - lamp_at(p)) - .062 - .018 * m.small; }
fn map(p: vec3f) -> f32 { let q = vec2f(length(p.xz), p.y); return min(min(hull(q), collar(q)), min(glass(p), bulb(p))); }

// Spun steel: the light lies on it as a wedge that runs out from the middle.
fn tone(v: f32) -> vec3f {
  var c = mix(hex(0x24262Cu), hex(0x5E636Cu), sm(.0, .34, v)); c = mix(c, hex(0x9BA2ABu), sm(.26, .58, v));
  c = mix(c, hex(0xCDD3D9u), sm(.52, .80, v)); return mix(c, hex(0xF6F8FAu), sm(.78, 1.04, v));
}
fn metal(p: vec3f, n: vec3f) -> vec3f {
  let r = length(p.xz); let u = to_world(vec3f(p.x, 0., p.z)).x / max(r, .05);
  var v = .44 + .48 * bump(u + .30, .30) - .24 * bump(u - .42, .30) + .20 * bump(u - .86, .16) - .22 * sm(-.70, -1., u);
  v += .16 * n.y; var c = vec3f(0);
  // The far half lies away from the lamp.
  v -= .16 * sm(.1, -.7, to_world(vec3f(p.x, 0., p.z)).z / max(r, .05)) * step(0., n.y);
  v = mix(v, .10 + .42 * v + .10 * sm(-.9, -.2, n.y), sm(.10, -.30, n.y));
  c = tone(v);
  if (p.y > 0.) {
    // Each step throws a short shade on the next.
    c *= 1. - .34 * exp(-max(r - .800, 0.) / .022) * sm(.794, .799, r) - .34 * exp(-max(r - .620, 0.) / .022) * sm(.614, .619, r) * sm(.799, .794, r) - .45 * exp(-max(r - .440, 0.) / .03) * sm(.619, .614, r);
  }
  return c;
}
// Who sits inside: a flat shape in the middle of the dome.
fn pilot(q: vec2f) -> f32 {
  let head = ellipse(q - vec2f(.0, .200), vec2f(.112 + .28 * (q.y - .200), .135));
  let neck = max(abs(q.x) - .022, abs(q.y - .05) - .06);
  return smin(smin(head, neck, .03), ellipse(vec2f(q.x, max(q.y + .045, 0.)), vec2f(.150, .105)), .05);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let mid = middle(); let o = to_local(vec3f(at - mid, 1.5)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0);
  var out = vec4f(0);
  let on = beaming();
  if (on > 0.) {
    let q = at - mid - to_world(vec3f(0, -.36, 0)).xy; let s = -q.y; let end = mid.y + 1.01 - .36;
    if (s > -.05) {
      let w = .245 + .50 * s; let e = abs(q.x) / w; let ring = .5 + .5 * sin(26. * (s + .10 * e * e) - m.time * 9.);
      let a = on * sm(1., .72, e) * sm(end, end * .18, s) * (.80 + .20 * ring);
      out = vec4f(mix(hex(0xD9FFDCu), hex(0x58E88Au), sm(.0, .9, e) * .8 + .2 * sat(s)), 1.) * a * .86;
    }
  }
  // Everything lies inside a flat ball: most rays miss it, the others start on it.
  let big = vec3f(1.03, .80, 1.03); let bo = o / big; let bd = d / big; let bb = dot(bo, bd); let ba = dot(bd, bd);
  let root = bb * bb - ba * (dot(bo, bo) - 1.); if (root < 0.) { return out; }
  let stop = (-bb + sqrt(root)) / ba;
  var t = max((-bb - sqrt(root)) / ba, 0.); var hit = false; var last = 9.;
  for (var i = 0; i < 120 + none; i++) {
    let h = map(o + d * t); if (h < .0007) { hit = true; break; }
    last = h; t += max(h * .9, .0014); if (t > stop) { break; }
  }
  if (!hit && (t > stop || last > .003)) { return out; }
  let p = o + d * t; var g = vec3f(0);
  for (var i = 0; i < 4 + none; i++) { let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; g += e * map(p + e * .0010); }
  let nl = normalize(g); let n = to_world(nl); let edge = 1. - sat(n.z);
  let q = vec2f(length(p.xz), p.y); let key = dot(n, normalize(vec3f(-.42, .72, .55)));
  let dh = hull(q); let dc = collar(q); let dg = glass(p); let db = bulb(p);
  let l = lamp_at(p); let run = 1. - .75 * m.warm * sq(.5 + .5 * sin(atan2(l.x, l.z) * 2. - m.time * 6.));
  var c = vec3f(0);
  if (db < min(dh, min(dc, dg))) {
    // A lamp is palest inside, its colour lies at the rim.
    c = mix(hex(0xE8860Eu), hex(0xFFCB3Au), sm(.95, .45, edge)); c = mix(c, hex(0xFFF7CEu), sm(.60, .12, edge));
    c = mix(c * vec3f(.74, .47, .22), c, run);
  } else if (dg < min(dh, dc)) {
    c = mix(hex(0x075A8Cu), hex(0x22AEDFu), sm(-.55, .25, -.55 * key + .55 * (1. - edge)));
    c = mix(c, hex(0x8CECFBu), sm(.05, .75, dot(n.xy, vec2f(.62, -.20)) + .30 * (1. - edge)) * .75);
    // Through the glass: the seat is dark below, the pilot leans on it.
    let to = o - d * (dot(o, vec3f(0, 0, 1)) / d.z); let h = to.y - SILL;
    c = mix(c, hex(0x0A4468u), sm(.16, -.04, h) * .70);
    let k = pilot(vec2f(to.x, h)); let e = vec2f(abs(to.x), h);
    var who = mix(hex(0x1C5A4Au), hex(0x4FA878u), sm(.05, .32, h - .3 * to.x));
    let eye = ellipse(turn2(e - vec2f(.052, .185), .55), vec2f(.040, .024) * (1. + .3 * m.small)); who = mix(who, hex(0x06222Eu), sat(.5 - eye / px));
    c = mix(c, who, sat(.5 - k / (px + .006)) * .80);
    // The shell: denser along its edge, one window of light.
    c = mix(c, hex(0x0B4A78u), pow(edge, 3.) * .85);
    let r = length(n.xy); let turn = atan2(n.x, n.y) + .86; let pane = box2(vec2f(turn * .7, r - .66), vec2f(.32, .13), .12);
    c = mix(c, hex(0xE4FBFFu), .66 * sm(.04, -.08, pane) * sm(.44, .80, r));
    c = mix(c, hex(0x063452u), .7 * exp(-max(p.y - SILL - .03, 0.) / .025));
  } else if (dc < dh) {
    c = mix(hex(0x2A0E12u), hex(0x8E2B2Eu), sm(-.4, .7, key)); c = mix(c, hex(0xE88A7Cu), sm(.70, 1., key) * .6);
  } else {
    c = metal(p, n);
    if (p.y < -.36) { c = mix(c, hex(0x66E89Au), .8 * on); }
    // The lamps light the steel around them, over a dark seat.
    let far = length(p - l) - .062;
    if (p.y < -.03) { c *= mix(.45, 1., sm(.0, .030, far)); c += vec3f(.60, .34, .07) * exp(-max(far, 0.) / .050) * run * .75; }
  }
  return vec4f(clamp(c, vec3f(0), vec3f(1)), 1.);
}
