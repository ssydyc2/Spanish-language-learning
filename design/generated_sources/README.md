# Reference-matched production art

These files were generated with Codex's built-in `image_gen` mode. The approved
visual anchor is `design/reference/andean_cute_pixel_concept.png`. The active
large village, three interiors, human sheets, and animal sheet were generated to
match its warm, detailed, three-quarter-view pixel-art style. The earlier
single-screen `village_no_player.png` remains here only as a design iteration and
is no longer exported by Godot.

## Large explorable village

`village_large.png` is the active outdoor production source. It is kept at its
full 1824×862 generated size so the 844×390 game camera sees only part of the
world and follows the player. All three buildings are complete, and the lower
and side plots leave room for future construction.

```text
Use case: stylized-concept
Asset type: production game environment background for a camera-following 2D RPG world
Input image: style reference only; match its warm high-detail Andean pixel-art language, palette, material treatment, three-quarter top-down camera angle, chunky pixels, cool violet baked shadows, terracotta, carved wood, turquoise, coral, woven textiles, pottery, flowers and plants; do not copy a commercial game
Primary request: create a much larger, horizontally expansive Andean village map intended to be explored through a smaller moving camera viewport, not a single-screen composition
Scene/backdrop: one continuous navigable village district with a complete cream village school on the left, a complete turquoise library around the upper middle, and a complete coral cafe on the right; every building including the cafe facade, entrance, roof and surrounding patio must be fully visible inside the world image with generous margin, never cropped by the image edge; connect them with broad cobblestone streets, a main plaza and at least two clear connecting passages
Future expansion space: leave substantial believable open cobblestone and grassy building plots at both far sides and toward the lower edge, integrated into the village, so more buildings can be added later; include low walls, path stubs and planting around those plots but keep the centers open
Gameplay layout: broad readable walkable paths, no narrow dead ends, doors accessible from the streets, enough open ground for a centered player-follow camera
Composition/framing: extra-wide establishing map, three-quarter top-down, all three named building types separated and easy to identify, noticeably more world area than one screen; environmental scale should make each 844x390 camera view show only part of the village
Lighting/mood: bright gentle Andean afternoon, cozy and welcoming, soft baked shadows
Constraints: empty environment only; absolutely no people, player characters, cats, dogs, alpacas, llamas, or other animals because all living characters will be separate sprites; no text, no UI, no logo, no watermark; no cut-off cafe; no cropped building entrance; no photorealism, no 3D rendering, no vector-flat programmer art, no smooth gradients, no copyrighted characters or recognizable copied map
```

## Interactive animal sheet

`animal_sheet_alpha.png` supplies the separate cat, dog, and alpaca used by the
village `Characters` interface.

```text
Use case: stylized-concept
Asset type: production 2D RPG animal idle sprite sheet for transparent extraction
Input image: style reference only; match its warm high-detail hand-painted pixel art, chunky crisp pixels, dark plum outlines, warm highlights and cool violet shadows
Primary request: create one strict 2-column by 3-row animal idle animation sheet on a perfectly flat solid #ff00ff chroma-key background
Grid contents: top row is the same small friendly calico village cat in two subtle front-facing idle frames; middle row is the same fluffy golden village dog in two subtle front-facing idle frames; bottom row is the same small cream Andean alpaca with a colorful woven neck band in two subtle front-facing idle frames
Character consistency: each animal must keep identical identity, proportions, scale, baseline and lighting across its two frames; frame 2 should be a tiny blink, ear movement, tail movement, or breathing change; full body visible with generous padding; each grid cell contains exactly one animal
Scale: readable beside a 56x72 chibi human sprite; cat slightly smaller, dog medium, alpaca tallest; natural cute proportions matching the reference, not babyish
Chroma requirements: background must be one completely uniform #ff00ff color with no texture, shadows, gradients, floor plane or lighting variation; do not use #ff00ff anywhere in the animals; crisp separated silhouettes; no cast shadow or contact shadow
Constraints: exactly six sprites in a clean 2 by 3 grid; no people, text, labels, borders, guide lines, UI, props, logos, watermarks, extra animals, transparency checkerboard, photorealism, 3D rendering, or smooth vector art
```

## Village edit

