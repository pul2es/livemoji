# The laws of light and matter

What good glossy emoji have in common, measured on 1388 of them. `GUIDE.md` says how to build an emoji, this file says how to light it.

**How to read the numbers.** L is HSL lightness, S saturation, h hue in degrees, luma is brightness from 0 to 100. "%" of a length is a share of the picture's longer side; in shader units (the thing 2 wide) 1% is .02. For a face it is a share of its diameter. Hex colours are what the eye sees: write `hex()` in a face or `free` emoji, `lin()` in a `march` emoji. Mixing in linear light makes the middle of a ramp paler. Where a ramp must match exactly, mix with `hex()` and end with `pow(c, vec3f(2.2))`.

## General laws

### Light
1. **Light comes from above.** The upper third is lighter than the lower third in 69% of all pictures, the reverse is true in 15%. Left against right is nearly even (26% / 18%).
2. **Two families, never mixed in one picture.** *Symbols* (face, tile, heart, star, sun) are lit from straight above and are the same left and right: use `h.n.y` or `q.y`. *Solid things* (fruit, balls, globe, vessels) are lit from above and one side: use `KEY`. Turned metal may take its light from the left or the right, whichever separates the parts better, but all of the thing takes the same side.
3. **One lamp.** One strong light for each form. A return light on the far side has at most a third of its strength. No second window, no spark beside it.

### Tones
4. **Every material has three tones or more, picked by hand.** Multiplying by a grey number is not shade. Normal span: darkest 5% at L 18-40, middle L 45-61, lightest 5% at L 70-94. A darkest 5% above L 45 means that shade is missing (star, bolt, sparkles and moon are exempt).
5. **Hue moves with the light.** From light to shade, yellow and orange turn 9-20 degrees towards red, blue turns 3-14 towards violet, yellow-green turns 5-14 towards green. Pure red and pure green stay within 5. Saturation in the shade stays at 58-98%: shade is a deep colour, not a dirty one. Metal and white things are exempt.
6. **Form decides the range.** A round body runs through 35-55 points of luma, a flat sheet 12-29, one face of a box 1-3. A flat face is one tone; the form is told by the step to the next face.
7. **Boxes:** left face 1.0, right face .55-.78 of its luma as one hard step, top .85-1.0. The top is never a pastel.
   `base = mix(left, left * .65, sm(.3, .7, h.nl.x)); base = mix(base, left * .9, sm(.5, .8, h.nl.y));`

### Rims
8. **The rim answers the body.** Light, coloured and golden things have a darker rim of their own hue: soft, 3-5% wide, luma 5-20 points lower, strongest at the foot. Black things have a *lighter* line instead, 1-2% wide, `0x606060`-`0xA7A7A7`, on top.
   Light: `c = mix(c, deep, pow(h.edge, 3.) * mix(.55, .25, sm(-.5, .6, h.n.y)));` Dark: `c += lin(0x8A8E94) * pow(h.edge, 4.) * sm(-.2, .7, h.n.y);`
9. **A rim is one ramp from the outline inwards.** Never a band of one tone, never a second pale line along it, never a drawn line. Flat faces of boxes and cards have no rim.
10. **Folded, cut or bevelled edges** that face up carry one light line: 1.5-3% wide, L +7 to +16 of the material itself, never white. Lower and right edges get a dark line. Corner radius 1-3%.

### Highlights
11. **A highlight is a tint of the thing.** Colours stop at L 70-83, gold at L 67-75, coloured lacquer at about L 83 (red: `0xFFA9AA`). Near-white is only for faces (see there), the upper 4% of a glossy heart, steel, glass and porcelain.
12. **Flat white (every channel above 245) covers 0%** of coloured and metal things. The median of the whole set is 0%, three quarters have under 1.8%. White belongs to signs, teeth, paper and dials, and even paper and dials are L 85-91.
13. **The gloss window** of symbols lies 5-6% inside the outline and follows it. Its upper edge is crisp (1-2%) and brightest; downwards it only fades. Half of it is gone at 16% of the height on tiles, 13-16% on hearts, 26-29% on balls; all of it at 30%, 55% and 50%.
14. **Matt things have no window.** Their light is a lighter tone of the same hue (L 60-78) that blurs over 25-45% of the body. Leave `lamp()` out, or use blur >= .6 and strength <= .12, tinted.

