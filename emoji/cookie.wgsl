//! name: Cookie
//! char: 🍪
//! kind: free
//! zoom: 1.03
//! turn: 0.45
//! idle: 1.0
//! poke: squash=-.8 act=4 flip=1.9

// A flat round of dough facing the viewer, marched.
const KEY = vec3f(-.40, .76, .51);
const STEP = .88;
fn pose() -> mat3x3f { return rx(-.09) * ry(.05) * rz(.03 * m.warm * sin(m.time * 2.1)); }

// How far the bite has gone in: it comes in three snaps, and the dough grows back.
fn bite() -> f32 {
  let f = m.flip;
  return select(0., (.55 * sm(.02, .07, f) + .45 * sm(.13, .18, f)) * sm(.93, .56, f), f < 1.);
}
// Where the chunks of chocolate sit: x, y, size; then the shape of each: cosine and
// sine of its turn, how long it is, how its top leans.
const CX = mat2x4f(-.40, .33, .03, .64, -.65, -.30, .37, .09);
const CY = mat2x4f(.50, .62, .13, .09, -.05, -.46, -.37, -.77);
const CR = mat2x4f(.155, .110, .150, .125, .115, .165, .140, .090);
const HC = mat2x4f(.92, .36, .77, -.42, .98, .25, .70, .50);
const HS = mat2x4f(.39, .93, -.64, .91, -.20, .97, .71, -.87);
const HL = mat2x4f(.75, .95, .66, .72, .85, .80, .70, .90);
const HT = mat2x4f(.50, -.40, .70, -.55, .40, .20, -.70, .55);

struct Parts { dough: f32, chip: f32, cut: f32, e: f32, gap: f32, q: vec2f }
fn parts(p: vec3f, b: f32) -> Parts {
  let l = length(p.xy); let u = p.xy / max(l, 1e-3);
  let u2 = vec2f(u.x * u.x - u.y * u.y, 2. * u.x * u.y); let u3 = vec2f(u2.x * u.x - u2.y * u.y, u2.x * u.y + u2.y * u.x);
  let u5 = vec2f(u2.x * u3.x - u2.y * u3.y, u2.x * u3.y + u2.y * u3.x);
  let e = l - (.950 + dot(u2, vec2f(.002, -.002)) + dot(u3, vec2f(.004, .004)) + dot(u5, vec2f(-.002, .003)));
  // Low hills on top; it sinks towards the rim.
  let hill = .012 * sin(p.x * 6.3 + 1.7 * sin(p.y * 4.1)) * sin(p.y * 5.7 + 1.1);
  let k = sat(-e / .36); let top = .150 + .095 * k * (2. - k) + hill * sat(-e * 6.);
  // The nearest chunk: a blunt lump, with the dough drawn up around it.
  let xa = p.x - CX[0]; let ya = p.y - CY[0]; let xb = p.x - CX[1]; let yb = p.y - CY[1];
  let da = sqrt(xa * xa + ya * ya) - CR[0]; let db = sqrt(xb * xb + yb * yb) - CR[1];
  let ma = min(min(da.x, da.y), min(da.z, da.w)); let mb = min(min(db.x, db.y), min(db.z, db.w)); let mm = min(ma, mb);
  let wa = select(vec4f(0), vec4f(1), da == vec4f(mm)); let wb = select(vec4f(0), vec4f(1), db == vec4f(mm));
  let r = dot(wa, CR[0]) + dot(wb, CR[1]); let hc = dot(wa, HC[0]) + dot(wb, HC[1]); let hs = dot(wa, HS[0]) + dot(wb, HS[1]);
  let hl = dot(wa, HL[0]) + dot(wb, HL[1]); let ht = dot(wa, HT[0]) + dot(wb, HT[1]);
  let o0 = vec2f(dot(wa, xa) + dot(wb, xb), dot(wa, ya) + dot(wb, yb));
  let o = vec2f(hc * o0.x + hs * o0.y, hc * o0.y - hs * o0.x);
  // Broader at one end, and bent a little.
  let y = o.y + .30 * ht * o.x * o.x / r - .06 * ht * r; let half = r * hl * (1. - (.22 + .40 * ht) * o.x / r);
  let gap = length(max(vec2f(abs(o.x) - r * .52, abs(y) - half * .42), vec2f(0))) - r * .46;
  let lean = p.z - .235 - (.30 * ht * o.x + .22 * y) ;
  let chip = smax(gap, abs(lean + .8 * dot(o, o)) - r * .50, r * .62) * .92;
  let lip = .020 * bump(gap - .014, .040);
  var dough = smax(e, abs(p.z) - top - lip, .20);
  dough = smax(dough, -max(gap + .006, .15 - p.z), .022);
  // Teeth leave a row of scallops.
  var bit = 9.;
  if (b > .001) {
    let w = p.xy - vec2f(.80, .62) * (1.62 - .56 * b); let a = atan2(w.y, w.x);
    bit = (length(w) - .40 - .060 * sqrt(abs(sin(a * 4.5 + .6)) + .01)) * .85;
    dough = smax(dough, -bit, .014);
    return Parts(dough, smax(chip, -bit, .010), bit, e, gap, p.xy);
  }
  return Parts(dough, chip, bit, e, gap, p.xy);
}
fn near(t: Parts) -> f32 { return min(t.dough, t.chip); }

