//! name: Rizz
//! char: 😏
//! kind: free
//! turn: 0.34
//! zoom: 1.04
//! poke: squash=-1.3 hop=1.0 act=4 flip=1.8

// The head is a ball of radius BALL around MID; all that belongs to it is measured in its radius.
const BALL = .895;
const MID = vec2f(-.072, .082);

// ---- The click, told in the time of `flip`.
fn pulse(a: f32, b: f32) -> f32 { let t = sat((m.flip - a) / (b - a)); return sq(sin(t * 3.14159)); }
fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
var<private> wink: f32;   // 1 while the right eye is shut
var<private> brow: f32;   // how high the left brow is
var<private> teeth: vec4f; // their colour, and how much of them shows here
var<private> tooth: f32;   // place along the row, one per tooth
fn brow_now() -> f32 { return pulse(.01, .15) + pulse(.15, .31) + .35 * wink + m.warm * .55 * sq(sin(m.time * 1.9)); }
fn pose() -> mat3x3f { return rz(-.055 - .17 * hold(.22, .42, .66, .95) + .030 * m.warm * sin(m.time * 1.1)); }

// ---- What is pressed into the skin: brows and mouth.
// Stem and mouth share one line: from TAIL to BLOOM, bent like the smile. The rows of
// teeth part along it, in the very middle of the mouth.
const TAIL = vec3f(-.690, -.325, .80);
const BLOOM = vec3f(.800, -.255, .52);
const MIDWAY = .463;
const TOOTH = .108;
fn bend_at(t: f32) -> f32 { let s = (t - MIDWAY) * 1.493; return .74 * s * s / (1. + 2.4 * s * s) - .176; }
// Along the line from the middle of the mouth, and above it.
fn grin(p: vec2f) -> vec2f {
  let d = BLOOM.xy - TAIL.xy; let u = normalize(d); let q = p - TAIL.xy; let x = dot(q, u);
  return vec2f(x - MIDWAY * length(d), dot(q, vec2f(-u.y, u.x)) - bend_at(x / length(d)));
}
fn mouth(p: vec2f) -> f32 {
  var q = grin(p); q.y = (q.y - .05 * wink * sm(.0, .4, q.x)) / (1. + .42 * q.x);
  return ellipse(q, vec2f(.470, .148) + .030 * m.small) * .93;
}
fn feat(p: vec2f) -> f32 {
  let l = p.x < .02;   // one arc draws the nearer brow
  let c = select(vec2f(.470, -.178 - .02 * wink), vec2f(-.335, .280 + .092 * brow), l);
  let k = select(vec3f(.575, .36, -.17), vec3f(.275, .84, -.24), l);
  return min(arc(p, c, k.x, k.y, k.z, .044, .011) - .014 * m.small, mouth(p));
}
fn dents(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  // Three looks around the point give the slope, one its depth, one the roof above it.
  // They share a loop that is not unrolled: it compiles faster.
  var g = vec2f(0); var d = 0.; var roof = 0.; let looks = 5 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + (par * .015 + up * .036) * f32(i == 4));
    g += o * x; d += x * f32(i == 3); roof -= x * f32(i == 4);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let e = max(d, 0.); let deep = dot(g, par);
  var c = col + vec3f(.0, .09, .07) * exp(-e * e / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + (d + deep * .015) / px * .7)) * (1. - .40 * m.small);
  c = mix(c, fl, sat(.5 - d / px));
  if (f.y > .03) { return c; }
  // The teeth, clenched: one clean band, with only a breath of the partings.
  let q = grin(f + par * .022); let te = smax(d + deep * .022 + .017 + .012 * m.small, abs(q.x) - .425, .05);
  var w = mix(hex(0xC3C8D0u), hex(0xFCFCFBu), sm(-.012, .046, roof));
  w = mix(w, hex(0xC9D3E2u), sm(-.055, -.0, te) * .55 * (1. - m.small));
  w = mix(w, hex(0xB9BCC6u), sm(.20, .44, abs(q.x)) * .55);
  let part = abs(fract(q.x / TOOTH) - .5);
  w *= 1. - .10 * sm(.40, .5, part) * (1. - m.small) * sm(.0, .03, -te);
  let in_mouth = sat(.5 - (d + .009) / px);
  teeth = vec4f(w, sat(.5 - te / px) * in_mouth); tooth = q.x / TOOTH;
  return mix(c, mix(hex(0x3E1408u), w, sat(.5 - te / px)), in_mouth);
}

