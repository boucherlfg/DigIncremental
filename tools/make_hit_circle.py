#!/usr/bin/env python3
"""Draws assets/hit_circle.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

SIZE = 6
image = Image.new("RGBA", (SIZE, SIZE))
ImageDraw.Draw(image).ellipse((0, 0, SIZE - 1, SIZE - 1), (255, 255, 255, 110), (255, 255, 255, 255))
image.save("assets/hit_circle.png")
