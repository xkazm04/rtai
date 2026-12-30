"""n45 neck-stand: the painted neck of rivet_paint.py on every other bare sheet of Rivet's.

usage: python -W ignore tools/art/rivet_paint_poses.py sheets <dir> [--longer] [--stand <dir>]
       python -W ignore tools/art/rivet_paint_poses.py pack <dir> <name>... [--to <dir>]

sheets: for each image of PICTURES the picture to have painted, <dir>/refs/<name>.png: the cells with the
old band cut out, each row of them behind his finished stand of the same facing; <name>.json says what lies
where, <dir>/masks/<name>.png shows in blue what `pack` takes, and <dir>/jobs.json has the prompts.
--longer: the prompts of the longer paint. --stand: a folder with that paint's p70.png and p55.png.
pack: lays <dir>/out/<name>.png over the cells and takes neck, slope of the shoulders and top of the chest,
nothing else. Writes stand/<sheet>_paint.png, or into --to for a trial. A sheet of two images (run, walk)
needs both. RivetPaint draws every sheet that has such a file.
"""

import argparse
import json
import sys
from functools import cache
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_hips as hips  # noqa: E402
import rivet_paint as paint  # noqa: E402
import rivet_paint_neck as neck  # noqa: E402
import rivet_paint_words as words  # noqa: E402
import rivet_stand as stand  # noqa: E402

SIZE, RIM = (1536, 1024), 3  # a picture, and the green between two slots, pixels
GRIDS = {"rivet_run8": (8, 8), "rivet_walk8": (8, 8), "rivet_strike": (3, 8), "rivet_blows": (5, 5), "rivet_guard": (5, 4),
         "rivet_beat": (5, 4), "rivet_roll": (8, 8), "rivet_knock": (5, 4), "rivet_grab": (5, 4), "rivet_cut_katana": (6, 5)}
ACROSS = ("rivet_blows", "rivet_guard", "rivet_beat", "rivet_grab")  # a column a facing; the rest a row
FACES = {"rivet_knock": (0, 4, 2, 1)}  # the stand's cell a row is nearest to; else the row's own number
GRADE = {("p55", "rivet_knock"): (0.78, 0.82, 0.73)}  # RivetBeatsDraw.GRADE: the level table has no row


def rows(art: str, faces: tuple, *names: str) -> list:
    return [(art, f, names) for f in faces]


# most seen first: columns, and per row of the picture the camera, the facing and the sheets it is taken from
PICTURES = {}
for _n in ("run", "walk"):
    for _a in ("p70", "p55"):
        for _h, _f in (("a", (0, 1, 2, 5)), ("b", (3, 4, 6, 7))):
            PICTURES[f"{_n}_{_a[1:]}{_h}"] = (9, rows(_a, _f, f"rivet_{_n}8"))
for _a in ("p70", "p55"):
    PICTURES[f"strikes_{_a[1:]}"] = (9, rows(_a, range(5), "rivet_strike", "rivet_blows") + rows(_a, (5, 6, 7), "rivet_strike"))
for _a in ("p70", "p55"):
    PICTURES[f"guards_{_a[1:]}"] = (9, rows(_a, range(5), "rivet_guard", "rivet_beat"))
for _a in ("p70", "p55"):
    PICTURES[f"katana_{_a[1:]}"] = (7, rows(_a, range(5), "rivet_cut_katana"))
for _a in ("p70", "p55"):
    PICTURES[f"roll_{_a[1:]}"] = (9, rows(_a, range(8), "rivet_roll"))
PICTURES["falls"] = (11, [r for f in range(4) for r in (*rows("p70", (f,), "rivet_knock"), *rows("p70", (f,), "rivet_grab"))]
                     + rows("p70", (4,), "rivet_grab") + rows("p55", range(4), "rivet_knock"))


def source(art: str, name: str) -> Path:
    own = hips.ART / art / "stand" / f"{name}.png"
    return own if own.exists() else hips.ART / art / f"{name}.png"


@cache
def cells(art: str, name: str) -> list:
    return [c for row in hips.cells(source(art, name), *GRIDS[name]) for c in row]


@cache
def upright(art: str) -> list:
    return paint.cells(art)


@cache
def finished(folder: Path, art: str) -> list:
    path = folder / f"{art}.png" if folder else hips.ART / art / "stand/rivet_frames_paint.png"
    return hips.cells(path, stand.CELLS, 1)[0][:8]