// ---- An eye: a ball under a heavy lid. `side` is -1 on the left.
fn eye(col0: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32, side: f32) -> vec3f {
  let e = f - vec2f(.350 * side, .115); let x = e.x * side; var col = col0;
  let ball = ellipse(e, vec2f(.225, .205));
  let shut = select(0., wink, side > 0.);
  // The edges of the two lids; shut they meet in an arch.
  let bend = mix(.95, 2.6, shut); let low_bend = mix(-1.35, 2.6, shut);
  let top = mix(.040 - .012 * side, -.020, shut) - bend * x * x - .035 * x * (1. - shut) + .012 * m.small;
  let low = mix(-.140 + .012 * side - .035 * m.small, -.050, shut) - low_bend * x * x;
  let slope = sqrt(1. + sq(2. * bend * x));
  let lid = (e.y - top) / slope;
  // The socket: a soft shade round the ball, and light on the lower lid.
  col = mix(col, hex(0xD0720Au), sm(.085, -.01, ball) * .42 * sm(-.02, .12, e.y));
  // The lid, a round piece of the same skin.
  let dome = sat(-ball / .15) ;
  var skin_ = mix(hex(0xEE9C10u), hex(0xFFD632u), sm(.0, .42, dome));
  skin_ = mix(skin_, hex(0xFFEC6Au), bump(e.y - top - .070, .040) * sm(.2, .7, dome) * .8);
  skin_ = mix(skin_, hex(0xDB8208u), sm(.050, .0, lid) * .45);
  col = mix(col, skin_, sat(.5 - ball / px) * sm(-.03, .03, e.y - top + .02));
  let open = smax(smax(ball + .012, lid, .02), (low - e.y) * .9, .03);
  // The lower lid: a lit edge, and a soft fold under it.
  let under = low - e.y; let mid = sm(.215, .10, abs(x));
  col = mix(col, hex(0xFFF27Au), bump(under - .014, .012) * mid * .75 * (1. - m.small));
  col = mix(col, hex(0xD87A0Au), bump(under - .062, .020) * mid * .50 * (1. - m.small));
  if (open < px && shut < .97) {
    var c = mix(hex(0xFDFDFCu), hex(0xA3A7B8u), sm(-.050, .006, open) * .55);
    let gaze = vec2f(sin(m.look.x), -sin(m.look.y)) * .15 + vec2f(-.048, -.032);
    let i = e + vec2f(0, .018 * m.small) - clamp(gaze, vec2f(-.10, -.07), vec2f(.10, .02)) + par * .02; let r = length(i);
    var ic = mix(hex(0x5FC4FFu), hex(0x1560C8u), sm(-.105, .055, i.y));
    ic = mix(ic, hex(0x0A2C70u), sm(.075, .112, r) * .85);
    ic *= 1. + .10 * sin(atan2(i.y, i.x) * 17.) * sm(.045, .07, r) * sm(.11, .09, r) * (1. - m.small);
    ic = mix(ic, hex(0x071026u), sat(.5 - (r - .054 - .030 * m.small) / px));
    c = mix(c, ic, sat(.5 - (r - .112 - .012 * m.small) / px));
    c = mix(c, vec3f(1), sat(.5 - (length(i - vec2f(-.036, .030)) - .023) / px) * (1. - .6 * m.small));
    c = mix(c, hex(0xBFE9FFu), sat(.5 - (length(i - vec2f(.034, -.044)) - .011) / px) * .7 * (1. - m.small));
    // Shade thrown by the lid.
    c *= mix(vec3f(1), vec3f(.50, .50, .62), sm(.075, .0, -lid) * .85);
    col = mix(col, c, sat(.5 - open / px));
  }
  // The lash line.
  let lash = ellipse(vec2f(x - .004, e.y - top), vec2f(.220, .021 + .010 * shut + .014 * m.small)) ;
  col = mix(col, mix(hex(0x3A1503u), hex(0x7A3C06u), sm(-.01, .03, lid)), sat(.5 - lash / slope / px));
  return col;
}

