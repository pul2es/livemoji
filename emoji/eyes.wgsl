//! name: Eyes
//! char: 👀
//! kind: free
//! zoom: 1.03
//! turn: 0.60
//! poke: flip=1.15

// Each ball is egg-tall. Its surface is measured as a unit ball, s = local / HALF.
const HALF = vec3f(.468, .800, .52);
fn pose() -> mat3x3f { return mat3x3f(1., 0., 0., 0., 1., 0., 0., 0., 1.); }

// The double take: a look the other way, back again, then a blink.
fn away() -> f32 { let f = m.flip; return sm(.02, .13, f) * sm(.42, .30, f); }
fn blink() -> f32 { let f = m.flip; return .80 * sm(.50, .60, f) * sm(.76, .62, f) - .05 * sm(.70, .78, f) * sm(1., .80, f) - .035 * away(); }
fn gaze() -> vec2f {
  let own = vec2f(-.50, -.02);
  let mouse = vec2f(m.look.x, -m.look.y) * vec2f(1.15, .85) + .030 * vec2f(sin(m.time * 1.7), sin(m.time * 2.3 + 1.));
  var g = mix(own, mouse / max(1., length(mouse * vec2f(1., .85)) / .50), m.warm);
  g = mix(g, vec2f(mix(.50, -.50, sm(.10, .30, g.x)), g.y + .04), away());
  return g;
}
struct Eye { col: vec3f, a: f32 }

fn iris(i: vec2f, view: vec3f, px: f32) -> vec3f {
  // The iris lies under a clear dome, the pupil opens into the dark behind it.
  let slip = view.xy / max(view.z, .35);
  let j = i - slip * .10; let r = length(j); let dir = j / max(r, 1e-3);
  let fine = 1. - m.small;
  var c = mix(hex(0x3A1403u), hex(0x8A440Cu), sm(.42, .78, r));
  // Light falls in from above left and gathers on the far side of the bowl.
  let glow = sm(-.35, 1., dot(dir, normalize(vec2f(.30, -1.)))) * sm(.38, .84, r);
  c = mix(c, hex(0xC9791Au), glow * .85);
  c = mix(c, hex(0xF2B23Au), sm(.45, 1., glow) * .74);
  let thread = noise(dir * 13. + 7.) * .6 + noise(dir * 27. + 3.) * .4;
  c *= 1. + fine * .50 * (thread - .5) * sm(.40, .62, r) * sm(1., .80, r);
  c = mix(c, hex(0x2A0D02u), sm(.80, 1.02, r) * mix(.95, .60, glow));
  c = mix(c, hex(0x240B02u), sm(.05, .95, j.y) * .75);
  let k = i - slip * .15; let hole = length(k) - .56;
  c = mix(c, hex(0x1B0702u), sm(.10, .0, hole) * .55);
  c = mix(c, mix(hex(0x120401u), hex(0x33130Au), sm(.2, -.6, k.y)), sat(.5 - hole / px));
  return c;
}
fn eye(at: vec2f, side: f32, turned: mat3x3f, px: f32) -> Eye {
  let c = turned * vec3f(side * .506, 0., 0.);
  let q = (at - c.xy) / vec2f(1. + .05 * max(blink(), 0.), 1. - blink());
  let o = (vec3f(q, 2.) * turned) / HALF; let d = (vec3f(0, 0, -1) * turned) / HALF;
  let dd = dot(d, d); let along = -dot(o, d) / dd; let w = o + d * along; let l = length(w);
  // How fast l grows over the screen gives the clean edge.
  let g = turned * (w / HALF) / max(l, 1e-3);
  let off = (l - 1.) / max(length(g.xy), .5);
  let a = sat(.5 - off / px * (1. - .75 * max(blink(), 0.)));
  if (a <= 0.) { return Eye(vec3f(0), 0.); }
  let s = w - d * sqrt(max(1. - l * l, 0.) / dd);
  let n = normalize(turned * (s / HALF)); let edge = 1. - sat(n.z);

  // Porcelain: white in the light, a cool grey where it turns away, deepest at the foot.
  var col = mix(hex(0xDDE1E8u), hex(0xFFFFFFu), sm(-.95, .10, n.y));
  col = mix(col, hex(0xC9CED7u), sm(.35, .95, edge) * mix(.95, .66, sm(-.6, .7, n.y)) );
  col = mix(col, hex(0x8E95A3u), pow(edge, 3.4) * mix(.98, .74, sm(-.7, .8, n.y - .3 * n.x)));
  col = mix(col, hex(0x9BA1AEu), m.small * sm(.40, .95, edge) * .85);

  // A flat round plate, square to the ball at the point it looks out of.
  let look = gaze(); let f = normalize(vec3f(look, 1.)); let mid = f * HALF; let axis = normalize(f / HALF);
  let u = normalize(vec3f(axis.z, 0., -axis.x)); let v = cross(axis, u);
  let ray = d * HALF; let from_eye = o * HALF; let t = from_eye + ray * (dot(mid - from_eye, axis) / dot(ray, axis)) - mid;
  let size = vec2f(.296, .322) * (1. + .10 * m.small);
  let i = vec2f(dot(t, u), dot(t, v)) / size;
  if (dot(s, f) > 0.) {
    let r = length(i); let view = -ray; let e = px / size.y;
    col = mix(col, hex(0x9A8F92u), sm(1.22, .98, r) * .42);
    let vi = vec3f(dot(view, u), dot(view, v), dot(view, axis));
    var ic = iris(i, vi, e * 1.2);
    // The window on the dome keeps to the lamp, not to the gaze.
    let h = (i - vec2f(-.35, .45) + vi.xy * vec2f(.10, .0)) / vec2f(.245, .285);
    let win = sm(1.06, .90, length(h));
    ic = mix(ic, mix(hex(0xE8D3C2u), hex(0xFFFDF8u), sm(-1., .3, h.y)), win * mix(.72, 1., sm(-1., .2, h.y)));
    col = mix(col, ic, sat(.5 - (r - 1.) / e));
  }
  return Eye(col, a);
}
fn render(at: vec2f, px: f32) -> vec4f {
  let p = vec2f(at.x * sqrt(m.squash), (at.y + 1.) / m.squash - 1.);
  let turned = ry(m.look.x * .28) * rx(m.look.y * .30);
  let e = eye(p, select(1., -1., p.x < 0.), turned, px);
  return vec4f(e.col, 1.) * e.a;
}
