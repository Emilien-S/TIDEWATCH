#!/usr/bin/env python3
"""Generate 16-colour SNES OBJ sprites: courier and parcel."""
from PIL import Image, ImageDraw

W, H = 64, 32
colors = [
    (0, 0, 0),          # transparent
    (35, 45, 62),       # outline
    (236, 220, 184),    # skin / paper
    (42, 91, 126),      # jacket
    (28, 54, 78),       # trousers
    (190, 75, 54),      # parcel red
    (238, 190, 105),    # parcel tape
    (250, 239, 210),    # highlights
    (90, 145, 130),
    (0, 0, 0), (0, 0, 0), (0, 0, 0),
    (0, 0, 0), (0, 0, 0), (0, 0, 0), (0, 0, 0)
]
im = Image.new("P", (W, H), 0)
im.putpalette([v for c in colors for v in c] + [0] * (768 - len(colors) * 3))
d = ImageDraw.Draw(im)

# Courier, left 32x32 cell. Transparent background, dark 1px outline.
d.ellipse((9, 1, 22, 14), fill=1)
d.ellipse((10, 2, 21, 13), fill=2)
d.rectangle((12, 8, 19, 12), fill=2)
d.rectangle((7, 14, 24, 26), fill=1)
d.rectangle((8, 15, 23, 25), fill=3)
d.rectangle((10, 25, 15, 30), fill=1)
d.rectangle((17, 25, 22, 30), fill=1)
d.rectangle((11, 26, 14, 29), fill=4)
d.rectangle((18, 26, 21, 29), fill=4)
d.rectangle((5, 16, 8, 23), fill=1)
d.rectangle((23, 16, 26, 23), fill=1)
d.rectangle((6, 17, 7, 22), fill=3)
d.rectangle((24, 17, 25, 22), fill=3)
d.rectangle((13, 17, 18, 21), fill=7)

# Parcel, right 32x32 cell.
d.rectangle((39, 8, 57, 25), fill=1)
d.rectangle((40, 9, 56, 24), fill=5)
d.rectangle((47, 9, 50, 24), fill=6)
d.rectangle((40, 15, 56, 18), fill=6)
d.rectangle((41, 10, 45, 13), fill=7)
d.rectangle((52, 20, 55, 23), fill=7)

im.save("sprites.png", optimize=True)
