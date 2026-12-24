//! name: Cap
//! char: 🧢
//! kind: march
//! zoom: 1.06
//! turn: 0.40
//! poke: squash=-1.0 hop=2.6 act=5 flip=1.15

const STEP = .80;
const MID = vec3f(.0, .25, .29);           // of the whole cap, which the pose turns around
const HALF = vec3f(.605, .835, .705);      // the crown
fn turned() -> f32 { return TAU * sm(.04, .74, m.flip); }
fn flying() -> f32 { return sm(.0, .20, m.flip) * sm(.80, .55, m.flip); }
fn pose() -> mat3x3f {
  let f = flying();
  return rz(-.10 - .5 * m.look.x + .04 * m.warm * sin(m.time * 1.7) + .16 * f + .10 * sin((m.flip - .74) * 40.) * exp(-sq((m.flip - .84) / .07)) * step(.74, m.flip)) * rx(.23 + .30 * m.look.y + .20 * f + .05 * m.act) * ry(-.98 + turned());
}

// The crown: how far out in its own measure, the way to its axis, and the distance.
fn crown(p: vec3f) -> f32 {
  let q = vec3f(p.x, max(p.y, 0.), p.z + .02 * p.y) / HALF;
  let a = q * q; let h = a.y * sqrt(sqrt(a.y)); let r = a.x + a.z; let w = r * sqrt(sqrt(r));
  let k = pow(max(w + h, 1e-5), .4);
  let g = q / HALF * vec3f(sqrt(sqrt(r)), sqrt(sqrt(a.y)), sqrt(sqrt(r))) / max(sqrt(k), 1e-2);
  return (k - 1.) * k / max(length(g), .3);
}
// Six panels: how far it is to the next seam.
fn seam(p: vec3f) -> f32 {
  let q = p.xz / HALF.xz; let s = abs(vec3f(q.x, .5 * q.x + .866 * q.y, .5 * q.x - .866 * q.y));
  return min(s.x, min(s.y, s.z)) * .68;
}
// The peak seen from above.
fn leaf(p: vec2f) -> f32 {
  let z = p.y - .45; let l = vec2f(.622, select(.60, .88, z > 0.)); let q = vec2f(abs(p.x), abs(z)) / l; let a = q * q; let b = a * sqrt(sqrt(a));
  let k = pow(max(b.x + b.y, 1e-5), .4);
  let g = vec2f(b.x / max(q.x, 1e-3), b.y / max(q.y, 1e-3)) / l / max(k * sqrt(k), 1e-3);
  return (k - 1.) / max(length(g), .5);
}
// The sheet of the peak: it falls forwards and rolls down at both sides.
fn sheet(p: vec2f) -> f32 { let f = min(p.y - .65, .72); let x = min(p.x * p.x, .6); return .135 - .27 * f - .16 * f * f - 1.22 * x + .80 * x * x; }
// The crown is sewn on along it, so its lower edge rises in front.
fn hem(p: vec2f) -> f32 { return mix(-.105, sheet(p) - .040, sm(-.30, .42, p.y)); }
fn peak(p: vec3f, c: f32) -> f32 {
  let w = vec2f(leaf(p.xz), abs(p.y - sheet(p.xz)) * .66 - .013) + .012;
  let d = length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .012;
  return max(d, -c - .015);
}
fn button(p: vec3f) -> f32 { return ellipsoid(p - vec3f(0, HALF.y + .012, -.018), vec3f(.066, .036, .066)); }
fn map(at: vec3f) -> f32 {
  let p = at + MID; let c = crown(p); let s = seam(p);
  // The cloth swells a little between the seams and sinks in at them.
  var d = c - .011 * s * s / (s * s + .004) + .008 * exp(-s * s / .00012);
  // A shell with a hem; behind, an opening over the strap.
  let gap = max(length(vec2f(p.x, p.y - .08)) - .22, .08 - p.y) + 9. * step(0., p.z);
  d = smax(smax(abs(d + .014) - .014, (hem(p.xz) - p.y) * .85, .012), -gap, .012);
  return min(min(d, peak(p, c)), button(p));
}

