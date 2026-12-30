"""n45 collar-rest: the steel collar of rivet_plate.py on Rivet's other bare sheets.

usage: python tools/art/rivet_plate_rest.py sheets <dir>          the pictures to have painted, into <dir>/refs
       python tools/art/rivet_plate_rest.py pack <dir> [names]    from <dir>/out/<the same names>.png

Guard and beat, the roll, the hold and the knock-down, both pitches, as close-ups of his neck. He stands,
lies and tumbles there, so a cell's collar is found by its stripes, whichever way it is turned
(rivet_plate_claw.py). `slams`: the slam cells of the heavy blows once more, lower down, laid over the twin
that sheet already has. The rest is rivet_plate.py's.
"""

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_hips as hips  # noqa: E402
import rivet_plate as plate  # noqa: E402
import rivet_plate_claw as claw  # noqa: E402
import rivet_stand as stand  # noqa: E402

GRIDS = {"rivet_guard": (5, 4), "rivet_beat": (5, 4), "rivet_roll": (8, 8), "rivet_grab": (5, 4), "rivet_knock": (5, 4)}
GRIDS["stand/rivet_blows_plate"] = claw.GRIDS["rivet_blows"]
# picture: columns, a close-up in texels, and the sheets in it with the rows taken (None: all)
PICTURES = {
    "guards": (10, (106, 74), [(a, n, None) for a in ("p70", "p55") for n in ("rivet_guard", "rivet_beat")]),
    "roll_70": (8, (106, 74), [("p70", "rivet_roll", None)]),
    "roll_55": (8, (106, 74), [("p55", "rivet_roll", None)]),
    "holds": (10, (106, 86), [("p70", "rivet_grab", None), ("p70", "rivet_knock", None), ("p55", "rivet_knock", None)]
              + [(a, "stand/rivet_blows_plate", (3,)) for a in ("p70", "p55")]),
}


ZOOM = {("p55", "rivet_guard"): 1.4, ("p55", "rivet_beat"): 1.4}  # these are drawn small in their sheets

GRADE = {("p55", "rivet_knock"): (0.78, 0.82, 0.73)}  # RivetBeatsDraw.GRADE, for a sheet the level table lacks


def centre(a: np.ndarray, crop: tuple) -> tuple:
    """Where a close-up of the size `crop` shows most of the collar's stripes, None for a cell without."""
    paint = plate.orange(a) & ~plate.eyes(a)
    for n in (4, 3):
        core = plate.ndimage.binary_opening(paint, np.ones((n, n))).astype(np.float32)
        if core.any():
            seen = plate.cv2.blur(core, (crop[0] - 14, crop[1] - 14), borderType=plate.cv2.BORDER_CONSTANT)
            y, x = np.nonzero(seen > seen.max() * 0.985)
            return round(float(x.mean())), round(float(y.mean()))
    return None


def cells(art: str, name: str) -> list:
    cols, rows = GRIDS[name]
    return [c for row in hips.cells(hips.ART / art / f"{name}.png", cols, rows) for c in row]


