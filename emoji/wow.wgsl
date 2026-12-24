//! name: Wow
//! char: 😮
//! kind: face
//! turn: 0.42
//! poke: squash=-1.8 hop=3 act=11

fn pose() -> mat3x3f { return rx(-.03 * m.warm * sin(m.time * 1.3)) * rz(.02 * m.warm * sin(m.time * .9)); }
fn awe() -> f32 { return max(m.act, -.25) + .10 * m.warm; }
fn mouth(p: vec2f) -> f32 { let a = awe(); return ellipse(p - vec2f(0, -.405 - .02 * a), vec2f(.215 + .12 * a, .245 + .14 * a)); }
fn eye_at() -> vec2f { return vec2f(.325, .125 + .03 * awe()); }
fn oval(q: vec2f) -> f32 { return ellipse(q, vec2f(.134, .158) * (1. + .48 * awe())) - .014 * m.small; }
fn brows(q: vec2f) -> f32 { return arc(q, vec2f(.370, .235 + .27 * awe()), .315, .60, .12, .044, .016) - .008 * m.small; }
fn feat(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x), p.y);
  return min(min(oval(q - eye_at()), brows(q)), mouth(p));
}
fn paint(s: Skin) -> vec3f {
  // Brows are shallower than the eyes and the mouth.
  var t = s; t.par *= select(1., .25, brows(vec2f(abs(s.f.x), s.f.y)) < .03);
  let h = press(blush(s.col, s.f, .22), t); var col = h.col * (1. - .22 * m.small * h.inside); let f = s.f; let a = awe();
  let e = eye_at(); let q = h.floor_at - vec2f(select(e.x, -e.x, h.floor_at.x < 0.), e.y);
  let big = 1. + .48 * a;
  let ec = mix(hex(0x421B02u), hex(0x9A5A0Au), sm(.09, -.18, q.y)) * (1. - .25 * m.small);
  col = mix(col, ec, sm(.02, -.03, oval(q)) * h.inside);
  col = mix(col, hex(0xFFF6E2u), sm(1.12, .80, length((q / big - vec2f(-.040, .068)) / vec2f(.038, .044))) * h.inside * (.95 - .65 * m.small));
  let d = mouth(f);
  if (d < .02) {
    // The throat lies deep, the tongue rests on the lower lip.
    let deep = f + s.par * .11;
    var c = mix(hex(0x451005u), hex(0x8E3812u), sm(-.24, -.64, deep.y));
    let low = -.405 - .02 * a - (.245 + .14 * a);
    let t = ellipse(deep - vec2f(0, low - .015), vec2f(.185, .130) * (1. + .35 * a));
    var tc = mix(hex(0xB92A36u), hex(0xF5747Cu), sm(low - .02, low + .11, deep.y));
    tc = mix(tc, hex(0xB8283Au), exp(-sq(deep.x / .018)) * .22 * sm(low + .11, low + .03, deep.y) * (1. - m.small));
    c = mix(c, tc, sat(.5 - t / (s.px * 1.5)));
    c *= mix(.60, 1., sm(.0, .07, -mouth(f + s.par * .05 + s.up * .03)));
    col = mix(col, c, sat(.5 - (d + .012) / s.px));
  }
  return col;
}
