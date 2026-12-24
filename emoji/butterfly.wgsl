//! name: Butterfly
//! char: ðŸ¦‹
//! kind: free
//! zoom: 1.075
//! turn: 0.38
//! poke: hop=2.6 flip=1.5

// Two outlines for each wing around its own middle, the fore wing first: the edge of the
// wing and the edge of the blue, as radii at even angles once the wing is squeezed round.
const TURNS = 40;
const EDGE = array<vec2f, 80>(
  vec2f(0.3563,0.2411), vec2f(0.3501,0.2581), vec2f(0.3327,0.2674), vec2f(0.3164,0.2695), vec2f(0.3005,0.2604), vec2f(0.2868,0.2492), vec2f(0.2755,0.2382), vec2f(0.2656,0.2284),
  vec2f(0.2553,0.2197), vec2f(0.2445,0.2120), vec2f(0.2356,0.2064), vec2f(0.2302,0.2038), vec2f(0.2284,0.2042), vec2f(0.2290,0.2067), vec2f(0.2336,0.2129), vec2f(0.2441,0.2248),
  vec2f(0.2689,0.2502), vec2f(0.2942,0.2849), vec2f(0.2929,0.2878), vec2f(0.2841,0.2791), vec2f(0.2689,0.2649), vec2f(0.2566,0.2535), vec2f(0.2509,0.2480), vec2f(0.2501,0.2468),
  vec2f(0.2542,0.2504), vec2f(0.2643,0.2591), vec2f(0.2818,0.2740), vec2f(0.3093,0.2951), vec2f(0.3481,0.3170), vec2f(0.3935,0.3238), vec2f(0.4108,0.3015), vec2f(0.3751,0.2704),
  vec2f(0.3356,0.2443), vec2f(0.3059,0.2243), vec2f(0.2908,0.2118), vec2f(0.2868,0.2056), vec2f(0.2919,0.2042), vec2f(0.3084,0.2068), vec2f(0.3289,0.2145), vec2f(0.3502,0.2265),
  vec2f(0.3255,0.2251), vec2f(0.3158,0.2163), vec2f(0.3102,0.2107), vec2f(0.3087,0.2084), vec2f(0.3110,0.2100), vec2f(0.3180,0.2156), vec2f(0.3306,0.2255), vec2f(0.3488,0.2402),
  vec2f(0.3737,0.2602), vec2f(0.4063,0.2862), vec2f(0.4428,0.3183), vec2f(0.4767,0.3542), vec2f(0.4799,0.3816), vec2f(0.4487,0.3851), vec2f(0.4022,0.3652), vec2f(0.3655,0.3412),
  vec2f(0.3375,0.3189), vec2f(0.3185,0.3026), vec2f(0.3080,0.2934), vec2f(0.3048,0.2913), vec2f(0.3083,0.2956), vec2f(0.3190,0.3065), vec2f(0.3379,0.3253), vec2f(0.3673,0.3544),
  vec2f(0.4153,0.4007), vec2f(0.4353,0.3968), vec2f(0.3923,0.3249), vec2f(0.3527,0.2831), vec2f(0.3222,0.2591), vec2f(0.3047,0.2430), vec2f(0.2955,0.2336), vec2f(0.2936,0.2293),
  vec2f(0.2994,0.2300), vec2f(0.3120,0.2355), vec2f(0.3309,0.2439), vec2f(0.3563,0.2573), vec2f(0.3665,0.2649), vec2f(0.3653,0.2624), vec2f(0.3527,0.2533), vec2f(0.3378,0.2382));