def sheets(folder: Path) -> None:
    (folder / "refs").mkdir(parents=True, exist_ok=True)
    for name, (cols, crop, parts) in PICTURES.items():
        picture, places = Image.new("RGBA", plate.SIZE, plate.GREEN), []
        big = (round(crop[0] * plate.UP), round(crop[1] * plate.UP))
        count = sum(len(rows or range(GRIDS[n][1])) * GRIDS[n][0] for _, n, rows in parts)
        wide, high = plate.SIZE[0] // cols, plate.SIZE[1] // -(-count // cols)
        for art, sheet, rows in parts:
            for i, a in enumerate(cells(art, sheet)):
                if rows and i // GRIDS[sheet][0] not in rows:
                    continue
                k = ZOOM.get((art, sheet), 1.0)
                a = stand.scaled(Image.fromarray(a), k) if k != 1.0 else a
                a = np.asarray(a)
                at, n = centre(a, crop), len(places)
                if at is None:
                    print(f"{art} {sheet} {i}: no collar to be seen")
                    continue
                x, y = at[0] - crop[0] // 2, at[1] - crop[1] // 2
                box = [(wide - big[0]) // 2 + n % cols * wide, (high - big[1]) // 2 + n // cols * high]
                part = Image.fromarray(a).crop((x, y, x + crop[0], y + crop[1])).convert("RGBa")
                picture.alpha_composite(part.resize(big, Image.LANCZOS).convert("RGBA"), tuple(box))
                places.append({"art": art, "sheet": sheet, "cell": i, "at": [x, y], "k": k, "slot": box + list(big), "mid": at})
        picture.convert("RGB").save(folder / "refs" / f"{name}.png")
        (folder / "refs" / f"{name}.json").write_text(json.dumps(places), encoding="utf-8")


def tone(art: str, name: str, cell: int) -> np.ndarray:
    """What the hoop is multiplied by so that the game shows the walk's orange here too."""
    table = json.loads(plate.LEVEL.read_text(encoding="utf-8"))["sheets"]
    own = name.replace("stand/", "").replace("_plate", "")
    if f"{art}/{own}" in table:
        return claw.tone(art, own, cell)
    want = plate.tones(art)["walk", 0] * np.array(table[f"{art}/rivet_walk8"]["gain"][0])
    return want / np.array(GRADE.get((art, own), (1.0, 1.0, 1.0)))


def pack(folder: Path, names: list) -> None:
    done = {}
    for name in names:
        crop = PICTURES[name][1]
        old, new = [stand.keyed(folder / d / f"{name}.png") for d in ("refs", "out")]
        new = np.asarray(Image.fromarray(new).resize(old.shape[1::-1], Image.LANCZOS))
        dye = np.append(plate.ORANGE[:2] / plate.dyed(old, new)[:2], 1.0)
        print(f"{name}: red and green times {np.round(dye[:2], 2)}")
        for p in json.loads((folder / "refs" / f"{name}.json").read_text(encoding="utf-8")):
            key = (p["art"], p["sheet"])
            if key not in done:
                path = hips.ART / p["art"] / f"{p['sheet']}.png"
                done[key] = np.asarray(Image.open(path).convert("RGBA")).copy(), cells(*key)
            out, had = done[key]
            (x, y, w, h), cell, k = p["slot"], had[p["cell"]], p["k"]
            box = (slice(y, y + h), slice(x, x + w))
            try:
                m = plate.laid(new[box], old[box], plate.orange(old[box]) | plate.orange(new[box]))
            except plate.cv2.error:
                print(f"{key} {p['cell']}: not in register, left as it was")
                continue
            row, col = np.indices(cell.shape[:2])
            (u, v), mid = p["at"], [round(c / k) for c in p["mid"]]
            inside = (col * k > u + 2) & (col * k < u + crop[0] - 3) & (row * k > v + 2) & (row * k < v + crop[1] - 3)
            put = plate.onto(new[box], m, p, cell.shape)
            worn = plate.worn(cell, put, inside, p["art"], tone(*key, p["cell"]), dye, (*mid, 56, 46))
            h, w = cell.shape[:2]
            y, x = p["cell"] // GRIDS[p["sheet"]][0] * h, p["cell"] % GRIDS[p["sheet"]][0] * w
            out[y : y + h, x : x + w] = np.where(inside[..., None], worn, cell)
    for (art, sheet), (out, _) in done.items():
        to = hips.ART / art / (f"{sheet}.png" if sheet.startswith("stand/") else f"stand/{sheet}_plate.png")
        Image.fromarray(out).save(to, optimize=True)
        print(to.relative_to(hips.ROOT).as_posix(), out.shape[1::-1])


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("sheets", "pack"))
    ap.add_argument("dir", type=Path)
    ap.add_argument("names", nargs="*", default=list(PICTURES))
    args = ap.parse_args()
    if args.act == "sheets":
        sheets(args.dir)
    else:
        pack(args.dir, args.names)


if __name__ == "__main__":
    main()