// ---- The rose. Its parts are points of the head, brought to the screen.
const BITE = vec3f(.0, -.468, .95);
var<private> sway: f32;
fn on_rose(v: vec3f) -> vec2f {
  return to_world(BITE + vec3f(turn2(v.xy - BITE.xy, sway), v.z - BITE.z)).xy;
}
const SIZE = .335;
struct Rose { a: vec2f, b: vec2f, dir: vec2f }
fn rose_at() -> Rose {
  let a = on_rose(TAIL); let c = on_rose(BLOOM);
  let d = on_rose(BLOOM + vec3f(.30, -.10, .30)) - c;
  // It never leaves the picture.
  return Rose(a, vec2f(smin(c.x, .855, .10), smax(c.y, -.865, .10)), d);
}
const STALK = .026;
// Distance to the stem, how far across it, how far along; it is bent like the smile.
fn stem(q: vec2f, r: Rose) -> vec3f {
  let d = r.b - r.a; let l = length(d); let u = d / l; let p = q - r.a;
  let x = dot(p, u); let t = sat(x / l); let y = dot(p, vec2f(-u.y, u.x)) - bend_at(t);
  return vec3f(length(vec2f(x - t * l, y)) - STALK - .004 * m.small, y, t);
}
fn blade(p: vec2f, half: f32, wide: f32) -> f32 {
  let k = (half * half + wide * wide) / (2. * wide);
  return length(vec2f(p.x - half, abs(p.y) + k - wide)) - k;
}
struct Leaf { p: vec2f, half: f32, d: f32 }
// It grows out of the stem at t.
fn leaf(q: vec2f, r: Rose, t: f32, way: vec3f, wide: f32) -> Leaf {
  let e = r.b - r.a; let a = r.a + e * t + normalize(vec2f(-e.y, e.x)) * bend_at(t); let v = to_world(way).xy; let l = max(length(v), .05); let u = v / l;
  let o = q - a; var p = vec2f(dot(o, u), dot(o, vec2f(-u.y, u.x)));
  p.y += .30 * p.x * (l - p.x) / l;
  return Leaf(p, l * .5, blade(p, l * .5, wide));
}
fn leaf_colour(l: Leaf, px: f32) -> vec3f {
  let t = l.p.x / (2. * l.half); let y = l.p.y;
  var c = mix(hex(0x3F8A0Au), hex(0x79C424u), sm(-.05, .08, y + .02));
  let vein = abs(fract((t - abs(y) * 2.2) * 5.) - .5);
  c = mix(c, hex(0x9BE03Au), sm(.12, .5, vein) * .35 * (1. - m.small) * sm(.0, .02, -l.d));
  c = mix(c, hex(0x2C6605u), sm(.022, .0, abs(y + .004)) * .55 + sm(.25, .0, t) * .5);
  c = mix(c, hex(0xB6EC62u), sm(.008, .002, abs(y - .004)) * .6 * (1. - m.small));
  return mix(c, hex(0x2F6E08u), sm(-.022, .004, l.d) * .55);
}
fn bloom(under: vec4f, b: vec2f, dir: vec2f, px: f32) -> vec4f {
  var out = vec4f(0); let tilt = dir * 1.0;
  let spin = .35 + TAU * sm(.50, .92, m.flip) + .10 * m.warm * sin(m.time * 1.7);
  let n = 12 + min(i32(m.res), 0);
  for (var i = 0; i < n; i++) {
    // Rings of five, four and three petals, each smaller than the last.
    let ring = f32(i > 4) + f32(i > 8);
    let a = spin + f32(i) * TAU / (5. - ring) + ring * (.80 - .30 * ring);
    let u = vec2f(cos(a), sin(a)); let v = vec2f(-u.y, u.x);
    let size = .555 - .127 * ring; let off = .440 - .145 * ring;
    let c = u * off + tilt * (ring - 1.) * .18;
    let o = b - c; let x = dot(o, u); let y = dot(o, v);
    // A broad petal whose lip comes to a soft point.
    let d = length(vec2f(x + .34 * (sqrt(y * y + .008) - .09), y * .92)) - size;
    let lit = .5 + .5 * dot(u, vec2f(-.42, .90));
    // It shades the petals below it.
    out = vec4f(mix(out.rgb, hex(0x4E0010u) * out.a, sm(.17, -.02, d) * .62), out.a);
    let t = sat(.5 + .5 * x / size);
    var p = mix(hex(0x78000Fu), hex(0xC40A20u), sm(.10, .62, t)); p = mix(p, hex(0xEE2B36u), sm(.55, .98, t) * mix(.45, 1., lit));
    // The lip rolls over and catches the light.
    let lip = sm(-.105, -.045, d) * sm(.35, .75, t);
    p = mix(p, mix(hex(0xD21A2Cu), hex(0xFF7C78u), lit), lip * .85);
    p = mix(p, hex(0x9A0418u), sm(-.030, .0, d) * mix(.75, .25, lit));
    out = mix(out, vec4f(p * (1. + .18 * m.small), 1), sat(.5 - d / px));
  }
  // The heart of it winds up.
  let o = b - tilt * .18; let r = length(o); let w = fract(r * 5.2 - (atan2(o.y, o.x) - spin) / TAU);
  var c = mix(hex(0x6A000Eu), hex(0xE02432u), sm(.05, .85, w)); c = mix(c, hex(0xFF7A74u), sm(.70, .92, w) * sm(-.25, .2, o.y - o.x * .4) * .7);
  c = mix(c, hex(0x5A000Cu), sm(.10, .0, r) * .7 + .45 * m.small);
  out = mix(out, vec4f(c, 1), sat(.5 - (r - .235) / px));
  return under * (1. - out.a) + out;
}

