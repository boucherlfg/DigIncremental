#!/usr/bin/env python3
"""Draws the dirt icon, and the seller.
Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

OUTLINE = (24, 30, 48, 255)


def save(image, name, scale=1):
    image.resize((image.width * scale, image.height * scale), Image.NEAREST).save(f"assets/{name}.png")


# A dirt block, cut from the floor so that the two always match.
dirt = Image.open("assets/dirt_tiles.png").crop((0, 0, 12, 12)).convert("RGBA")
ImageDraw.Draw(dirt).rectangle((0, 0, 11, 11), outline=OUTLINE)
save(dirt, "dirt_icon", 2)

# The seller: the player's proportions, with green skin, an apron and a coin.
seller = Image.new("RGBA", (12, 16))
draw = ImageDraw.Draw(seller)
draw.ellipse((2, 0, 9, 7), (110, 184, 120, 255), OUTLINE)
draw.point([(4, 3), (7, 3)], OUTLINE)
draw.rectangle((2, 7, 9, 12), (150, 110, 180, 255), OUTLINE)
draw.rectangle((4, 9, 7, 12), (232, 232, 220, 255))
draw.ellipse((8, 8, 11, 11), (255, 214, 90, 255), OUTLINE)
draw.rectangle((3, 13, 4, 15), OUTLINE)
draw.rectangle((7, 13, 8, 15), OUTLINE)
save(seller, "seller", 2)
