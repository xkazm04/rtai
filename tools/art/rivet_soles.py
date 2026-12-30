"""n43 halves: where each boot stands in Rivet's armed running and walking grids (data/tables/rivet_soles.json).

usage: python tools/art/rivet_soles.py

RivetPlant holds a supporting boot still on the ground for the bare grids from its own measured
rows. The armed runs carry nearly the same legs a few texels off: this measures them the same way
(tools/film/foot_slide.py sole_x on alpha >= 64, texels from the cell's centre toward the facing,
the trailing boot on the third cell, 0 for the flight cell). Deterministic.

n45 gun-steps: the four-drawing walks of the three guns Rivet holds longest (contact and passing
for each boot), both as shipped and as redrawn under stand/, and the one redrawn run whose legs
differ from its strip's (the machine pistol at the street pitch).
"""

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/film"))
from foot_slide import sole_x  # noqa: E402

ART = ROOT / "project/features/characters/art/view"
TABLE = ROOT / "project/data/tables/rivet_soles.json"
ROWS = (1, 2, 5, 6)  # the facings that stride across the picture (RivetPlant.PAIR_FROM)
COLS = 8
WALK_COLS = 4
WALKERS = ("pistol", "gloria", "machine_pistol")
REDRAWN_RUNS = {"p70": ("machine_pistol",)}
DOC = (
    "The supporting sole in Rivet's armed grids (tools/art/rivet_soles.py): per view art "
    "and grid, eight rows (facing rows 1, 2, 5, 6, the first and the second half of the stride) "
    "of four cells, texels from the cell's centre toward the facing; 0 in a run's flight cell and "
    "in the two cells a walk's half stride does not have."
)


def soles(path: Path, cols: int = COLS) -> list:
    ink = np.asarray(Image.open(path).convert("RGBA"))[..., 3] >= 64
    h, w = ink.shape[0] // 8, ink.shape[1] // cols
    run = cols == COLS
    out = []
    for r in ROWS:
        for half in (0, cols // 2):
            row = []
            for c in range(3 if run else cols // 2):
                m = ink[r * h : (r + 1) * h, (half + c) * w : (half + c + 1) * w]
                m = m[:, ::-1] if r > 4 else m
                x = float(sole_x(m, c == 2)) - w / 2
                row.append(int(x) if x == int(x) else x)
            out.append(row + [0] * (4 - len(row)))  # a walk has two drawings a half stride
    return out


def grids_of(art: str) -> dict:
    out = {p.stem: soles(p) for p in sorted((ART / art).glob("rivet_run8_eq_*.png"))}
    for gun in REDRAWN_RUNS.get(art, ()):
        name = f"stand/rivet_run8_eq_{gun}_body"
        out[name] = soles(ART / art / f"{name}.png")
    for gun in WALKERS:
        for name in (f"rivet_walk_eq_{gun}", f"stand/rivet_walk_eq_{gun}_body"):
            path = ART / art / f"{name}.png"
            if path.exists():
                out[name] = soles(path, WALK_COLS)
    return out


def main() -> None:
    grids = {art: grids_of(art) for art in ("p55", "p70")}
    out = {"doc": DOC, "grids": grids, "schema": "gtai.rivet-soles/1"}
    TABLE.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