fn star4(p: vec2f, s: f32) -> f32 { let q = abs(p) / s; return (sq(sqrt(q.x) + sqrt(q.y)) + 9. * q.x * q.y - 1.) * s * .30; }

fn render(at: vec2f, px0: f32) -> vec4f {
  wink = hold(.30, .40, .60, .74); brow = brow_now();
  sway = .035 * m.warm * sin(m.time * 1.7) + .08 * m.act + .13 * hold(.46, .60, .66, .84) - .06 * pulse(.76, .98);
  let all = squashed(at); let q0 = (all - MID) / BALL; let px = px0 / BALL; var q = q0;
  let ro = rose_at(); var out = vec4f(0);
  let st = stem(q0, ro);
  // Two leaves; the nearer one counts.
  var l = Leaf(vec2f(0), 1., 9.); let two = 2 + min(i32(m.res), 0);
  for (var i = 0; i < two; i++) {
    let n = leaf(q0, ro, select(.795, .115, i == 0), vec3f(select(-.075, -.265, i == 0), select(-.335, .235, i == 0), -.10), select(.078, .072, i == 0) * (1. - .2 * m.small));
    if (n.d < l.d) { l = n; }
  }
  let b = (q0 - ro.b) / SIZE;
  let r = length(q); let a = sat((1. - r) / px + .5);
  {
    if (r > .9999) { q *= .9999 / r; }
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1)); let up = to_local(vec3f(0, 1, 0)).xy;
    var col = skin(q);
    {
      let f = p.xy; let par = f * w.z - v.xy; let pf = px * 1.1;
      let ch = (vec2f(abs(f.x), f.y) - vec2f(.640, -.15)) / vec2f(.32, .26);
      var s = mix(col, hex(0xFF7A10u), exp(-dot(ch, ch) * 1.5) * .62);
      s = dents(s, f, par, up, pf);
      s = eye(s, f, par, up, pf, select(1., -1., f.x < 0.));
      let seen = sm(0., .12, p.z); col = mix(col, s, seen); teeth.a *= seen;
    }
    // The rose shades what lies below it.
    let high = vec2f(0, .045);
    let s1 = stem(q0 + high, ro).x; 
    let sb = (length(b + vec2f(.02, .22)) - .90) * SIZE;
    var sh = max(sm(.045, -.02, s1) * (.50 - .35 * m.small), max(sm(.09, -.08, sb) * .62, sm(.05, -.02, l.d) * .40));
    sh *= 1. - .75 * teeth.a;
    col *= mix(vec3f(1), mix(vec3f(.72, .42, .30), vec3f(.52, .50, .54), sm(.45, .75, col.b) * sm(.0, -.1, q.y)), sh);
    out = vec4f(col, 1) * a;
  }
  // The two rows part for the stem and close on it: their tips lie over its edges.
  let half_way = abs(fract(tooth) - .5) * 2.;
  let tip = abs(st.y) - (.0135 + .010 * pow(half_way, 6.));
  let bitten = teeth.a * a * (1. - m.small * .3);
  out = mix(out, vec4f(hex(0x3A1206u), 1), bitten * sat(.5 + tip / -px));
  // Stem, leaves, sepals, bloom.
  let ny = clamp(st.y / STALK, -1., 1.);
  var sc = mix(hex(0x2C6A0Au), hex(0x6CB724u), sm(-.7, .3, ny)); sc = mix(sc, hex(0xB4E860u), bump(ny - .42, .28) * .75);
  out = mix(out, vec4f(sc * mix(1., .80, teeth.a), 1), sat(.5 - st.x / px));
  out = mix(out, vec4f(teeth.rgb * mix(vec3f(.62, .56, .56), vec3f(1), sm(-.004, .034, tip)), 1), bitten * sat(.5 + tip / px));
  out = mix(out, vec4f(leaf_colour(l, px), 1), sat(.5 - l.d / px));
  out = bloom(out, b, ro.dir / .33, px / SIZE);
  // A glint runs over a tooth.
  let g = hold(.42, .52, .54, .70);
  {
    let c = to_world(vec3f(mix(.12, .24, sm(.42, .70, m.flip)), -.385, .90)).xy; let s = turn2(q0 - c, m.flip * 2.2);
    let d = star4(s, .25 * g + .001);
    out = mix(out, vec4f(1), max(sat(.5 - d / px), exp(-dot(s, s) / .0022) * .85 * g) * out.a * step(.01, g));
  }
  // A small heart leaves the rose.
  let h = sat((m.flip - .56) / .42);
  {
    let k = .105 * sm(0., .25, h) + .001; let c = ro.b + vec2f(.13 + .04 * sin(h * 7.), .16 + 1.05 * h); let s = (q0 - c) / k;
    let t = turn2(s, .25 * sin(h * 7.)); let d = (length(vec2f(t.x, 1.12 * (t.y + .10) - .78 * sqrt(abs(t.x) + .012))) - 1.) * k * .8;
    let hc = mix(hex(0xD8142Cu), hex(0xFF7A80u), sm(-.6, .8, s.y));
    out = mix(out, vec4f(hc, 1), sat(.5 - d / px) * sm(1., .65, h) * step(.01, h));
  }
  return out;
}
