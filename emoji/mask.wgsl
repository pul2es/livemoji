//! name: Medical mask
//! char: 😷
//! kind: free
//! turn: 0.40
//! zoom: 1.06
//! poke: squash=.7 flip=1.7

// ---- The click, told in the time of `flip`: a deep breath, the sneeze, and rest.
fn within(a: f32, b: f32, c: f32, d: f32) -> f32 { return sm(a, b, m.flip) * sm(d, c, m.flip); }
fn inhale() -> f32 { return within(.0, .24, .30, .345); }
fn sneeze() -> f32 { return within(.315, .37, .44, .74); }
fn shake() -> f32 { return sin(m.flip * 95.) * within(.33, .38, .40, .62); }
fn breath() -> f32 { return m.warm * sin(m.time * 2.2); }
// How far the cloth stands off, 0 at rest.
fn puff() -> f32 { return .30 * breath() - .75 * inhale() + 1.15 * sneeze(); }
fn pose() -> mat3x3f {
  return rx(.018 * breath() - .20 * inhale() + .24 * sneeze()) * rz(.022 * m.warm * sin(m.time * .9) + .030 * shake());
}

// ---- What is pressed into the skin.
fn shut() -> f32 { return within(.24, .33, .52, .62); }
fn lids(p: vec2f) -> f32 {
  let q = vec2f(abs(p.x) - .330, p.y - .140); let s = shut(); let k = .010 * m.small;
  // Shut and calm: a full lid that sinks towards the temple.
  let a = arc(q, vec2f(.0, -.250 - .015 * inhale()), .278, .57, .19, .049 + k, .024 + k);
  if (s <= 0.) { return a; }
  // Squeezed: both lids run to a corner at the nose.
  let b = min(seg(q, vec2f(-.115, .010), vec2f(.120, .080)), seg(q, vec2f(-.115, .010), vec2f(.115, -.075))) - .028 - k;
  return mix(a, b, s);
}
fn brows(p: vec2f) -> f32 {
  let k = .008 * m.small; let up = .07 * inhale() - .075 * sneeze();
  return arc(vec2f(abs(p.x), p.y), vec2f(.345 - .02 * sneeze(), .150 + up), .320, .54, .34, .037 + k, .013 + k);
}
fn feat(p: vec2f) -> f32 { return min(lids(p), brows(p)); }
fn face(col: vec3f, f: vec2f, par: vec2f, up: vec2f, px: f32) -> vec3f {
  let d = feat(f);
  if (d > .16) { return col; }
  let sunk = par * .016;
  // Three looks give the slope, one the roof above; a loop that is not unrolled compiles faster.
  var g = vec2f(0); var roof = 0.; let looks = 4 + min(i32(m.res), 0);
  for (var i = 0; i < looks; i++) {
    let o = vec2f(f32(i == 0) - .5 * f32(i == 1 || i == 2), .866 * (f32(i == 1) - f32(i == 2)));
    let x = feat(f + o * .004 + (sunk + up * .036) * f32(i == 3)); g += o * x; roof -= x * f32(i == 3);
  }
  g /= max(length(g), 1e-5);
  let gy = dot(g, up); let o = max(d, 0.);
  let c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);
  var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.03, .085, roof));
  fl = mix(fl, mix(hex(0x4A2500u), hex(0xA5620Au), sat(-gy * .9 + .10)), sat(.5 + (d + dot(g, sunk)) / px * .7));
  fl *= 1. - .24 * m.small;
  return mix(c, fl, sat(.5 - d / px));
}

// ---- The mask lies on the ball. In its own measure it is a sheet 1 wide and .64 high:
// the upper edge bows over the nose, the lower one follows the chin.
const HALF = vec2f(.50, .32);
fn on_sheet(d: vec3f) -> vec2f {
  let x2 = d.x * d.x;
  let top = -.035 - .20 * x2 + .030 * bump(d.x, .17); let foot = -.735 + .34 * x2;
  let y = (d.y - .5 * (top + foot)) / (top - foot) * 2.;
  return vec2f(d.x / (1.03 - .035 * y * y + .02 * y), y * HALF.y) / (1. + .055 * puff());
}
fn sheet(s: vec2f) -> f32 { return box2(s, HALF + .012 * m.small, .045); }
// How high the cloth stands over the skin.
fn stand(s: vec2f) -> f32 {
  let k = sat(1. - sq(s.x / HALF.x)) * sat(1. - sq(s.y / HALF.y));
  return .022 + (.060 + .130 * max(puff(), -.4)) * sqrt(k);
}
fn cloth(v: f32) -> vec3f {
  var c = mix(hex(0x74767Cu), hex(0xAEB0B5u), sm(.0, .35, v)); c = mix(c, hex(0xDCDDDEu), sm(.28, .66, v));
  return mix(c, hex(0xF9F8F5u), sm(.60, 1., v));
}
// Three folds; each strip of cloth hangs over the next.
const PLEAT = .130;
const LOWEST = -.172;
fn see_mask(s: vec2f, n: vec3f, px: f32) -> vec3f {
  // Round as the face is: light above, a long fall to the chin and the sides.
  let bulge = vec2f(s.x * .55, s.y * .9) * (1. + 1.1 * puff());
  let w = normalize(n + to_world(vec3f(bulge, 0.)));
  var v = .66 + .30 * w.y + .22 * w.z - .10 * sq(w.x);
  let inside = min(HALF.x - .046 - abs(s.x), HALF.y - .042 - abs(s.y));
  // The folds open with the breath and lie flat where they are sewn down. `t` runs up
  // from the nearest fold; just under it lies the shade.
  let t = s.y - LOWEST - clamp(round((s.y - LOWEST) / PLEAT), 0., 2.) * PLEAT;
  let deep = (.9 - .30 * puff()) * mix(.45, 1., sm(-.005, .12, HALF.x - .046 - abs(s.x))) * step(0., inside);
  v -= deep * .40 * select(exp(t / .030) * sm(-.066, -.030, t), exp(-t / .006) * .5, t > 0.);
  v += deep * .07 * bump(t - .036, .028);
  // Hem and seams are a second layer, sewn on with small stitches.
  v += .03 * step(inside, 0.) - .14 * exp(-max(inside, 0.) / .010) * step(0., inside);
  let along = select(s.y, s.x, abs(s.y) - HALF.y > abs(s.x) - HALF.x);
  v -= .15 * sm(.006, .002, abs(inside + .013)) * sm(.38, .30, abs(fract(along / .032) - .5)) * (1. - m.small);
  return cloth(v);
}

