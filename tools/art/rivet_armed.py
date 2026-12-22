"""n44 stand: the armed Rivet in the bare one's metal (`armed` in rivet_level.json; rivet_level.py calls it).

Every sheet of every weapon (stand, walk, run, fire, wind-up, reload) gets the factor that brings
the mean of all his metal to the bare stand's as it is drawn: a walk or run grid one a row, as the
bare grids, any other strip one for all its cells, so nothing flickers when he fires.
The metal is picked by hue and against the drawing's own highlights, never by a fixed brightness: with
a fixed one, which pixels count moves with the factor, and the sheet that fits is wrong on screen.
SOFT is the game's downscale: with it the measure is within 1.6 % of captured frames for the bare
stand, the pistol stand and the pistol run at both pitches (0 and 0.7 were 7 and 6 % off).
"""

import numpy as np
from scipy import ndimage

import rivet_hips as hips

GRIDS = {"rivet_walk_eq_": 4, "rivet_run8_eq_": 8}  # columns
STRIPS = {"_diag": 4, "_left": 3, "_thrust": 3, "_thrust_recover": 3, "_left_windup": 1, "_left_strike": 1, "_left_fire": 1, "_windup": 2}
REACH, SOFT = 0.3, 0.5
# Left in their own metal: in captured frames their stand moved further from their run than without a
# factor (rgb distance 8 to 13 and 9 to 13). At this pitch they run on the bare grid.
LEFT = ("p55/rivet_eq_mini_nuke", "p55/rivet_eq_chainsaw")


def drawn(a: np.ndarray) -> np.ndarray:
    """The solid texels of a cell, softened as the game's downscale does."""
    solid = a[..., 3:].astype(float) / 255
    soft = ndimage.gaussian_filter(np.concatenate([a[..., :3] * solid, solid], axis=2), (SOFT, SOFT, 0))
    keep = soft[..., 3] > 0.8
    return soft[keep][:, :3] / soft[keep][:, 3:]


def metal(cells: list) -> np.ndarray:
    """The mean colour of his bronze: no outline, collar, visor, flash or grey steel."""
    rgb = np.concatenate([drawn(a) for a in cells])
    top = rgb.max(axis=1).clip(1)
    deep, warm = 1 - rgb[:, 2] / top, 1 - rgb[:, 1] / top
    ok = (rgb[:, 0] >= top) & (deep > 0.3) & (deep < 0.68) & (warm > 0.14) & (warm < 0.5)
    light = np.percentile(top[ok], 90)
    return rgb[ok & (top > 0.45 * light) & (top < 1.35 * light)].mean(axis=0)


def factor(cells: list, bare: np.ndarray) -> list:
    gain = np.round(np.clip(bare / metal(cells), 1 - REACH, 1 + REACH), 3).tolist()
    return [int(v) if v == int(v) else v for v in gain]


def layout(stem: str) -> tuple:
    for grid, cols in GRIDS.items():
        if stem.startswith(grid):
            return cols, 8
    ends = [s for s in STRIPS if stem.endswith(s)]
    return (STRIPS[max(ends, key=len)] if ends else 8), 1


def factors(art: str, bare: np.ndarray) -> dict:
    """{"<pitch>/<sheet>": [factor a row]} for every armed and reload sheet of the pitch."""
    out = {}
    for path in sorted((hips.ART / art).glob("rivet_*.png")):
        if not ("_eq_" in path.stem or "_reload_" in path.stem) or path.stem.endswith("_noflash"):
            continue
        if f"{art}/{path.stem}".startswith(LEFT):
            continue
        cols, rows = layout(path.stem)
        out[f"{art}/{path.stem}"] = [factor(row, bare) for row in hips.cells(path, cols, rows)]
    return out
