#!/usr/bin/env python3
"""Draws assets/tile_refused.png. Run from the repository root after editing the art."""
from PIL import Image

Image.new("RGBA", (12, 12), (235, 60, 50, 150)).save("assets/tile_refused.png")
