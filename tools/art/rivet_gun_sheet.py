"""n45 guns-all: one sheet a weapon, as the game draws Rivet with it: standing, walking and running in eight directions,
firing or striking, and the drawn reload, at the street's camera and at the bosses'.

usage: python -W ignore tools/art/rivet_gun_sheet.py <table.json of dev/rivet_motion/size_table.tscn> <out dir>

A yellow ring is the point the flash and the tracer start at (data/tables/rivet_muzzle.json). Only existing drawings are
laid side by side; a pose whose sheet does not hold the weapon is named "bare".
"""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import rivet_hips as hips
import rivet_size_sheet as sheet

MUZZLE = json.loads((hips.ROOT / "project/data/tables/rivet_muzzle.json").read_text(encoding="utf-8"))["strips"]
VIEW = hips.ROOT / "project/features/characters/art/view"
ACTS = ("stand", "walk", "run", "strike")
NAMES = ("right", "right down", "down", "left down", "left", "left up", "up", "right up")
VIEWS = {"p70": "street camera", "p55": "boss camera"}
sheet.CELL = (270, 230)  # room for a blade's reach
GREY, W, H, LEFT = (122, 116, 112), sheet.CELL[0], sheet.CELL[1], 110


def stem(d: dict) -> str:
    return Path(d["sheet"]).stem.removesuffix("_paint").removesuffix("_noflash")


def ring(im: Image.Image, d: dict) -> None:
    at = MUZZLE[d["art"]].get(stem(d), {}).get("cells", {}).get(str(d["frame"]))
    if at is None:
        return
    at = [v * hips.density(f"{d['art']}/{stem(d)}", 1) for v in at]
    wide = sheet.cell(d).shape[1]
    x = (wide - at[0] if d["flip"] else at[0]) + d["offset"][0]
    x = W / 2 + x * d["scale"][0] * sheet.ZOOM
    y = H - 22 + sheet.pressed(d, at[1] + d["offset"][1]) * d["scale"][1] * sheet.ZOOM
    ImageDraw.Draw(im).ellipse((x - 4, y - 4, x + 4, y + 4), outline=(255, 230, 0, 255), width=2)


def reloads(gun: str, art: str) -> list:
    out = []
    for side in ("", "_left"):
        path = VIEW / art / f"rivet_reload_{gun.replace('-', '_')}{side}.png"
        if path.exists():
            im = Image.open(path).convert("RGBA")
            out.append(im.resize((round(im.width * H / im.height), H), Image.LANCZOS))
    return out


def page(rows: list, gun: str) -> Image.Image:
    strips = {art: reloads(gun, art) for art in VIEWS}
    lines = sum(len(ACTS) + len(strips[a]) for a in VIEWS)
    im = Image.new("RGB", (LEFT + W * 8, 20 + H * lines), GREY)
    pen, y = ImageDraw.Draw(im), 20
    for c, name in enumerate(NAMES):
        pen.text((LEFT + c * W + 60, 4), name, fill=(255, 255, 0))
    for art, where in VIEWS.items():
        for act in ACTS:
            pen.text((4, y + 8), f"{gun}\n{where}\n{act}", fill=(255, 255, 255))
            for d in (r for r in rows if (r["art"], r["gun"], r["act"]) == (art, gun, act)):
                p = sheet.picture(d)
                ring(p, d)
                im.paste(p, (LEFT + d["oct"] * W, y), p)
                if gun.replace("-", "_") not in d["sheet"]:
                    pen.text((LEFT + d["oct"] * W + 4, y + H - 14), "bare", fill=(255, 255, 0))
            y += H
        for strip in strips[art]:
            strip.thumbnail((W * 8, H), Image.LANCZOS)
            pen.text((4, y + 8), f"{gun}\n{where}\nreload", fill=(255, 255, 255))
            im.paste(strip, (LEFT, y), strip)
            y += H
    return im


def main() -> None:
    rows, to = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8")), Path(sys.argv[2])
    rows = [r for r in rows if r["arm"] == "on"]
    for gun in sorted({r["gun"] for r in rows} - {"bare"}):
        page(rows, gun).save(to / f"sheet_{gun}.png")
        print(gun, "sheet written")


if __name__ == "__main__":
    main()
