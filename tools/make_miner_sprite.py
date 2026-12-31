#!/usr/bin/env python3
"""Draws assets/miner.png. Run from the repository root after editing the art."""
from PIL import Image

PALETTE = {
    ".": (0, 0, 0, 0),
    "K": (35, 28, 30, 255),     # outline, eyes, boots
    "Y": (242, 191, 58, 255),   # helmet
    "L": (255, 244, 180, 255),  # helmet lamp
    "S": (226, 170, 126, 255),  # skin
    "B": (128, 82, 48, 255),    # beard
    "R": (178, 66, 50, 255),    # shirt
    "O": (64, 98, 142, 255),    # overalls
    "G": (110, 110, 118, 255),  # belt
}

# 12 x 16 pixels, saved at twice that size to match the player's 24 x 32 box.
MINER = [
    "....KKKK....",
    "...KYYYYK...",
    "..KYYYLLYK..",
    "..KYYYLLYK..",
    ".KYYYYYYYYK.",
    "..KSSSSSSK..",
    "..KSKSSKSK..",
    "..KBSSSSBK..",
    "..KBBBBBBK..",
    ".KRRBBBBRRK.",
    "KRRORRRRORRK",
    "KSKOOOOOOKSK",
    ".K.GGGGGG.K.",
    "..KOOKKOOK..",
    "..KOOK.OOK..",
    ".KKKK..KKKK.",
]

image = Image.new("RGBA", (12, 16))
for y, row in enumerate(MINER):
    assert len(row) == 12, row
    for x, key in enumerate(row):
        image.putpixel((x, y), PALETTE[key])
image.resize((24, 32), Image.NEAREST).save("assets/miner.png")
