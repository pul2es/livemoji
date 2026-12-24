//! name: Globe
//! char: 🌍
//! kind: free
//! zoom: 1.055
//! turn: 0.7
//! idle: 0.8
//! poke: squash=-1.2 hop=2.5 spin=13

fn pose() -> mat3x3f { return rz(-.16) * rx(.27) * ry(-.33 + m.phase); }

// Corner points of the lands, each on a flat map around its own middle (equal area).
const CORNERS = array<vec2f, 198>(
  // Africa
  vec2f(-.334, .590), vec2f(-.411, .501), vec2f(-.572, .355), vec2f(-.604, .193), vec2f(-.515, .061), vec2f(-.398, .013), vec2f(-.225, .072), vec2f(-.122, .027),
  vec2f(-.148, -.087), vec2f(-.052, -.226), vec2f(-.101, -.365), vec2f(-.016, -.551), vec2f(0., -.676), vec2f(.150, -.669), vec2f(.273, -.521), vec2f(.308, -.401),
  vec2f(.432, -.307), vec2f(.364, -.138), vec2f(.450, -.012), vec2f(.619, .204), vec2f(.452, .131), vec2f(.349, .269), vec2f(.244, .438), vec2f(.236, .507),
  vec2f(.047, .459), vec2f(-.015, .518), vec2f(-.100, .611), vec2f(-.235, .575),
  // Eurasia
  vec2f(-.873, .237), vec2f(-.803, .212), vec2f(-.703, .258), vec2f(-.644, .189), vec2f(-.678, .037), vec2f(-.607, .059), vec2f(-.598, .206), vec2f(-.592, .071),
  vec2f(-.608, -.049), vec2f(-.541, .045), vec2f(-.486, .011), vec2f(-.564, -.025), vec2f(-.520, -.091), vec2f(-.421, -.109), vec2f(-.496, -.210), vec2f(-.475, -.385),
  vec2f(-.444, -.564), vec2f(-.263, -.554), vec2f(-.116, -.437), vec2f(-.267, -.390), vec2f(-.299, -.259), vec2f(-.220, -.346), vec2f(-.128, -.384), vec2f(.016, -.416),
  vec2f(.078, -.532), vec2f(.177, -.724), vec2f(.228, -.551), vec2f(.357, -.386), vec2f(.490, -.444), vec2f(.541, -.594), vec2f(.678, -.681), vec2f(.573, -.493),
  vec2f(.746, -.459), vec2f(.625, -.312), vec2f(.772, -.202), vec2f(.759, -.022), vec2f(.617, .091), vec2f(.718, .085), vec2f(.810, .091), vec2f(.689, .184),
  vec2f(.703, .394), vec2f(.563, .442), vec2f(.555, .603), vec2f(.741, .561), vec2f(.554, .681), vec2f(.501, .807), vec2f(.390, .887), vec2f(.335, .803),
  vec2f(.363, .695), vec2f(.287, .612), vec2f(.216, .519), vec2f(.109, .572), vec2f(.073, .440), vec2f(.020, .442), vec2f(-.050, .376), vec2f(-.140, .359),
  vec2f(-.230, .329), vec2f(-.171, .370), vec2f(-.200, .484), vec2f(-.281, .493), vec2f(-.407, .472), vec2f(-.482, .435), vec2f(-.476, .341), vec2f(-.448, .302),
  vec2f(-.364, .396), vec2f(-.275, .406), vec2f(-.367, .351), vec2f(-.315, .294), vec2f(-.369, .307), vec2f(-.458, .251), vec2f(-.530, .305), vec2f(-.474, .380),
  vec2f(-.537, .341), vec2f(-.609, .344), vec2f(-.688, .404), vec2f(-.744, .285), vec2f(-.770, .409), vec2f(-.895, .317),
  // North America
  vec2f(-.442, .441), vec2f(-.588, .391), vec2f(-.385, .407), vec2f(-.326, .275), vec2f(-.286, .083), vec2f(-.348, -.045), vec2f(-.281, -.229), vec2f(-.198, -.419),
  vec2f(-.225, -.258), vec2f(-.175, -.353), vec2f(-.119, -.479), vec2f(.053, -.559), vec2f(.217, -.629), vec2f(.332, -.677), vec2f(.397, -.604), vec2f(.291, -.634),
  vec2f(.269, -.520), vec2f(.174, -.533), vec2f(.188, -.403), vec2f(.119, -.488), vec2f(.017, -.509), vec2f(0., -.296), vec2f(.210, -.261), vec2f(.300, -.375),
  vec2f(.239, -.247), vec2f(.308, -.150), vec2f(.360, -.041), vec2f(.375, .061), vec2f(.436, .228), vec2f(.270, .267), vec2f(.152, .317), vec2f(.181, .107),
  vec2f(.026, .227), vec2f(.081, .424), vec2f(-.045, .384), vec2f(-.176, .437), vec2f(-.271, .566), vec2f(-.410, .561),
  // South America
  vec2f(-.334, .302), vec2f(-.399, .173), vec2f(-.288, .041), vec2f(-.157, -.039), vec2f(-.170, -.214), vec2f(-.191, -.425), vec2f(-.180, -.629), vec2f(-.041, -.701),
  vec2f(-.070, -.586), vec2f(-.054, -.434), vec2f(.087, -.332), vec2f(.206, -.164), vec2f(.368, -.002), vec2f(.450, .177), vec2f(.176, .327), vec2f(0., .458),
  vec2f(-.193, .498), vec2f(-.343, .406),
  // Australia
  vec2f(-.329, .028), vec2f(-.267, -.213), vec2f(-.173, -.174), vec2f(-.030, -.096), vec2f(.058, -.167), vec2f(.160, -.278), vec2f(.254, -.246), vec2f(.339, -.063),
  vec2f(.215, .104), vec2f(.157, .291), vec2f(.107, .102), vec2f(.052, .252), vec2f(-.060, .191), vec2f(-.184, .133),
  // Greenland
  vec2f(-.067, .043), vec2f(-.085, -.114), vec2f(-.019, -.269), vec2f(.015, -.131), vec2f(.114, .022), vec2f(.057, .178), vec2f(-.018, .193), vec2f(-.114, .120),
  // Antarctica
  vec2f(-.130, .184), vec2f(-.207, .127), vec2f(-.457, .241), vec2f(-.319, .084), vec2f(-.325, -.059), vec2f(-.179, -.215), vec2f(-.036, -.208), vec2f(.057, -.327),
  vec2f(.208, -.362), vec2f(.390, -.227), vec2f(.450, -.002), vec2f(.368, .256), vec2f(.199, .344), vec2f(0., .363),
);
// Middle of each land, and the cosine of how far it reaches.
const LANDS = array<vec4f, 7>(
  vec4f(.292, .052, .955, .697),   // Africa
  vec4f(.620, .743, .251, .443),   // Eurasia
  vec4f(-.675, .731, -.095, .642),   // North America
  vec4f(-.832, -.276, .481, .684),   // South America
  vec4f(.663, -.423, -.618, .898),   // Australia
  vec4f(-.196, .956, .217, .932),   // Greenland
  vec4f(0., -1.000, .002, .812),   // Antarctica
);
const FIRST = array<i32, 8>(0, 28, 106, 144, 162, 176, 184, 198);
// Islands: middle, then the way they lie; half length and half width.
const ISLES = array<vec3f, 12>(
  vec3f(.688, -.326, .648),   // Madagascar
  vec3f(-.025, .812, .583),   // Britain
  vec3f(-.138, .906, .400),   // Iceland
  vec3f(.534, .602, -.594),   // Japan
  vec3f(.914, .009, -.407),   // Borneo
  vec3f(.978, -.017, -.208),   // Sumatra
  vec3f(.627, -.087, -.774),   // New Guinea
  vec3f(.104, -.663, -.742),   // New Zealand
  vec3f(.820, .208, -.533),   // Philippines
  vec3f(-.912, .367, .185),   // Cuba
  vec3f(-.341, .934, .111),   // Baffin
  vec3f(.924, -.139, -.355),   // Java
);
const LIE = array<vec3f, 12>(
  vec3f(.437, .899, -.013),
  vec3f(-.224, .564, -.795),
  vec3f(.946, 0., .326),
  vec3f(-.797, .594, -.115),
  vec3f(-.268, .766, -.584),
  vec3f(-.159, -.707, -.689),
  vec3f(-.749, -.341, -.568),
  vec3f(-.492, .614, -.617),
  vec3f(-.072, -.887, -.457),
  vec3f(.100, -.241, .965),
  vec3f(-.482, -.275, .832),
  vec3f(-.370, -.104, -.923),
);
const SIZE = array<vec2f, 12>(vec2f(.133, .051), vec2f(.098, .051), vec2f(.073, .045), vec2f(.166, .040), vec2f(.105, .080), vec2f(.148, .042), vec2f(.166, .059), vec2f(.140, .040), vec2f(.113, .044), vec2f(.113, .030), vec2f(.175, .066), vec2f(.105, .028));
// Distance to the lands on the ball, and the way to the nearest shore.
var<private> away: vec3f;
fn lands(p: vec3f) -> f32 {
  var best = 1.;
  for (var k = 0; k < 7; k++) {
    let c = LANDS[k].xyz; let z = dot(p, c);
    if (z < LANDS[k].w) { continue; }
    let e = normalize(vec3f(c.z, 0., -c.x)); let n = cross(c, e);
    let q = vec2f(dot(p, e), dot(p, n)) * sqrt(2. / (1. + z));
    // The corners pull a closed smooth curve, piece by piece a parabola. Pieces
    // that are far away count as straight.
    let i0 = FIRST[k]; let i1 = FIRST[k + 1]; var near = 1e3; var s = 1.;
    var on = vec2f(0); var way = vec2f(0);   // nearest point of the shore, and along it
    var b = CORNERS[i1 - 1]; var d = CORNERS[i0]; var a = (b + d) * .5;
    for (var i = i0; i < i1; i++) {
      b = d; d = CORNERS[select(i + 1, i0, i + 1 == i1)]; let g = (b + d) * .5;
      let steps = select(1, 3, dot(q - b, q - b) < .005 + 2.4 * max(dot(a - b, a - b), dot(g - b, g - b)));
      var u = a;
      for (var j = 1; j <= steps; j++) {
        let t = f32(j) / f32(steps); let w = mix(mix(a, b, t), mix(b, g, t), t);
        let v = w - u; let r = q - u; let h = sat(dot(r, v) / dot(v, v)); let x = r - v * h;
        if (dot(x, x) < near) {
          near = dot(x, x); let o = (f32(j) - 1. + h) / f32(steps);
          way = mix(b - a, g - b, o); on = mix(mix(a, b, o), mix(b, g, o), o);
        }
        if ((u.y > q.y) != (w.y > q.y) && q.x < v.x * (q.y - u.y) / v.y + u.x) { s = -s; }
        u = w;
      }
      a = g;
    }
    // Close by, measured from the parabola itself, or its pieces would show.
    let to = normalize(vec2f(way.y, -way.x)); let far = sqrt(near);
    let l = mix(dot(q - on, to), far * s, sm(.02, .04, far));
    if (l < best) { best = l; away = e * to.x + n * to.y; }
  }
  for (var k = 0; k < 12; k++) {
    let c = ISLES[k]; if (dot(p, c) < .95) { continue; }
    let e = LIE[k]; let n = cross(c, e); let q = vec2f(dot(p, e), dot(p, n)); let r = SIZE[k];
    let l = ellipse(q, r);
    if (l < best) { best = l; let g = q / (r * r); away = e * g.x + n * g.y; }
  }
  return best;
}
// Far from every shore one look is enough for all samples of a pixel.
var<private> known: f32;
fn coast(p: vec3f) -> f32 {
  if (spot.start > 0.) { return known; }
  known = lands(p);
  if (known > .19 || known < -.13) { spot.start = 1.; }
  return known;
}
fn blob(p: vec3f, c: vec3f, k: f32) -> f32 { return exp((dot(p, c) - 1.) * k); }
// Little white clouds, bent along the wind. The size is below 0 for a mirrored one.
const WHERE = array<vec3f, 12>(vec3f(-.416, .669, .616), vec3f(-.280, -.292, .915), vec3f(.837, -.342, .427), vec3f(.843, .530, .089), vec3f(.507, .616, -.604), vec3f(.207, .087, -.974), vec3f(-.277, .588, -.760), vec3f(-.700, -.139, -.700), vec3f(-.314, -.669, -.674), vec3f(-.878, -.105, .467), vec3f(-.682, .731, 0.), vec3f(.769, -.588, -.250));
const HOW = array<vec2f, 12>(vec2f(1.05, -.3), vec2f(-1.1, .1), vec2f(-1., .15), vec2f(.8, .25), vec2f(-1.1, -.2), vec2f(1.15, .2), vec2f(1.2, -.25), vec2f(-1.1, .15), vec2f(-1.2, .2), vec2f(.85, .2), vec2f(-.95, .1), vec2f(1.1, .2));
fn puff(at: vec2f) -> f32 {
  let q = vec2f(at.x, at.y + .2 * at.x * at.x);
  let base = seg(q, vec2f(-.140, -.030), vec2f(.155, -.030)) - .027;
  let tops = min(length(q - vec2f(-.020, .022)) - .066, length(q - vec2f(.075, -.002)) - .048);
  return smin(smin(base, tops, .022), length(q - vec2f(-.095, -.010)) - .040, .022);
}
// The cloud here, and the one whose shadow falls here, `off` away.
fn clouds(p: vec3f, off: vec3f) -> vec2f {
  var best = vec2f(1.);
  for (var k = 0; k < 12; k++) {
    let c = WHERE[k]; if (dot(p, c) < .965) { continue; }
    let e = normalize(vec3f(c.z, 0., -c.x)); let n = cross(c, e); let s = vec2f(HOW[k].x, abs(HOW[k].x));
    let q = vec2f(dot(p, e), dot(p, n));
    best = min(best, s.y * vec2f(puff(turn2(q, HOW[k].y) / s), puff(turn2(q + vec2f(dot(off, e), dot(off, n)), HOW[k].y) / s)));
  }
  return best;
}
fn render(at: vec2f, px: f32) -> vec4f {
  var q = squashed(at); let r = length(q); let al = sat((1. - r) / px + .5);
  if (al <= 0.) { return vec4f(0); }
  if (r > .9999) { q *= .9999 / r; }
  let n = vec3f(q, sqrt(1. - dot(q, q))); let p = to_local(n);
  let l = dot(n, normalize(vec3f(-.42, .68, .60)));
  // One wide fall from day to night lies over sea and land alike.
  let day = sm(-.62, .62, l);
  var c = mix(hex(0x0C2070u), hex(0x1156D6u), sm(-.70, .12, l));
  c = mix(c, hex(0x36A2FFu), sm(.10, 1., l) * .92);
  // Land.
  let d = coast(p) - .010 * m.small; let g = to_world(away); let lit = dot(normalize(g + vec3f(1e-6)), normalize(vec3f(-.5, .85, .2)));
  c = mix(c, hex(0x46BCF6u), exp(-sq(max(d, 0.) / .045)) * .42 * day);
  c = mix(c, hex(0x06308Eu), exp(-sq(max(d, 0.) / .030)) * sat(.20 - lit) * .60);
  let sand = sat(1.1 * blob(p, vec3f(.032, .375, .927), 26.) + 1.1 * blob(p, vec3f(.374, .391, .841), 26.) + 1.1 * blob(p, vec3f(.673, .391, .628), 34.) + .9 * blob(p, vec3f(.676, .643, .360), 40.) + .9 * blob(p, vec3f(.762, .643, .080), 34.) + .9 * blob(p, vec3f(.721, .669, -.180), 34.) + 1.1 * blob(p, vec3f(.704, -.423, -.570), 22.) + .9 * blob(p, vec3f(.310, -.423, .852), 60.) + blob(p, vec3f(-.774, .559, -.297), 34.) + .8 * blob(p, vec3f(-.715, -.643, .275), 40.));
  let lush = sat(blob(p, vec3f(.342, -.017, .940), 24.) + blob(p, vec3f(-.861, -.105, .497), 14.) + blob(p, vec3f(.933, .259, -.250), 18.) + .6 * blob(p, vec3f(.242, .819, .520), 10.));
  // Hills and plains: broad patches and a finer grain.
  let hill = (noise(p.xy * 9. + p.z * 4.) * .5 + noise(p.zy * vec2f(21., 23.) - p.x * 9. + 40.) * .5 - .5) * 1.2 * (1. - m.small);
  var e = mix(hex(0x6BC936u), hex(0x259C3Au), sat(lush + hill * .40));
  e = mix(e, mix(hex(0xF4DA90u), hex(0xE6BC6Eu), sat(.30 + hill * .7)), sm(.15, .95, sand + hill * .22) * .96);
  e = mix(e, hex(0xF4FAFFu), max(sm(.90, .97, p.y), max(sm(-.80, -.90, p.y), sm(.55, .85, blob(p, vec3f(-.196, .956, .217), 30.)))));
  e *= mix(vec3f(.30, .30, .36), vec3f(1.05, 1.05, 1.), day);
  e = mix(e, hex(0xFFFFE8u), exp(-sq((d + .010) / .010)) * sat(lit) * .38 * day);
  e *= 1. - .26 * exp(-sq((d + .004) / .020)) * sat(-lit);
  c = mix(c, e, sat(.5 - d / px));
  // Clouds, with their shadow.
  let w = clouds(p, to_local(vec3f(-.018, .034, 0.)));
  c *= 1. - .30 * sm(.026, -.026, w.y);
  c = mix(c, mix(hex(0x9FBCEEu), vec3f(1), sm(-.5, .3, l) * sm(.002, -.022, w.x) * .5 + .5 * sm(-.5, .3, l)), sm(.007, -.010, w.x) * .96);
  // The rim turns deeper, and thin air glows softly on the lit side alone.
  c = mix(c, c * vec3f(.62, .66, .80), sm(.70, 1., r) * mix(.9, .35, day));
  c = mix(c, hex(0x7ED6FFu), sm(.88, 1.01, r) * sm(-.2, .6, l) * .80);
  c = mix(c, hex(0xCFEAFFu), sq(sm(.45, 1.05, l)) * .20);
  return vec4f(c, 1) * al;
}
