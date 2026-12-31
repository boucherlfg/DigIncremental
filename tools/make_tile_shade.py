#!/usr/bin/env python3
"""Draws assets/tile_shade.png. Run from the repository root after editing the art."""
from PIL import Image

Image.new("RGBA", (12, 12), (0, 0, 0, 70)).save("assets/tile_shade.png")
