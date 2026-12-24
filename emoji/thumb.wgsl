//! name: Thumbs up
//! char: 👍
//! kind: free
//! zoom: 1.02
//! turn: 0.32
//! poke: squash=1.5 hop=2.4 act=8

// Two outlines of arcs that run into each other: the hand with its thumb, then the cuff
// that lies under it. Middle, radius (below 0 where it is hollow), sine of half the
// opening; and the direction of its middle.
const HAND = 42;
const ALL = 62;
const ARC = array<vec4f, ALL>(
  vec4f(0.0090, 0.7635, 0.1875, 0.19514), vec4f(-0.0315, 0.6658, 0.2933, 0.12615), vec4f(0.0373, 0.7571, 0.1790, 0.17549), vec4f(-0.4540, 0.4406, 0.7633, 0.04175),
  vec4f(-0.0395, 0.6610, 0.2939, 0.15617), vec4f(-0.2715, 0.6200, 0.5295, 0.08742), vec4f(-0.2002, 0.6200, 0.4582, 0.09526), vec4f(-12.0234, 2.9039, 12.5000, 0.00351),
  vec4f(-0.4360, 0.5770, 0.6815, 0.04015), vec4f(0.3908, 0.3462, -0.1769, 0.15300), vec4f(0.3520, 0.3448, -0.1381, 0.18665), vec4f(0.4147, 0.3721, -0.2064, 0.12607),
  vec4f(0.3359, 0.3105, -0.1064, 0.34161), vec4f(0.4447, 0.8206, -0.6280, 0.06148), vec4f(0.3676, -0.0607, 0.2566, 0.35265), vec4f(0.3788, -0.0500, 0.2412, 0.37219),
  vec4f(-0.5710, -0.0500, 1.1910, 0.13830), vec4f(3.6788, -1.2605, -3.2279, 0.05146), vec4f(0.2719, -0.6598, 0.2316, 0.44931), vec4f(0.1633, -0.4429, 0.4742, 0.23855),
  vec4f(0.1715, 0.0262, 0.9433, 0.09372), vec4f(0.1811, 0.0725, 0.9907, 0.08928), vec4f(-0.0359, -0.4645, 0.4115, 0.10650), vec4f(0.1516, -0.1889, 0.7448, 0.05907),
  vec4f(-0.1524, -0.5386, 0.2814, 0.19739), vec4f(1.3975, 0.2251, 2.0093, 0.02819), vec4f(0.3229, -0.2311, 0.8418, 0.10345), vec4f(0.3792, -0.2200, 0.8992, 0.09692),
  vec4f(0.7112, -0.2200, 1.2312, 0.06128), vec4f(-0.2864, -0.0970, 0.2261, 0.31709), vec4f(0.7209, -1.0697, 1.6263, 0.03675), vec4f(-1.7843, 1.7333, -2.1331, 0.02802),
  vec4f(-0.7214, 0.6704, -0.6299, 0.08419), vec4f(-0.9913, 0.8618, -0.9607, 0.05531), vec4f(-0.4402, 0.5563, -0.3307, 0.15127), vec4f(-0.5653, 0.5820, -0.4584, 0.10973),
  vec4f(-1.2369, 0.5703, -1.1301, 0.04212), vec4f(1.8074, 0.8810, 1.9301, 0.02468), vec4f(4.3516, 1.0143, 4.4778, 0.00699), vec4f(-0.0243, 0.8463, 0.0986, 0.30237),
  vec4f(-0.0233, 0.8457, 0.0998, 0.32107), vec4f(0.0090, 0.7546, 0.1964, 0.16973), vec4f(-0.6200, -0.6280, 0.7070, 0.07834), vec4f(-1.4900, -6.1299, 6.2773, 0.00885),
  vec4f(-0.4585, -0.2797, 0.3369, 0.38888), vec4f(-0.5618, -0.3500, 0.4618, 0.29430), vec4f(-0.7239, -0.3500, 0.6239, 0.21152), vec4f(-0.3842, -0.5042, 0.2509, 0.47391),
  vec4f(-0.1346, -2.0807, -1.3453, 0.05687), vec4f(-0.6450, -0.2427, 0.5623, 0.13503), vec4f(-0.6450, -0.6510, 0.1540, 0.24756), vec4f(-0.6382, -0.6385, 0.1682, 0.22779),
  vec4f(-0.3610, -0.4444, 0.5066, 0.08003), vec4f(-0.2025, -0.3677, 0.6827, 0.05947), vec4f(-0.3283, -0.4111, 0.5496, 0.10585), vec4f(0.0968, -0.3600, 0.9778, 0.05973),
  vec4f(1.0429, -0.3600, 1.9239, 0.03318), vec4f(-0.2267, -0.2756, 0.6515, 0.09756), vec4f(-0.4039, -0.2281, 0.4681, 0.08449), vec4f(-0.6172, -0.1301, 0.2333, 0.16769),
  vec4f(-0.6873, -0.0624, 0.1359, 0.31427), vec4f(-0.6200, -0.4701, 0.5491, 0.08164));