// Cracks of a baked top: they run along the borders of cells and come only in places.
// Gives the slope across the crack and how deep the point lies in it.
fn cracks(at: vec2f) -> vec3f {
  let p = at + .11 * vec2f(noise(at * 5.), noise(at * 5. + 40.)); let i = floor(p);
  var a = vec3f(9.); var b = vec3f(9.);
  for (var k = 0; k < 9 + min(i32(m.res) - 1, 0); k++) {
    let c = i + vec2f(f32(k % 3), f32(k / 3)) - 1.; let v = c + .1 + .8 * vec2f(hash(c), hash(c + 31.7)) - p; let d = dot(v, v);
    if (d < a.z) { b = a; a = vec3f(v, d); } else if (d < b.z) { b = vec3f(v, d); }
  }
  let n = normalize(b.xy - a.xy); let d = dot(.5 * (a.xy + b.xy), n);
  let on = sm(.44, .80, noise(at * 1.3 + 5.)); let wide = .075 * on + .001;
  return vec3f(n * sm(wide, wide * .3, d) * on, sm(wide, .0, d) * on);
}
fn grain(p: vec2f) -> f32 { let q = vec2f(.80 * p.x - .60 * p.y, .60 * p.x + .80 * p.y); return .010 * noise(q * 11.) + .0048 * noise(p * 23.) + .0020 * noise(q.yx * 52.); }

struct Hit { p: vec3f, nl: vec3f, n: vec3f, r: vec3f, key: f32, ao: f32, edge: f32, t: Parts }
fn shade(h: Hit) -> vec3f {
  let t = h.t; let fine = 1. - m.small; let q = t.q;
  let bitten = sm(.020, .004, t.cut);
  if (t.chip < t.dough) {
    let w = h.key;
    var c = mix(lin(0x1C0B06u), lin(0x46251Au), sm(-.35, .45, w)); c = mix(c, lin(0x6E4536u), sm(.35, .85, w));
    c = mix(c, lin(0xA88070u), lamp(h.r, normalize(vec3f(-.40, .74, .54)), vec2f(.14, .12), .30) * .75 * (1. - bitten));
    c = mix(c, lin(0x5A3222u), bitten * .6);
    return c * mix(vec3f(.42, .30, .26), vec3f(1), h.ao);
  }
  // The relief bends the light on the flat top.
  var n = h.n; var deep = 0.;
  if (m.small < .5) {
    let s = .006; var g = vec2f(0);
    for (var i = 0; i < 3 + min(i32(m.res) - 1, 0); i++) {
      let k = vec2f(f32(i & 1), f32(i >> 1u)); g += grain(q + k * s) * (k - select(0., 1., i == 0)) / s;
    }
    let v = cracks(q * 3.4 + 2.);
    n = normalize(n - to_world(vec3f(g * 1.0 - v.xy * .38, 0.)) * sm(-.1, .45, h.nl.z) * (1. - bitten)); deep = v.z;
  }
  let w = dot(n, normalize(KEY)) + .16 * q.y - .05 * q.x;
  var c = mix(lin(0x824716u), lin(0xC08340u), sm(-.40, .26, w)); c = mix(c, lin(0xDFAC66u), sm(.18, .54, w));
  c = mix(c, lin(0xF3D299u), sm(.50, .92, w));
  // Baked darker towards the rim and in patches.
  c = mix(c, c * lin(0xDDAA7Au), sm(-.34, -.02, t.e) * .80);
  c = mix(c, c * lin(0xE2B27Eu), sm(.45, .75, noise(q * 3.1 + 4.)) * .40);
  c = mix(c, c * vec3f(.62, .44, .30), deep * .55);
  // Crumb where it was bitten.
  let crumb = mix(lin(0xB98245u), lin(0xF3D49Cu), sm(-.3, .6, h.key + .7 * (noise(vec2f(q.x - q.y, h.p.z) * 34.) - .5)));
  c = mix(c, crumb, bitten);
  // Short warm shade around the chunks.
  c *= mix(vec3f(.60, .40, .28), vec3f(1), sm(-.02, .040, t.gap));
  c = mix(c, lin(0x7A3E12u), pow(h.edge, 3.) * .55);
  return c * mix(vec3f(.48, .28, .16), vec3f(1), h.ao);
}

