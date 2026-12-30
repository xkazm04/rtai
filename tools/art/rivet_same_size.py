"""n45 same-size: one size for Rivet on every sheet (project/data/tables/rivet_same_size.json).

usage: python -W ignore tools/art/rivet_same_size.py [--art=p70|p55] [--report]

size: how much wider than the bare run's a sheet draws his helmet, both in 110-space px (one number a
sheet: the median of the circles rivet_hips.girth finds round the crowns; rivet_same_size.json or
rivet_hips.json where a blade or a pack hides it). RivetFit draws the sheet that much smaller.
press, neck: his standing drawings have longer legs than his walk. A cell whose figure, at the same helmet, stands
more than LOW over the mean height of the walk in its facing is pressed below the neck (`neck`, texels from the
cell's top) by `press` until it stands REACH over it; the helmet stays round. 1 = as painted (a crouch, a lunge).
own: some cells of a sheet are painted smaller or larger than the rest (a gun's fire cells); each has its own factor
on top of `size`.
A walk or run within NEAR of his size is left as it is. Those further off have a small helmet on a body
of full height: `by` brings the helmet to NEAR of his and the height to MOVING over the walk (factors x, y). --art writes that pitch's rows and keeps the other's.
"""

import json
import re
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np

import rivet_hips as hips
import rivet_paint_band as band
import rivet_paint_old as old

TABLE = hips.ROOT / "project/data/tables/rivet_same_size.json"
TOLD = json.loads((hips.ROOT / "tools/art/rivet_same_size.json").read_text(encoding="utf-8"))["sizes"]
OWN = json.loads((hips.ROOT / "tools/art/rivet_same_size.json").read_text(encoding="utf-8")).get("own", {})
SPEC = json.loads(hips.SPEC.read_text(encoding="utf-8"))["sheets"]
GUNS = (
    "gloria", "pistol", "machine_pistol", "assault_rifle", "hand_cannon", "plasma_rifle", "gatling", "flamethrower",
    "rocket_launcher", "electro_baton", "plasma_sword", "katana", "chainsaw",
)  # what a fight hands out
ENDS = ("", "_left", "_diag", "_left_fire", "_windup", "_left_windup", "_left_strike", "_thrust", "_thrust_recover")
OPEN = (0.78, 1.2)  # a circle further off is an arm's or a pack's
NEAR, LOW, REACH, WILD, LEAST, MOVING = 0.04, 1.03, 1.02, 1.25, 0.7, 1.05
CROUCH = ("windup", "strike", "thrust")  # their height is the pose
DOC = " ".join(__doc__.split("\n\n")[2].split())


def names(art: str) -> list:
    out = ["stand/rivet_frames", "rivet_cut_katana"]
    for gun in GUNS:
        stems = [f"rivet_eq_{gun}{end}" for end in ENDS] + [f"rivet_reload_{gun}", f"rivet_reload_{gun}_left"]
        for stem in stems + [f"rivet_walk_eq_{gun}", f"rivet_run8_eq_{gun}"]:
            body = f"stand/{stem}_body"
            out.append(body if (hips.ART / art / f"{body}.png").exists() else stem)
    return [n for n in out if (hips.ART / art / f"{n}.png").exists()]


def layout(name: str) -> tuple:
    if name.endswith("rivet_frames"):
        return 14, 1, list(range(8))
    if name == "rivet_cut_katana":
        return 6, 5, [f for f in range(5) for _ in range(6)]
    return old.layout(name.removeprefix("stand/").removesuffix("_body"))


def size_of(key: str, cells: list, faces: list, res: float, run: list) -> float:
    told = TOLD.get(key, SPEC.get(key, {}).get("size"))
    if isinstance(told, (int, float)):
        return float(told)
    every = 1 if len(cells) < 15 else len(cells) // 16  # a grid: two cells a facing
    seen = [(a, f) for a, f in zip(cells[::every], faces[::every])]
    wide = [hips.girth(a, 0.7 * run[f] * res, 1.5 * run[f] * res) for a, f in (seen if every > 1 else seen[:5])]
    wide = [w / (run[f] * res) for (w, on), (_, f) in zip(wide, seen) if on > hips.SURE]
    wide = [w for w in wide if OPEN[0] < w < OPEN[1]]
    if len(wide) < 2:
        sys.exit(f"{key}: no helmet to be read, tell its size")
    return round(float(np.median(wide)), 3)


def owned(key: str, faces: list) -> list:
    """How much wider than the sheet's helmet each cell's is (told, see rivet_same_size.json `own`)."""
    return [OWN.get(f"{key}:{i}", 1) for i in range(len(faces))]


def pads() -> dict:
    """The boot lines the game keeps by hand: "<pitch>/<strip>[:cell]", in 110-space px but for a cell's own."""
    out = {}
    for file in ("rivet_strips", "rivet_cell_feet", "rivet_gun_diag"):
        text = (hips.ROOT / f"project/features/characters/{file}.gd").read_text(encoding="utf-8")
        for key, pad in re.findall(r'"(p\d\d/[\w.:]+)": ([-\d.]+),', text):
            out.setdefault(key if ".png" in key else f"{key}_diag", float(pad))
    return out


