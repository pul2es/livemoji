//! name: Hourglass
//! char: ⏳
//! kind: free
//! zoom: 1.08
//! turn: 0.32
//! poke: flip=2.8

// ---- The click: what is left above runs out, the glass turns over, and the sand falls
// anew until it stands as it stood before.
fn moving() -> bool { return m.flip < 1.; }
fn turned() -> f32 {
  let f = m.flip; let k = sat((f - .24) / .22);
  if (f >= .46) { return .09 * sin((f - .46) * 46.) * exp(-(f - .46) * 13.) * step(f, .9999); }
  return 3.14159265 * k * k * k * (k * (k * 6. - 15.) + 10.);
}
// Share of the sand in the upper bulb.
fn above() -> f32 {
  let f = m.flip; if (f >= .46) { return mix(.95, .5, 1. - sq(1. - sat((f - .50) / .50))); }
  return mix(.5, .05, sm(.0, .24, f));
}
// 1 while it stands and runs, 0 while it turns: then the sand lies level.
fn stands() -> f32 { return 1. - sm(.17, .25, m.flip) * sm(.62, .48, m.flip); }
fn pose() -> mat3x3f { return rx(.085 - .8 * m.look.y) * rz(turned() + .022 * m.warm * sin(m.time * 1.3)); }

const FLOOR = .775;                       // where the glass meets the wood
const RODS = vec2f(.578, .190);           // place of the pillars
// ---- All of it is turned: x is the distance from the axis, y the height, folded up.
fn glass(at: vec2f) -> f32 {
  let c = vec2f(at.x, sqrt(at.y * at.y + .0036)); let y = c.y - .475; let q = vec2f(c.x, y * select(.62, 1.27, y < 0.)); let l = length(q);
  let bulb = l * (l - .490) / max(length(q * vec2f(1., select(.62, 1.27, y < 0.))), 1e-3);
  let waist = length(vec2f(c.x, max(c.y - .10, 0.))) - .042;
  return smin(bulb, waist, .20);
}
fn bead(c: vec2f, at: f32, r: f32, half: f32, e: f32) -> f32 { let q = vec2f(c.x - r, abs(c.y - at) - half) + e; return length(max(q, vec2f(0))) + min(max(q.x, q.y), 0.) - e; }
fn ends(c: vec2f) -> f32 {
  let plate = bead(c, .925, .690, .056, .040); let step_ = bead(c, .826, .640, .046, .030);
  return smin(plate, step_, .022);
}
fn rods(p: vec3f) -> f32 {
  let q = abs(vec3f(p.x, p.y, p.z)); let r = length(q.xz - RODS);
  let ring = length(max(vec2f(r - .032, abs(q.y - .764) - .010), vec2f(0))) - .012;
  return max(min(r - .0235 - .016 * m.small, ring), q.y - .80);
}
var<private> level: vec4f;   // height above, height below, how much it stands, flow
var<private> up: vec2f;
fn full(v: f32) -> f32 { return .74 * pow(v, .75); }
fn low(v: f32) -> f32 { return -.815 + .42 * v; }
fn begin() {
  let v = above(); let a = turned(); let k = select(.5 - .5 * cos(a), 0., m.flip >= .46);
  let s = stands();
  level = vec4f(mix(full(v), low(v), k), mix(low(1. - v), full(1. - v), k), s, s * sm(.05, .09, v));
  up = vec2f(sin(a), cos(a));
}
fn sand(p: vec3f, c: vec2f) -> f32 {
  let u = dot(p.xy, up);
  let hollow = u - level.x + .15 * level.z * exp(-c.x * c.x / .035);
  let heap = u - level.y + .62 * level.z * (sqrt(c.x * c.x + .0012) - .25);
  let body = smax(max(glass(vec2f(c.x, abs(p.y))) + .030 + .020 * exp(-p.y * p.y / .004), abs(p.y) - .80), select(heap, hollow, p.y > 0.) * .82, .014);
  // The running thread.
  let thread = max(c.x - (.0135 + .020 * m.small + .0170 * exp(min(p.y, 0.) / .040) + .005 * m.warm) * level.w, max(p.y - .10, -p.y - .78));
  return smin(body, thread + (1. - step(.01, level.w)), .016);
}
fn solid(p: vec3f) -> f32 {
  let c = vec2f(length(p.xz), p.y); let k = vec2f(c.x, abs(p.y));
  return min(min(ends(k), rods(p)), sand(p, c));
}
fn normal(p: vec3f) -> vec3f {
  // A loop that is not unrolled compiles faster.
  var s = vec3f(0);
  for (var i = 0; i < 4 + min(i32(m.res), 0); i++) {
    let e = vec3f(vec3i((i + 3) & 2, i & 2, (i << 1u) & 2)) - 1.;
    s += e * solid(p + e * .0008);
  }
  return normalize(s);
}
const LAMP = vec3f(-.44, .72, .54);

