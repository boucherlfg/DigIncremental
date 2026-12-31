#!/usr/bin/env python3
"""Draws assets/character.png. Run from the repository root after editing the art."""
from PIL import Image

PALETTE = {
    ".": (0, 0, 0, 0),
    "K": (24, 30, 48, 255),     # outline and eyes
    "S": (88, 156, 226, 255),   # blue skin
    "T": (168, 168, 176, 255),  # plain top
    "P": (86, 88, 100, 255),    # plain trousers
}

# 12 x 16 pixels, saved at twice that size to match the player's 24 x 32 box.
CHARACTER = [
    "....KKKK....",
    "..KKSSSSKK..",
    "..KSSSSSSK..",
    ".KSSSSSSSSK.",
    ".KSSKSSKSSK.",
    ".KSSKSSKSSK.",
    "..KSSSSSSK..",
    "...KKSSKK...",
    "..KTTTTTTK..",
    ".KTTTTTTTTK.",
    "KSKTTTTTTKSK",
    "KSKTTTTTTKSK",
    ".K.KPPPPK.K.",
    "...KPKKPK...",
    "...KPKKPK...",
    "..KKKK.KKKK.",
]

image = Image.new("RGBA", (12, 16))
for y, row in enumerate(CHARACTER):
    assert len(row) == 12, row
    for x, key in enumerate(row):
        image.putpixel((x, y), PALETTE[key])
image.resize((24, 32), Image.NEAREST).save("assets/character.png")
