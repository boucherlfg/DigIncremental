#!/usr/bin/env python3
"""Draws assets/coin.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

image = Image.new("RGBA", (5, 5))
draw = ImageDraw.Draw(image)
draw.ellipse((0, 0, 4, 4), (255, 206, 70, 255), (140, 96, 20, 255))
draw.line([(2, 1), (2, 3)], (255, 240, 170, 255))
image.resize((10, 10), Image.NEAREST).save("assets/coin.png")