def numbers(name: str, row: int) -> list:
    """The cells of `name` that belong to a picture's row."""
    cols, high = GRIDS[name]
    return [k * cols + row for k in range(high)] if name in ACROSS else [row * cols + k for k in range(cols)]


def places(name: str) -> list:
    """What lies where in a picture: `cell` of `sheet`, or of the finished stand (`sheet` empty)."""
    cols, lines = PICTURES[name]
    flat, n = [], 0
    for art, row, names in lines:
        found = [(s, i, neck.centre(cells(art, s)[i], art, s)) for s in names for i in numbers(s, row)]
        found = [f for f in found if f[2]]
        n = n if n % cols + 1 + len(found) <= cols else n + cols - n % cols
        face = FACES.get(names[0], range(8))[row]
        for s, i, mid in [("", face, None)] + found:
            flat.append({"art": art, "sheet": s, "cell": i, "mid": mid, "row": row, "n": n})
            n += 1
    size = (SIZE[0] // cols, min(SIZE[1] // -(-n // cols), 256))
    for p in flat:
        k = min(size[k] / neck.WIDE[p["art"]][k] for k in (0, 1))
        if not p["sheet"]:
            a = upright(p["art"])[p["cell"]]
            p["mid"] = [int(v.mean()) for v in np.nonzero(paint.band(a))][::-1]
            k *= hips.STAND_FIT[p["art"]]
        p |= {"k": k, "rows": 999, "size": size, "slot": [p["n"] % cols * size[0], p["n"] // cols * size[1]]}
        p["at"] = [round(p["mid"][j] - size[j] / k / 2) for j in (0, 1)]
    return flat


def boxed(p: dict) -> tuple:
    (x, y), (w, h) = p["slot"], p["size"]
    return slice(y, y + h), slice(x, x + w)


def framed(a: np.ndarray) -> np.ndarray:
    a[:RIM] = a[-RIM:] = a[:, :RIM] = a[:, -RIM:] = 0
    return a


def picture(spots: list, folder: Path) -> tuple:
    """The picture to have painted, and the cells as they are with what is taken in blue."""
    out, mask = [np.full((SIZE[1], SIZE[0], 3), paint.GREEN, np.float32) for _ in range(2)]
    for p in spots:
        a = (cells(p["art"], p["sheet"]) if p["sheet"] else finished(folder, p["art"]))[p["cell"]].copy()
        blue = a.copy()
        if p["sheet"]:
            gone = neck.hole(a, p["art"], p["sheet"], p["mid"])[1]
            blue[gone] = blue[gone] // 2 + np.array((0, 40, 127, 127), np.uint8)
            a[gone] = 0
        for to, what in ((out, a), (mask, blue)):
            to[boxed(p)] = paint.onto(framed(paint.shown(what, p)), paint.GREEN)
    return [np.round(np.clip(v, 0, 255)).astype(np.uint8) for v in (out, mask)]


def sheets(folder: Path, names: list, longer: bool, done: Path) -> None:
    for sub in ("refs", "masks", "out"):
        (folder / sub).mkdir(parents=True, exist_ok=True)
    jobs = []
    for name in names or PICTURES:
        spots = places(name)
        out, mask = picture(spots, done)
        Image.fromarray(out).save(folder / "refs" / f"{name}.png")
        Image.fromarray(mask).save(folder / "masks" / f"{name}.png")
        (folder / "refs" / f"{name}.json").write_text(json.dumps(spots), encoding="utf-8")
        print(f"{name}: {sum(bool(p['sheet']) for p in spots)} cells, {spots[0]['k']:.2f} pixels a texel")
    for name in PICTURES:
        told = folder / "refs" / f"{name}.json"
        if told.exists():
            jobs.append(words.job(name, json.loads(told.read_text(encoding="utf-8")), PICTURES[name][0], longer))
    (folder / "jobs.json").write_text(json.dumps({"style": words.STYLE, "jobs": jobs}, indent=1), encoding="utf-8")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("sheets", "pack"))
    ap.add_argument("dir", type=Path)
    ap.add_argument("names", nargs="*", help=" ".join(PICTURES))
    ap.add_argument("--longer", action="store_true")
    ap.add_argument("--stand", type=Path)
    ap.add_argument("--to", type=Path)
    args = ap.parse_intermixed_args()
    if args.act == "sheets":
        sheets(args.dir, args.names, args.longer, args.stand)
    else:
        import rivet_paint_lay as lay

        lay.pack(args.dir, args.names, args.to, args.stand)


if __name__ == "__main__":
    main()
