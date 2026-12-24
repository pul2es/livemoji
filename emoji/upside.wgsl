//! name: Upside down
//! char: 🙃
//! kind: face
//! turn: 0.40
//! poke: squash=-1.4 hop=1.8 flip=2.3

// ---- The click, told in the time of `flip`: right way up, a blink, a broad smile,
// and over again.
fn within(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
// From 0 to 1 with a spring, still again after a time of 1.
fn sprung(t: f32) -> f32 { let u = sat(t); return 1. - (1. - sm(.5, 1., u)) * exp(-5.4 * u) * cos(11. * u); }
fn turned() -> f32 { return sprung(m.flip / .36) + sprung((m.flip - .60) / .40); }
// The head is lit from above however it hangs: only what is pressed into it turns.
fn pose() -> mat3x3f { return rz(3.14159265 * (1. - turned()) + .24 * m.warm * sin(m.time * 2.6)); }
fn wide() -> f32 { return 1. - within(.33, .37, .39, .44); }
fn joy() -> f32 { return .25 * m.warm + within(.26, .40, .62, .80); }

fn eye(p: vec2f) -> vec2f { return p - vec2f(select(.285, -.285, p.x < 0.), .185); }
fn eyes(p: vec2f) -> f32 {
  let q = eye(p); let w = wide(); let k = 2.7 * (1. - w) * (1. - w); let slope = 2. * k * clamp(q.x, -.2, .2);
  return ellipse(vec2f(q.x, q.y + k * q.x * q.x - .03 * (1. - w)), mix(vec2f(.185, .036), vec2f(.102, .150 - .012 * joy()), w)) / sqrt(1. + slope * slope);
}
fn mouth(p: vec2f) -> f32 {
  let j = joy();
  return arc(vec2f(p.x, -p.y), vec2f(0., -.022 - .03 * j), .520, .86 + .12 * j, 0., .045 + .018 * j + .012 * m.small, .0105 + .008 * m.small);
}
fn feat(p: vec2f) -> f32 { return min(eyes(p), mouth(p)); }
fn paint(s: Skin) -> vec3f {
  let q0 = eye(s.f); let open_ = wide();
  // Strokes are shallower than the eyes.
  let is_eye = step(eyes(s.f), mouth(s.f));
  var t = s; t.par *= mix(.30, 1., is_eye * open_);
  let h = press(s.col, t); var col = h.col * (1. - .26 * m.small * h.inside);
  // The glow low in the eye and its glint keep to the real top of the picture.
  let up = normalize(s.up); let side = vec2f(up.y, -up.x);
  let v = eye(h.floor_at); let q = vec2f(dot(v, side), dot(v, up));
  let e = mix(hex(0x421B02u), hex(0x9A5A0Au), sm(.10, -.18, q.y)) * (1. - .25 * m.small);
  col = mix(col, e, sm(.02, -.03, eyes(h.floor_at)) * is_eye * open_ * h.inside);
  return mix(col, hex(0xFFF6E2u), sm(1.12, .80, length((q - vec2f(-.034, .072)) / vec2f(.034, .042))) * sm(.6, .95, open_) * is_eye * h.inside * (.95 - .65 * m.small));
}