```text
Edit only the supplied image. Remove the student character standing in the center of the cobblestone plaza and reconstruct the cobblestones and soft baked shadow behind them. Preserve every building, animal, plant, textile, color, pixel-art detail, camera angle, crop, and lighting treatment exactly. Do not redesign or simplify the village. Do not add text, UI, logos, or new characters.
```

## School

```text
Use the supplied Andean village concept as an exact style and detail-density reference. Create a wide 844:390 game background for a cozy three-quarter top-down Andean village classroom in the same high-detail hand-painted pixel-art language: warm cream plaster, terracotta and dark carved wood, turquoise accents, cool violet baked shadows, subtle irregular pixels, woven textiles, pottery, flowers, and plants. Include a large chalkboard, teacher desk, five student desks with generous walkable aisles, bookcases, rugs, and a clearly readable bottom-center entrance. The room must feel like the interior of the cream school in the reference. Empty environment only: no people, no text, no UI, no logo, no watermark. Avoid blocky programmer art, vector-flat shapes, 3D rendering, photorealism, smooth gradients, and copied commercial-game assets.
```

## Cafe

```text
Use the supplied Andean village concept as an exact style and detail-density reference. Create a wide 844:390 game background for a cozy three-quarter top-down Andean cafe in the same high-detail hand-painted pixel-art language: coral and cream plaster, terracotta, turquoise tile accents, dark carved wood, cool violet baked shadows, subtle irregular pixels, woven chair textiles, pottery, flowers, and plants. Include a service counter with bread, cups, and a small espresso setup, five round tables with generous walkable aisles, shelves, a hearth, and a clearly readable bottom-center entrance. The room must feel like the interior of the coral cafe in the reference. Empty environment only: no people, no text, no UI, no logo, no watermark. Avoid blocky programmer art, vector-flat shapes, 3D rendering, photorealism, smooth gradients, and copied commercial-game assets.
```

## Library

```text
Use the supplied Andean village concept as an exact style and detail-density reference. Create a wide 844:390 game background for a cozy three-quarter top-down Andean library in the same high-detail hand-painted pixel-art language: turquoise and cream plaster, terracotta, dark carved wood, cool violet baked shadows, subtle irregular pixels, woven textiles, pottery, flowers, and plants. Include tall bookcases, three reading tables with open books and generous walkable aisles, a globe, rugs, ladders, a small fireplace, and a clearly readable bottom-center entrance. The room must feel like the interior of the turquoise library in the reference. Empty environment only: no people, no text, no UI, no logo, no watermark. Avoid blocky programmer art, vector-flat shapes, 3D rendering, photorealism, smooth gradients, and copied commercial-game assets.
```

## Student animation sheet

```text
Use the supplied Andean village concept as the exact character-style reference. On a perfectly flat solid #ff00ff chroma background, create one strict 4-column by 3-row pixel-art animation sheet of the same cute Andean student: oversized complete head silhouette, about three heads tall, short limbs, red-and-navy knit cap, dark hair, blue jacket, red scarf, dark pants and boots. Row 1 is front/down walk, row 2 is back/up walk, row 3 is right-facing side walk. Each row has exactly four distinct readable walk frames with identical scale, baseline, margins, palette, lighting, proportions, and cell spacing. Crisp detailed pixels matching the reference, no cast shadows, no labels, no borders, no guide lines, no UI, no extra objects, no transparency checkerboard, no gradients in the chroma background.
```

## NPC idle sheet

```text
Use the supplied Andean village concept as the exact character-style reference. On a perfectly flat solid #ff00ff chroma background, create one strict 2-column by 2-row pixel-art idle sheet. Top row: a friendly female village teacher in teal-and-gold Andean dress, two subtle idle frames. Bottom row: a warm male library scholar in a mustard jacket and green trousers, two subtle idle frames. Both characters use the same detailed chibi proportions, dark plum outlines, warm highlights, cool violet shadows, scale, baseline, margins, and lighting as the student in the reference. Front-facing full-body sprites only. No cast shadows, labels, borders, guide lines, UI, extra objects, transparency checkerboard, or gradients in the chroma background.
```

`student_sheet_alpha.png`, `npc_sheet_alpha.png`, and
`animal_sheet_alpha.png` were produced from the chroma-key sheets with the
imagegen skill's `remove_chroma_key.py` helper. Run
`tools/process_generated_hd_art.py` to make the runtime backgrounds and
normalized animation strips under `godot/assets/art/hd_pixel/`.
