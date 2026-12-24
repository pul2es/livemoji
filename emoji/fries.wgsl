//! name: French Fries
//! char: 🍟
//! kind: free
//! zoom: 1.075
//! turn: 0.36
//! poke: squash=-.8 hop=.4 flip=1.7

const KEY = vec3f(-.40, .76, .51);
fn pose() -> mat3x3f { return rz(.02 * m.warm * sin(m.time * 2.1)) * rx(.20); }

// ---- The box: five sheets of card. Each is a plane, n and where it lies; the front one leans
// out, the sides are folded back from it.
const FOOT = -.96;
const SHEETS = array<vec4f, 5>(
  vec4f(0.0000, -0.1720, 0.9851, 0.3621),
  vec4f(-0.9476, -0.1507, 0.2817, 0.6938), vec4f(0.9476, -0.1507, 0.2817, 0.6938), vec4f(0.0000, -0.1009, -0.9949, 0.2959), vec4f(0.0000, -1.0000, 0.0000, 0.9600));
// Up to where a sheet reaches.
fn rim(p: vec3f, i: i32) -> f32 {
  let x = abs(p.x);
  if (i == 3) { return .34 + .33 * sqrt(max(1. - sq(x / .93), 0.)); }
  if (i == 4) { return 9.; }
  // The front dips in a wide bow and rises to the corners.
  return select(.30 + .52 * (x - .655), -.13 + .43 * pow(x / .655, 2.2), x < .655);
}
fn red(v: f32) -> vec3f {
  var c = mix(hex(0x66060Fu), hex(0xA60F1Au), sm(.0, .35, v)); c = mix(c, hex(0xD5262Au), sm(.28, .66, v)); return mix(c, hex(0xF6564Bu), sm(.62, 1.02, v));
}

// ---- The sticks: where one passes the rim (x, z), how far it leans, how high it ends.
const COUNT = 27;
const STICKS = array<vec4f, 27>(
  vec4f(-.62, -.22, -.30, .50), vec4f(-.47, -.25, -.16, .72), vec4f(-.30, -.22, -.13, .83), vec4f(-.13, -.25, .03, .95), vec4f(.03, -.14, -.15, .86), vec4f(.22, -.25, .10, .93), vec4f(.38, -.22, .08, .76), vec4f(.52, -.24, .22, .69), vec4f(.65, -.21, .30, .47),
  vec4f(-.58, -.05, -.10, .43), vec4f(-.40, -.03, -.20, .60), vec4f(-.24, -.06, .05, .68), vec4f(-.07, -.04, -.10, .74), vec4f(.10, -.09, .21, .74), vec4f(.30, .05, -.16, .63), vec4f(.42, -.05, .17, .58), vec4f(.58, -.04, .20, .36),
  vec4f(-.50, .13, -.24, .27), vec4f(-.36, .14, .09, .41), vec4f(-.18, .12, -.14, .54), vec4f(-.02, .15, .07, .46), vec4f(.15, .13, -.08, .57), vec4f(.31, .14, .13, .45), vec4f(.47, .13, .10, .30),
  vec4f(-.26, .25, -.09, .19), vec4f(.05, .26, .14, .22), vec4f(.24, .25, .20, .16));
