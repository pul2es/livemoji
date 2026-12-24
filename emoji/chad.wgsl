//! name: Chad
//! char: 🗿
//! kind: free
//! turn: 0.42
//! zoom: 1.03
//! poke: squash=-.7 hop=.5 act=3 flip=1.8

fn hold(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
var<private> flex: f32;   // the click: cheeks in, jaw out, lips forward
fn pose() -> mat3x3f { return rz(.135 + .022 * m.warm * sin(m.time * 1.1) - .05 * hold(.05, .30, .60, .95)) * ry(-.11) * rx(-.05); }

// ---- The head: one outline, given depth. A round crown, straight cheeks, a square jaw.
fn outline(p: vec2f) -> f32 {
  let x = sqrt(p.x * p.x + .0004);
  let w = .775 - (.020 + .034 * flex) * bump(p.y + .200, .15) - .030 * sm(.1, -.50, p.y);
  let side = length(vec2f(x, max(p.y - .175, 0.))) - w;
  let jaw = dot(vec2f(x, p.y) - vec2f(.745, -.650), vec2f(.640, -.768));
  return smax(smax(side, jaw, .09 - .05 * flex), -.950 - p.y, .09);
}
fn head(p: vec3f) -> f32 {
  let z = abs(p.z) + .16 * p.x * p.x + .10 * p.y * p.y - .50;
  let q = vec2f(outline(p.xy), z) + .30;
  return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - .30;
}
// The planes of the face, a relief on the front.
fn relief(p: vec2f) -> f32 {
  let a = vec2f(abs(p.x), p.y);
  var h = .022 * bump(a.y - .30, .09) * sm(.75, .5, a.x);
  h += .040 * exp(-dot(p - vec2f(0, -.50), p - vec2f(0, -.50)) / .06);
  return h + .030 * exp(-sq(p.x / .22) - sq((p.y + .84) / .09));
}

fn ink(col: vec3f, c: vec3f, d: f32, px: f32) -> vec3f { return mix(col, c, sat(.5 - d / px)); }
// A stroke that is a graph over x: middle line, half width, from a to b.
fn stroke(x: f32, y: f32, w: f32, a: f32, b: f32, k: f32) -> f32 { return smax(abs(y) - w, max(a - x, x - b), k); }

// Cheekbones, the hollows below them, the light on the jaw.
fn planes(col0: vec3f, f: vec2f) -> vec3f {
  var col = col0; let a = vec2f(abs(f.x), f.y) - vec2f(.74, -.05);
  let u = normalize(vec2f(-.40, -.31)); let t = dot(a, u) / .50;
  // The fold bends down beside the mouth.
  let s = dot(a, vec2f(-u.y, u.x)) - .13 * t * t;
  let bl = vec2f(abs(f.x), f.y) - vec2f(.47, -.08);
  col = mix(col, hex(0xFF7414u), exp(-dot(bl, bl) / .032) * .55);
  let run = sm(1.22, .55, t);
  col = mix(col, hex(0xFFEE74u), bump(s + .060, .050) * run * sm(-.05, .30, t) * .55);
  let deep = sm(-.030, .040, s) * sm(.30 - .12 * t, .02, s) * run;
  col = mix(col, hex(0xBF5C04u), deep * (.88 + .12 * flex));
  let cl = (f - vec2f(.0, -.800)) / vec2f(.026, .040);
  col = mix(col, hex(0xC26208u), exp(-dot(cl, cl)) * .42 * (1. - m.small));
  // The edge, where the front turns to the side: lit along the jaw, more so when it is shown.
  let d = outline(f); let jaw = sm(-.18, -.42, f.y);
  let turned = sat(-m.look.x * sign(f.x) * 2.6); let show = .30 + turned + .3 * flex - .3 * sat(m.look.x * sign(f.x) * 2.6);
  col = mix(col, mix(hex(0xFFE966u), hex(0xFFF388u), turned), bump(d + .155, .032 + .024 * turned) * jaw * min(show, .80) * sm(.05, .30, abs(f.x)));
  // The glint of the click runs down the jaw.
  let way = dot(f, vec2f(.35, .94)) - mix(.45, -1.05, sat((m.flip - .24) / .42));
  let run2 = bump(way, .14) * sm(-.72, -.50, f.y * .94 + f.x * .35) * bump(d + .150, .050) * step(0., f.x) * step(m.flip, .999);
  return mix(col, hex(0xFFFDE4u), min(run2 * 1.2, 1.) * sm(.12, -.05, f.y));
}
fn star4(p: vec2f, s: f32) -> f32 { let q = abs(p) / s; return (pow(pow(q.x + 1e-4, .55) + pow(q.y + 1e-4, .55), 1.818) - 1.) * s * .35; }
fn nose(col0: vec3f, f: vec2f, lift: vec2f, px: f32) -> vec3f {
  var col = col0; let y0 = sat((.26 - f.y) / .46);             // 0 at the brow, 1 at the tip
  let p = f + lift * mix(.02, .14, y0);
  let y = sat((.26 - p.y) / .46); let w = .050 + .022 * y; let on = sm(.33, .06, p.y) * sm(-.24, -.17, p.y);
  let tip = smin(ellipse(p - vec2f(0, -.166), vec2f(.076, .076)), ellipse(vec2f(abs(p.x) - .096, p.y + .166), vec2f(.046, .044)), .035);
  let below = ellipse(p - vec2f(.012, -.222), vec2f(.140, .045));
  col = mix(col, hex(0xB25A06u), sm(.03, -.03, below) * .75);
  // The dark side, the lit side.
  col = mix(col, hex(0xC96A06u), sat(.5 + (p.x - w) / .016) * sm(w + .075 + .06 * y, w - .01, p.x) * on * .85);
  col = mix(col, hex(0xE8920Eu), sat(.5 + (-w - p.x) / .016) * sm(-w - .06, -w, p.x) * on * .40);
  // The tip with its wings, and the flat bridge that runs into it.
  var c = mix(hex(0xB86006u), hex(0xFFDC40u), sm(-.236, -.140, p.y + .10 * max(p.x, 0.)));
  col = mix(col, c, sat(.5 - tip / .012) * sm(-.085, -.130, p.y - .5 * max(abs(p.x) - .06, 0.)));
  col = mix(col, hex(0xFFEE68u), sat(.5 - (abs(p.x) - w) / .016) * sm(.34, .02, p.y) * sm(-.190, -.090, p.y) * .85);
  let g = (p - vec2f(-.018, -.135)) / vec2f(.036, .028);
  return mix(col, hex(0xFFFCD0u), exp(-dot(g, g)) * .9);
}
fn brow(col0: vec3f, f: vec2f, px: f32) -> vec3f {
  // Two creases of a frown.
  let z = seg(vec2f(abs(f.x + .004) , f.y), vec2f(.052, .278), vec2f(.034, .355 + .02 * flex)) - .007 * sm(.38, .28, f.y);
  let col = mix(mix(col0, hex(0xFFF9A0u), sm(.030, .0, z) * .25), hex(0xBE6C0Au), sm(.014, -.008, z) * .75 * (1. - m.small));
  let r = f.x > 0.; let x = abs(f.x); let t = sat((x - .11) / .56);
  let peak = select(.0, 1., r);
  let c = mix(.262, .290, peak) + mix(.24, .50, peak) * (x - .11) - mix(.45, .95, peak) * sq(max(x - .36, 0.)) * 1.9 + .06 * flex * (.3 + peak);
  let w = mix(.060, .012, t * t) + .016 * m.small;
  let d = stroke(x - .25 * (f.y - c), f.y - c, w, .105, .665, .035);
  var b = mix(hex(0x8A4A05u), hex(0x4A2002u), sm(-w, w, f.y - c));
  let c2 = mix(col, col * vec3f(.86, .66, .45), sm(.055, .0, d) * sm(.02, -.03, f.y - c));
  return ink(c2, b, d * .9, px);
}
fn eye(col0: vec3f, f: vec2f, lift: vec2f, px: f32) -> vec3f {
  let side = select(-1., 1., f.x > 0.); var col = col0;
  let x = abs(f.x) - .350; let y = f.y - .095 - .022 * side - .05 * x;
  // A straight heavy lid above, a firm one below that is drawn up.
  let top = .046 - .012 * m.warm - 14. * sq(sq(x)) - .30 * x * x; let low = -.044 + 1.15 * x * x + 18. * sq(sq(x));
  col = mix(col, hex(0xD27A0Au), exp(-sq(x / .19) - sq((y - .095) / .040)) * .70);
  col = mix(col, hex(0xFFE24Cu), bump(y - top - .036, .014) * sm(.19, .10, abs(x)) * .75);
  col = mix(col, hex(0xFFEE70u), bump(y - low + .030, .016) * sm(.18, .08, abs(x)) * .8);
  col = mix(col, hex(0xCC760Au), bump(y - low + .070, .022) * sm(.19, .06, abs(x)) * .45);
  let open = smax(y - top, low - y, .02);
  if (open < .06) {
    var c = mix(hex(0xFFF8E8u), hex(0xD9B58Au), sm(-.034, .004, open));
    let g = vec2f(sin(m.look.x) * .16 + side * -.012, clamp(-sin(m.look.y) * .08, -.022, .022));
    let i = vec2f(f.x - side * .350, y) - g - vec2f(0, .008); let l = length(i);
    var ic = mix(hex(0xB87A1Cu), hex(0x5A2C04u), sm(-.055, .035, i.y));
    ic = mix(ic, hex(0x3A1A02u), sm(.050, .070, l) * .8);
    ic = ink(ic, hex(0x1E0B01u), l - .032 - .016 * m.small, px);
    c = ink(c, ic, l - .070 - .020 * m.small, px);
    c = ink(c, hex(0xFFFDF2u), length(i - vec2f(-.024, .014)) - .014, px);
    c *= mix(vec3f(1), vec3f(.62, .45, .32), sm(.032, .0, top - y));
    col = ink(col, c, open, px);
  }
  let lash = stroke(x, y - top - .008, .017 - .16 * x * x + .012 * m.small, -.168, .178, .02);
  return ink(col, hex(0x3E1A02u), lash, px);
}
fn lips(col0: vec3f, f: vec2f, lift: vec2f, px: f32) -> vec3f {
  let k = 1. + .10 * flex + .03 * m.warm + .06 * m.small; var col = col0;
  let p = turn2(f + lift * (.09 + .05 * flex) - vec2f(-.005, -.505), -.03) / k; let x = abs(p.x);
  let half = .295; let u = min(x / half, 1.); let r = 1. - u * u;
  let mid = .004 - .016 * bump(x, .055) - .030 * u * u;
  let hi = mid + .088 * r + .026 * bump(x - .080, .055);
  let lo = .002 - .030 * u * u - .164 * sqrt(r);
  let up = smax(p.y - hi, max(mid - p.y, x - half), .02); let dn = smax(lo - p.y, max(p.y - mid, x - half), .02);
  let d = min(up, dn);
  // What they push up around them, and the shade they throw.
  col = mix(col, hex(0xB85A06u), sm(.10, -.02, ellipse(p - vec2f(0, -.105), vec2f(.235, .100))) * .70);
  col = mix(col, hex(0xFFF07Au), bump(d - .022, .018) * sm(.02, .07, p.y) * .55);
  var c = mix(hex(0xCF2B5Eu), hex(0xF7628Cu), sm(.0, 1., (p.y - mid) / (hi - mid + .02)));
  let v = (mid - p.y) / (mid - lo + .001);
  let l = mix(mix(hex(0xDD3A6Au), hex(0xFF7C9Eu), sm(.0, .38, v)), hex(0xC9285Au), sm(.45, 1.05, v));
  c = select(c, l, p.y < mid);
  c = mix(c, hex(0xFFC9D4u), sm(.022, -.010, ellipse(vec2f(p.x + .055, p.y - mid + .055 + .5 * sq(p.x + .055)), vec2f(.100, .017))) * .80);
  col = ink(col, c, d, px / k);
  let line = stroke(p.x, p.y - mid, .010 * (1.25 - u * u) + .006 * m.small, -half, half, .01);
  return ink(col, hex(0x7E1236u), line, px / k);
}

// At the corner of the jaw, as the glint passes it.
fn sparkle(under: vec4f, q: vec2f, px: f32) -> vec4f {
  let k = hold(.40, .50, .54, .72);
  if (k <= 0.) { return under; }
  let p = turn2(q - to_world(vec3f(.640, -.590, .33)).xy, (m.flip - .5) * 2.2);
  let a = max(sat(.5 - star4(p, .210 * k) / px), exp(-dot(p, p) / .0035) * .8 * k);
  return mix(under, vec4f(1., .995, .93, 1.), a);
}
fn render(at: vec2f, px: f32) -> vec4f {
  flex = hold(.05, .25, .65, .95);
  let q = squashed(at);
  let o = to_local(vec3f(q, 2.)); let dir = to_local(vec3f(0, 0, -1));
  let steps = 56 + min(i32(m.res), 0); var t = 1.1; var near = 1e3; var p = o;
  for (var i = 0; i < steps; i++) {
    p = o + dir * t; let d = head(p); near = min(near, d);
    if (d < .0008 || t > 3.) { break; }
    t += d * .92;
  }
  let a = sat(1. - (near - .0008) / px);
  if (a <= 0.) { return sparkle(vec4f(0), q, px); }
  var g = vec3f(0); let corners = 4 + min(i32(m.res), 0);
  for (var i = 0; i < corners; i++) {
    let e = vec3f(f32(((i + 3) >> 1u) & 1), f32((i >> 1u) & 1), f32(i & 1)) * 2. - 1.;
    let s = p + e * .003;
    g += e * (head(s) - relief(s.xy));
  }
  let nl = normalize(g); let n = to_world(nl);
  // The skin of the family, laid out by the slope: flat planes stay calm, the edges carry the rim.
  var s = vec2f(n.x * .97 + .10 * q.x * (1. - abs(n.x)), n.y * .97 + .44 * q.y * (1. - abs(n.y)));
  let l = max(length(s), 1e-3); s *= min(pow(min(l, 1.), mix(-.05, -.40, sm(-.45, .30, s.y)) * sm(.35, .80, l)), .99 / l);
  var col = skin(s);
  if (p.z > 0.) {
    let v = -dir; let lift = v.xy / max(v.z, .3); let f = p.xy; let pf = px * 1.1;
    var c = planes(col, f);
    c = eye(c, f, lift, pf);
    c = nose(c, f, lift, pf);
    c = brow(c, f + lift * .03, pf);
    c = lips(c, f, lift, pf);
    col = mix(col, c, sm(.10, .30, nl.z));
  }
  return sparkle(vec4f(col, 1) * a, q, px);
}
