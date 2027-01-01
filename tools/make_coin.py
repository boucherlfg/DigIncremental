#!/usr/bin/env python3
"""Draws assets/coin.png, and a one letter font of it so that a coin can be written
in any text. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

# A private use character, which no ordinary font draws.
LETTER = 0xE000

image = Image.new("RGBA", (5, 5))
draw = ImageDraw.Draw(image)
draw.ellipse((0, 0, 4, 4), (255, 206, 70, 255), (140, 96, 20, 255))
draw.line([(2, 1), (2, 3)], (255, 240, 170, 255))
coin = image.resize((10, 10), Image.NEAREST)
coin.save("assets/coin.png")
# The font needs an image of its own: Godot takes it over, and it is no longer a
# texture. It is drawn finer and larger, to stay readable in small text.
glyph = Image.new("RGBA", (7, 7))
draw = ImageDraw.Draw(glyph)
draw.ellipse((0, 0, 6, 6), (255, 206, 70, 255), (140, 96, 20, 255))
draw.line([(3, 2), (3, 4)], (255, 240, 170, 255))
glyph.resize((14, 14), Image.NEAREST).save("assets/coin_glyph.png")

# Sized against 16 point text: the coin stands on the line.
with open("assets/coin_font.fnt", "w") as font:
    font.write(
        'info face="coin" size=16 unicode=1\n'
        "common lineHeight=23 base=18 scaleW=14 scaleH=14 pages=1\n"
        'page id=0 file="coin_glyph.png"\n'
        "chars count=1\n"
        f"char id={LETTER} x=0 y=0 width=14 height=14 xoffset=1 yoffset=4 xadvance=16 page=0 chnl=15\n"
    )