const MIDDLE = array<vec2f, ALL>(
  vec2f(0.1951, 0.9808), vec2f(0.4963, 0.8682), vec2f(0.7326, 0.6806), vec2f(0.8626, 0.5059), vec2f(0.9454, 0.3258), vec2f(0.9962, 0.0874),
  vec2f(0.9955, -0.0953), vec2f(0.9812, -0.1931), vec2f(0.9732, -0.2301), vec2f(-0.9930, 0.1184), vec2f(-0.9753, -0.2208), vec2f(-0.8593, -0.5114),
  vec2f(-0.5303, -0.8478), vec2f(-0.1482, -0.9890), vec2f(0.4329, 0.9015), vec2f(0.9282, 0.3722), vec2f(0.9904, -0.1383), vec2f(-0.9746, 0.2241),
  vec2f(0.8018, -0.5976), vec2f(0.2216, -0.9751), vec2f(-0.1111, -0.9938), vec2f(-0.2903, -0.9569), vec2f(-0.4712, -0.8820), vec2f(-0.6103, -0.7921),
  vec2f(-0.7921, -0.6104), vec2f(-0.9091, -0.4165), vec2f(-0.9560, -0.2934), vec2f(-0.9953, -0.0969), vec2f(-0.9981, 0.0613), vec2f(-0.9025, 0.4307),
  vec2f(-0.6933, 0.7206), vec2f(0.6870, -0.7266), vec2f(0.7641, -0.6451), vec2f(0.8465, -0.5324), vec2f(0.9379, -0.3469), vec2f(0.9957, -0.0924),
  vec2f(0.9982, 0.0596), vec2f(-0.9970, -0.0770), vec2f(-0.9990, -0.0454), vec2f(-0.9641, 0.2656), vec2f(-0.6194, 0.7851), vec2f(-0.1697, 0.9855),
  vec2f(0.0783, 0.9969), vec2f(0.1649, 0.9863), vec2f(0.5430, 0.8398), vec2f(0.9557, 0.2943), vec2f(0.9774, -0.2115), vec2f(0.6058, -0.7956),
  vec2f(-0.2124, 0.9772), vec2f(0.1350, -0.9908), vec2f(-0.2476, -0.9689), vec2f(-0.6670, -0.7451), vec2f(-0.8624, -0.5062), vec2f(-0.9245, -0.3812),
  vec2f(-0.9747, -0.2237), vec2f(-0.9982, -0.0597), vec2f(-0.9994, 0.0332), vec2f(-0.9866, 0.1633), vec2f(-0.9406, 0.3395), vec2f(-0.8256, 0.5642),
  vec2f(-0.4646, 0.8855), vec2f(-0.0816, 0.9967));

fn pose() -> mat3x3f { return rz(.15 * m.act + .022 * m.warm * sin(m.time * 1.9)); }

// Distance to an outline and the way out of it. Neighbours share their tangents, so
// the nearest point is always the foot of a plumb line and the ends need no care.
fn line(p: vec2f, first: i32, end: i32) -> vec3f {
  var b = vec3f(9., 0., 1.);
  for (var i = first; i < end + min(i32(m.res), 0); i++) {
    let a = ARC[i]; let w = MIDDLE[i]; let v = p - a.xy; let l = length(v); let d = l - abs(a.z);
    if (abs(d) < abs(b.x) && dot(v, w) > 0. && abs(v.x * w.y - v.y * w.x) <= a.w * l + 3e-4) { b = vec3f(d, v / max(l, 1e-4)) * sign(a.z); }
  }
  return b;
}
// The thumb bends back from its lower joint.
fn bent(p: vec2f) -> vec2f { return vec2f(p.x + (.30 * m.act + .035 * m.warm * sin(m.time * 1.9 + .8)) * sq(max(p.y - .28, 0.)), p.y); }

// Four fingers at once, fore to little: middles, half sizes, corners.
const FX = vec4f(.511, .513, .488, .455); const FY = vec4f(.035, -.261, -.546, -.820);
const FW = vec4f(.369, .366, .336, .270); const FH = vec4f(.160, .149, .147, .131);
struct Four { d: vec4f, x: vec4f, y: vec4f }
fn fingers(p: vec2f) -> Four {
  let r = FH * .97; let x = p.x - FX; let y = p.y - FY + .05 * x * x; let q = abs(x) - FW + r; let e = abs(y) - FH + r;
  let u = max(q, vec4f(0)); let v = max(e, vec4f(0));
  return Four(sqrt(u * u + v * v) + min(max(q, e), vec4f(0)) - r, x, y);
}

