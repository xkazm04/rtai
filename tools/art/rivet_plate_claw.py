"""n45 walk-collar: the steel collar of rivet_plate.py on Rivet's claw strikes and heavy blows.

usage: python tools/art/rivet_plate_claw.py sheet <dir>    every claw cell of both pitches, <dir>/refs/claws.png
       python tools/art/rivet_plate_claw.py pack <dir>     from <dir>/out/claws.png

One picture of 98 close-ups of his neck. A raised claw is his highest texel in many of them, so a cell's
collar is found by its own stripes and not from his crown. The rest is rivet_plate.py's.
"""

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_hips as hips  # noqa: E402
import rivet_plate as plate  # noqa: E402
import rivet_stand as stand  # noqa: E402

GRIDS = {"rivet_strike": (3, 8), "rivet_blows": (5, 5)}  # columns, rows
CROP, SLOT, COLS = (106, 54), (165, 86), 10


def cells(art: str, name: str) -> list:
    cols, rows = GRIDS[name]
    return [c for row in hips.cells(hips.ART / art / f"{name}.png", cols, rows) for c in row]


def centre(a: np.ndarray) -> tuple:
    """The middle of the collar's box: the thick orange patches that lie together, his visor left out."""
    paint = plate.orange(a) & ~plate.eyes(a)
    core = ndimage.binary_opening(paint, np.ones((4, 4)))
    lab, n = ndimage.label(ndimage.binary_dilation(core, iterations=9))
    size = ndimage.sum(core, lab, range(1, n + 1))
    y, x = np.nonzero(core & (lab == 1 + int(np.argmax(size))))
    return round((int(x.min()) + int(x.max())) / 2), round((int(y.min()) + int(y.max())) / 2)


def sheet(folder: Path) -> None:
    picture, places = Image.new("RGBA", plate.SIZE, plate.GREEN), []
    big = (round(CROP[0] * plate.UP), round(CROP[1] * plate.UP))
    for art in ("p70", "p55"):
        for name in GRIDS:
            for i, a in enumerate(cells(art, name)):
                at, n = centre(a), len(places)
                x, y = at[0] - CROP[0] // 2, at[1] - CROP[1] // 2
                box = [4 + n % COLS * SLOT[0], 2 + n // COLS * SLOT[1]]
                part = Image.fromarray(a).crop((x, y, x + CROP[0], y + CROP[1])).convert("RGBa")
                picture.alpha_composite(part.resize(big, Image.LANCZOS).convert("RGBA"), tuple(box))
                places.append({"art": art, "sheet": name, "cell": i, "at": [x, y], "k": 1.0, "slot": box + list(big), "mid": at})
    picture.convert("RGB").save(folder / "refs/claws.png")
    (folder / "refs/claws.json").write_text(json.dumps(places), encoding="utf-8")


def tone(art: str, name: str, cell: int) -> np.ndarray:
    """What the hoop is multiplied by so that the game shows the walk's orange here too."""
    walk = plate.tones(art)["walk", 0]
    table = json.loads(plate.LEVEL.read_text(encoding="utf-8"))["sheets"]
    mean = walk * np.array(table[f"{art}/rivet_walk8"]["gain"][0])
    row = table[f"{art}/{name}"]
    return mean / np.array(row["gain"][min(cell // row["by"], len(row["gain"]) - 1)])


def pack(folder: Path) -> None:
    old, new = [stand.keyed(folder / d / "claws.png") for d in ("refs", "out")]
    new = np.asarray(Image.fromarray(new).resize(old.shape[1::-1], Image.LANCZOS))
    dye = np.append(plate.ORANGE[:2] / plate.dyed(old, new)[:2], 1.0)
    print("red and green times", np.round(dye[:2], 2))
    places = json.loads((folder / "refs/claws.json").read_text(encoding="utf-8"))
    for art in ("p70", "p55"):
        for name, (cols, _) in GRIDS.items():
            path = hips.ART / art / f"{name}.png"
            out, had = np.asarray(Image.open(path).convert("RGBA")).copy(), cells(art, name)
            for p in [q for q in places if (q["art"], q["sheet"]) == (art, name)]:
                x, y, w, h = p["slot"]
                box, cell = (slice(y, y + h), slice(x, x + w)), had[p["cell"]]
                m = plate.laid(new[box], old[box], plate.orange(old[box]) | plate.orange(new[box]))
                row, col = np.indices(cell.shape[:2])
                (u, v) = p["at"]
                inside = (col > u + 2) & (col < u + CROP[0] - 3) & (row > v + 2) & (row < v + CROP[1] - 3)
                put = plate.onto(new[box], m, p, cell.shape)
                done = plate.worn(cell, put, inside, art, tone(art, name, p["cell"]), dye, tuple(p["mid"]))
                h, w = cell.shape[:2]
                y, x = p["cell"] // cols * h, p["cell"] % cols * w
                out[y : y + h, x : x + w] = np.where(inside[..., None], done, cell)
            to = hips.ART / art / "stand" / f"{name}_plate.png"
            Image.fromarray(out).save(to, optimize=True)
            print(to.relative_to(hips.ROOT).as_posix(), out.shape[1::-1])


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("sheet", "pack"))
    ap.add_argument("dir", type=Path)
    args = ap.parse_args()
    (sheet if args.act == "sheet" else pack)(args.dir)


if __name__ == "__main__":
    main()