fn cloth(v: f32) -> vec3f {
  var c = mix(lin(0x0B1F5Cu), lin(0x143C9Eu), sm(.0, .30, v)); c = mix(c, lin(0x2461D6u), sm(.22, .55, v));
  c = mix(c, lin(0x3D80F2u), sm(.48, .80, v)); return mix(c, lin(0x7FB2FFu), sm(.74, 1.05, v));
}
// A row of stitches: distance to the row, way along it, length of a stitch.
fn stitch(d: f32, along: f32, len: f32) -> f32 {
  let x = (abs(fract(along / len) - .5) - .30) * len; let q = vec2f(max(x, 0.), d);
  return length(q) - .0055;
}
fn shade(h: Hit) -> vec3f {
  let p = h.p + MID; let fine = 1. - m.small; let c = crown(p); let k = peak(p, c); let b = button(p);
  let key = dot(h.n, normalize(vec3f(-.42, .74, .53)));
  let weave = (noise(vec2f(p.x + p.z, p.y) * 210.) + noise(vec2f(p.x - p.z, p.y * 1.3) * 160.) - 1.) * fine;
  var v = .34 + .50 * key + .10 * p.y;
  var thread = 1.; var under = 0.;
  if (k < .004 && b > .004) {
    let e = leaf(p.xz); let top = p.y - sheet(p.xz);
    if (top > -.006) {
      v += .08 + .06 * m.small;
      // Seven rows follow the outline.
      let row = clamp(round((-e - .060) / .062), 0., 6.); let way = atan2(p.x, p.z - .30);
      thread = stitch(-e - .060 - .062 * row, way * (1. - .06 * row), .040);
      v -= .035 * sm(.015, .0, abs(-e - .060 - .062 * row)) * fine;
      v -= .34 * exp(-max(c, 0.) / .040) + (.12 + .25 * m.small) * exp(-max(c, 0.) / .14);
    } else { under = sm(-.006, -.018, top); }
  } else if (b < .004) { v += .04; }
  else {
    let s = seam(p); let outer = c > -.012;
    v -= .16 * exp(-s * s / .00008);
    let way = atan2(p.y, length(p.xz) * 1.2);
    thread = min(stitch(s - .030, way, .046), stitch(p.y - hem(p.xz) - .052, atan2(p.x, p.z), .062));
    // An eyelet in each panel, sewn around.
    let a = atan2(p.x / HALF.x, p.z / HALF.z); let u = (fract(a / (TAU / 6.)) - .5) * (TAU / 6.);
    let e = vec2f(u * length(p.xz), (p.y - .655) * 1.25); let r = length(e);
    if (outer && p.y > .5) {
      let ring = sm(.043, .036, r); v += ring * (.12 + .10 * dot(e, vec2f(-.4, .9)) / max(r, .01)) * fine;
      v -= .30 * sm(.010, .0, abs(r - .043)) * fine; v = mix(v, -.1, sm(.018, .012, r) * fine);
      if (r < .06) { thread = 1.; }
    }
    if (!outer) { v = v * .45 - .02; thread = 1.; }
  }
  v += weave * .04 + .10 * sm(.55, 1., key);
  v -= .30 * pow(h.edge, 3.) * mix(1., .5, sm(-.2, .7, h.n.y));
  var o = cloth(v);
  let t = sm(.004, -.002, thread) * fine; o = mix(o, cloth(v + .24) * vec3f(1.10, 1.02, 1.), t * .75);
  o = mix(o, mix(lin(0x0A1A4Au), lin(0x1D3F96u), sm(-.9, .2, key)), under);
  return o * mix(vec3f(.30, .32, .48), vec3f(1), h.ao);
}