### Shadows
15. **Contact shade is short and warm.** At the joint the lower part drops to 40-60% of its luma (.85 under a thin lid) and is back within 2-4% of the size under eaves, 6-8% under a cap or cup. Colour: the material itself, 5-17 degrees redder.
    `c *= mix(own_deep / own, vec3f(1), h.ao);` and where `h.ao` is too weak: `c = mix(c, own_deep, .5 * exp(-gap / .05));`
16. **Thrown shade falls straight down.** Nothing above the thing, 2-4% at its sides, 8-10% below something raised. Never grey or black on a coloured ground.
17. **No shadow on the ground.** Weight comes from the dark foot of the thing itself.
18. **Holes and insides** are the same material at .45-.60 of its luma, a little more saturated, darkest just under the upper or front edge. Real black is for lens, tyre, speaker and screen.

### Edges, size, viewpoint
19. Crisp shapes, soft light: an outline changes within 1 px, a tone within 8-20% of the width. The only hard edges *inside* a form are the top of a gloss window, the step between two faces, facets, and prints.
20. The thing fills 91-96% of the picture. Faces are drawn at 92% of the size of a tile, never larger than it.
21. Symbols stand upright, face-on. Long things lie on a diagonal (half of them do). Boxes and vehicles are in three-quarter view.
22. Details show the light of the *whole* thing: take the tone of small repeated parts (rays, studs, letters) from `h.p.y`, and let their own normal count for 20-30%.
23. **Small sizes.** At 20 px a pixel is 5%: rims, light lines and grain are gone, so the picture must hold by three things alone: outline, step between main tones, light top against dark foot. With `m.small`, make strokes at least 8% wide, drop grain and light lines, and widen the gloss instead of brightening it.

## Materials

**Face.** One skin for the family; only cheeks and coloured moods change it. The foot is a wide crescent that starts at .67 r (L 54) and falls to L 45 at .90 and L 41 at .97. The rim runs from lemon at the top to burnt orange below. The glass is one dome of .915 r. It is `skin()` in `common.wgsl`.
```wgsl
fn skin(q: vec2f) -> vec3f {
  let r = length(q); let y = q.y; let u = y / max(r, 1e-3); let low = sm(.35, -.75, y);
  var c = mix(hex(0xFFB800u), hex(0xFFC33Au), sm(-1., -.45, y));
  c = mix(c, hex(0xFFDA32u), sm(-.62, .05, y)); c = mix(c, hex(0xFFFC20u), sm(.0, .5, y));
  c = mix(c, hex(0xFF960Du), sm(.40, .96, r) * .57);
  c = mix(c, hex(0xEA9C0Eu), sm(.67, .92, r) * low); c = mix(c, hex(0xD07203u), sm(.84, 1., r) * low);
  let rim = mix(mix(hex(0xF28E02u), hex(0xFFB301u), sm(0., .7, u)), hex(0xFFDB0Cu), sm(.7, 1., u));
  c = mix(c, rim, sm(.86, .94, r) * sm(-.35, .15, u)) * (1. - .05 * sm(.92, 1., r));
  return mix(c, mix(hex(0xFFFFECu), hex(0xFFFFB8u), sm(.05, .90, abs(q.x))), sm(.016, -.016, r - .915) * sm(.0, .98, y));
}
```
- *Dents* (eyes, brows, mouths) share one floor, `0xA66707`. Under the upper lip they start at `0x5E2901` and reach the floor after 6% of the diameter. No black.
- The skin *above* a dent is untouched. Below lies one line of light, 1-2% wide. `press()` does it:
  `var c = col + vec3f(.0, .09, .07) * exp(-o * o / .0004) * sat(-gy * 1.1);`
  `var fl = mix(hex(0x5E2901u), hex(0xA66707u), sm(-.04, .10, -feature(floor_at + s.up * .040)));`
