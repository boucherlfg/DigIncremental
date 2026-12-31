#!/usr/bin/env python3
"""Draws the touch control images. Run from the repository root after editing the art."""
from PIL import Image, ImageDraw

FILL = (255, 255, 255, 60)
EDGE = (255, 255, 255, 140)
MARK = (255, 255, 255, 220)


def circle(size, fill, scale=2):
    """A pixel-art disc drawn small, to be scaled up like the miner."""
    image = Image.new("RGBA", (size // scale, size // scale))
    ImageDraw.Draw(image).ellipse((0, 0, image.width - 1, image.height - 1), fill, EDGE)
    return image


def save(image, name, scale=2):
    image.resize((image.width * scale, image.height * scale), Image.NEAREST).save(f"assets/{name}.png")


save(circle(96, FILL), "joystick_base")
save(circle(40, EDGE), "joystick_knob")

jump = circle(64, FILL)
ImageDraw.Draw(jump).polygon([(16, 8), (25, 19), (19, 19), (19, 24), (12, 24), (12, 19), (6, 19)], MARK)
save(jump, "jump_button")
