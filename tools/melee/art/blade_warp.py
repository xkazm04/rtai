"""n33 fight 02g: the katana's drawn blade shorter or longer along its own chord, pixel edit only.
In chord coordinates (guard -> drawn tip) the point (the last L px) moves rigidly by d and the body
between a_b (just past the guard) and the point is resampled (nearest, the sheet's own pixels) to
fill; the perpendicular profile (line weight, edge, curve bow) is kept. Nothing outside the blade's
band is touched. Usage: python blade_warp.py <src_dir> <out_dir>"""
import json
import sys

import numpy as np
from PIL import Image

MAX_W = 22  # px: a run wider than the blade is cut at this width
M_PER_PX = 1.65 * 1.5 / (110 * 1.5)  # p70 X15 strip: 0.015 m per texture px
# file, cells, cell, blade start (just past the guard), drawn tip, d px along the chord (+ longer),
# rigid point L px, perp band (lo, hi) about the chord
EDITS = [
    ("rivet_eq_katana_thrust.png", 3, 0, (345, 184), (440, 184), -38, 30, (-3, 18)),
    ("rivet_eq_katana_thrust.png", 3, 2, (134, 180), (38, 180), -38, 30, (-18, 3)),
    ("rivet_eq_katana_left_windup.png", 1, 0, (219, 36), (279, 6), -20, 14, None),
    ("rivet_eq_katana.png", 8, 1, (290, 196), (323, 179), 34, 14, None),
    ("rivet_eq_katana.png", 8, 3, (296, 178), (311, 141), 50, 14, None),
]


def coords(c, G, T):
    u = np.array(T, float) - np.array(G, float)
    n = np.hypot(*u)
    u /= n
    v = np.array([-u[1], u[0]])
    h, w = c.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w]
    al = (xs - T[0]) * u[0] + (ys - T[1]) * u[1]
    pe = (xs - T[0]) * v[0] + (ys - T[1]) * v[1]
    return u, v, n, al, pe


def runs_of(c, T, u, v, a_b):
    """per integer along a (0 .. a_b): the opaque run across the perpendicular that holds the blade,
    tracked back from the tip (its centre follows the run's), so the hand or a hose beside it is
    never part of it."""
    h, w = c.shape[:2]
    runs, centre = {}, 0.0
    for a in range(8, int(np.floor(a_b)) - 1, -1):
        ps = np.arange(-18, 19)
        xs = np.round(T[0] + a * u[0] + ps * v[0]).astype(int)
        ys = np.round(T[1] + a * u[1] + ps * v[1]).astype(int)
        ok = (xs >= 0) & (xs < w) & (ys >= 0) & (ys < h)
        op = np.zeros(ps.size, bool)
        op[ok] = c[ys[ok], xs[ok], 3] > 10
        best = None
        j = 0
        while j < ps.size:
            if op[j]:
                k = j
                while k + 1 < ps.size and op[k + 1]:
                    k += 1
                mid = (ps[j] + ps[k]) / 2
                if best is None or abs(mid - centre) < abs((best[0] + best[1]) / 2 - centre):
                    best = (ps[j], ps[k])
                j = k + 1
            else:
                j += 1
        if best is None or (a < 0 and abs((best[0] + best[1]) / 2 - centre) > 6):
            continue
        runs[a] = (best[0] - 0.5, min(best[1], best[0] + MAX_W) + 0.5)
        centre = (runs[a][0] + runs[a][1]) / 2
    return runs


def blade_mask(c, al, pe, runs):
    a = np.round(al).astype(int)
    m = np.zeros(al.shape, bool)
    for k, (lo, hi) in runs.items():
        m |= (a == k) & (pe >= lo) & (pe <= hi)
    return m


def warp(c, G, T, d, L, band):
    u, v, n, al, pe = coords(c, G, T)
    a_b = -n
    runs = runs_of(c, T, u, v, a_b)
    blade = blade_mask(c, al, pe, runs) & (al >= a_b)
    lo = min(r[0] for r in runs.values()) - 1.5 if not band else band[0]
    hi = max(r[1] for r in runs.values()) + 1.5 if not band else band[1]
    reg = (pe >= lo) & (pe <= hi) & (al >= a_b) & (al <= 8 + max(d, 0))
    src_al = np.where(al >= -L + d, al - d, a_b + (al - a_b) * (-L - a_b) / (-L + d - a_b))
    out = c.copy()
    ys, xs = np.nonzero(reg)
    sa, sp = src_al[ys, xs], pe[ys, xs]
    sx = np.round(T[0] + sa * u[0] + sp * v[0]).astype(int)
    sy = np.round(T[1] + sa * u[1] + sp * v[1]).astype(int)
    h, w = c.shape[:2]
    ok = (sx >= 0) & (sx < w) & (sy >= 0) & (sy < h) & (sa <= 8)
    # shortening: the whole band past the body is cleared (it holds only blade, ink fringe included);
    # lengthening: the blade's own pixels and the faint fringe beside them
    out[(reg if d < 0 else blade & reg) | (reg & (c[..., 3] <= 10))] = 0
    # only the blade's own pixels are copied; a pixel of him the blade does not cover stays
    sp_ok = ok.copy()
    sp_ok[ok] = blade[sy[ok], sx[ok]]
    out[ys[sp_ok], xs[sp_ok]] = c[sy[sp_ok], sx[sp_ok]]
    D = np.round(u * d).astype(int)
    return out, (int(T[0] + D[0]), int(T[1] + D[1])), (lo, hi)


def tip_reach(c, G, T):
    u, v, n, al, pe = coords(c, G, T)
    m = (c[..., 3] > 40) & (np.abs(pe) < 20) & (al > -n)
    return float(al[m].max())


def main(src, out):
    sheets, rows = {}, []
    for f, cells, i, G, T, d, L, band in EDITS:
        if f not in sheets:
            sheets[f] = np.array(Image.open(f"{src}/{f}").convert("RGBA"))
        im = sheets[f]
        w = im.shape[1] // cells
        c = im[:, i * w:(i + 1) * w].copy()
        new, nt, bd = warp(c, G, T, d, L, band)
        im[:, i * w:(i + 1) * w] = new
        r0, r1 = tip_reach(c, G, T), tip_reach(new, G, T)
        rows.append({"file": f, "cell": i, "guard": G, "tip": T, "new_tip": nt, "d_px": d, "band": [round(bd[0], 1), round(bd[1], 1)],
                     "reach_px_change": round(r1 - r0, 1), "reach_m_change": round((r1 - r0) * M_PER_PX, 3)})
    for f, im in sheets.items():
        Image.fromarray(im).save(f"{out}/{f}", optimize=True)
    json.dump(rows, open(f"{out}/../edits.json", "w"), indent=1)
    for r in rows:
        print(r)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
