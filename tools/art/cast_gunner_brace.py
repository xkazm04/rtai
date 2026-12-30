"""n45: pack the robot gunner's braced shoulder cannon (chroma green, 5 facings x 3 moments).

usage: python tools/art/cast_gunner_brace.py <p70|p55> <generated.png>

Writes project/features/characters/art/view/<pitch>/robot_gunner_brace.png: 5 x 4 cells of
320 x 320 with the boot line 32 texels above the bottom, as his attack sheet. Rows: 0 the cannon
coming down, 1 braced, 2 the shell leaves (flame), 3 the same kick without the flame.
The figures were painted at the shipped texel size (box head 54 px at 70 degrees, 52 at 55), so
nothing is resampled. Rows 2 and 3 are laid on row 1 by their boots, so the boots stand still
through the salvo. ERASE: seen from behind, a second rifle muzzle over the head (70 degrees) and
the belt's arc behind the head in the kick alone (55).
"""

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rivet_stand import keyed  # noqa: E402

VIEW = Path(__file__).resolve().parents[2] / "project/features/characters/art/view"
CELL, FOOT, BOOTS = 320, 288, 58
ROWS = [(0, 340), (340, 640), (640, 971)]
# The middle between his two boots, sheet px, for the rows 0 and 1.
MID = {
    "p70": [[186, 503, 803, 1118, 1439], [176, 492, 800, 1114, 1438]],
    "p55": [[172, 505, 793, 1083, 1442], [157, 482, 785, 1085, 1444]],
}
SOLE = {
    "p70": [[297, 299, 300, 297, 300], [583, 579, 582, 581, 584]],
    "p55": [[273, 279, 282, 288, 279], [567, 569, 574, 579, 568]],
}
INK = (20, 15, 16, 255)
AIM = [(0, 1), (0.8, 0.6), (1, 0), (0.85, -0.53), (0, -1)]
ERASE = {
    "p70": [
        [(1444, 141), (1454, 104), (1488, 104), (1490, 154), (1475, 149)],
        [(1434, 456), (1434, 424), (1474, 424), (1474, 456)],
        [(1434, 748), (1434, 724), (1484, 724), (1484, 766)],
    ],
    "p55": [[(1433, 741), (1433, 730), (1480, 730), (1480, 760), (1475, 763), (1471, 745), (1468, 741)]],
}


def figures(rgba: np.ndarray) -> list[list[tuple[np.ndarray, int, int]]]:
    """Per row and facing: the figure alone on the whole sheet's canvas."""
    solid = rgba[..., 3] > 60
    near, n = ndimage.label(ndimage.binary_dilation(solid, iterations=5))
    size = ndimage.sum(solid, near, range(1, n + 1))
    ids = [i + 1 for i in range(n) if size[i] > 4000]
    if len(ids) != 15:
        raise SystemExit(f"expected 15 figures, got {len(ids)}")
    at = {i: ndimage.center_of_mass(near == i) for i in ids}
    out = []
    for top, end in ROWS:
        row = sorted((i for i in ids if top <= at[i][0] < end), key=lambda i: at[i][1])
        out.append([np.where((near == i)[..., None], rgba, 0).astype(np.uint8) for i in row])
    return out


def cell(fig: np.ndarray, x: int, y: int) -> np.ndarray:
    """The CELL window with the sheet's (x, y) on its foot point."""
    big = np.pad(fig, ((CELL, CELL), (CELL, CELL), (0, 0)))
    x0, y0 = x + CELL - CELL // 2, y + CELL - FOOT
    return big[y0 : y0 + CELL, x0 : x0 + CELL].copy()


def on_boots(fig: np.ndarray, base: np.ndarray, x: int, y: int) -> np.ndarray:
    """`fig` moved so that its boots lie on those of `base`."""
    want = base[FOOT - BOOTS : FOOT + 4].astype(np.float32)
    best = None
    for dy in range(-14, 15):
        for dx in range(-14, 15):
            got = cell(fig, x + dx, y + dy)
            off = np.abs(got[FOOT - BOOTS : FOOT + 4].astype(np.float32) - want).mean()
            best = min(best, (off, dx, dy)) if best else (off, dx, dy)
    print(f"  boots {best}")
    return cell(fig, x + best[1], y + best[2])


def without_flame(c: np.ndarray, aim: tuple[float, float]) -> np.ndarray:
    r, g, b, a = [c[..., k].astype(np.int32) for k in range(4)]
    hot = (a > 40) & (r > 222) & (g > 185)
    seen, n = ndimage.label(ndimage.binary_dilation(hot, iterations=1))
    sizes = ndimage.sum(hot, seen, range(1, n + 1))
    spots = [i + 1 for i in range(n) if sizes[i] > 60]
    mids = {i: ndimage.center_of_mass(seen == i) for i in spots}
    flame = max(spots, key=lambda i: mids[i][1] * aim[0] + mids[i][0] * aim[1])
    out = c.copy()
    out[ndimage.binary_dilation(seen == flame, iterations=5) & (r - b > 25) & (r > 120)] = 0
    out[seen == flame] = 0
    gone = (c[..., 3] > 60) & (out[..., 3] <= 60)
    rim = ndimage.binary_dilation(gone, iterations=3) & (out[..., 3] > 60)
    out[rim] = INK
    keep, n = ndimage.label(out[..., 3] > 60)
    small = [i + 1 for i in range(n) if (keep == i + 1).sum() < 60]
    out[np.isin(keep, small)] = 0
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("pitch", choices=("p70", "p55"))
    ap.add_argument("sheet", type=Path)
    a = ap.parse_args()
    art = Image.fromarray(keyed(a.sheet), "RGBA")
    for poly in ERASE[a.pitch]:
        ImageDraw.Draw(art).polygon(poly, fill=(0, 0, 0, 0))
    figs = figures(np.asarray(art))
    grid = np.zeros((CELL * 4, CELL * 5, 4), np.uint8)
    for f in range(5):
        cells = [cell(figs[r][f], MID[a.pitch][r][f], SOLE[a.pitch][r][f]) for r in (0, 1)]
        guess = SOLE[a.pitch][1][f] + round(np.nonzero(figs[2][f][..., 3])[0].max() - np.nonzero(figs[1][f][..., 3])[0].max())
        guess = min(guess, SOLE[a.pitch][1][f] + 316)
        kick = on_boots(figs[2][f], cells[1], MID[a.pitch][1][f], guess)
        cells += [kick, without_flame(kick, AIM[f])]
        for r, c in enumerate(cells):
            edge = np.concatenate([c[0], c[-1], c[:, 0], c[:, -1]])
            if edge[..., 3].max() > 0:
                print(f"  facing {f} row {r}: touches the cell's edge")
            c[[0, -1]] = 0
            c[:, [0, -1]] = 0
            grid[r * CELL : (r + 1) * CELL, f * CELL : (f + 1) * CELL] = c
    out = VIEW / a.pitch / "robot_gunner_brace.png"
    Image.fromarray(grid, "RGBA").save(out, optimize=True)
    print(out)


if __name__ == "__main__":
    main()
