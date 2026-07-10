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
- an all-2D, three-quarter-view 1824×862 Andean village explored through a centered 844×390 camera, with matching school, cafe, and library interiors
- reference-matched high-detail pixel art for terracotta roofs, carved balconies, woven textiles, plants, furniture, a cat, a dog, and an alpaca
- a detailed chibi 56×72 student with four-frame directional walks at 8 fps and two-frame idle loops
- separate two-frame cat, dog, and alpaca characters with rotating bilingual conversations
- a fixed 844×390 mobile camera viewport, immediate player-centered outdoor following, and independently sharp text HUD
- free player movement with keyboard, tap-to-move, and a circular mobile joystick
- integer-position cameras, nearest-neighbor textures, and baked palette lighting without post-processing blur or color drift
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

Run the all-2D pixel scene smoke test (Compatibility/OpenGL is used only for headless CI):

```sh
godot --headless --rendering-method gl_compatibility --rendering-driver opengl3 \
  --path godot --script res://tests/SmokeTest.gd
```

The app logic is intentionally small and data-driven:

- `godot/scripts/Main.gd`: fixed-resolution 2D rendering, movement, location switching, portals, and NPC interaction
- `godot/scripts/CuteVillage.gd`: reference-matched village background, walkable plaza and lane, portals, and spawns
- `godot/scripts/CuteInterior.gd`: shared reference-matched school, cafe, and library runtime with furniture collision
- `godot/scripts/VirtualJoystick.gd`: mobile movement control
- `godot/scripts/QuizPanel.gd`: scholar quiz UI and vocabulary loading
- `godot/scripts/NumberLessonPanel.gd`: teacher number rules and number drills

Rebuild the runtime pixel assets after changing a generated source:

```sh
python3 tools/process_generated_hd_art.py
```

The processor preserves the 1824×862 village world, crops the three interior backgrounds to 844×390, and extracts the transparent human and animal sheets into runtime frame strips under `godot/assets/art/hd_pixel/`. `godot/tools/CapturePixelScenes.gd` captures the village center, each outdoor building entrance, and all three interiors for visual QA.
The approved visual reference, generation prompts, and full-size generated sources are kept under `design/` and stay outside the Godot project so they are not exported with the mobile build.

## iOS/mobile assets

The repo also contains iOS-oriented Godot assets:

- mobile joystick/tap controls in `godot/scripts/VirtualJoystick.gd`
- iOS app icon sizes under `godot/icons/`, including `app_1024x1024.png`
- mobile-friendly Godot project assets under `godot/`

Use Godot 4's iOS export workflow from the `godot/` project when preparing an iPhone or iPad build.
