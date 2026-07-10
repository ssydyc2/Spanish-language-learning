# Spanish Quest

Spanish Quest contains a Godot 4 village-learning game prototype, iOS-ready mobile assets, and a small Rust CLI for maintaining vocabulary/audio data.

## Rust CLI

The Rust CLI is an asset helper, not a quiz app. It only:

- prints the complete vocabulary/course list
- generates missing ElevenLabs MP3 files and updates the JSON metadata

## Commands

Open the interactive menu:

```sh
cargo run --
```

From the menu, choose list all, generate audio, or exit.
The menu uses arrow-key selection, color, and short descriptions for each action.

List every vocabulary item, including Spanish text, ID, type, English meaning, audio path, and any extra JSON metadata:

```sh
cargo run -- list
```

Generate ElevenLabs audio:

```sh
cargo run -- generate-audio --api-key-file seven_eleven_key
```

The API key file is passed in explicitly and is ignored by Git. Audio files are written to `data/audio/` and committed with the vocabulary so audio drills work without regenerating everything on each checkout.

By default, `generate-audio` reuses existing audio files. Pass `--overwrite` when you intentionally want to regenerate them.

Generate the Godot number-course audio:

```sh
cargo run -- --data godot/data/courses/numbers.json generate-audio --api-key-file seven_eleven_key
```

The number course stores audio paths under `godot/data/audio/numbers/` so the teacher's number lesson can use the same generated MP3 files for explanation examples and listening drills.

## Godot village prototype

The game-first prototype lives in `godot/` and is intended to become the main implementation for the village learning experience.

It currently includes:

- a Godot 4 project with `res://scenes/Main.tscn` as the entry scene
- a Blender-authored true-3D Andean village with connected lower and 2.2m-elevated streets, plus 2D school, cafe, and library interiors
- real 3D stone roads, retaining walls, twin stairways, terracotta roofs, carved balconies, arcades, shutters, and highland planting
- a 48×64 directional student rendered entirely as a depth-tested `AnimatedSprite3D`, with six-frame walks at 7.5 fps
- a native 844×390 world viewport with nearest-neighbor pixel textures and stable warm-light/cool-shadow grading, while the HUD remains independently sharp
- free player movement with keyboard, tap-to-move, and a circular mobile joystick
- a three-quarter orthographic village camera with tier interpolation, plus retained interior zoom controls
- gravity, floor snapping, 45-degree slope limits, and hidden ramps under both visible stairways
- enterable school, cafe, and library scenes
- a scholar inside the library who opens a simple Spanish quiz
- a teacher inside the school who opens course study, starting with a Spanish numbers course
- vocabulary and audio copied from `data/vocabulary.json` and `data/audio/`
- a number-course data file at `godot/data/courses/numbers.json`

Open it with Godot 4:

```sh
godot4 --path godot
```

If your Godot binary is named `godot`, use:

```sh
godot --path godot
```

Run a headless smoke test:

```sh
godot --headless --path godot --quit-after 2
```

Run the HD-2D scene smoke test (Compatibility/OpenGL is used only for headless CI):

```sh
godot --headless --rendering-method gl_compatibility --rendering-driver opengl3 \
  --path godot --script res://tests/SmokeTest.gd
```

The app logic is intentionally small and data-driven:

- `godot/scripts/Main.gd`: fixed-resolution mixed 3D/2D rendering, movement, location switching, portals, and NPC interaction
- `godot/scripts/Village3D.gd`: two-tier collision, stair ramps, camera, portals, and golden-hour 3D lighting
- `godot/blender/build_andean_village.py`: reproducible Blender source and optimized GLB generation
- `godot/scripts/VirtualJoystick.gd`: mobile movement control
- `godot/scripts/QuizPanel.gd`: scholar quiz UI and vocabulary loading
- `godot/scripts/NumberLessonPanel.gd`: teacher number rules and number drills

Rebuild the outdoor model after changing the Blender script:

```sh
blender --background --factory-startup --python godot/blender/build_andean_village.py
```

The source is saved to `blender_assets/andean_village.blend`; Godot imports `godot/assets/models/andean_village.glb`.

## iOS/mobile assets

The repo also contains iOS-oriented Godot assets:

- mobile joystick/tap controls in `godot/scripts/VirtualJoystick.gd`
- iOS app icon sizes under `godot/icons/`, including `app_1024x1024.png`
- mobile-friendly Godot project assets under `godot/`

Use Godot 4's iOS export workflow from the `godot/` project when preparing an iPhone or iPad build.