// Lacquered mahogany, turned on a lathe: the grain runs round.
fn wood(p: vec3f, n: vec3f, nl: vec3f) -> vec3f {
  let k = dot(n, normalize(LAMP)); let a = atan2(p.z, p.x);
  let face = sm(.80, .97, abs(nl.y)) ;
  let g = mix(noise(vec2f(a * 3.2, abs(p.y) * 62.)) * .65 + noise(vec2f(a * 7., abs(p.y) * 150.)) * .35, noise(vec2f(p.x * 5., p.z * 46.)), face);
  var c = mix(hex(0x220A05u), hex(0x54200Eu), sm(-.55, .20, k)); c = mix(c, hex(0x84391Au), sm(.08, .72, k));
  c *= 1. + (g - .5) * .42 * (1. - m.small);
  // The lamp runs as one narrow line along each turned edge, longest on the left.
  let r = reflect(vec3f(0, 0, -1), n);
  c = mix(c, hex(0xD98F58u), bump(n.y - .70, .13) * (.12 + .88 * sm(.75, -.55, n.x)) * (1. - face) * .60);
  c = mix(c, hex(0xB9683Au), lamp(r, normalize(vec3f(.92, .22, .25)), vec2f(.12, .30), .25) * .35);
  c *= 1. - .45 * pow(1. - sat(n.z), 3.) * sm(.5, -.4, n.y);
  // Shade in the groove between the two discs.
  return c * mix(vec3f(.42, .30, .26), vec3f(1), sm(.0, .022, abs(abs(p.y) - .871) + max(length(p.xz) - .655, 0.) * 1.5));
}
fn brass(p: vec3f, n: vec3f) -> vec3f {
  let u = dot(n.xy, vec2f(-.93, .37));
  let v = .28 + .22 * sm(-.8, .4, u) + .40 * bump(u - .45, .24) - .14 * sm(.75, 1., u) + .16 * bump(u + .75, .15);
  var c = pow(gold(v), vec3f(1. / 2.2));
  // Dark where it goes into the wood.
  return c * mix(vec3f(.42, .30, .20), vec3f(1), sm(-.0, .075, .785 - abs(p.y)) );
}
fn grains(p: vec3f, n: vec3f) -> vec3f {
  let w = dot(n, normalize(vec3f(-.40, .74, .54))) - .10 * p.x;
  var c = mix(hex(0x7E4A14u), hex(0xBE7F2Au), sm(-.45, .22, w)); c = mix(c, hex(0xE3AE52u), sm(.12, .72, w)); c = mix(c, hex(0xF4CF82u), sm(.72, 1., w));
  let c2 = length(p.xz);
  let s = select(p.xy, p.xz, to_local(n).y > .6); let g = noise(s * 128.) * .6 + noise(s.yx * 61.) * .4;
  c *= 1. + (g - .5) * .30 * (1. - m.small);
  // Touched, grains slide down the heap and into the hollow.
  let slide = noise(vec2f(atan2(p.z, p.x) * 9., c2 * 34. - sign(-p.y) * m.time * 7.));
  c = mix(c, hex(0xFFE7A8u), sm(.62, .95, slide) * .55 * m.warm * level.w * sm(.5, .8, to_local(n).y) * sm(.02, .07, c2) * sm(.40, .22, c2));
  // Deep in the funnel, and where the heap lies on the wood, it is darker.
  c = mix(c, hex(0x7A4714u), .60 * sm(.24, .04, p.y) * sm(-.06, .05, p.y) * sm(.0, .05, c2));
  c *= mix(vec3f(.62, .50, .40), vec3f(1), sm(.0, .06, .785 - abs(p.y)));
  return c;
}
fn thread(p: vec3f, n: vec3f) -> vec3f {
  let y = p.y * 26. + m.time * 34.;
  let g = noise(vec2f(p.x * 90., y)) * .5 + noise(vec2f(3., y * 2.3)) * .5;
  return mix(hex(0xB97A2Au), hex(0xF6D48Cu), sat(.35 - n.x * .5 + (g - .5) * .9 * (1. - m.small)));
}
fn over(under: vec4f, c: vec3f, a: f32) -> vec4f { return vec4f(c * a, a) + under * (1. - a); }