// ---- The elastic: taut on the ball, so each band is a great circle.
fn bands(d: vec3f) -> f32 {
  let q = vec3f(abs(d.x), d.yz);
  let a = normalize(cross(vec3f(.485, -.130, .865), vec3f(.985, .140, -.10)));
  let b = normalize(cross(vec3f(.450, -.590, .670), vec3f(.925, -.345, -.10)));
  let x = dot(q, a); let y = dot(q, b);
  return length(vec2f(min(abs(x), abs(y)), max(.40 - q.x, 0.)));
}

fn over(c: vec4f, t: vec3f, a: f32) -> vec4f { let all = a + c.a * (1. - a); return vec4f(mix(c.rgb, t, a / max(all, 1e-4)), all); }

fn render(at: vec2f, px: f32) -> vec4f {
  var q0 = squashed(at); q0.y = (q0.y + 1.) * (1. + .07 * sneeze() - .02 * inhale()) - 1.; q0.x /= 1. + .02 * sneeze();
  let r = length(q0); let a = sat((1. - r) / px + .5); var out = vec4f(0);
  if (r > 1.25) { return out; }
  let up = to_local(vec3f(0, 1, 0));
  if (a > 0.) {
    let q = q0 * min(1., .9999 / max(r, 1e-4));
    let w = vec3f(q, sqrt(max(1. - dot(q, q), 0.)));
    let p = to_local(w); let v = to_local(vec3f(0, 0, 1));
    var col = skin(q);
    if (p.z > 0.) {
      col = mix(col, blush(col, p.xy, .40), sm(0., .12, p.z));
      col = mix(col, face(col, p.xy, p.xy * w.z - v.xy, up.xy, px * 1.1), sm(0., .12, p.z));
    }
    // Shade under the elastic and the mask, straight down.
    let wide = .029 + .016 * m.small;
    let e0 = bands(p + up * .016) - wide;
    col = mix(col, min(col, hex(0xB45408u)), sm(.030, -.012, e0) * .60);
    if (p.z > -.1) {
      let s = sheet(on_sheet(p + up * .050)); let near = sheet(on_sheet(p + up * .012));
      col = mix(col, min(col, hex(0xC05E08u)), sm(.10, -.03, s) * .75);
      col = mix(col, min(col, hex(0x8E4408u)), sm(.026, -.012, near) * .60);
    }
    let e = bands(p); let k = e / wide;
    let lit = .72 + .16 * w.y + .10 * w.z + .10 * sqrt(max(1. - k * k, 0.));
    col = mix(col, cloth(lit), sat(.5 - (e - wide) / px));
    out = vec4f(col, 1) * a;
  }
  // Where the ray meets the cloth that stands off the ball.
  var h = .08; var d = vec3f(0); var n = vec3f(0); var s = vec2f(9.);
  let steps = 4 + min(i32(m.res), 0);
  for (var i = 0; i < steps; i++) {
    let z2 = sq(1. + h) - r * r; if (z2 <= 0.) { return out; }
    n = vec3f(q0, sqrt(z2)) / (1. + h); d = to_local(n); s = on_sheet(d); h = stand(s);
  }
  if (d.z < 0.) { return out; }
  let e = sheet(s);
  if (e > px) { return out; }
  let c = over(vec4f(out.rgb / max(out.a, 1e-4), out.a), see_mask(s, n, px), sat(.5 - e / px));
  return vec4f(c.rgb * c.a, c.a);
}
fn blush(col: vec3f, f: vec2f, k: f32) -> vec3f {
  let c = (vec2f(abs(f.x), f.y) - vec2f(.635, -.02)) / vec2f(.34, .26);
  return mix(col, hex(0xFF7A10u), exp(-dot(c, c) * 1.5) * k * 1.25);
}