- *Brows* are 22-25% long, 4-5% thick and run out to a point (1-2%). *Teeth* are one band `0xF3F4F5` with sharp corners, and a dark line of 1-2% between lip and teeth.
- *Cheeks* change the hue, not the lightness: `0xFF8A0B`, half gone at .22 r, without a core. *Tongue*: cold pink, `0xE14484` to `0xFC88C8` at 3/4 of its length, tip `0xCE0660`.
- *Lying things* throw `0xE08614` straight down, 8-10% for hearts, 2-3% for glasses. *Eyes* with a light: keep the glint small and warm; only big wet eyes carry a white oval (11-12%).
- *Coloured mood*: turn everything together, dents too, and let the glass end in a pale tint of the same family (L 73-80).

**Water, tears.** Light inside, dark rim. From tip to belly `0xDBFFFF`, `0xA3F2FF`, `0x59D7FF` at 2/3, `0x23B5FF`, `0x12A1EC`, and a light returning at the foot, `0x2BB9FB`. Rim 2-3% wide, `0x0FA6F2`. Hue 180-205, never royal blue, and no white blob.

**Gold and brass.** The highlight is yellow, not cream: h 55-59, S 96-99, L 67-75. Middles are bronze, S 55-75. The shade is brown at luma 20-40, never black. One ramp for all gold (warmer than the measured one, which looked green beside our set):
```wgsl
fn gold(v: f32) -> vec3f {
  var c = mix(lin(0x4A2C08u), lin(0x8C5A12u), sm(.0, .28, v)); c = mix(c, lin(0xCB942Bu), sm(.20, .50, v));
  c = mix(c, lin(0xF2C341u), sm(.44, .70, v)); c = mix(c, lin(0xFFE05Au), sm(.66, .88, v));
  return mix(c, lin(0xFFF6A0u), sm(.86, 1.04, v));
}
```
For a redder cup change only the first two stops to `0x5A2C02` and `0x8E5304`. A *casting* (bell, crown) keeps v within .22-.95 and has one light and one long fall, no dark stripe. A *polished tube or cup* has, across its width: one light of 15-25%, one dark band 25-40% away from it, a weak return, and edges that take 8-20% of the width. Tint for `h.ao`: `vec3f(.45, .34, .18)`.

**Steel.** Cold sky above, a white core, warm brown below; never one blue-grey. `u` is the normal across the bar, towards the light:
```wgsl
fn steel(u: f32) -> vec3f {
  var c = mix(lin(0x46484Au), lin(0x6A5A5Cu), sm(-.95, -.45, u)); c = mix(c, vec3f(1), sm(-.25, .15, u));
  return mix(mix(c, lin(0xA8C8EDu), sm(.25, .60, u)), lin(0x7896B8u), sm(.70, 1., u));
}
```
*Brushed or cast metal* is nearly flat: one broad step of 8-20%, 6-8 streaks over the height at 2-5%, a light lip on top (2-3%), a dark bevel at the foot (4-5%).

**Glass.** A dark pane shows one thing: a smooth fall from pale to near black (curved), or one weak sheet of light with one hard diagonal edge (flat). A lens is nearly colourless (S < 10%, at most 25% as our own accent): centre `0x1A1B1C`-`0x3B4043`, three grey rings of 3-5%, one blurred reflection `0x6A7074`. Clear bodies are deep on the lamp's side and glow on the far side:
`c = mix(deep, glow, sm(-.6, .8, -.6 * h.key + .5 * (1. - h.edge))); c = mix(c, deep, pow(h.edge, 3.) * .7);`

**Gem.** A mosaic of flat facets, each one tone, 8-20 L apart from its neighbours. The table is among the *darker* ones (`0x4FA0E4`), the bezels around it are light (`0x7AF4FF`), the pavilion is `0x32A5FC`-`0x3ABFFF`. Hue goes from 208 (deep) to 181 (light). No white wires: edges are steps, the girdle is one dark line `0x2076C9`, 1.5%.

