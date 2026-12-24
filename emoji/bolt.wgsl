//! name: Lightning
//! char: ⚡
//! kind: march
//! zoom: 1.07
//! turn: 0.42
//! poke: flip=1.0

const STEP = .95;
const RIM = .068;   // how wide the golden slope around the core is
fn pose() -> mat3x3f { return rz(.03 * m.warm * sin(m.time * 1.7)) * rx(.10) * ry(-.24); }
// It draws back, strikes down, trembles and settles.
fn after() -> f32 { return max(m.flip - .22, 0.); }
fn hit() -> f32 { return step(.22, m.flip) * exp(-after() * 6.) * (1. - sm(.8, 1., m.flip)); }
fn jolt() -> vec3f {
  let up = sm(0., .16, m.flip) * (1. - sm(.16, .24, m.flip));
  let t = after();
  return vec3f(.03 * sin(t * 88.) * hit(), .04 * up - .05 * hit() * cos(t * 26.), 0);
}
// A long triangle that runs from the point above to the one at the side.
fn blade(p: vec2f) -> f32 {
  let a = dot(p - vec2f(.47, 1.03), vec2f(-0.7458, 0.6662));
  let b = dot(p - vec2f(.47, 1.03), vec2f(0.9480, -0.3183));
  let c = dot(p - vec2f(-.66, -.235), vec2f(0.0688, -0.9976));
  return max(max(a, b), c);
}
// The bolt is that blade and the same one turned half round.
fn outline(p: vec2f) -> f32 { let q = p * (1. + .12 * m.small); return min(blade(q), blade(-q)) - .050 * m.small; }
// The side wall runs out towards the four points, so that they are sharp.
fn wall(p: vec2f) -> f32 {
  let q = p * sign(p.y + p.x * .3 + 1e-5);
  return .030 * sm(.02, .45, min(length(q - vec2f(.47, 1.03)), length(q - vec2f(.66, .235))));
}
fn map(at: vec3f) -> f32 {
  let p = at - jolt(); let z = abs(p.z); let d = outline(p.xy); let s = wall(p.xy);
  return smax(max(d, (d + z - s) * .7071), z - .030 - RIM, .03);
}
fn shade(h: Hit) -> vec3f {
  let p = h.p - jolt(); let d = outline(p.xy);
  let w = sm(-.6, 1., h.key);
  // Gold: deep orange away from the lamp, clear yellow towards it.
  var c = mix(lin(0xDE6200u), lin(0xFF9C00u), sm(.05, .55, w));
  c = mix(c, lin(0xFFC61Au), sm(.50, .92, w));
  // Light of the core soaks into the slope; its outer edge stays deep.
  c = mix(c, c * vec3f(.90, .62, .30), sm(-.040, .0, d) * .55);
  c = mix(c, lin(0xFFDC48u), sm(-.030, -.085, d) * .55 * mix(.45, 1., w));
  // The core shines from inside, palest along its middle.
  let face = sm(.80, .97, abs(h.nl.z));
  let deep = sm(-RIM + .012, -RIM - .075, d);
  let core = mix(mix(lin(0xFFCF16u), lin(0xFFE94Au), sm(-.9, .7, p.y)), mix(lin(0xFFFBD2u), lin(0xFFDF3Cu), m.small), deep);
  c = mix(c, core, face);
  let k = hit();
  return mix(c, mix(max(c, lin(0xFFB000u)), lin(0xFFFFF0u), face), sm(.1, .75, k));
}
