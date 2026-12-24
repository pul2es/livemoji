//! name: Snowman
//! char: ⛄
//! kind: free
//! zoom: 1.085
//! turn: 0.40
//! poke: squash=-.9 hop=1.0 flip=1.7

// He stands on y = -1. A click: he ducks, the hat stays in the air and turns over, his
// head goes round once, and he comes up under the hat again.
fn wave(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
var<private> low: f32;     // his height against rest
var<private> arm: vec4f;   // cosine and sine of the left arm, then of the right one
var<private> face: vec2f;  // of the head's turn
var<private> cap: vec4f;   // of the hat's turn; its place
var<private> tail: vec2f;
fn cs(a: f32) -> vec2f { return vec2f(cos(a), sin(a)); }
fn ready() {
  let up = wave(.02, .20, .52, .74); let t = m.time;
  low = 1. - .24 * up + .03 * wave(.70, .80, .82, .98);
  let joy = wave(.04, .16, .75, .96) * (.22 + .22 * sin(m.flip * 50.));
  arm = vec4f(cs(-.12 + m.warm * .10 * sin(t * 2.3) + joy), cs(.10 + m.warm * (.12 + .22 * sin(t * 6.)) + joy));
  face = cs(-TAU * sm(.10, .66, m.flip) + .06 * m.warm * sin(t * 1.5));
  let turn = TAU * sm(.08, .60, m.flip);
  cap = vec4f(cs(-.085 + turn), .045, .555 - .02 * up + 1.5 * max(low - 1., 0.));
  tail = vec2f(.10, .34) + m.warm * vec2f(.07, .10) * sin(t * vec2f(2.1, 2.6) + vec2f(0, .7)) + .3 * up * sin(m.flip * 26.);
}
fn pose() -> mat3x3f { return rz(.028 * m.warm * sin(m.time * 2.3)) * rx(.13); }

fn body(p: vec3f) -> f32 { return smax(ellipsoid(p - vec3f(0, -.485, 0), vec3f(.660, .525, .60)), -.985 - p.y, .16); }
const HEAD = vec3f(0, .250, .02);
fn on_head(p: vec3f) -> vec3f { let q = p - HEAD; return vec3f(face.x * q.x + face.y * q.z, q.y, face.x * q.z - face.y * q.x); }
// Coal: eyes and the two outer pairs of the smile, its middle, two buttons.
fn coal(p: vec3f) -> f32 {
  let h = on_head(p); let x = abs(h.x);
  let a = vec4f(.160, .190, .104, 0.) - x; let b = vec4f(.100, -.088, -.156, -.182) - h.y; let c = vec4f(.378, .372, .378, .380) - h.z;
  let r = vec4f(.066, .032, .033, .034) + .010 * m.small;
  let d = sqrt(a * a + b * b * vec4f(.80, 1., 1., 1.) + c * c) - r;
  let y = vec2f(-.375, -.640) - p.y; let z = vec2f(.565, .558) - p.z;
  let e = sqrt(p.x * p.x + y * y + z * z) - .062 - .010 * m.small;
  return min(min(min(d.x, d.y), min(d.z, d.w)), min(e.x, e.y));
}
const NOSE = vec3f(-.142, -.032, .420);   // from its root to its tip
fn nose(p: vec3f) -> f32 {
  let q = on_head(p) - vec3f(.010, .012, .385); let l = dot(q, NOSE) / dot(NOSE, NOSE); let k = sat(l);
  return (length(q - NOSE * k) - mix(.068 + .012 * m.small, .010, k) - .010 * k * (1. - k)) * .95;
}
fn in_hat(p: vec3f) -> vec3f { let q = vec3f(p.x, (p.y + 1.) * low - 1., p.z) - vec3f(cap.zw, .0); return vec3f(cap.x * q.x + cap.y * q.y, cap.x * q.y - cap.y * q.x, q.z); }
fn hat(q: vec3f) -> f32 {
  let r = length(q.xz);
  let v = vec2f(r - .295 - .10 * sq(q.y - .10), abs(q.y - .195) - .215) + .028;
  let crown = length(max(v, vec2f(0))) + min(max(v.x, v.y), 0.) - .028;
  // The brim rolls up a little at both sides.
  let b = vec2f(r - .455, abs(q.y - .34 * q.x * q.x + .012) - .022) + .020;
  return min(crown, (length(max(b, vec2f(0))) + min(max(b.x, b.y), 0.) - .020) * .94);
}
// The scarf: a loop round the neck, a knot, two ends that lie on the belly.
const KNOT = vec2f(.205, -.085);
var<private> wrap: f32;
fn loop_(p: vec3f) -> f32 {
  // Twice round: the upper turn sits closer and lies over the lower one.
  let y = p.y - vec2f(-.062, -.132) - vec2f(-.060, .020) * p.x; let x = length(vec2f(p.x, p.z - .01)) - vec2f(.350, .428) + .20 * y;
  let a = sqrt(x * x / vec2f(.0132, .0100) + y * y / vec2f(.0056, .0052)); let b = sqrt(x * x / vec2f(.000174, .0001) + y * y / vec2f(.0000314, .000027));
  let d = a * (a - 1.) / max(b, vec2f(1e-4)); wrap = d.x - d.y; return min(d.x, d.y);
}
fn end_(p: vec3f, belly: f32, a: f32, long: f32, lift: f32) -> vec3f {
  let v = turn2(p.xy - KNOT, -a); let w = .080 + .05 * sat(-v.y);
  var d = box2(v + vec2f(0, long * .5), vec2f(w, long * .5), .012);
  let s = (fract(v.x / .0330) - .5) * .0330;
  d = max(d, sm(-long + .085, -long + .070, v.y) * (.0125 - abs(s)) * (1. - m.small));
  return vec3f(smax(d, abs(belly - lift) - .030, .035), v);
}
fn twig(p: vec3f, a: vec2f, b: vec2f, r0: f32, r1: f32) -> f32 {
  let d = b - a; let k = sat(dot(p.xy - a, d) / dot(d, d)); return length(vec3f(p.xy - a - d * k, p.z)) - mix(r0, r1, k);
}
fn in_arm(p: vec3f) -> vec3f {
  let t = select(arm.xy, arm.zw, p.x > 0.); let q = vec3f(abs(p.x), p.yz) - vec3f(.530, -.290, .05);
  return vec3f(t.x * q.x + t.y * q.y, t.x * q.y - t.y * q.x, q.z);
}
fn arms(p: vec3f) -> f32 {
  let q = in_arm(p); let f = .014 * m.small;
  var d = twig(q, vec2f(-.09, -.05), vec2f(.200, .165), .036 + f, .029 + f);
  d = smin(d, twig(q, vec2f(.200, .165), vec2f(.330, .500), .029 + f, .013 + f), .015);
  d = smin(d, twig(q, vec2f(.205, .180), vec2f(.425, .270), .022 + f, .011 + f), .025);
  return smin(d, twig(q, vec2f(.225, .250), vec2f(.150, .440), .020 + f, .010 + f), .025);
}
// All its parts here: snow, coal, nose, hat; loop, both ends, arms.
var<private> part: vec4f;
var<private> soft: vec4f;
var<private> end_a: vec3f;
var<private> end_b: vec3f;
var<private> belly: f32;
fn map(at: vec3f) -> f32 {
  let p = vec3f(at.x, (at.y + 1.) / low - 1., at.z);
  belly = body(p);
  part = vec4f(min(belly, ellipsoid(p - HEAD, vec3f(.435, .418, .425))), coal(p), nose(p), hat(in_hat(p)));
  end_a = end_(p, belly, tail.x, .54, .036); end_b = end_(p, belly, tail.y, .44, .020);
  soft = vec4f(loop_(p), max(end_a.x, -p.z), max(end_b.x, -p.z), arms(p));
  let a = min(part, soft); return min(min(a.x, a.y), min(a.z, a.w)) * min(low, 1.);
}

fn white(v: f32) -> vec3f {
  var c = mix(hex(0x6C86A8u), hex(0x9DB4CEu), sm(.0, .26, v)); c = mix(c, hex(0xCBDAE9u), sm(.18, .48, v));
  c = mix(c, hex(0xEAF1F8u), sm(.40, .70, v)); return mix(c, hex(0xFCFDFEu), sm(.66, .92, v));
}
fn red(v: f32) -> vec3f {
  var c = mix(hex(0x5E0612u), hex(0xA80F1Cu), sm(.0, .34, v)); c = mix(c, hex(0xDB2127u), sm(.28, .62, v));
  return mix(c, hex(0xF0504Au), sm(.60, 1., v));
}
// Rows of small V's, as a knitted thing shows them. u runs along the scarf.
fn knit(u: f32, v: f32) -> f32 {
  let x = abs(fract(v) - .5); let s = abs(fract(u - x * 1.3) - .5);
  return (sm(.5, .15, s) - .55) * .5 - .6 * sm(.10, .0, x) * .6 - .5 * sm(.40, .5, x);
}
fn paint(at: vec3f, nl: vec3f, ao: f32) -> vec3f {
  let n = to_world(nl); let edge = 1. - sat(n.z);
  let p = vec3f(at.x, (at.y + 1.) / low - 1., at.z); let ih = in_hat(p);
  let ds = part.x; let dc = part.y; let dn = part.z; let dh = part.w; let dk = min(soft.x, min(soft.y, soft.z)); let da = soft.w;
  let near = min(min(min(ds, dc), min(dn, dh)), min(dk, da)) + .0001;
  let key = dot(n, normalize(vec3f(-.36, .72, .60)));
  if (dh <= near) {
    // Felt: a broad dull sheen, and a lighter line where it turns away.
    var v = .5 + .5 * key;
    var c = mix(hex(0x0C0C10u), hex(0x24252Bu), sm(.15, .60, v)); c = mix(c, hex(0x4B4D57u), sm(.55, 1.0, v));
    c = mix(c, hex(0x8A8E9Au), .55 * pow(edge, 3.) * sm(-.3, .7, n.y));
    let band = step(.0, ih.y) * sm(.118, .112, ih.y) * step(length(ih.xz), .307 + .10 * sq(ih.y - .10));
    c = mix(c, red(.10 + .62 * v) * .92, band);
    return mix(c * .30, c, ao);
  }
  if (da <= near) {
    let q = in_arm(p); let grain = noise(vec2f(q.x + q.y, q.x - q.y) * vec2f(16., 90.));
    let v = .5 + .5 * key + .28 * (grain - .5) * (1. - m.small);
    var c = mix(hex(0x2A130Au), hex(0x5E3520u), sm(.12, .55, v)); c = mix(c, hex(0x9A6A45u), sm(.55, 1.05, v));
    return mix(c * .5, c, ao);
  }
  if (dn <= near) {
    let q = on_head(p) - vec3f(.010, .012, .385); let k = dot(q, NOSE) / dot(NOSE, NOSE);
    let v = .5 + .5 * key;
    var c = mix(hex(0xA43402u), hex(0xE8650Cu), sm(.10, .52, v)); c = mix(c, hex(0xFB8A1Eu), sm(.45, .80, v)); c = mix(c, hex(0xFFB65Cu), sm(.78, 1.0, v));
    let ring = bump(k - .22, .020) + bump(k - .42, .018) * sm(.0, .4, n.x + .2) + bump(k - .62, .016);
    c = mix(c, hex(0xA63A04u), .45 * ring * (1. - m.small));
    return mix(c * vec3f(.62, .42, .40), c, ao);
  }
  if (dc <= near) {
    var c = mix(hex(0x08080Bu), hex(0x24252Au), sm(-.2, .75, key)); 
    c = mix(c, hex(0xB9C2CEu), sm(.955, .992, dot(n, normalize(vec3f(-.34, .50, .80)))) * .85);
    c = mix(c, hex(0x5A616Cu), .5 * pow(edge, 3.) * sm(-.8, .2, -n.y));
    return c;
  }
  if (dk <= near) {
    let a = end_a; let b = end_b; let on_a = a.x <= b.x; let e = select(b, a, on_a);
    let hang = min(soft.y, soft.z) < soft.x;
    var v = .46 + .46 * key; var u = vec2f(0); let long = select(.44, .54, on_a);
    if (hang) { u = vec2f(e.z / .040, e.y / .0400 + .5); }
    else { v -= .05; u = vec2f(atan2(p.x, p.z) * 8.0, (p.y + .09) / .062 + select(.5, .1, wrap < 0.)); v -= .30 * exp(-abs(wrap) / .012); }
    let fringe = f32(hang) * sm(-long + .085, -long + .078, e.z);
    v += knit(u.x, u.y) * .34 * (1. - m.small) * (1. - fringe);
    var c = red(v);
    let y = -e.z / long; let stripe = f32(hang) * (sm(.56, .565, y) * sm(.645, .64, y) + sm(.70, .705, y) * sm(.785, .78, y));
    c = mix(c, white(v + .12), stripe * .96);
    if (hang) { c = mix(c * vec3f(.45, .30, .36), c, sm(-.02, .075, soft.x)); if (!on_a) { c *= mix(vec3f(.55, .45, .5), vec3f(1), sm(.0, .06, a.x)); } }
    return mix(c * vec3f(.42, .24, .30), c, ao);
  }
  // Snow, pressed by hand: broad shallow dents, a fine grain.
  let g = p * 5.5; let lump = noise(g.xy + g.z * .7) - .5; let grain = noise(p.xy * 75. + p.z * 31.) - .5;
  let own = select(-.485, .250, ds < belly - .0001);
  var v = .455 + .44 * key + .13 * (p.y - own) + (.05 * lump + .035 * grain) * (1. - m.small);
  // Light comes back from the ground, blue.
  var c = white(v);
  c = mix(c, hex(0x86A0C2u), pow(edge, 2.6) * mix(.80, .42, sm(-.3, .8, n.y)));
  let shade_ = .75 * exp(-max(dh, 0.) / .045) + .80 * exp(-max(dk, 0.) / .035) + .75 * exp(-max(dc, 0.) / .010) + .7 * exp(-max(dn, 0.) / .028) + .6 * exp(-max(da, 0.) / .02);
  c = mix(c, hex(0x6480A6u), .62 * sat(shade_));
  return mix(c * vec3f(.55, .64, .78), c, ao);
}

fn render(at: vec2f, px: f32) -> vec4f {
  let s = m.squash; let q = vec2f(at.x * sqrt(s), (at.y + 1.) / s - 1.);
  let d = to_local(vec3f(0, 0, -1)); let o = to_local(vec3f(q, 1.4)); let mid = to_local(vec3f(spot.at.x * sqrt(s), (spot.at.y + 1.) / s - 1., 1.4));
  ready();
  // One loop does it all: the pixel's beam, the ray of this sample, then nine looks around
  // the point it met. So the shape is compiled only once.
  var beam = spot.start < 0. && m.grid > 1.; var t = max(spot.start, 0.); let r = spot.r * 1.1;
  var look = -1; var p = o; var n = vec3f(0); var ao = 0.; var k = 1.; var near = 9.;
  for (var i = 0; i < 140 + min(i32(m.res), 0); i++) {
    var x = select(o, mid, beam) + d * t; let j = f32(look - 3); let far = .014 * j * j + .01;
    let e = vec3f(vec3i(((look + 3) >> 1u) & 1, (look >> 1u) & 1, look & 1)) * 2. - 1.;
    if (look >= 0) { x = p + select(n * far, e * .0010, look < 4) * f32(look < 8); }
    let h = map(x);
    if (look >= 0) {
      if (look < 4) { n += e * h; if (look == 3) { n = normalize(n); } } else if (look < 8) { ao += max(far - h, 0.) * k; k *= .62; }
      look++; if (look > 8) { break; }
    } else if (beam) {
      if (h * .92 - r < .003 || t > 2.6) { beam = false; spot.start = t; } else { t += h * .92 - r; }
    } else if (h < .0008 || (i > 110 && h < .01)) { p = x; look = 0; }
    else if (t > 2.6 || i > 110) { break; }
    else { t += h * .92; }
  }
  var c = vec4f(0);
  if (look > 8) { c = vec4f(clamp(paint(p, n, sat(1. - 2.6 * ao)), vec3f(0), vec3f(1)), 1.); }
  // Flakes drift down past him while he is touched.
  if (m.warm > .01) {
    for (var i = 0; i < 7 + min(i32(m.res), 0); i++) {
      let x = f32(i); let k = fract(m.time * (.16 + .03 * sin(x * 2.)) + x * .377); let side = select(-1., 1., (i & 1) == 0);
      let o = vec2f(side * (.62 + .30 * fract(x * .61)) + .05 * sin(m.time * 1.6 + x * 2.), .96 - 1.75 * k);
      let e = length(at - o) - .020 - .010 * fract(x * .43);
      let a = sat(.5 - e / px) * m.warm * sm(.0, .12, k) * sm(1., .82, k);
      c = mix(c, vec4f(mix(hex(0xE9F2FBu), hex(0x9FBAD8u), sm(-.022, .004, e)), 1.), a);
    }
  }
  return c;
}
