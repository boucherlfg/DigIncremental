#!/usr/bin/env python3
"""Draws assets/fullscreen_button.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

image = Image.new("RGBA", (16, 16))
draw = ImageDraw.Draw(image)
draw.rectangle((0, 0, 15, 15), (255, 255, 255, 60), (255, 255, 255, 140))
for corner, along_x, along_y in [((3, 3), 1, 1), ((12, 3), -1, 1), ((3, 12), 1, -1), ((12, 12), -1, -1)]:
    x, y = corner
    draw.line([(x + 3 * along_x, y), (x, y), (x, y + 3 * along_y)], (255, 255, 255, 230))
image.resize((32, 32), Image.NEAREST).save("assets/fullscreen_button.png")
