"""n44 stand: one metal and one size for the bare Rivet (project/data/tables/rivet_level.json).

usage: python tools/art/rivet_level.py [--report]

Each of his sheets was painted in its own bronze, the walk and run grids even in one per facing. The
measure is the median colour of his helmet (`helmet`), the one part every cell shows whole.
`metal` is the pitch's mean over the facings of the bare walk and run, as the game shows them (the
boss pitch's two grids darkened by RivetBeatsDraw.GRADE); `gain` is the factor per channel that
brings a row of a sheet (`by` 1: a cell of the one-row stand strip) to it. RivetLevel draws them.
`size` (the guard and beat sheets, whose standing rows nothing else sizes, and the strike grids): how much larger than the
run a row is drawn, helmet against helmet; at the boss pitch with the strips' own factor in it.
--report prints helmet and lower body, as painted and as drawn, and writes nothing.
"""

import json
import sys

import numpy as np

import rivet_armed as armed
import rivet_grade as grade
import rivet_hips as hips

TABLE = hips.ROOT / "project/data/tables/rivet_level.json"
GRADE = {
    "p55/rivet_walk8": (0.79, 0.83, 0.75),
    "p55/rivet_run8": (0.78, 0.83, 0.75),
}
# Both sheets are painted at one size (heads matched row to row: within 3 % at the boss pitch), and only
# the open guard shows the whole helmet: crossed arms or a thrown-back head read up to 24 % too wide.
SIZED = ("rivet_guard", "rivet_beat")
# The strike grids' sizes are the spec's (rivet_hips.json) but for the facing away: there the ear
# discs had passed for the helmet. Read off a sheet of heads at 4x (row 4 = straight away).
AWAY = {"p55/rivet_strike": 1.02, "p70/rivet_strike": 1.1}
# Degrees (clockwise) a strike cell's upper body turns about the collar on running legs, so its hips
# come over the run's: up-left at the boss pitch it is painted bent far over. By eye, a cell a column.
TURN = {"p55/rivet_strike": {7: [10, 18, 18]}}
REACH = 0.3  # a gain further off 1 is a misread
SHEETS = {  # name: (columns, rows)
    "rivet_walk8": (8, 8),
    "rivet_run8": (8, 8),
    "stand/rivet_frames": (14, 1),
    "rivet_strike": (3, 8),
    "rivet_blows": (5, 5),
    "rivet_grab": (5, 4),
    "rivet_guard": (5, 4),
    "rivet_beat": (5, 4),
}
DOC = (
    "One metal and one size for the bare Rivet (tools/art/rivet_level.py): metal = his helmet's median colour "
    "per pitch, r g b 0-255; gain = the factor per channel that brings a sheet to it, one a row, "
    "or one a cell where `by` is 1 (else the columns of a row); size = how much larger than his run "
    "the row is drawn; turn = degrees a cell's upper body turns about the collar on running legs. The armed sheets come from tools/art/rivet_armed.py."
)


def lower(a: np.ndarray) -> np.ndarray:
    """The mean metal under his waist."""
    ys = np.nonzero((a[..., 3] > 100).any(axis=1))[0]
    m = np.zeros(a.shape[:2])
    m[int(ys.min() + 0.62 * (ys.max() - ys.min())) :] = 1
    total, n = hips.bronze(a, m)
    return total / max(n, 1)


def groups(name: str) -> list:
    """The sheet's cells that share a gain. The base strip: its eight stands one by one; the roll,
    the sprawl and the other old cells hide the helmet, so they share the old stands' reading."""
    cols, rows = SHEETS[name.split("/", 1)[1]]
    graded = hips.ART / name.replace("/", "/stand/")  # the row rivet_grade.py brings to his metal
    drawn = graded if rows > 1 and graded.with_suffix(".png").exists() else hips.ART / name
    grid = hips.cells(drawn.with_suffix(".png"), cols, rows)
    if drawn == graded:
        grid[grade.WRONG] = grid[grade.MODEL]  # it has that row's spread, so it takes its factor
    if rows > 1:
        return grid
    old = hips.cells(hips.ART / f"{name.replace('stand/', '')}.png", cols, 1)[0][:8]
    return [[a] for a in grid[0][:8]] + [old] * (cols - 8)


