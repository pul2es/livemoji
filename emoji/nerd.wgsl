//! name: Nerd
//! char: 🤓
//! kind: face
//! turn: 0.42
//! poke: squash=-2.2 hop=2.4 act=6

const HIGH = .085;
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * .8)); }
fn brows(p: vec2f) -> f32 {
  return arc(vec2f(abs(p.x), p.y), vec2f(.40, .345 + .12 * max(m.act, 0.) + .02 * m.warm), .300, .50, .10, .040, .018 + .010 * m.small) - .006 * m.small;
}
fn mouth(p: vec2f) -> f32 {
  let o = (length((p - vec2f(0, -.33)) / vec2f(.400, .330)) - 1.) * .33;
  return smax(o, p.y - (-.360 + .30 * p.x * p.x), .07);
}
fn feat(p: vec2f) -> f32 { return min(brows(p), mouth(p)); }
// Two front teeth with round corners and a fine gap.
fn teeth(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x) - .078, p.y + .405);
  return box2(q, vec2f(.0725, .105), .034);
}

fn worn(p: vec2f) -> vec2f { return turn2(p - vec2f(0, .11 + .28 * m.act), -.12 * m.act); }
// In text the glasses are larger and thicker, and the white fills them.
fn size() -> f32 { return .274 + .036 * m.small; }
fn at_lens(p: vec2f) -> vec2f { return vec2f(abs(p.x) - .372 - .018 * m.small, p.y); }
fn ring(p: vec2f) -> f32 { return length(at_lens(p)) - size(); }
fn frame(p: vec2f) -> f32 {
  let w = .037 + .018 * m.small;
  let b = arc(p, vec2f(0, -.045), .120, .8, 0., .034, .040);
  return smin(abs(ring(p)) - w, max(b, -ring(p) - w), .05);
}
// The arms are measured along the round of the head. Seen from the front they run
// off its edge; when it turns their round ends come into view at the ears.
fn arms(p: vec2f) -> f32 {
  let around = asin(min(abs(p.x) / sqrt(max(1. - sq(p.y + .11), .05)), 1.));
  return seg(vec2f(around, p.y), vec2f(.74, .060), vec2f(1.60 - .25 * sm(.02, .25, abs(R[0].z)), .050)) - .035;
}
fn tall(p: vec2f) -> f32 { let k = sat(-frame(p) / .038); return sqrt(1. - sq(1. - k)) * .034; }