// A spot between each two veins, near the edge.
const SPOTS = array<vec2f, 14>(vec2f(0.7459,0.1424), vec2f(0.7755,0.2289), vec2f(0.7967,0.3348), vec2f(0.8207,0.4680), vec2f(0.8843,0.6741), vec2f(0.9060,0.8539), vec2f(0.7535,0.8222), vec2f(0.4108,-0.8153), vec2f(0.5699,-0.7341), vec2f(0.6855,-0.5865), vec2f(0.7606,-0.4236), vec2f(0.8011,-0.2609), vec2f(0.7940,-0.1111), vec2f(0.6965,-0.0086));
const KEY = vec3f(-.10, .80, .59);
fn pose() -> mat3x3f { return rz(.035 * m.warm * sin(m.time * 1.3) + .07 * flying() * sin(m.flip * 13.)); }
fn flying() -> f32 { return sm(.0, .06, m.flip) * sm(1., .70, m.flip); }
// How far the wings are folded up, in radians; the hind wings follow a little later.
fn fold(late: f32) -> f32 {
  let calm = m.warm * (.36 - .50 * cos(m.time * 3.1 - late));
  return mix(calm, .42 - .74 * cos(m.flip * 41. - late), flying());
}

const FAN = array<f32, 2>(.195, .270);   // radians from vein to vein
struct Wing { p: vec2f, d: vec2f, n: vec3f, u: vec3f, v: f32, r: f32, margin: f32 }
// Where the ray of a pixel meets the wing: along it and up the body. What is nearer looks larger.
fn wing(q: vec2f, side: f32, a: f32, hind: bool) -> Wing {
  let u = R * vec3f(side * cos(a), 0., sin(a)); let v = R[1];
  let g = u.xy + .13 * u.z * q; let h = v.xy + .13 * v.z * q;
  let k = g.x * h.y - h.x * g.y;
  let p = vec2f(q.x * h.y - h.x * q.y, g.x * q.y - q.x * g.y) / k;
  // Polar in the squeezed plane.
  let at = p - select(vec2f(.47, .36), vec2f(.42, -.36), hind); let t = select(0.8380, -1.3182, hind); let thin = select(2., 1.45, hind);
  let w = vec2f((at.x * cos(t) + at.y * sin(t)) / thin, at.y * cos(t) - at.x * sin(t)); let r = max(length(w), .08);
  let s = (atan2(w.y, w.x) / TAU + 1.) * f32(TURNS); let i = i32(floor(s)); let f = fract(s);
  let o = select(0, TURNS, hind);
  let e0 = EDGE[(i + TURNS - 1) % TURNS + o]; let e1 = EDGE[i % TURNS + o]; let e2 = EDGE[(i + 1) % TURNS + o]; let e3 = EDGE[(i + 2) % TURNS + o];
  let c1 = (e2 - e0) * .5; let c2 = e0 - 2.5 * e1 + 2. * e2 - .5 * e3; let c3 = (e3 - e0) * .5 + 1.5 * (e1 - e2);
  let e = e1 + f * (c1 + f * (c2 + f * c3)); let de = (c1 + f * (2. * c2 + f * 3. * c3)) * f32(TURNS) / TAU;
  let ra = w / r; let gx = (ra.x + ra.y * de / r) / thin; let gy = ra.y - ra.x * de / r;
  var d = (r - e) / sqrt(gx * gx + gy * gy);
  // Veins fan out from the end of the cell in the middle of the wing; they lie at whole
  // numbers. Between them the margin draws in a little.
  let c = p - select(vec2f(.30, .24), vec2f(.22, -.10), hind); let l = length(c); var n = 0.; var margin = 0.;
  if (hind) { n = (atan2(c.x, -c.y) - .02 - .12 * l) / FAN[1]; margin = sm(-.2, .7, n) * sm(6.0, 5.4, n); }
  else { n = (atan2(c.y, c.x) + .42 - .16 * l) / FAN[0]; margin = sm(.1, .9, n) * sm(6.5, 5.8, n); }
  let mid = .5 - .5 * cos(TAU * n);
  d += vec2f(.013 * mid, -.010 - .022 * mid + .030 * m.small) * margin + vec2f(0., .012 * m.small);
  return Wing(p, d, R * vec3f(-side * sin(a), 0., cos(a)), u, n, l, margin);
}

