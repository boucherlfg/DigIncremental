#!/usr/bin/env python3
"""Draws the floor and crack tiles. Run from the repository root after editing the art."""
import random

from PIL import Image, ImageDraw

TILE = 12
random.seed(7)

# A seamless 8 x 8 tile patch of dirt: neighbouring tiles show neighbouring parts of it,
# so the floor has no outlines and no pattern that repeats every tile.
patch = Image.new("RGBA", (TILE * 8, TILE * 8), (89, 64, 46, 255))
for colour, count in [((70, 50, 36, 255), 260), ((106, 78, 56, 255), 200)]:
    for _ in range(count):
        x, y = random.randrange(patch.width), random.randrange(patch.height)
        for dx in range(random.choice([1, 1, 2])):
            patch.putpixel(((x + dx) % patch.width, y), colour)
patch.save("assets/dirt_tiles.png")

# Four stages of cracks, left to right; each one adds to the one before.
CRACK = (35, 24, 18, 255)
STAGES = [
    [[(6, 6), (5, 4), (6, 2)]],
    [[(6, 6), (8, 7), (9, 9)]],
    [[(6, 6), (3, 7), (2, 9), (0, 10)], [(6, 2), (7, 0)]],
    [[(9, 9), (11, 11)], [(8, 7), (11, 5)], [(5, 4), (2, 3), (0, 1)], [(3, 7), (5, 11)]],
]
cracks = Image.new("RGBA", (TILE * len(STAGES), TILE))
tile = Image.new("RGBA", (TILE, TILE))
for stage, lines in enumerate(STAGES):
    for line in lines:
        ImageDraw.Draw(tile).line(line, CRACK)
    cracks.paste(tile, (stage * TILE, 0))
cracks.save("assets/cracks.png")