fn wall(p: vec3f, w: vec3f, n: vec3f, under: vec4f) -> vec4f {
  let e = 1. - sat(n.z); let r = reflect(vec3f(0, 0, -1), n); let k = dot(n, normalize(LAMP)); var out = under;
  // A thin film: nearly nothing where one looks straight through, blue-grey towards the edge.
  out = over(out, mix(hex(0xB4CBDCu), hex(0xEEF6FAu), sm(-.5, .6, k)), mix(.16, .72, sm(.18, .85, e)) * (1. - .55 * under.a));
  out = over(out, mix(hex(0x54707Fu), hex(0x8FAABBu), sm(-.6, .6, n.y)), sm(.66, .97, e) * .80);
  out = over(out, hex(0xF6FCFFu), bump(e - .60, .075) * mix(.25, .75, sm(-.4, .6, -n.x)) );
  // One tall window, a weak return on the other side.
  let win = lamp(r, normalize(vec3f(-.70, .12, .70)), vec2f(.105, .60), .07);
  out = over(out, hex(0xFFFFFFu), win * .80);
  out = over(out, hex(0xDCEBF5u), lamp(r, normalize(vec3f(.88, -.10, .30)), vec2f(.10, .50), .22) * .50);
  // Shade of the wood on its ends.
  return over(out, hex(0x3A1C10u), .55 * exp(-max(.79 - abs(p.y), 0.) / .030));
}

fn render(at: vec2f, px0: f32) -> vec4f {
  begin();
  let a = turned(); let sa = sq(sin(a));
  // It steps back while it turns, so that its corners stay in the picture.
  let size = min(1. - .13 * sa, 1.040 / (.98 * abs(cos(a)) + .69 * (sqrt(sa + .0009) - .03) + .0585)); let px = px0 / size;
  let q = squashed(at) / size; let o = to_local(vec3f(q, 1.3)); let d = to_local(vec3f(0, 0, -1));
  if (abs(q.x) > 1.25) { return vec4f(0); }
  var t = 0.; var near = false; var h = 1.;
  for (var i = 0; i < 90; i++) {
    h = solid(o + d * t); if (h < .0008) { near = true; break; }
    t += h * .86; if (t > 2.4) { break; }
  }
  near = near || (t <= 2.4 && h < .030);
  var out = vec4f(0);
  if (near) {
    let p = o + d * t; let nl = normal(p); let n = to_world(nl);
    let c = vec2f(length(p.xz), p.y); let wd = ends(vec2f(c.x, abs(p.y))); let rd = rods(p); let sd = sand(p, c);
    var col = vec3f(0);
    if (sd < min(wd, rd)) {
      col = grains(p, n);
      if (c.x < .070 && p.y < .11 && nl.y < .35) { col = mix(col, thread(p, n), sm(.10, .0, p.y) * sm(.070, .040, c.x)); }
    } else if (rd < wd) { col = brass(p, n); } else { col = wood(p, n, nl); }
    out = vec4f(clamp(col, vec3f(0), vec3f(1)), 1);
  }
  // The glass before it.
  var g = 0.; var hit = false; let stop = select(2.4, t, near);
  for (var i = 0; i < 40; i++) {
    let p = o + d * g; let h = glass(vec2f(length(p.xz), abs(p.y))); if (h < .0008) { hit = true; break; }
    g += h * .92; if (g > stop) { break; }
  }
  let p = o + d * g;
  if (hit && g < stop && abs(p.y) < .80) {
    let c = vec2f(length(p.xz), abs(p.y)); let e = .001; let g0 = glass(c);
    let s = vec2f(glass(c + vec2f(e, 0)) - g0, glass(c + vec2f(0, e)) - g0);
    let nl = normalize(vec3f(p.xz / max(c.x, 1e-4) * s.x, s.y * sign(p.y)).xzy);
    out = wall(p, to_world(p), to_world(nl), out);
  }
  return out;
}
