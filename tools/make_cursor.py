#!/usr/bin/env python3
"""Draws the cursor's ring and fill. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

# Much larger than it is shown, and drawn at four times that, so the edges stay smooth.
SIZE = 96
SUPERSAMPLE = 4
RING_WIDTH = SIZE // 6


def circle(path, fill, outline=None, width=0):
    big = SIZE * SUPERSAMPLE
    image = Image.new("RGBA", (big, big), (*(outline or fill)[:3], 0))
    ImageDraw.Draw(image).ellipse((0, 0, big - 1, big - 1), fill, outline, width * SUPERSAMPLE)
    image.resize((SIZE, SIZE), Image.LANCZOS).save(path)


circle("assets/cursor_ring.png", (0, 0, 0, 90), (255, 255, 255, 255), RING_WIDTH)
circle("assets/cursor_fill.png", (255, 214, 90, 255))
