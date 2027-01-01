#!/usr/bin/env python3
"""Draws assets/jump_puff.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

OUTLINE = (150, 160, 180, 255)
WHITE = (244, 246, 252, 255)
# Bumps of one little cloud, as (left, top, right, bottom).
BUMPS = [(0, 3, 7, 9), (4, 0, 13, 8), (11, 3, 19, 9), (5, 4, 14, 9)]

image = Image.new("RGBA", (20, 10))
draw = ImageDraw.Draw(image)
for bump in BUMPS:
    draw.ellipse(bump, OUTLINE)
# The insides over the outlines, so that only the rim of the whole cloud stays.
for left, top, right, bottom in BUMPS:
    draw.ellipse((left + 1, top + 1, right - 1, bottom - 1), WHITE)
image.save("assets/jump_puff.png")
