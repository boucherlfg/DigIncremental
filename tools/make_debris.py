#!/usr/bin/env python3
"""Draws assets/debris.png. Run from the repository root after editing the art."""
from PIL import Image

# A small ragged clump of dirt, in the floor's colours.
image = Image.new("RGBA", (4, 4))
for x, y in [(1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (3, 1), (0, 2), (1, 2), (2, 2), (3, 2), (2, 3)]:
    image.putpixel((x, y), (112, 82, 58, 255) if y < 2 else (58, 41, 30, 255))
image.save("assets/debris.png")
