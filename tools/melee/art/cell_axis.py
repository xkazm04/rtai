"""n34 reach: a strike cell's blade axis from its yellow (plasma) pixels or an explicit colour test.
Usage: python cell_axis.py <sheet.png> <cells> <cell> [mode]   mode yellow (default) -> prints guard, tip (cell px)."""
import sys
import numpy as np
from PIL import Image

def axis(c, mode="yellow"):
    r, g, b, a = [c[..., i].astype(int) for i in range(4)]
    if mode == "yellow":
        m = (a > 200) & (r > 200) & (g > 140) & (b < 120)
    else:
        raise SystemExit("mode")
    ys, xs = np.nonzero(m)
    P = np.stack([xs, ys], 1).astype(float)
    mu = P.mean(0)
    u, s, vt = np.linalg.svd(P - mu, full_matrices=False)
    d = vt[0]
    t = (P - mu) @ d
    lo, hi = P[t.argmin()], P[t.argmax()]
    return mu, d, lo, hi, m.sum()

if __name__ == "__main__":
    sheet, cells, cell = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    im = np.array(Image.open(sheet).convert("RGBA"))
    w = im.shape[1] // cells
    c = im[:, cell * w:(cell + 1) * w]
    mu, d, lo, hi, n = axis(c)
    print(f"cell {cell} {w}x{im.shape[0]} yellow px {n} centre {mu.round(1)} dir {d.round(3)} end_a {lo} end_b {hi}")
