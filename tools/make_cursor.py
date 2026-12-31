#!/usr/bin/env python3
"""Draws the cursor's ring and fill. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

# Drawn large and shown at the size of the hit circle, so the ring is thick.
SIZE = 24
ring = Image.new("RGBA", (SIZE, SIZE))
ImageDraw.Draw(ring).ellipse((0, 0, SIZE - 1, SIZE - 1), (0, 0, 0, 90), (255, 255, 255, 255), 4)
ring.save("assets/cursor_ring.png")

fill = Image.new("RGBA", (SIZE, SIZE))
ImageDraw.Draw(fill).ellipse((0, 0, SIZE - 1, SIZE - 1), (255, 214, 90, 255))
fill.save("assets/cursor_fill.png")
