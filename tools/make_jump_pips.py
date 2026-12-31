#!/usr/bin/env python3
"""Draws the jump pips. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

OUTLINE = (30, 30, 40, 255)
for name, arrow in (("jump_pip_full", (255, 214, 90, 255)), ("jump_pip_empty", (90, 90, 104, 255))):
    image = Image.new("RGBA", (11, 11))
    # An arrow pointing up: a head over a stem.
    ImageDraw.Draw(image).polygon(
        [(5, 0), (10, 5), (7, 5), (7, 10), (3, 10), (3, 5), (0, 5)], arrow, OUTLINE
    )
    image.save(f"assets/{name}.png")
