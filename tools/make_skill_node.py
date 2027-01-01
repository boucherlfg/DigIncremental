#!/usr/bin/env python3
"""Draws assets/skill_node.png. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

image = Image.new("RGBA", (12, 12), (74, 84, 132, 255))
ImageDraw.Draw(image).rectangle((0, 0, 11, 11), outline=(200, 204, 220, 255))
image.save("assets/skill_node.png")

# Milestones: the same node with a thick gold border.
milestone = Image.new("RGBA", (12, 12), (74, 84, 132, 255))
ImageDraw.Draw(milestone).rectangle((0, 0, 11, 11), outline=(255, 206, 70, 255), width=2)
milestone.save("assets/skill_node_milestone.png")
