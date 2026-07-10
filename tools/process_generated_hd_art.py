#!/usr/bin/env python3
"""Prepare reference-anchored imagegen sources for the Godot runtime."""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "design" / "generated_sources"
OUTPUT = ROOT / "godot" / "assets" / "art" / "hd_pixel"
BACKGROUND_SIZE = (844, 390)
FRAME_SIZE = (56, 72)
ANIMAL_FRAME_SIZE = (72, 80)


def crop_to_aspect(image: Image.Image, target_size: tuple[int, int]) -> Image.Image:
    source_ratio = image.width / image.height
    target_ratio = target_size[0] / target_size[1]
    if source_ratio < target_ratio:
        height = round(image.width / target_ratio)
        top = (image.height - height) // 2
        image = image.crop((0, top, image.width, top + height))
    else:
        width = round(image.height * target_ratio)
        left = (image.width - width) // 2
        image = image.crop((left, 0, left + width, image.height))
    return image.resize(target_size, Image.Resampling.NEAREST)


def save_background(name: str) -> None:
    image = Image.open(SOURCE / f"{name}.png").convert("RGB")
    prepared = crop_to_aspect(image, BACKGROUND_SIZE)
    prepared.save(OUTPUT / f"{name}.png", optimize=True)


def save_large_village() -> None:
    image = Image.open(SOURCE / "village_large.png").convert("RGB")
    image.save(OUTPUT / "village_large.png", optimize=True)


def normalized_frame(cell: Image.Image) -> Image.Image:
    alpha = cell.getchannel("A")
    bounds = alpha.getbbox()
    frame = Image.new("RGBA", FRAME_SIZE, (0, 0, 0, 0))
    if bounds is None:
        return frame
    subject = cell.crop(bounds)
    max_width = FRAME_SIZE[0] - 4
    max_height = FRAME_SIZE[1] - 4
    scale = min(max_width / subject.width, max_height / subject.height)
    size = (max(1, round(subject.width * scale)), max(1, round(subject.height * scale)))
    subject = subject.resize(size, Image.Resampling.NEAREST)
    x = (FRAME_SIZE[0] - subject.width) // 2
    y = FRAME_SIZE[1] - subject.height - 2
    frame.alpha_composite(subject, (x, y))
    return frame


def extract_grid(source_name: str, columns: int, rows: int) -> list[list[Image.Image]]:
    sheet = Image.open(SOURCE / source_name).convert("RGBA")
    result: list[list[Image.Image]] = []
    for row in range(rows):
        row_frames: list[Image.Image] = []
        top = round(row * sheet.height / rows)
        bottom = round((row + 1) * sheet.height / rows)
        for column in range(columns):
            left = round(column * sheet.width / columns)
            right = round((column + 1) * sheet.width / columns)
            row_frames.append(normalized_frame(sheet.crop((left, top, right, bottom))))
        result.append(row_frames)
    return result


def save_strip(name: str, frames: list[Image.Image]) -> None:
    strip = Image.new("RGBA", (FRAME_SIZE[0] * len(frames), FRAME_SIZE[1]), (0, 0, 0, 0))
    for index, frame in enumerate(frames):
        strip.alpha_composite(frame, (index * FRAME_SIZE[0], 0))
    strip.save(OUTPUT / f"{name}.png", optimize=True)


def normalized_animal_frame(cell: Image.Image, target_height: int) -> Image.Image:
    alpha = cell.getchannel("A")
    bounds = alpha.getbbox()
    frame = Image.new("RGBA", ANIMAL_FRAME_SIZE, (0, 0, 0, 0))
    if bounds is None:
        return frame
    subject = cell.crop(bounds)
    scale = min(target_height / subject.height, (ANIMAL_FRAME_SIZE[0] - 4) / subject.width)
    size = (max(1, round(subject.width * scale)), max(1, round(subject.height * scale)))
    subject = subject.resize(size, Image.Resampling.NEAREST)
    x = (ANIMAL_FRAME_SIZE[0] - subject.width) // 2
    y = ANIMAL_FRAME_SIZE[1] - subject.height - 2
    frame.alpha_composite(subject, (x, y))
    return frame


def save_animal_strips() -> None:
    sheet = Image.open(SOURCE / "animal_sheet_alpha.png").convert("RGBA")
    animal_names = ("cat", "dog", "alpaca")
    target_heights = (44, 58, 76)
    # The generated sheet is visually gridded but the subjects intentionally use
    # unequal row heights, so crop the empty chroma bands instead of slicing thirds.
    row_bands = ((70, 470), (470, 900), (880, 1500))
    for row, animal_name in enumerate(animal_names):
        frames: list[Image.Image] = []
        top, bottom = row_bands[row]
        for column in range(2):
            left = round(column * sheet.width / 2)
            right = round((column + 1) * sheet.width / 2)
            cell = sheet.crop((left, top, right, bottom))
            frames.append(normalized_animal_frame(cell, target_heights[row]))
        strip = Image.new("RGBA", (ANIMAL_FRAME_SIZE[0] * 2, ANIMAL_FRAME_SIZE[1]), (0, 0, 0, 0))
        for index, frame in enumerate(frames):
            strip.alpha_composite(frame, (index * ANIMAL_FRAME_SIZE[0], 0))
        strip.save(OUTPUT / f"{animal_name}.png", optimize=True)


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    save_large_village()
    for name in ("school", "cafe", "library"):
        save_background(name)

    student = extract_grid("student_sheet_alpha.png", 4, 3)
    save_strip("student_down", student[0])
    save_strip("student_up", student[1])
    save_strip("student_side", student[2])

    npcs = extract_grid("npc_sheet_alpha.png", 2, 2)
    save_strip("teacher", npcs[0])
    save_strip("scholar", npcs[1])
    save_animal_strips()

    print(f"Prepared high-detail pixel art in {OUTPUT}")


if __name__ == "__main__":
    main()
