"""n43 halves: where each boot stands in Rivet's armed running grids (data/tables/rivet_soles.json).

usage: python tools/art/rivet_soles.py

RivetPlant holds a supporting boot still on the ground for the bare grids from its own measured
rows. The armed runs carry nearly the same legs a few texels off: this measures them the same way
(tools/film/foot_slide.py sole_x on alpha >= 64, texels from the cell's centre toward the facing,
the trailing boot on the third cell, 0 for the flight cell). Deterministic.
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
DOC = (
    "The supporting sole in Rivet's armed running grids (tools/art/rivet_soles.py): per view art "
    "and grid, eight rows (facing rows 1, 2, 5, 6, the first and the second half of the stride) "
    "of four cells, texels from the cell's centre toward the facing; 0 in the flight cell."
)


def soles(path: Path) -> list:
    ink = np.asarray(Image.open(path).convert("RGBA"))[..., 3] >= 64
    h, w = ink.shape[0] // 8, ink.shape[1] // COLS
    out = []
    for r in ROWS:
        for half in (0, 4):
            row = []
            for c in range(3):
                m = ink[r * h : (r + 1) * h, (half + c) * w : (half + c + 1) * w]
                m = m[:, ::-1] if r > 4 else m
                x = float(sole_x(m, c == 2)) - w / 2
                row.append(int(x) if x == int(x) else x)
            out.append(row + [0])
    return out


def main() -> None:
    grids = {
        art: {p.stem: soles(p) for p in sorted((ART / art).glob("rivet_run8_eq_*.png"))}
        for art in ("p55", "p70")
    }
    out = {"doc": DOC, "grids": grids, "schema": "gtai.rivet-soles/1"}
    TABLE.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
