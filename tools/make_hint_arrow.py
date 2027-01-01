#!/usr/bin/env python3
"""Draws assets/hint_arrow.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

# An arrow pointing left, at whatever the message beside it is about.
image = Image.new("RGBA", (11, 11))
ImageDraw.Draw(image).polygon(
    [(0, 5), (5, 0), (5, 3), (10, 3), (10, 7), (5, 7), (5, 10)], (255, 214, 90, 255), (30, 30, 40, 255)
)
image.resize((22, 22), Image.NEAREST).save("assets/hint_arrow.png")
