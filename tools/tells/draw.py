"""The reader's pictures (tools/tells/tells.mjs sheet): cut, lightly blurred, a letter under each foe's feet.

python draw.py <truth.json> <folder of the raw stills> <folder for 01.jpg ...>
The letters are drawn after the blur, so they stay sharp and say nothing about who strikes.
"""

import json
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

BELOW_PX = 16


def main() -> None:
    plan, raw, out = sys.argv[1:4]
    with open(plan, encoding="utf8") as f:
        truth = json.load(f)
    os.makedirs(out, exist_ok=True)
    font = ImageFont.load_default(size=18)
    for row in truth["rows"]:
        box = row["box"]
        img = Image.open(os.path.join(raw, row["still"])).convert("RGB")
        img = img.crop((box["x"], box["y"], box["x"] + box["w"], box["y"] + box["h"]))
        img = img.filter(ImageFilter.GaussianBlur(truth["blur"]))
        pen = ImageDraw.Draw(img)
        for foe in row["foes"]:
            at = (foe["x"] - box["x"], min(foe["y"] - box["y"] + BELOW_PX, box["h"] - 12))
            pen.text(at, foe["letter"], fill="white", stroke_width=3, stroke_fill="black", font=font, anchor="mm")
        img.save(os.path.join(out, f"{row['n']:02d}.jpg"), quality=92)


main()
