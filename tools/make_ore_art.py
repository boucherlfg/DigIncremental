#!/usr/bin/env python3
"""Draws the tiles, icon and debris of each block deeper than dirt.
Run from the repository root after editing the art."""
import random

from PIL import Image, ImageDraw

TILE = 12
PATCH = TILE * 8
OUTLINE = (24, 30, 48, 255)

# name: rock colour, its speckles, and the (light, dark) of what is set in it, if anything.
BLOCKS = {
    "stone": ((112, 112, 120), [(94, 94, 104), (132, 132, 140)], None),
    "iron": ((88, 86, 92), [(74, 72, 80), (104, 102, 108)], ((214, 142, 96), (160, 90, 60))),
    "gold": ((84, 74, 70), [(70, 62, 60), (100, 90, 82)], ((255, 220, 90), (200, 150, 40))),
    "crystal": ((56, 48, 88), [(46, 40, 74), (70, 60, 106)], ((170, 250, 255), (80, 180, 220))),
    "obsidian": ((22, 18, 28), [(14, 12, 20), (36, 30, 46)], ((196, 140, 255), (112, 64, 180))),
}


def speckle(image, colours, count):
    for colour in colours:
        for _ in range(count):
            x, y = random.randrange(image.width), random.randrange(image.height)
            for dx in range(random.choice([1, 1, 2])):
                image.putpixel(((x + dx) % image.width, y), (*colour, 255))


def nugget(draw, x, y, light, dark):
    draw.polygon([(x + 1, y), (x + 3, y + 1), (x + 2, y + 3), (x, y + 2)], (*dark, 255))
    draw.line([(x + 1, y + 1), (x + 2, y + 1)], (*light, 255))


for seed, (name, (rock, speckles, ore)) in enumerate(BLOCKS.items()):
    random.seed(seed + 11)
    # A seamless patch: rock all over, so that the ground has no outlines.
    patch = Image.new("RGBA", (PATCH, PATCH), (*rock, 255))
    speckle(patch, speckles, 230)
    if ore:
        draw = ImageDraw.Draw(patch)
        # Two in every tile, kept inside it, so that each single block reads as ore.
        for tx in range(8):
            for ty in range(8):
                nugget(draw, tx * TILE + random.randrange(1, 4), ty * TILE + random.randrange(1, 4), *ore)
                nugget(draw, tx * TILE + random.randrange(5, 8), ty * TILE + random.randrange(5, 8), *ore)
    patch.save(f"assets/{name}_tiles.png")

    icon = patch.crop((0, 0, TILE, TILE))
    ImageDraw.Draw(icon).rectangle((0, 0, TILE - 1, TILE - 1), outline=OUTLINE)
    icon.resize((TILE * 2, TILE * 2), Image.NEAREST).save(f"assets/{name}_icon.png")

    debris = Image.new("RGBA", (4, 4))
    light, dark = ore if ore else (speckles[1], speckles[0])
    for x, y in [(1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (3, 1), (0, 2), (1, 2), (2, 2), (3, 2), (2, 3)]:
        debris.putpixel((x, y), (*(light if y < 2 else dark), 255))
    debris.save(f"assets/{name}_debris.png")
