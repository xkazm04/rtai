"""n45 same-size: his size as the game draws it, off and on, from the log of dev/rivet_motion/size_table.tscn.

usage: python -W ignore tools/art/rivet_size_sheet.py <table.json> <out dir>

Writes sizes.txt (every weapon: the helmet's width against the bare run's and the figure's height against the bare
walk's, standing / walking / running / striking, each the median of eight facings, with the widest and narrowest) and
sheet_<pitch>.png: five weapons, off above on, two facings, one scale. The helmet is the circle rivet_hips.girth finds;
a cell without one takes the size told for its sheet.
"""

import json
import sys
from concurrent.futures import ProcessPoolExecutor
from functools import cache
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

import rivet_hips as hips
import rivet_paint_band as band
import rivet_same_size as same

SHEETS = json.loads(same.TABLE.read_text(encoding="utf-8"))["sheets"]
FIVE = ("bare", "pistol", "plasma_rifle", "flamethrower", "plasma_sword")
ACTS = ("stand", "walk", "run", "strike")
FACE = hips.OCT  # octant -> row of the bare run
ZOOM, CELL = 1.6, (190, 200)


@cache
def sheet(path: str) -> np.ndarray:
    return np.asarray(Image.open(hips.ROOT / path.replace("res://", "project/")).convert("RGBA"))


def cell(d: dict) -> np.ndarray:
    im = sheet(d["sheet"])
    h, w = im.shape[0] // d["rows"], im.shape[1] // d["cols"]
    y, x = divmod(d["frame"], d["cols"])
    a = im[y * h : (y + 1) * h, x * w : (x + 1) * w]
    return a[:, ::-1] if d["flip"] else a


def key(d: dict) -> str:
    stem = d["sheet"].split("/view/")[1].removesuffix(".png").removesuffix("_paint").removesuffix("_noflash")
    for name in (stem, stem.replace("stand/", "")):
        if name in SHEETS:
            return name
    return stem


def helmet(job: tuple) -> float:
    """The width of the helmet in a cell, texels."""
    d, run = job
    name = key(d)
    res = 1.5 if d["rows"] > 1 else hips.density(name.replace("stand/", "").replace("_body", ""), 1)
    told = run * SHEETS.get(name, {}).get("size", 1.0) * res
    got, on = hips.girth(cell(d), 0.82 * told, 1.18 * told)
    return got if on > hips.SURE else np.nan


def ident(d: dict) -> tuple:
    return d["sheet"], d["frame"], d["flip"]


def measured(rows: list) -> dict:
    """Every cell once, off and on draw mostly the same ones."""
    run = {art: hips.run_girths(art) for art in ("p70", "p55")}
    jobs = {ident(d): (d, run[d["art"]][FACE[d["oct"]]]) for d in rows}
    with ProcessPoolExecutor(4) as pool:
        return dict(zip(jobs, pool.map(helmet, jobs.values(), chunksize=16)))


def pressed(d: dict, y: float) -> float:
    return y * d["press"] if y >= d["neck"] else y + d["neck"] * (d["press"] - 1)


CELLS = {}


def crown_of(which: tuple, art: str) -> int:
    if which not in CELLS:
        CELLS[which] = band.helmet(cell(BY[which]), art)[2]
    return CELLS[which]


def tall(d: dict, art: str) -> float:
    BY[ident(d)] = d
    crown = crown_of(ident(d), art)
    return -pressed(d, crown + d["offset"][1]) * d["scale"][1]


def picture(d: dict) -> Image.Image:
    out, a = Image.new("RGBA", CELL), Image.fromarray(cell(d))
    foot, k = CELL[1] - 22, (ZOOM * d["scale"][0], ZOOM * d["scale"][1])
    top, line = d["offset"][1], d["neck"] if d["press"] < 1 else d["offset"][1]
    for lo, hi in ((top, line), (line, top + a.height)):
        if hi - lo < 1:
            continue
        y0, y1 = (foot + pressed(d, y) * k[1] for y in (lo, hi - 1e-6))
        part = a.crop((0, round(lo - top), a.width, round(hi - top)))
        part = part.resize((max(1, round(a.width * k[0])), max(1, round(y1) - round(y0))), Image.LANCZOS)
        out.alpha_composite(paste(part, round(CELL[0] / 2 + d["offset"][0] * k[0]), round(y0)))
    return out


def paste(part: Image.Image, x: int, y: int) -> Image.Image:
    full = Image.new("RGBA", CELL)
    full.paste(part, (x, y))
    return full


def draw(rows: list, art: str, to: Path) -> None:
    faces = (0, 4)
    im = Image.new("RGB", (90 + CELL[0] * 8, CELL[1] * 10), (122, 116, 112))
    pen = ImageDraw.Draw(im)
    for r, (gun, arm) in enumerate((g, a) for g in FIVE for a in ("off", "on")):
        pen.rectangle((0, r * CELL[1], im.width, (r + 1) * CELL[1]), fill=(122, 116, 112) if r % 4 < 2 else (108, 103, 100))
        pen.text((4, r * CELL[1] + 8), f"{gun}\n{'before' if arm == 'off' else 'after'}", fill=(255, 255, 255))
        for c, (o, act) in enumerate((o, act) for o in faces for act in ACTS):
            d = next(x for x in rows if (x["art"], x["arm"], x["gun"], x["act"], x["oct"]) == (art, arm, gun, act, o))
            p = picture(d)
            im.paste(p, (90 + c * CELL[0], r * CELL[1]), p)
            if r == 0:
                pen.text((94 + c * CELL[0], 2), act, fill=(255, 255, 0))
        y = (r + 1) * CELL[1] - 22 - round(BARE[art] * ZOOM)
        pen.line((90, y, im.width, y), fill=(0, 220, 220))
    im.save(to / f"sheet_{art}.png")


BARE, BY = {}, {}


def main() -> None:
    rows, to = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8")), Path(sys.argv[2])
    lines, seen_in = [], measured(rows)
    for art in ("p70", "p55"):
        run = hips.run_girths(art)
        ref = {o: next(d for d in rows if (d["art"], d["arm"], d["gun"], d["act"], d["oct"]) == (art, "off", "bare", "run", o)) for o in range(8)}
        unit = {o: ref[o]["scale"][0] * 1.5 * run[FACE[o]] for o in range(8)}
        walk = {}
        for o in range(8):
            d = next(d for d in rows if (d["art"], d["arm"], d["gun"], d["act"], d["oct"]) == (art, "off", "bare", "walk", o))
            walk[o] = np.mean([tall(d | {"frame": FACE[o] * 8 + c}, art) for c in range(8)])
        BARE[art] = float(np.mean([walk[0], walk[4]]))
        lines.append(f"\n{art}: helmet width / height, median of eight facings (narrowest-widest helmet)")
        for gun in dict.fromkeys(d["gun"] for d in rows):
            for arm in ("off", "on"):
                text = []
                for act in ACTS:
                    got = [d for d in rows if (d["art"], d["arm"], d["gun"], d["act"]) == (art, arm, gun, act)]
                    w = np.array([seen_in[ident(d)] * d["scale"][0] / unit[d["oct"]] for d in got])
                    h = [tall(d, art) / walk[d["oct"]] for d in got]
                    seen = w[~np.isnan(w)]
                    size = f"{np.median(seen):.2f}/{np.median(h):.2f} ({seen.min():.2f}-{seen.max():.2f})" if len(seen) else "?"
                    text.append(f"{act} {size:24}")
                lines.append(f"{gun:16}{arm:4}" + " ".join(text))
        draw(rows, art, to)
    (to / "sizes.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
