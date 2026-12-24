//! name: Rocket
//! char: 🚀
//! kind: march
//! zoom: 1.025
//! turn: 0.40
//! idle: 9
//! poke: squash=-.8 hop=2.6 flip=0.95

const STEP = .95;
const PORT = vec3f(0, .27, .378);   // middle of the window
fn ease() -> f32 { let f = m.flip; return f * f * f * (f * (f * 6. - 15.) + 10.); }
fn burst() -> f32 { return sq(sin(m.flip * TAU * .5)) * step(m.flip, .9999); }
fn pose() -> mat3x3f {
  let shake = m.warm * .016 * sin(m.time * 31.) + .02 * burst() * sin(m.time * 47.);
  return rz(-.77 + shake) * rx(-.10) * ry(-.16 + ease() * TAU);
}
// A pointed oval turned around y, with round tips: half width, half length.
fn oval(q: vec2f, w: f32, l: f32) -> f32 {
  let d = .5 * (l * l - w * w) / w; let p = abs(q);
  let tip = l * p.x < d * (p.y - l);
  return length(p - select(vec2f(-d, 0), vec2f(0, l), tip)) - select(d + w, 0., tip);
}
fn hull(q: vec2f) -> f32 {
  let d = oval(q - vec2f(0, .10), .315, .89) - .085;
  return smax(d, -.545 - q.y, .05);
}
fn nozzle(q: vec2f) -> f32 {
  let w = vec2f(q.x - .205 + .20 * (q.y + .58), abs(q.y + .575) - .075) + .025;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - .025;
}
// Three swept fins, that rise out of the hull thin and grow thicker downwards.
fn fins(p: vec3f) -> f32 {
  // The nearest of the three, without angles.
  let x = abs(p.x); let there = x * .8660254 - p.z * .5 > p.z;
  let along = select(p.z, x * .8660254 - p.z * .5, there);
  let side = select(x, abs(x * .5 + p.z * .8660254), there); let q = vec2f(along, p.y);
  let out = length(q - vec2f(-.14, -.76)) - .73;             // leading edge
  let under = .60 - length(q - vec2f(.17, -1.27));           // hollow below
  let s = smax(smax(out, under, .09), -.86 - q.y, .07);
  let thick = mix(.016, .056, sm(-.18, -.62, p.y)) + .02 * m.small;
  let w = vec2f(s, side - thick) + thick * .9;
  return length(max(w, vec2f(0))) + min(max(w.x, w.y), 0.) - thick * .9;
}
const LEAN = mat3x3f(1., 0., 0., 0., .99156, .12963, 0., -.12963, .99156);   // the wall leans here
fn at_port(p: vec3f) -> vec3f { return LEAN * (p - PORT); }
fn ring(p: vec3f) -> f32 {
  let q = at_port(p); let big = 1. + .18 * m.small;
  return length(vec2f(length(q.xy) - .150 * big, q.z)) - .040 * big;
}
fn reach() -> f32 { return .47 + .03 * m.warm * sin(m.phase * 1.7) + .12 * burst() + .04 * m.small; }
fn flame(p: vec3f) -> f32 {
  let t = max(-.62 - p.y, 0.); let live = .07 * t * max(m.warm, burst());
  let c = p.xz + vec2f(sin(t * 7. - m.phase), sin(t * 6. - m.phase * .8)) * live;
  let r = length(c); let l = reach(); let q = vec2f(r, p.y + .74);
  let drop = smin(oval(q, .185 + .03 * m.small, l * .84) - .03, oval(q, .055, l * 1.13) - .02, .16);
  return max(drop, p.y + .60) * .9;
}
fn ahead(p: vec3f) -> vec3f { return p - vec3f(0, .15 * burst(), 0); }
fn map(at: vec3f) -> f32 {
  let p = ahead(at); let r = length(p.xz); let q = vec2f(r, p.y);
  return min(min(smin(hull(q), fins(p), .035), nozzle(q)), min(ring(p), flame(p)));
}
fn shade(h: Hit) -> vec3f {
  let p = ahead(h.p); let r = length(p.xz); let q = vec2f(r, p.y); let w = sm(-.75, 1., h.key);
  let bd = hull(q); let fd = fins(p); let nd = nozzle(q); let rd = ring(p); let fl = flame(p);
  let lo = min(min(min(bd, fd), nd), min(rd, fl));
  let top = lamp(h.r, normalize(vec3f(-.55, .60, .60)), vec2f(.75, .07), .11);
  if (lo == fl) {
    let k = sat((-.62 - p.y) / (reach() + .12)); let face = 1. - h.edge;
    var c = mix(lin(0xFF6400u), lin(0xFFA010u), sm(.15, .75, face));
    c = mix(c, lin(0xFFE23Au), sm(.35, .95, face) * sm(1., .45, k));
    return mix(c, lin(0xFFFBD8u), sm(.62, 1., face) * sm(.62, .05, k));
  }
  var c = vec3f(0); var glass = 1.;
  // Contact shade where the fins and the nozzle leave the hull.
  let near = exp(-max(min(fd, nd), 0.) / .030);
  if (lo == nd) {
    c = mix(vec3f(.012, .013, .017), vec3f(.20, .215, .24), w); c = mix(c, vec3f(.75, .78, .82), top * .7);
    c *= mix(1., .45, exp(-max(bd, 0.) / .030));
    c += lin(0xFF7A10u) * sm(-.60, -.66, p.y) * .45;
  } else if (lo == rd) {
    let up = to_local(vec3f(-.45, .89, 0)).xy; let g = at_port(p).xy;
    c = mix(steel(dot(h.n, vec3f(-.50, .84, .05)) * .9 - .20), lin(0xA0A8B4u), .40);
    c *= mix(1., .62, sm(.150, .115, length(g)) * sm(-.02, .08, dot(g, up)));
  } else {
    // Lacquered metal: the light lies along the body, the far side is deep.
    let v = h.key;
    var white = mix(lin(0x51628Au), lin(0xACBBD7u), sm(-.70, .0, v));
    white = mix(white, lin(0xE6ECF6u), sm(-.10, .50, v)); white = mix(white, lin(0xF4F7FCu), sm(.45, .90, v));
    white = mix(white, lin(0xA0B3D4u), pow(h.edge, 2.2) * .75);
    var red = mix(lin(0x5E050Fu), lin(0xDA1D25u), sm(-.75, .35, v)); red = mix(red, lin(0xFF4B40u), sm(.35, .95, v) * .8);
    let cap = sat(.5 + (p.y - .62) / .006); let fin = sat(.5 + (bd - fd) / .006);
    // Seams between the plates: a dark cut with a light lip below.
    if (m.small < .5) {
      let y = p.y + .31; let seam = min(abs(p.y - .620), abs(y));
      let s = bump(seam, .0065); white *= 1. - .50 * s; red *= 1. - .50 * s * cap;
      white = mix(white, vec3f(1), (bump(y + .014, .006) + bump(p.y - .606, .006)) * .55 * sm(-.3, .5, v));
    }
    // Fins are deep at the root and clear at the tip.
    red *= mix(1., mix(.62, 1.08, sm(.26, .52, length(p.xz))), fin);
    c = mix(mix(white, red, cap), red, fin);
    c *= mix(vec3f(1), vec3f(.50, .46, .54), near * (1. - fin));
    if (p.z > 0.) {
      let g = at_port(p); let e = length(g.xy) - .15 * (1. + .18 * m.small);
      // The ring shades the hull below it.
      let up = to_local(vec3f(-.45, .89, 0)).xy; let v = dot(g.xy, up) / .15; let u = dot(g.xy, vec2f(up.y, -up.x)) / .15;
      c *= 1. - .42 * sm(.085, .035, e) * sm(.4, -1., v);
      if (e < 0.) {
        // Glass: night above, sky below, a soft crescent of light.
        let b = length(vec2f(u, v));
        c = mix(lin(0x48B6F6u), lin(0x0B3C98u), sm(-.95, .45, v));
        c = mix(c, lin(0x061A4Cu), sm(-.055, .0, e) * sm(-.6, .5, v) * .85);
        c = mix(c, lin(0xDCEEFFu), sm(.80, .72, b) * sm(.28, .74, length(vec2f(u, v + .18))) * sm(.0, .45, v) * sm(.62, .1, abs(u + .05)) * .85);
        glass = 0.;
      }
    }
    let metal = max(cap, fin);
    let far = pow(h.edge, 3.) * sm(.35, -.3, v) * glass;
    c = mix(c, mix(lin(0x414D66u), lin(0x4A030Au), metal), far * .75);
    c = mix(c, mix(vec3f(1), lin(0xFFB4ACu), metal), top * mix(.95 * (1. - near), .60, metal) * glass);
  }
  return c * mix(vec3f(.36, .36, .46), vec3f(1), mix(1., h.ao, .35 + .65 * glass));
}