struct Stick { at: vec3f, half: vec3f, m: mat3x3f, slant: f32 }
fn stick(i: i32) -> Stick {
  let s = STICKS[i]; let a = hash(vec2f(f32(i), 3.)); let b = hash(vec2f(f32(i), 8.)); let live = m.warm * sin(m.time * (3. + 2. * a) + a * 40.);
  var top = s.w; var lean = s.z + .035 * live; var up = .022 * m.warm * sin(m.time * (4. + 2. * b) + b * 40.);
  // A click lets some fly up, one after the other.
  if (m.flip < 1. && i % 3 == 1) {
    let t = sat((m.flip - .02 - .42 * a) / .50); let h = 4. * t * (1. - t); up += (.98 - top) * h; lean *= 1. - .3 * h;
  }
  let axis = normalize(vec3f(lean, 1., -.10 + .16 * (b - .5))); let roll = (a - .5) * 1.1;
  let u = normalize(cross(axis, vec3f(sin(roll), 0., cos(roll)))); let v = cross(u, axis);
  let half = .58; let end = vec3f(s.x * 1.03, .10, s.y * .95) + axis * (top - .10 + up);
  return Stick(end - axis * half, vec3f(.050 + .018 * a, half, .050 + .018 * b) * (1. + .16 * m.small), mat3x3f(u, axis, v), .5 * (a - .5));
}
fn in_stick(s: Stick, p: vec3f) -> vec3f { var q = (p - s.at) * s.m; q.y += q.x * s.slant; return q; }
fn fried(v: f32) -> vec3f {
  var c = mix(hex(0x8C4A0Au), hex(0xD98F1Eu), sm(.0, .32, v)); c = mix(c, hex(0xF8C040u), sm(.24, .54, v)); c = mix(c, hex(0xFFDE74u), sm(.48, .78, v)); return mix(c, hex(0xFFEFB0u), sm(.78, 1.02, v));
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let o = to_local(vec3f(q, 2.)); let d = to_local(vec3f(0, 0, -1)); let none = min(i32(m.res), 0); let key = to_local(normalize(KEY));
  var t = 9.; var what = -1; var edge = 0.; var from_in = false;
  for (var i = 0; i < 5 + none; i++) {
    let w = SHEETS[i]; let z = (w.w - dot(w.xyz, o)) / dot(w.xyz, d); if (z > t) { continue; }
    let p = o + d * z; let e = rim(p, i) - p.y; if (e < 0.) { continue; }
    var out_ = -9.; for (var j = 0; j < 5 + none; j++) { if (j != i) { out_ = max(out_, dot(SHEETS[j].xyz, p) - SHEETS[j].w); } }
    if (out_ > 0.) { continue; }
    t = z; what = i; edge = e; from_in = dot(w.xyz, d) > 0.;
  }
  var hit = -1; var n = vec3f(0); var own = vec3f(0);
  for (var i = 0; i < COUNT + none; i++) {
    let k = stick(i); let a = o - k.at; let side = cross(k.m[1], d); let off = dot(a, side); if (off * off > .0125 * dot(side, side)) { continue; }
    var a2 = a * k.m; a2.y += a2.x * k.slant; var d2 = d * k.m; d2.y += d2.x * k.slant;
    let inv = 1. / d2; let c = -a2 * inv; let r = abs(inv) * k.half; let near = c - r; let far = c + r;
    let z = max(near.x, max(near.y, near.z)); if (z > min(far.x, min(far.y, far.z)) || z > t || z < 0.) { continue; }
    let p = o + d * z; if (p.y < FOOT + .05) { continue; }
    // Nothing pierces the card.
    let past = max(dot(SHEETS[0].xyz, p) - SHEETS[0].w, dot(SHEETS[2].xyz, vec3f(abs(p.x), p.yz)) - SHEETS[2].w);
    if (past > 0. && p.y < rim(p, 0)) { continue; }
    t = z; hit = i; own = a2 + d2 * z;
    n = -sign(d2) * step(near.yzx, near.xyz) * step(near.zxy, near.xyz);
  }
  if (t > 8.) { return vec4f(0); }
  let p = o + d * t;
  if (hit >= 0) {
    let k = stick(hit); let nl = k.m * n; let w = dot(nl, key); let id = f32(hit) * 7.3;
    // How near the next edge of the stick is.
    let g = (k.half - abs(own)) + 9. * abs(n); let e = min(g.x, min(g.y, g.z)); let tip = k.half.y - own.y;
    let grain = noise(vec2f(own.x + own.z, own.y * .35) * 26. + id); let spot_ = noise(vec2f(own.x - own.z, own.y) * 11. + id);
    // The open air around: what stands close, and what stands towards the lamp.
    var shut = 0.; var dim = 0.; let a1 = p + nl * .05; let a2 = p + nl * .02 + key * .11;
    for (var i = 0; i < COUNT + none; i++) {
      if (i == hit) { continue; }
      let j = stick(i); let q1 = abs(in_stick(j, a1)) - j.half; let q2 = abs(in_stick(j, a2)) - j.half;
      shut = max(shut, sm(.05, -.03, max(q1.x, max(q1.y, q1.z)))); dim = max(dim, sm(.05, -.04, max(q2.x, max(q2.y, q2.z))));
    }
    let deep = sm(.26, -.06, p.y - rim(p, 0)) ;
    var v = .47 + .52 * w + .08 * sm(.2, .9, p.y) - .22 * shut - .17 * dim - .24 * deep + .07 * (grain - .5) * (1. - m.small);
    var c = fried(v);
    c = mix(c, hex(0xDC9428u), sm(.55, .85, spot_) * .22 * (1. - m.small));
    // Browned edges, most of all at the tips.
    c = mix(c, hex(0xC47414u), sm(.020 + .012 * spot_, .001, e) * (.08 + .44 * spot_ + .3 * sm(.10, .0, tip)) * (1. - .6 * m.small));
    return vec4f(c, 1);
  }
  let sheet = SHEETS[what].xyz; let nw = to_world(sheet * select(1., -1., from_in)); let w = dot(nw, normalize(KEY));
  var v = .21 + .44 * w + .33 * sm(FOOT, .35, p.y);
  // The front bulges a little.
  if (what == 0 && !from_in) { v += .12 - .20 * sq(p.x + .20); }
  if (from_in) { v = .22 + .22 * sm(.0, .7, p.y); }
  if (what == 1) { v -= .20; }
  // Folds and cut edges catch the light.
  let by = SHEETS[select(0, 1, what == 0 && p.x < 0.)]; let fold = abs(dot(by.xyz, p) - by.w);
  if (!from_in && what < 3) { v += .15 * sm(.022, .002, fold) * (1. - m.small) * step(p.x, 0.) + .10 * sm(.018, .002, fold) * step(0., p.x) * f32(what == 2); }
  v += .22 * sm(.022, .010, edge) * (1. - .5 * m.small);
  return vec4f(red(v), 1);
}