// Scales that make their colour by their build: deep violet blue from the side, cyan towards the light.
fn morpho(v: f32) -> vec3f {
  var c = mix(hex(0x1B1470u), hex(0x3029B4u), sm(-.42, .02, v)); c = mix(c, hex(0x2348DEu), sm(-.02, .26, v)); c = mix(c, hex(0x1D84F4u), sm(.18, .48, v));
  c = mix(c, hex(0x22B6FFu), sm(.40, .72, v)); return mix(c, hex(0x74EAFFu), sm(.68, 1.05, v));
}
fn paint(w: Wing, hind: bool, px: f32) -> vec3f {
  let p = w.p; let fine = 1. - m.small; let wide = select(FAN[0], FAN[1], hind);
  let cell = fract(w.v) - .5; let gap = (.5 - abs(cell)) * w.r * wide;
  // The cell: a drop from the root. The veins begin at its end.
  let o = turn2(p - vec2f(.03, .02), select(-.66, .56, hind)); let k = o.x / select(.52, .40, hind); let s = sat(k);
  let drop = abs(o.y) - select(.075, .070, hind) * sqrt(s) * sqrt(max(1. - s * s * s * s, 0.)) ;
  let plain = sm(.0, .012, max(drop, (k - 1.) * .5));
  let rays = select(sm(-.3, -.1, w.v) * sm(6.3, 6.1, w.v), sm(-.3, -.1, w.v) * sm(5.4, 5.2, w.v), hind);
  let vein = max(sm(.0070, .0010, gap) * plain * sm(.05, .30, w.r) * rays, .45 * sm(.0060, .0010, abs(drop)) * step(k, 1.) * sm(.05, .4, k)) * fine;
  let blue = w.d.y;
  // A wing is a little hollow along its length and bends down at its edges.
  let bend = vec2f(.34 * (p.x - .46), .40 * (p.y - select(.36, -.30, hind)));
  let n = normalize(w.n + w.u * bend.x + R[1] * bend.y);
  let f = dot(n, normalize(KEY + vec3f(0, 0, 1)));
  var t = 1. - 1.25 * sat(4.2 * (.965 - f) / (1. + 2.8 * max(.965 - f, 0.)));
  // Almost from the side only its upper parts still answer the light.
  t += .30 * sm(.75, .30, w.n.z) * sm(-.7, .9, p.y);
  t += (.05 * cos(TAU * cell) - .03) * plain * rays * sm(.05, .3, w.r) + .09 * (noise(vec2f(w.v * 11., w.r * 2.5)) - .5) * fine * sm(.05, .30, w.r);
  t = t - .58 * sm(.27, .03, length(p - vec2f(0., .02))) - .22 * exp(min(blue, 0.) / .045);
  var c = morpho(t); c = mix(c, morpho(t - .34), vein * .62);

  // Velvet border, a shade lighter where it turns to the light above.
  var b = mix(hex(0x07080Eu), hex(0x272A3Au), sm(-.2, .9, w.p.y) * .6 + .25 * sat(dot(n, KEY)));
  b = mix(b, hex(0x575D74u), sm(-.022, -.004, w.d.x) * mix(.25, .75, sm(-.8, .8, p.y)));
  b = mix(b, hex(0x3D4461u), .5 * m.small);
  b = mix(b, hex(0x4A2E20u), select(0., .85, hind) * sm(.35, .12, p.x + .10 * p.y));
  let which = i32(clamp(floor(w.v), 0., 6.));
  let spot = length(p - SPOTS[which + select(0, 7, hind)]) - select(.0105 + .0014 * f32(which), .0115, hind);
  b = mix(b, mix(hex(0xF1F4FAu), hex(0xBFC8DAu), sm(.6, -.8, p.y)), sat(.5 - spot / px) * select(step(1., w.v), step(0., w.v) * step(w.v, 6.), hind) * step(w.v, 6.) * fine);
  return mix(b, c, sat(.5 - blue / max(px, .007)));
}

