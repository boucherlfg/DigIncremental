#!/usr/bin/env python3
"""Draws assets/character.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

OUTLINE = (24, 30, 48, 255)
SKIN = (88, 156, 226, 255)
TOP = (168, 168, 176, 255)
TROUSERS = (86, 88, 100, 255)

# The same shapes as the seller in make_shop_art.py, 12 x 16 pixels saved at twice the size.
image = Image.new("RGBA", (12, 16))
draw = ImageDraw.Draw(image)
draw.ellipse((2, 0, 9, 7), SKIN, OUTLINE)
draw.point([(4, 3), (7, 3)], OUTLINE)
draw.rectangle((2, 7, 9, 12), TOP, OUTLINE)
draw.rectangle((3, 11, 8, 12), TROUSERS)
for leg in (3, 7):
    draw.rectangle((leg, 13, leg + 1, 14), TROUSERS)
    draw.line((leg, 15, leg + 1, 15), OUTLINE)
image.resize((24, 32), Image.NEAREST).save("assets/character.png")
