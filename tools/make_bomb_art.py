#!/usr/bin/env python3
"""Draws the bomb, its blast and its touch button. Run from the repository root after
editing the art."""
from PIL import Image, ImageDraw

BODY = (38, 40, 58, 255)
EDGE = (12, 14, 24, 255)
SHINE = (140, 148, 180, 255)
FUSE = (196, 160, 110, 255)
SPARK = (255, 214, 90, 255)

bomb = Image.new("RGBA", (8, 8))
draw = ImageDraw.Draw(bomb)
draw.ellipse((0, 1, 6, 7), BODY, EDGE)
draw.point((2, 3), SHINE)
draw.line([(5, 2), (6, 1)], FUSE)
draw.point((7, 0), SPARK)
bomb.save("assets/bomb.png")

# A disc of fire, hottest in the middle; the game scales it to the size of the blast.
blast = Image.new("RGBA", (24, 24))
draw = ImageDraw.Draw(blast)
draw.ellipse((0, 0, 23, 23), (255, 128, 40, 170))
draw.ellipse((4, 4, 19, 19), (255, 196, 60, 220))
draw.ellipse((8, 8, 15, 15), (255, 248, 200, 255))
blast.save("assets/blast.png")

button = Image.new("RGBA", (32, 32))
ImageDraw.Draw(button).ellipse((0, 0, 31, 31), (255, 255, 255, 60), (255, 255, 255, 140))
button.alpha_composite(bomb.resize((16, 16), Image.NEAREST), (8, 8))
button.resize((64, 64), Image.NEAREST).save("assets/bomb_button.png")

# The pips in the corner: a bomb that is ready, and the ghost of a used one.
full = bomb.resize((16, 16), Image.NEAREST)
full.save("assets/bomb_pip_full.png")
ghost = full.copy()
ghost.putalpha(full.getchannel("A").point(lambda alpha: alpha * 70 // 255))
ghost.save("assets/bomb_pip_empty.png")