def ground(key: str, cell: int, rows_: int, res: float) -> float:
    """The row of a cell his boots stand on: a flash or a hanging blade may be drawn lower."""
    name = key.replace("stand/", "").replace("_body", "")
    known, diag = pads(), name.endswith("_diag")
    if f"{name}.png:{cell}" in known:
        return rows_ - known[f"{name}.png:{cell}"]
    if diag:
        gun = name.replace("rivet_eq_", "")
        return rows_ - known.get(gun, {"p70": 35.0, "p55": 15.0}[name[:3]])
    return rows_ - known.get(f"{name}.png", 77.0 / res if name == "p70/rivet_eq_assault_rifle" else 2.0) * res


def height(a: np.ndarray, art: str, crown) -> tuple:
    """Crown and boots, texels from the cell's top."""
    foot = int(np.nonzero((a[..., 3] > 110).sum(axis=1) > 2)[0].max()) + 1
    return band.helmet(a, art, crown or None)[2], foot


def pressed(key: str, art: str, cells: list, faces: list, res: float, sizes: list, tall: list, run: list) -> tuple:
    press, neck, by_face = [], [], {}
    for i, (a, f, size) in enumerate(zip(cells, faces, sizes)):
        top, foot = height(a, art, band.SPEC["crowns"].get(f"{key}:{i}"))[0], ground(key, i, len(a), res)
        over = (foot - top) / (res * size * tall[f])
        if over > WILD and f in by_face:  # something held over his head
            over, top = by_face[f][0], foot - by_face[f][1]
        by_face.setdefault(f, (over, foot - top))
        line = min(top + run[f] * res * size, foot - 1)
        low = (foot - line) / (res * size * tall[f])
        k = 1.0 if over <= LOW else max(LEAST, 1 - (over - REACH) / low)
        press.append(round(k, 3))
        neck.append(round(line))
    return press, neck


def row_of(job: tuple) -> tuple:
    art, name, run, tall = job
    cols, lines, faces = layout(name)
    cells = [a for row in hips.cells(hips.ART / art / f"{name}.png", cols, lines) for a in row]
    key = f"{art}/{name}"
    res = 1.5 if lines > 1 else hips.density(key.replace("stand/", "").replace("_body", ""), 1)
    size = size_of(key, cells, faces, res, run)
    if lines == 8 and abs(size - 1) <= NEAR:
        return key, None
    row = {"size": size}
    if lines == 8:
        by = (1 - NEAR if size < 1 else 1 + NEAR) / size
        high = [np.subtract(*height(a, art, None)[::-1]) / (1.5 * tall[f]) for a, f in zip(cells, faces)]
        row["by"] = [round(by, 3), round(min(by, MOVING / float(np.median(high))), 3)]
    own = owned(key, faces) if lines == 1 else []
    if any(k != 1 for k in own):
        row["own"] = own
    if lines == 1 and not any(word in name for word in CROUCH):
        press, neck = pressed(key, art, cells[: len(faces)], faces, res, [size * k for k in own], tall, run)
        if min(press) < 1:
            row |= {"neck": neck, "press": press}
    return key, row


def rows(art: str) -> dict:
    run = hips.run_girths(art)
    walk = hips.cells(hips.ART / art / "rivet_walk8.png", 8, 8)
    tall = [float(np.mean([np.subtract(*height(a, art, None)[::-1]) for a in row])) / 1.5 for row in walk]
    with ProcessPoolExecutor(4) as pool:
        found = dict(pool.map(row_of, [(art, name, run, tall) for name in names(art)]))
    for key, row in found.items():
        print(f"{key:46} {row['size']:.3f} {row.get('press', row.get('by', ''))} {row.get('own', '')}" if row else f"{key:46} as it is")
    return {key: row for key, row in found.items() if row}


def main() -> None:
    arts = [a.split("=")[1] for a in sys.argv if a.startswith("--art=")] or ["p55", "p70"]
    sheets = json.loads(TABLE.read_text(encoding="utf-8"))["sheets"] if TABLE.exists() else {}
    for art in arts:
        sheets = {k: v for k, v in sheets.items() if not k.startswith(art)} | rows(art)
    if "--report" not in sys.argv:
        out = {"doc": DOC, "schema": "gtai.rivet-same-size/1", "sheets": sheets}
        TABLE.write_text(json.dumps(hips.canonical(plain(out)), indent=2) + "\n", encoding="utf-8", newline="\n")


def plain(v):
    """1 and not 1.0 (canonical JSON)."""
    if isinstance(v, dict):
        return {k: plain(x) for k, x in v.items()}
    if isinstance(v, list):
        return [plain(x) for x in v]
    return int(v) if isinstance(v, float) and v == int(v) else v


if __name__ == "__main__":
    main()
