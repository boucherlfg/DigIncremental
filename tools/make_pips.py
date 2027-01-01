#!/usr/bin/env python3
"""Draws the jump and dash pips. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

OUTLINE = (30, 30, 40, 255)
EMPTY = (90, 90, 104, 255)
SHAPES = {
    # An arrow pointing up: a head over a stem.
    "jump": ([(5, 0), (10, 5), (7, 5), (7, 10), (3, 10), (3, 5), (0, 5)], (255, 214, 90, 255)),
    # The same arrow on its side, for speed.
    "dash": ([(10, 5), (5, 0), (5, 3), (0, 3), (0, 7), (5, 7), (5, 10)], (140, 204, 255, 255)),
}

for kind, (shape, colour) in SHAPES.items():
    for state, fill in (("full", colour), ("empty", EMPTY)):
        image = Image.new("RGBA", (11, 11))
        ImageDraw.Draw(image).polygon(shape, fill, OUTLINE)
        image.save(f"assets/{kind}_pip_{state}.png")