def helmet(a: np.ndarray) -> np.ndarray:
    """rivet_hips.helmet's texels with the salmon ones in: the boss pitch's run up-right is painted so
    red that its reading left most of that helmet out."""
    top, x = int(np.nonzero((a[..., 3] > 100).any(axis=1))[0].min()), hips.dome(a)
    b = a[top : top + hips.DOME, max(0, x - hips.HEAD) : x + hips.HEAD]
    rgb = b[..., :3].astype(float)
    warm = rgb[..., 0] - rgb[..., 1]
    ok = (b[..., 3] > 200) & (rgb.max(axis=2) > 60) & (warm > 12) & (warm < 105)
    return rgb[ok & (rgb[..., 2] > 40)]


def plain(values: list) -> list:
    """90 and not 90.0 (canonical JSON)."""
    return [int(v) if v == int(v) else v for v in values]


def head(cells: list) -> np.ndarray:
    return np.median(np.concatenate([helmet(a) for a in cells]), axis=0)


def main() -> None:
    out = {"doc": DOC, "metal": {}, "schema": "gtai.rivet-level/1", "sheets": {}}
    for art in ("p55", "p70"):
        names = [f"{art}/{n}" for n in SHEETS if (hips.ART / art / f"{n}.png").exists()]
        shown = [head(g) * GRADE.get(n, 1.0) for n in names[:2] for g in groups(n)]
        want = np.mean(shown, axis=0)
        out["metal"][art] = plain(np.round(want, 1).tolist())
        for name in names:
            gains = []
            for k, cells in enumerate(groups(name)):
                is_, low = head(cells), np.mean([lower(a) for a in cells], axis=0)
                gain = np.round(want / is_, 3)
                if np.abs(gain - 1).max() > REACH:
                    print(f"{name} {k}: {gain} is held at {REACH}")
                gain = np.clip(gain, 1 - REACH, 1 + REACH)
                gains.append(plain(gain.tolist()))
                if "--report" in sys.argv:
                    print(f"{name:26} {k:2} helmet {np.round(is_)} low {np.round(low)} gain {gain} low drawn {np.round(low * gain)}")
            cols, rows = SHEETS[name.split("/", 1)[1]]
            row = {"by": 1 if rows == 1 else cols, "gain": gains}
            if name.split("/")[1] in SIZED:
                guard = f"{art}/{SIZED[0]}"
                wide = hips.sizes(guard, hips.cells(hips.ART / f"{guard}.png", cols, rows), None)
                row["size"] = plain([round(wide[0] * hips.STAND_FIT[art], 3)] * rows)
                print(name, "size", row["size"])
            if name in AWAY:
                row["size"] = list(json.loads(hips.SPEC.read_text(encoding="utf-8"))["sheets"][name]["size"])
                row["size"][4] = AWAY[name]
            if name in TURN:
                row["turn"] = [v for r in range(rows) for v in TURN[name].get(r, [0] * cols)]
            out["sheets"][name] = row
        name = f"{art}/stand/rivet_frames"
        gains = out["sheets"][name]["gain"][:8]
        bare = np.mean([armed.metal(c) * g for c, g in zip(groups(name), gains)], axis=0)
        print(art, "bare stand as drawn", np.round(bare))
        for key, rows in armed.factors(art, bare).items():
            out["sheets"][key] = {"by": armed.layout(key.split("/")[1])[0], "gain": rows}
    if "--report" not in sys.argv:
        text = json.dumps(hips.canonical(out), indent=2) + "\n"
        TABLE.write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
