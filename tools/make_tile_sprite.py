#!/usr/bin/env python3
"""Draws assets/dirt_tile.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

SIZE = 12
image = Image.new("RGBA", (SIZE, SIZE), (89, 64, 46, 255))
draw = ImageDraw.Draw(image)
# Lit top and left, shaded bottom and right, so that each tile reads on its own.
draw.line([(0, 0), (SIZE - 1, 0)], (112, 82, 58, 255))
draw.line([(0, 0), (0, SIZE - 1)], (112, 82, 58, 255))
draw.line([(0, SIZE - 1), (SIZE - 1, SIZE - 1)], (58, 41, 30, 255))
draw.line([(SIZE - 1, 0), (SIZE - 1, SIZE - 1)], (58, 41, 30, 255))
for pebble in [(3, 3), (8, 4), (5, 7), (9, 9), (2, 8)]:
    draw.point(pebble, (70, 50, 36, 255))
image.save("assets/dirt_tile.png")