**Enamel tile.** Corner radius 21%. Body of two close tones, darker below, no pool of light in the foot. Rim: the body's own colour, luma .85, gone after 3-5%. In sRGB, y from -1 to 1:
`c = mix(hex(0x00AE00u), hex(0x00C40Cu), sm(-1., .5, y)); c = mix(c, hex(0xA9E5B2u), sm(.34, 1.05, y) * sm(.01, -.02, win));`
The sign is flat `0xFFFFFF`: no gradient, no thickness, no shadow. Strokes are even, 12-13% wide, with crisp corners.

**Paper and card.** Paper L 85-94 in one tone, S < 5%. Coloured card keeps one tone per face with a range of 12-29, one light line on the upper edge, and .5 of its luma behind it. Limit the false swell of the normal to `* .10`.

**Cloth, book cloth, ribbon.** Matt, round where it is stuffed, dark in the folds (L 35-40). Irregular grain at 3%: `c *= 1. + .03 * (noise(q * f) - .5) * 2. * (1. - m.small);` never a sine mesh. Stitches are 3% thick and throw a small shade.

**Leather.** Fine grain in the normal and a broad dull sheen at S 10-30, no window. Black leather is neutral, `0x353535`-`0x4B4B4B`, darker below.

**Wood.** Middle S 30-55, grain stretched 1:8 along the wood at 10%, end grain and shaded faces at .6. Lacquered wood adds one light line along the upper edge, `0xC86A34` at half strength.

**Plastic.** Calm and slightly satin: a full range from L 75 to L 30, and one narrow streak, 3-4% wide, on the turned edge only. Without a dark side it looks like a toy.

**Rubber.** Black: L 8-30, a wide grey sheen, a light line on top, no glint. Coloured (eraser, wheel): light tone to .45 of its luma across the width, half black where another part covers it.

**Porcelain, white sheet, snow.** Flat white on 0-10% only. Light `0xF8F7F3`, middle `0xD0D2D5` (cups `0xB0ABA0`), shade `0x8C8A86`, S < 10%. Light lies left or in the middle and falls to about 55% at the foot; the inside is dark just under a bright lip of 3%. Clouds and snow end cool, `0xAEBCC9`.

**Leaf.** Middle `0x6CB41D`, light `0x8FE32C` in soft streaks between the veins, shade `0x4A8A06` at the tip and along the rib. Midrib 1% wide, side veins at 10-15% contrast, no light border. The stem has one light and one dark half.

**Globe, moon.** Matt. One wide terminator over sea *and* land, from `0x3F84D4` to `0x25316A`; no pale line of air, no window. The moon is an even `0xF3CB45` with a bright line of 4% on its inner edge.

**Glowing things.** Palest inside, colour only at the outline. A bulb is `0xFFFEFB` over the inner 60-70% and `0xF8DE86` at the rim. A star is `0xFFFFEB` with a rim `0xFDAA32` of 4-8%, a visible curved end of the glass at 60% of its height, and gold down to `0xD69F1A` below. Fire goes in flat steps through h 7, 14, 22, 30, 39, 51, 60, without light lines between the layers.
`c = mix(rim, core, sm(.0, .14, -d));` No grey, no black, no lamp on a thing that is itself a lamp.

## Ten questions for every emoji

1. Is its top lighter than its foot, and is there only one lamp?
2. Is it a symbol (light from straight above) or a solid (above and one side), and is that kept everywhere?
3. Are light, middle and shade three picked colours whose hue moves?
4. Is the darkest 5% below L 45, and still a deep colour rather than grey?
5. Is the highlight a tint of the thing, with 0% flat white where the material is not white?
6. Is the rim one soft ramp, darker on light things and lighter on black ones?
7. Are flat faces really flat, with a clear step between them and one thin light line on the upper edges?
8. Where two parts touch, is there a short, warm shade below the joint, and none on the ground?
9. Could you name the material from a patch of 10%, without seeing the outline?
10. At 20 px on white and on dark, do outline, main step and light top still say what it is?
