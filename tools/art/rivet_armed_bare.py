"""The bare Rivet every armed sheet of his is made from (rivet_armed_body.py, _walk.py, _reload.py, _gun.py).

SHEETS is the one place that says which drawings he is: his stand, walk and run without a gun. When they are
painted anew, his neck for one, change them there (or the files) and run `sheets` below: every *_body.png,
its metal and its cuts follow.

usage: python tools/art/rivet_armed_bare.py sheets <dir of the painted arms>
"""

import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_hips as hips  # noqa: E402
import rivet_stand as stand  # noqa: E402

SHEETS = {
    ("p70", "stand"): "p70/stand/rivet_frames.png",
    ("p70", "walk"): "p70/rivet_walk8.png",
    ("p70", "run"): "p70/rivet_run8.png",
    ("p55", "stand"): "p55/stand/rivet_frames.png",
    ("p55", "walk"): "p55/rivet_walk8.png",
    ("p55", "run"): "p55/stand/rivet_run8.png",  # n44: the run the game draws has one row graded
}
LO, HI = {"p70": 48, "p55": 40}, {"p70": 108, "p55": 92}  # the rows of his neck under his crown, texels


def cells(art: str, kind: str) -> list:
    """His cells: a list of eight for the stand, eight rows of eight for the walk and the run."""
    path = hips.ART / SHEETS[art, kind]
    return hips.cells(path, stand.CELLS, 1)[0][:8] if kind == "stand" else hips.cells(path, 8, 8)


def disc(n: int) -> np.ndarray:
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n, n))


def crown(a: np.ndarray) -> tuple:
    """The first row of his figure, and the middle of his helmet."""
    return int(np.nonzero((a[..., 3] > 100).any(axis=1))[0].min()), hips.dome(a)


def orange(a: np.ndarray) -> np.ndarray:
    """The stripes painted on his neck (and rust seams, which are thin)."""
    r, g, b = [a[..., k].astype(np.float32) for k in range(3)]
    hi = np.maximum(np.maximum(r, g), b)
    sat = (hi - np.minimum(np.minimum(r, g), b)) / np.maximum(hi, 1)
    hue = (g - b) / np.maximum(r - b, 1)
    return (a[..., 3] > 110) & (r == hi) & (hi > 92) & (sat > 0.66) & (hue < 0.62)


def eyes(a: np.ndarray) -> np.ndarray:
    """The lit slits of his visor and their edges, which are orange too."""
    r, g, b = [a[..., k].astype(int) for k in range(3)]
    warm = (g > 130) & (g * 100 > r * 58) & (b < 130) & (a[..., 3] > 110)
    lab, n = ndimage.label(warm)
    yellow = ndimage.sum(warm & (g > 150) & (g * 100 > r * 76) & (b < 110), lab, range(1, n + 1)) if n else []
    return ndimage.binary_dilation(np.isin(lab, 1 + np.nonzero(np.asarray(yellow) >= 12)[0]), iterations=4)


def patches(a: np.ndarray, art: str, at: tuple = None) -> np.ndarray:
    """The thick patches of orange where a cell can have its neck: its stripes, and rust on his helmet.
    `at`: the neck's centre, for a cell whose crown is not his highest texel (a raised claw), and how far
    round it to look (60 texels to a side and 30 up and down, unless it says)."""
    zone = np.zeros(a.shape[:2], np.uint8)
    if at:
        x, y, wide, high = (*at, 60, 30)[:4] if len(at) == 2 else at
        zone[max(0, y - high) : y + high, max(0, x - wide) : x + wide] = 1
    else:
        top, cx = crown(a)
        zone[top + LO[art] : top + HI[art], max(0, cx - 68) : cx + 68] = 1
    paint = (orange(a) & ~eyes(a)).astype(np.uint8) * zone
    core = cv2.morphologyEx(paint, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    n, lab, stats, _ = cv2.connectedComponentsWithStats(cv2.dilate(core, np.ones((3, 3), np.uint8)) & paint)
    return np.isin(lab, [i for i in range(1, n) if stats[i, cv2.CC_STAT_AREA] >= 14])


def closed(mask: np.ndarray, n: int) -> np.ndarray:
    pad = np.pad(mask.astype(np.uint8), 2 * n)
    return cv2.morphologyEx(pad, cv2.MORPH_CLOSE, disc(n))[2 * n : -2 * n, 2 * n : -2 * n] > 0


def grey(a: np.ndarray) -> np.ndarray:
    return cv2.cvtColor(stand.flat(a), cv2.COLOR_RGB2GRAY).astype(np.float32)


def main() -> None:
    if sys.argv[1:2] != ["sheets"] or len(sys.argv) != 3:
        raise SystemExit(__doc__)
    for step in (["body", "pack", sys.argv[2]], ["walk", "pack"], ["gun", "pack"], ["reload", "pack"]):
        script = Path(__file__).with_name(f"rivet_armed_{step[0]}.py")
        subprocess.run([sys.executable, "-W", "ignore", str(script), *step[1:]], check=True)


if __name__ == "__main__":
    main()
