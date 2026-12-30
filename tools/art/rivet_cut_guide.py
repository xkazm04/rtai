"""n45 blade-swing: the pictures Rivet's katana cut is painted from (gtai-art/n45-blade-swing/refs).

usage: python tools/art/rivet_cut_guide.py <out dir>

model_<art>.png: his standing figure in five facings with the steel collar, and the sword.
guide_<art>_a.png, _b.png: every figure to paint, standing, in its place on the sheet, with a cyan dot
where his hands go and a magenta line where the blade lies. `places` is that layout; rivet_cut.py cuts
the painted sheets by it, so nothing has to be found in the painting.

A cut has five stations, degrees off his facing (clockwise on the screen = to his right): where the
sim's blade is as the wind-up ends, one tick before contact, at contact, one tick past it and at
the end of the cut (MeleeSwing.angle for the street's katana). The sixth is the way back to guard.
"""

import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
VIEW = ROOT / "project/features/characters/art/view"
SWORD = ROOT / "project/features/combat/weapons/art/showcase"
GREEN = (0, 177, 64)
SIZE = (1536, 1024)
FACINGS = ("front", "front34", "side", "back34", "back")  # the sheet's rows
LOOK = {"front": 90, "front34": 45, "side": 0, "back34": -45, "back": -90}  # screen degrees
STATIONS = (92, 46, 0, -45, -96)
GUARD = 8
TALL = 150.0  # his height on the guide
CHEST = 0.45  # of his height: the point he swings about
SHEETS = {
    "a": [[(f, a) for a in STATIONS] for f in FACINGS[:3]],
    "b": [[(f, a) for a in STATIONS] for f in FACINGS[3:]] + [[(f, GUARD) for f in FACINGS]],
}


def stand(art: str, face: str) -> tuple:
    """His standing figure, its height in sheet texels and its middle off the cell's."""
    sheet = Image.open(VIEW / art / "stand/rivet_frames_plate.png").convert("RGBA")
    w, i = sheet.width // 14, FACINGS.index(face)
    cell = sheet.crop((i * w, 0, (i + 1) * w, sheet.height))
    box = cell.getbbox()
    return cell.crop(box), box[3] - box[1], (box[0] + box[2]) / 2 - w / 2


def figure(art: str, face: str, tall: float) -> Image.Image:
    im = stand(art, face)[0]
    return im.resize((round(im.width * tall / im.height), round(tall)), Image.LANCZOS)


def places(art: str, name: str) -> list:
    """Every figure of a sheet: (facing, station, middle x, foot y, hands, tip), in sheet px."""
    rows, out = SHEETS[name], []
    h = SIZE[1] / len(rows)
    for y, row in enumerate(rows):
        for x, (face, turn) in enumerate(row):
            near = 0.6 if turn == GUARD else 1.0  # the hands are drawn in
            wide = figure(art, face, TALL).width / 2
            at = math.radians(LOOK[face] + turn)
            ux, uy, far = math.cos(at), math.sin(at), 1.22 - 0.42 * (1 - near)
            hands = (0.42 * TALL * ux * near, 0.36 * TALL * uy * near)
            tip = (far * TALL * ux, (far - 0.1) * TALL * uy)
            left, right = min(-wide, tip[0] - 6), max(wide, tip[0] + 6)
            top, low = min(-TALL * (1 - CHEST), tip[1] - 6), max(TALL * CHEST, tip[1] + 6)
            cx = (x + 0.5) * SIZE[0] / len(row) - (left + right) / 2
            cy = (y + 0.5) * h - (top + low) / 2
            ends = [(cx + p[0], cy + p[1]) for p in (hands, tip)]
            out.append((face, turn, cx, cy + CHEST * TALL, *ends))
    return out


def guide(art: str, name: str) -> Image.Image:
    im = Image.new("RGB", SIZE, GREEN)
    d = ImageDraw.Draw(im)
    for face, turn, cx, foot, hands, tip in places(art, name):
        man = figure(art, face, TALL)
        behind = math.sin(math.radians(LOOK[face] + turn)) < -0.3
        for part in ("sword", "man") if behind else ("man", "sword"):
            if part == "man":
                im.paste(man, (round(cx - man.width / 2), round(foot - TALL)), man)
                continue
            d.line([hands, tip], fill=(255, 0, 255), width=9)
            d.ellipse([hands[0] - 10, hands[1] - 10, hands[0] + 10, hands[1] + 10], fill=(0, 220, 255))
    return im


def model(art: str) -> Image.Image:
    im = Image.new("RGB", (SIZE[0], 620), GREEN)
    for i, face in enumerate(FACINGS):
        man = figure(art, face, 300)
        im.paste(man, (round(170 + i * 300 - man.width / 2), 30), man)
    sword = Image.open(SWORD / art / "katana.png").convert("RGBA")
    sword = sword.crop(sword.getbbox())
    k = min(900 / sword.width, 220 / sword.height)
    sword = sword.resize((round(sword.width * k), round(sword.height * k)), Image.LANCZOS)
    im.paste(sword, (320, 370), sword)
    return im


def main() -> None:
    out = Path(sys.argv[1])
    for art in ("p70", "p55"):
        model(art).save(out / f"model_{art}.png")
        for name in SHEETS:
            guide(art, name).save(out / f"guide_{art}_{name}.png")


if __name__ == "__main__":
    main()
