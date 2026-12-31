#!/usr/bin/env python3
"""Draws assets/menu_background.png. Run from the repository root after editing the art."""
from PIL import Image

Image.new("RGBA", (12, 12), (26, 26, 36, 255)).save("assets/menu_background.png")