fn corner(i: i32) -> vec3f { return vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.; }
// Crumbs that fly from the bite and fall.
fn crumbs(at: vec2f, px: f32) -> vec4f {
  let u = (m.flip - .05) * 1.9; if (u <= 0. || u > 1.1) { return vec4f(0); }
  var c = vec4f(0);
  for (var i = 0; i < 9 + min(i32(m.res) - 1, 0); i++) {
    let k = f32(i); let a = hash(vec2f(k, 1.3)); let b = hash(vec2f(k, 7.1)); let t = u - .10 * step(5., k) - .04 * a;
    if (t <= 0.) { continue; }
    let v = vec2f(.62, .46) + vec2f((a - .50) * .95, -.10 + 1.15 * hash(vec2f(k, 3.9))) * t - vec2f(0, 1.5) * t * t;
    let r = (.024 + .030 * b) * sm(.75, .45, t) * (1. + .5 * m.small);
    let d = turn2(at - v, a * 9. + t * 7.) * vec2f(1., 1.25); let g = box2(d, vec2f(r), r * .75);
    let s = mix(hex(0x9A5C22u), hex(0xEBBB78u), sm(-.6, .8, dot(at - v, vec2f(-.5, .85)) / max(r, 1e-3)));
    let e = sat(.5 - g / px) * step(.004, r);
    c = mix(c, vec4f(select(s, s * vec3f(.42, .30, .28), b > .72), 1.), e);
  }
  return c;
}
fn render(on: vec2f, px: f32) -> vec4f {
  let b = bite(); var fly = vec4f(0);
  if (m.flip < 1.) { fly = crumbs(on, px); if (fly.a > .99) { return fly; } }
  let s = m.squash; let d = to_local(vec3f(0, 0, -1));
  let o = to_local(vec3f(on.x * sqrt(s), (on.y + 1.) / s - 1., 2.));
  // The way down to the slab holds nothing. One loop goes there, takes the slope, then
  // the shade, and ends at the point itself: so the field is compiled only once.
  var t = max((o.z - .345) / max(-d.z, .2), 0.); var j = -1; var x = o + d * t; var p = x;
  var g = vec3f(0); var nl = vec3f(0); var shut = 0.; var own = Parts(); var far = 0.;
  for (var i = 0; i < 78; i++) {
    own = parts(x, b); let v = near(own);
    if (j < 0) {
      if (v >= .0006) { t += v * STEP; if (t > 3.) { return fly; } x = o + d * t; if (i < 66) { continue; } }
      if (v > .01) { return fly; }
      p = x;
    } else if (j < 4) { g += corner(j) * v; if (j == 3) { nl = normalize(g); } }
    else if (j < 7) { shut += max(far - v, 0.) * pow(.65, f32(j - 4)); }
    else { break; }
    j++; far = .022 * f32((j - 3) * (j - 3)) + .006;
    x = p + select(select(nl * far, corner(j) * .0007, j < 4), vec3f(0), j == 7);
  }
  let n = to_world(nl);
  let h = Hit(p, nl, n, reflect(vec3f(0, 0, -1), n), dot(n, normalize(KEY)), sat(1. - 3.0 * shut), 1. - sat(n.z), own);
  let c = vec4f(pow(clamp(shade(h), vec3f(0), vec3f(1)), vec3f(1. / 2.2)), 1);
  return fly + c * (1. - fly.a);
}