// Skin from the deepest shade (0) to the light (1).
fn flesh(v: f32) -> vec3f {
  var c = mix(hex(0xC06A08u), hex(0xE08E14u), sm(.0, .26, v)); c = mix(c, hex(0xF6AC24u), sm(.18, .50, v));
  c = mix(c, hex(0xFFCC34u), sm(.42, .78, v)); return mix(c, hex(0xFFDA56u), sm(.74, 1., v));
}
const FOLD = vec3f(.70, .33, .03);

// Where the ray of this pixel meets the height z over the plane of the hand.
fn under(at: vec2f, z: f32) -> vec2f {
  let q = at - R[2].xy * z; let k = R[0].x * R[1].y - R[1].x * R[0].y;
  return vec2f(q.x * R[1].y - q.y * R[1].x, q.y * R[0].x - q.x * R[0].y) / k;
}
// Full and matt: brightest where it faces us, a little more from above.
fn light(n: vec2f) -> f32 {
  let w = R * vec3f(n, sqrt(max(1. - dot(n, n), 0.)));
  return -.04 + .98 * max(w.z, 0.) + .22 * dot(w.xy, vec2f(-.20, .98));
}
// The slope of a round edge: b is a line, wide how far in the edge reaches.
fn roll(b: vec3f, wide: f32) -> vec2f { let s = 1. - sat(-b.x / wide); return b.yz * s * sqrt(s) * .97; }

fn render(at: vec2f, px: f32) -> vec4f {
  let q = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  var c = vec3f(0); var cover = 0.;
  let f0 = fingers(under(q, .12)); let df = min(min(f0.d.x, f0.d.y), min(f0.d.z, f0.d.w));
  if (df > -px) {
    let g = under(q, .0); let cuff = line(g, HAND, ALL);
    let p = bent(under(q, .06)); let hand = line(p, 0, HAND);
    let a0 = sat(.5 - cuff.x / px); let a1 = sat(.5 - (hand.x - .028 * m.small * sm(.1, .4, p.y)) / px);
    if (max(a0, a1) <= 0. && df > px) { return vec4f(0); }
    // At its rim the cuff goes under the hand in a fold; in the middle one runs into the other.
    let open_ = sm(.43, .06, abs(p.y + .35)) * sm(-.20, -.36, p.x);
    c = flesh(light(roll(cuff, .30)));
    c = mix(c, FOLD, .50 * exp(-max(hand.x, 0.) / .045) * (1. - open_) * (1. - m.small) * sm(.02, .10, -cuff.x + .06));
    if (hand.x < px) {
      let wide = mix(.42, .20, sm(-.10, .50, p.y));
      let n = roll(hand, wide) * (1. - .9 * open_);
      let near = fingers(p); let gap = max(min(min(near.d.x, near.d.y), min(near.d.z, near.d.w)), 0.);
      var v = light(n) - .40 * exp(-gap / .13) * sm(.34, .12, p.y);
      var h = flesh(v);
      h = mix(h, FOLD, .75 * exp(-max(df, 0.) / mix(.022, .032, m.small)) * sm(.24, .02, p.y));
      c = mix(c, h, a1 * mix(1., sm(.0, .22, -hand.x), open_));
    }
    cover = max(a0, a1);
  }
  if (df < px) {
    // One finger answers for the pixel: the nearest.
    let p = under(q, .24); let f = fingers(p);
    let one = vec4f(f0.d == vec4f(df)); let pick = one / max(dot(one, vec4f(1)), 1.);
    let h = dot(FH, pick); let hw = dot(FW, pick); let x = dot(f.x, pick); let y = dot(f.y, pick) / h;
    let e = max(abs(x) - (hw - h), 0.) / h * sign(x);
    let k = min(length(vec2f(e, y)), 1.); let n = vec2f(e, y) * k * .95;
    // The last bones of the fingers turn away towards the palm.
    var t = flesh(light(n) - .36 * sm(-.02, -.27, x + hw - .37));
    let next = min(min(select(f0.d.x, 9., one.x > 0.), select(f0.d.y, 9., one.y > 0.)), min(select(f0.d.z, 9., one.z > 0.), select(f0.d.w, 9., one.w > 0.)));
    t = mix(t, FOLD, .80 * exp(-max(next - df, 0.) * .5 / mix(.013, .022, m.small)));
    let a = sat(.5 - df / px);
    c = mix(c, t, a / max(a + cover * (1. - a), 1e-4)); cover = a + cover * (1. - a);
  }
  return vec4f(c * cover, cover);
}
