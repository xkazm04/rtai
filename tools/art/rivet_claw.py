"""Cut a generated 5x4 sheet of Rivet (chroma green) into a claw sheet (n43 claw: RivetClawSheet).

usage: py -3 tools/art/rivet_claw.py <generated.png> <rivet_strike.png of the pitch> <out.png>
         --rows=<anchor>:<dx>:<dy>,... (four) [--scale=k] [--more=<generated2.png>:<dx>:<dy>]

Five facings in the guard sheet's order (front .. back), four pose rows. The soles sit on the foot
line; the x of the cell's centre is his dome (`dome`, for the rows whose arms stay down) or the
middle of his boots (`feet`, where an arm is beside the helmet or the body really leans over them).
The hazard collar, which the strike grid registers on, is half hidden by the folded claw here. dx
moves the figure toward its facing, dy down (px of the sheet). One scale for the whole sheet: the
dome (the widest chord of the top 28 % of row 1's figures) levelled with the strike grid's.
Colours are levelled to the strike grid's mean. Prints cell, foot and scale.
--more: the first row of a second generated sheet (its own scale by the dome) becomes a fifth row.
"""
import argparse
import statistics

import numpy as np
from PIL import Image
from scipy import ndimage

FACINGS, ROWS, PAD = 5, 4, 4
FOOT = 24  # px under the foot line: a boot or a claw toward the camera
FACE_X = [0.0, 0.7, 1.0, 0.7, 0.0]
FACE_Y = [1.0, 0.7, 0.0, -0.7, -1.0]


def dome(a):
    """The widest chord of the top 28 % of the figure: (width, middle x)."""
    mask = a[..., 3] > 128
    ys = np.where(mask.any(axis=1))[0]
    best = (0.0, 0.0)
    for y in range(ys[0], ys[0] + int((ys[-1] - ys[0]) * 0.28)):
        runs, n = ndimage.label(mask[y])
        for r in range(1, n + 1):
            xs = np.where(runs == r)[0]
            if xs[-1] - xs[0] > best[0]:
                best = (float(xs[-1] - xs[0]), (xs[-1] + xs[0]) / 2.0)
    return best


def feet(a):
    mask = a[..., 3] > 128
    ys = np.where(mask.any(axis=1))[0]
    xs = np.where(mask[ys[-1] - int((ys[-1] - ys[0]) * 0.16):].any(axis=0))[0]
    return (xs[0] + xs[-1]) / 2.0


def key(path, rows=0):
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    green = g - np.maximum(r, b)
    alpha = np.clip(1.0 - (green - 20.0) / 50.0, 0.0, 1.0)
    g2 = np.where(alpha < 1.0, np.minimum(g, np.maximum(r, b) + 6.0), g)
    rgba = np.dstack([r, g2, b, alpha * 255.0]).astype(np.uint8)
    solid = ndimage.binary_opening(alpha > 0.5, iterations=1)
    labels, n = ndimage.label(solid)
    sizes = ndimage.sum(solid, labels, range(1, n + 1))
    figs = []
    for i, size in enumerate(sizes):
        if size > 1500:
            sl = ndimage.find_objects(labels)[i]
            figs.append((sl, i + 1))
    rows = rows or len(figs) // FACINGS
    assert len(figs) == FACINGS * rows, "found %d figures" % len(figs)
    figs.sort(key=lambda f: f[0][0].start + f[0][0].stop)
    out = []
    for k in range(rows):
        for sl, i in sorted(figs[k * FACINGS:(k + 1) * FACINGS], key=lambda f: f[0][1].start):
            grown = ndimage.binary_dilation(labels == i, iterations=2)
            part = rgba[sl[0].start - 2:sl[0].stop + 2, sl[1].start - 2:sl[1].stop + 2].copy()
            mask = grown[sl[0].start - 2:sl[0].stop + 2, sl[1].start - 2:sl[1].stop + 2]
            part[..., 3] = np.where(mask, part[..., 3], 0)
            out.append(Image.fromarray(part, "RGBA"))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("strike")
    ap.add_argument("out")
    ap.add_argument("--rows", required=True)
    ap.add_argument("--scale", type=float, default=0.0)
    ap.add_argument("--more", default="")
    args = ap.parse_args()
    rows = [(r.split(":")[0], float(r.split(":")[1]), float(r.split(":")[2])) for r in args.rows.split(",")]
    strike = np.asarray(Image.open(args.strike).convert("RGBA"))
    sw, sh = strike.shape[1] // 3, strike.shape[0] // 8
    figs = key(args.src, ROWS)
    want = [dome(strike[k * sh:(k + 1) * sh, sw:2 * sw])[0] for k in range(FACINGS)]
    ratios = [want[k] / dome(np.asarray(f))[0] for k, f in enumerate(figs[:FACINGS])]
    scale = args.scale or statistics.median(ratios)
    scales = [scale] * len(figs)
    if args.more:
        path, dx, dy = args.more.rsplit(":", 2)
        extra = key(path)[:FACINGS]
        rows.append(("dome", float(dx), float(dy)))
        figs += extra
        levels = [want[k] / dome(np.asarray(f))[0] for k, f in enumerate(extra)]
        scales += [statistics.median(levels)] * FACINGS
    cells = []
    for k, f in enumerate(figs):
        scale = scales[k]
        c = f.resize((max(1, round(f.width * scale)), max(1, round(f.height * scale))), Image.LANCZOS)
        a = np.asarray(c)
        row, face = divmod(k, FACINGS)
        anchor, dx, dy = rows[row]
        x = dome(a)[1] if anchor == "dome" else feet(a)
        cells.append((c, x - dx * FACE_X[face], dy + dx * FACE_Y[face] * 0.6))
    half = max(max(x, c.width - x) for c, x, _ in cells)
    ncw = (int(half * 2) + PAD * 2 + 3) // 4 * 4
    nch = (int(max(c.height - y for c, _, y in cells)) + FOOT + PAD + 3) // 4 * 4
    sheet = Image.new("RGBA", (ncw * FACINGS, nch * len(rows)), (0, 0, 0, 0))
    for k, (c, x, y) in enumerate(cells):
        row, face = divmod(k, FACINGS)
        at = (round(face * ncw + ncw / 2 - x), round((row + 1) * nch - FOOT - c.height + y))
        sheet.alpha_composite(c, at)
    sa = np.asarray(sheet).astype(np.float32)
    new, ref = sa[..., 3] > 200, strike[..., 3] > 200
    grade = [float(np.clip(strike[..., j][ref].mean() / sa[..., j][new].mean(), 0.8, 1.3)) for j in range(3)]
    for j in range(3):
        sa[..., j] = np.clip(sa[..., j] * grade[j], 0, 255)
    Image.fromarray(sa.astype(np.uint8), "RGBA").save(args.out, optimize=True)
    print("cell", ncw, nch, "foot_px", FOOT / 1.5, "scale", round(scale, 4), "spread",
          round(min(ratios), 3), round(max(ratios), 3), "grade", [round(g, 3) for g in grade])


main()