// 1 while the lids are shut. A blink every few seconds, only while touched.
fn blink() -> f32 {
  let x = m.time % 2.9 - 1.9;
  return m.warm * exp(-sq(sq(x / .085))) * (1. - sat(m.act * 6.));
}
fn paint(s: Skin) -> vec3f {
  // Thin strokes are shallow, or their far wall would show as a notch.
  var thin = s; thin.par *= mix(.25, 1., sm(.0, -.10, s.f.y));
  let hole = press(s.col, thin); var col = hole.col * (1. - .24 * m.small * hole.inside); let f = s.f; let fl = hole.floor_at;
  if (hole.inside > 0. && f.y < 0.) {
    var c = mix(hex(0x4A1206u), hex(0x8E3410u), sm(-.35, -.62, f.y));
    let tongue = (length((fl - vec2f(0, -.70)) / vec2f(.23, .15)) - 1.) * .15;
    c = mix(c, mix(hex(0xD42E58u), hex(0xFF86A2u), sm(-.68, -.56, fl.y)), sat(.5 - tongue / s.px));
    let tf = f + s.par * .018; let te = smax(teeth(tf), mouth(tf) + .006, .02);
    c = mix(c, c * .55, sm(.05, 0., te));
    // Enamel: round at its sides, shaded by the lip.
    var w = mix(hex(0xB9BBC2u), hex(0xFAFAF8u), sm(.0, .040, -te));
    w = mix(w, hex(0xC4C6CCu), sm(.095, .150, abs(tf.x)) * .7);
    w *= mix(vec3f(.70, .64, .62), vec3f(1), sm(-.33, -.42, tf.y));
    c = mix(c, w, sat(.5 - te / s.px));
    col = mix(col, c, hole.inside * sat(.5 - (mouth(f) + .008) / s.px));
  }

  let g = worn(f); let high = s.par * HIGH * (1. - .6 * m.small);
  // What the glasses throw on the face.
  let shade = min(frame(g + s.up * .045), arms(g + s.up * .03));
  col = mix(col, hex(0xC46608u), sm(.060, -.03, shade) * .50);

  // The eyes: a white ball in the skin, and an iris that looks at the mouse.
  let sx = select(1., -1., f.x < 0.); let wide = 1. + .25 * m.act;
  let e = f - vec2f(.388 * sx, .118); let er = vec2f(.186, .206) * wide * (1. + .30 * m.small);
  let shut = blink(); let lid = e.y - er.y * mix(1.3, -.42, shut) - 3.2 * e.x * e.x * shut;
  let ball = ellipse(e, er); let eye = smax(ball, lid, .01);
  if (ball < .03) {
    col = mix(col, hex(0xD9780Au), sm(.022, -.004, ball) * .75);
    col = mix(col, mix(hex(0xF08E0Cu), hex(0xFFC42Au), sm(-.15, .2, e.y)), sat(.5 - ball / s.px));
    var c = mix(hex(0xFBFAF7u), hex(0xB2B0B8u), sm(-.050, .004, ball) * mix(.45, .95, sm(-.12, .2, e.y)));
    c = mix(c, hex(0xB9B4BAu), sm(.08, .20, e.y) * .30);
    let gaze = vec2f(sin(m.look.x), -sin(m.look.y)) * vec2f(.17, .17) + vec2f(-.014 * sx, -.010);
    let i = (e - gaze) / (1. + .10 * m.act); let ir = length(i);
    var ic = mix(hex(0xC87830u), hex(0x54250Bu), sm(-.11, .07, i.y));
    ic = mix(ic, hex(0x2E1206u), sm(.092, .125, ir) * .90);
    ic = mix(ic, hex(0x120703u), sat(.5 - (ir - .066 - .040 * m.small) / s.px));
    c = mix(c, ic, sat(.5 - (ir - .124 - .012 * m.small) / s.px));
    c = mix(c, vec3f(1), sat(.5 - (length(i - vec2f(-.042, .050)) - .036) / s.px) * (1. - m.small));
    c = mix(c, hex(0xE9A873u), sat(.5 - (length(i - vec2f(.040, -.052)) - .014) / s.px) * .6 * (1. - m.small));
    col = mix(col, c, sat(.5 - eye / s.px) * sm(1., .88, shut));
    col = mix(col, hex(0x6B3205u), sat(.5 - (abs(lid) - .017 - .012 * m.small) / s.px) * sat(.5 - (ball + .012) / s.px) * sm(.3, .8, shut));
  }

  let t = g - high; let r0 = ring(t);
  // Clear glass: a little brighter, with a soft sheen.
  let q = at_lens(t); let sxt = select(1., -1., t.x < 0.);
  let slant = q.x * sxt * .75 + q.y * .66;
  // One sheet of light in the corner, clear of the iris.
  let glass = .05 + .08 * sm(-.05, .27, q.y) + .24 * sm(.150, .160, slant) * sm(.0, .20, q.y) * (1. - m.small);
  col = mix(col, vec3f(1), glass * sat(.5 - r0 / s.px));

  let arm = arms(g - high * .35);
  col = mix(col, mix(hex(0x07080Cu), hex(0x4A5060u), sm(.02, .10, g.y)), sat(.5 - arm / s.px) * step(0., r0));
  var side = 1e3;
  for (var i = 0; i < 6; i++) { side = min(side, frame(g - high * (.3 + .7 * f32(i) / 5.))); }
  col = mix(col, hex(0x050609u), sat(.5 - side / s.px));
  let d = frame(t);
  if (d > s.px) { return col; }
  let h = vec2f(.003, 0);
  let gr = vec2f(tall(t + h.xy) - tall(t - h.xy), tall(t + h.yx) - tall(t - h.yx)) / .006;
  let r = reflect(vec3f(0, 0, -1), to_world(normalize(vec3f(-gr + t * .25, 1.))));
  var c = mix(hex(0x050507u), hex(0x34363Eu), sm(-.3, .9, r.y));
  c = mix(c, hex(0xDCE2EEu), lamp(r, normalize(vec3f(-.25, .85, .5)), vec2f(.9, .08), .17) * .90);
  return mix(col, c, sat(.5 - d / s.px));
}