fn body(q: vec2f, px: f32) -> vec4f {
  let y = q.y / R[1].y; let x = q.x - R[1].x * y; let wide = 1. + .45 * m.small;
  // Hairs stand out a little along the breast.
  let fur = (noise(vec2f(x * 110., y * 26. + abs(x) * 20.)) - .5) * (1. - m.small);
  let p = vec2f(x / wide, y);
  let breast = ellipse(p - vec2f(0, .070), vec2f(.062, .135)); let head = ellipse(p - vec2f(0, .222), vec2f(.043, .045));
  let taper = mix(.040, .020, sm(-.10, -.46, y));
  let tail = seg(p, vec2f(0, -.02), vec2f(0, -.42)) - taper;
  let d = smin(smin(breast, tail, .05), head, .018) + (noise(vec2f(x * 60., y * 95.)) - .5) * .012 * sm(-.10, .0, y) * sm(.24, .17, y) * (1. - m.small);
  let w = mix(taper, mix(.044, .062, sm(.20, .12, y)), sm(-.12, -.02, y));
  let nx = clamp(p.x / w, -1., 1.); let nz = sqrt(1. - nx * nx);
  var t = .06 + .55 * nz * sm(-.3, 1., nz) + .25 * sm(-.4, .25, y) + fur * .40 * sm(-.14, .0, y);
  t -= .24 * (1. - m.small) * sm(.55, 1., sin(y * 88.)) * sm(-.06, -.12, y);
  t -= .25 * bump(y - .178, .016) + .20 * bump(y + .055, .025);
  var c = mix(hex(0x0E0706u), hex(0x2E1C16u), sm(.1, .6, t)); c = mix(c, hex(0x6E4D3Bu), sm(.50, 1.0, t));
  // Eyes.
  let eye = ellipse(vec2f(abs(p.x) - .039, y - .228), vec2f(.016, .021));
  c = mix(c, mix(hex(0x0C0808u), hex(0x6A5A58u), sm(.225, .25, y)), sat(.5 - eye / px) * (1. - m.small));
  var a = sat(.5 - min(d, eye) / px);
  // Feelers, thicker towards their clubs.
  let k = sat((y - .245) / .36); let fx = .010 + .064 * k + .135 * k * k; let slant = (.06 + .27 * k) / .36;
  let off = (abs(x) - fx) / sqrt(1. + slant * slant);
  let thick = .0062 + .010 * m.small + .010 * sm(.86, .97, k);
  let f = length(vec2f(off, max(y - .600, max(.245 - y, 0.)))) - thick;
  let fa = sat(.5 - f / px);
  let fc = mix(hex(0x2A1A16u), hex(0x7C6257u), sm(.8, -.8, off / thick * sign(x) + .2) * .7);
  c = mix(fc, c, a); a = max(a, fa);
  return vec4f(c * a, a);
}

fn render(at: vec2f, px: f32) -> vec4f {
  // The body rises when the wings go down.
  let q = at + vec2f(.0, .03 * (fold(.0)) * max(m.warm, flying()));
  let b = body(q, px); if (b.a > .999) { return b; }
  let side = select(-1., 1., q.x - R[1].x * q.y / R[1].y > 0.);
  let f = wing(q, side, fold(.0), false); let h = wing(q, side, fold(.5), true);
  let fa = sat(.5 - f.d.x / px); let ha = sat(.5 - h.d.x / px);
  var c = vec3f(0); var a = max(fa, ha);
  if (a > 0.) {
    if (fa < 1. && ha > 0.) {
      c = paint(h, true, px); c = mix(c, hex(0x0B1038u), .62 * exp(-max(f.d.x, 0.) / .030));
    }
    if (fa > 0.) { c = mix(c, paint(f, false, px), fa / max(fa + ha * (1. - fa), 1e-4)); }
    a = fa + ha * (1. - fa);
    // The body throws a short shade on the roots.
    c = mix(c, hex(0x0C0A20u), .55 * exp(-max(abs(q.x) - .05, 0.) / .035) * sm(-.5, -.3, q.y) * sm(.30, .15, q.y));
  }
  return b + vec4f(c * a, a) * (1. - b.a);
}
