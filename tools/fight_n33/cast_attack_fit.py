"""wk 05 GA-19: fit a Codex 5 x 4 strike design into a cop strike sheet (riot_attack_fit.py, generalised).

The design is one image: five facings (the planted walk's row-1 order) by four rows (cocking, cocked,
the blow, recovery) on a flat cream ground. Each figure is keyed (the ground flooded from its grid
cell's edge), scaled so the design's recovery figure matches the walk cell's figure height in that
design row (the median over the five columns of the walk's body height, sole to crown without a
raised arm or tool, over the design figure's), and seated on the walk cell's sole line and stance centre, so the swap from the walk card does
not jump. Rows: 0 cocking, 1 cocked, 2 the blow (design rows 1-3), 3 recovery = the walk's own
standing cell (row 1), as RiotAttackCard reads them.

  python -I tools/fight_n33/cast_attack_fit.py <design png> --walk=<walk sheet> --out=<sheet name>
      [--pitch=p70] [--cell=240x256] [--seat=card|walk] [--one-scale] [--dest=<dir>] [--proof=<png>]
  --one-scale: one scale (the rows' median) for all three rows.
  --seat=walk sets each figure on the walk cell's own sole row (a cast card such as the contractor's,
  anchored by its walk), --seat=card on StreetWalkerCards.FOOT_Y (the cop cards, the default).
  python -I tools/fight_n33/cast_attack_fit.py --selftest
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
VIEW = ROOT / "project/features/characters/art/view"
FOOT_Y = 0.985  # StreetWalkerCards.FOOT_Y: the unanchored card's sole line in the cell
KEY_DIST = 40.0


def keyed(region):
    """The largest figure in `region`: the ground colour (its corner pixel) flooded from the edge is
    keyed out; ground-coloured pixels enclosed by the figure stay. One-pixel soft rim."""
    rgb = np.asarray(region.convert("RGB"), float)
    ground_rgb = rgb[2, 2]
    near = np.abs(rgb - ground_rgb).sum(axis=2) < KEY_DIST
    labels, _ = ndimage.label(near)
    edge = np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))
    figure = ~np.isin(labels, edge[edge > 0])
    parts, count = ndimage.label(figure)
    if count == 0:
        raise SystemExit("cast_attack_fit: an empty design cell")
    sizes = np.bincount(parts.ravel())
    sizes[0] = 0
    body = ndimage.binary_fill_holes(parts == sizes.argmax())
    rim = body & ~ndimage.binary_erosion(body)
    alpha = np.where(body, 255.0, 0.0)
    alpha[rim] = 160.0
    ys, xs = np.nonzero(body)
    out = Image.fromarray(np.dstack([rgb, alpha]).astype(np.uint8), "RGBA")
    return out.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))


def height(img):
    rows = np.nonzero((np.asarray(img)[..., 3] > 128).any(axis=1))[0]
    return float(rows.max() - rows.min() + 1)


def body_height(img, share=0.35):
    """Sole to crown, ignoring thin things held up (a raised arm or tool): the span of rows at
    least `share` as wide as the widest row."""
    a = np.asarray(img)[..., 3] > 128
    widths = a.sum(axis=1)
    rows = np.nonzero(widths >= widths.max() * share)[0]
    return float(rows.max() - rows.min() + 1)


def sole(cell):
    """(x, y): the stance centre of the lowest drawn rows and the lowest opaque row."""
    a = np.asarray(cell)[..., 3] > 128
    rows = np.nonzero(a.any(axis=1))[0]
    low = rows.max()
    band = a[max(0, low - 12) : low + 1]
    xs = np.nonzero(band.any(axis=0))[0]
    return (xs.min() + xs.max()) / 2.0, float(low)


def seat(figure, target, cell):
    fx, fy = sole(figure)
    out = Image.new("RGBA", cell, (0, 0, 0, 0))
    out.alpha_composite(figure, (int(round(target[0] - fx)), int(round(target[1] - fy))))
    return out


def design_cells(design):
    """design[row][col] keyed figures from a 5 x 4 grid."""
    w, h = design.size
    cw, ch = w / 5.0, h / 4.0
    return [[keyed(design.crop((round(c * cw), round(r * ch), round((c + 1) * cw), round((r + 1) * ch))))
             for c in range(5)] for r in range(4)]


def build(design, walk, cell, seat_on="card", one_scale=False):
    figs = design_cells(design)
    sheet = Image.new("RGBA", (cell[0] * 5, cell[1] * 4), (0, 0, 0, 0))
    foot = cell[1] * FOOT_Y - 1.0
    stands = [walk.crop((col * cell[0], cell[1], (col + 1) * cell[0], 2 * cell[1])) for col in range(5)]
    # One scale per design row (Codex draws its rows at slightly different sizes): the median over
    # the five columns of the walk's body height over the design figure's.
    ks = [float(np.median([body_height(stands[c]) / body_height(figs[r][c]) for c in range(5)]))
          for r in range(3)]
    if one_scale:  # a wide hat brim or a level tool can fool one row's body height: share the median
        ks = [float(np.median(ks))] * 3
    scales = ks
    for col in range(5):
        stand = stands[col]
        target = (sole(stand)[0], foot if seat_on == "card" else sole(stand)[1])
        rows = [figs[r][col] for r in range(3)]
        rows = [f.resize((max(1, round(f.width * ks[r])), max(1, round(f.height * ks[r]))), Image.LANCZOS)
                for r, f in enumerate(rows)]
        for row, fig in enumerate(rows + [stand]):
            placed = seat(fig, target, cell) if row < 3 else fig
            sheet.alpha_composite(placed, (col * cell[0], row * cell[1]))
    return sheet, scales


def proof(path, sheet):
    ground = Image.new("RGBA", sheet.size, (214, 208, 196, 255))
    ground.alpha_composite(sheet)
    ground.save(path)


def selftest():
    cell = (40, 48)
    walk = Image.new("RGBA", (200, 96), (0, 0, 0, 0))
    for c in range(5):
        walk.paste((10, 10, 10, 255), (c * 40 + 15, 48 + 10, c * 40 + 25, 48 + 47))
    design = Image.new("RGB", (500, 400), (242, 232, 213))
    for r in range(4):
        for c in range(5):
            design.paste((20, 20, 30), (c * 100 + 40, r * 100 + 10, c * 100 + 60, r * 100 + 84))
    sheet, scales = build(design, walk, cell)
    assert sheet.size == (200, 192), sheet.size
    assert len(scales) == 3 and all(abs(k - 0.5) < 0.03 for k in scales), scales
    for c in range(5):
        for r in range(3):
            got = sole(sheet.crop((c * 40, r * 48, c * 40 + 40, r * 48 + 48)))
            want = sole(walk.crop((c * 40, 48, c * 40 + 40, 96)))
            assert abs(got[0] - want[0]) <= 1 and abs(got[1] - (48 * FOOT_Y - 1)) <= 1, (c, r, got, want)
        rec = np.asarray(sheet.crop((c * 40, 144, c * 40 + 40, 192)))
        assert (rec == np.asarray(walk.crop((c * 40, 48, c * 40 + 40, 96)))).all(), "recovery = walk cell"
    print("cast_attack_fit selftest ok")
    return 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    a = dict(x.lstrip("-").split("=", 1) for x in argv[1:] if "=" in x)
    pitch = a.get("pitch", "p70")
    cw, ch = (int(v) for v in a.get("cell", "240x256").split("x"))
    walk = Image.open(VIEW / pitch / a["walk"]).convert("RGBA")
    sheet, scales = build(Image.open(argv[0]).convert("RGB"), walk, (cw, ch), a.get("seat", "card"), "--one-scale" in argv)
    dest = Path(a.get("dest", VIEW)) / pitch
    dest.mkdir(parents=True, exist_ok=True)
    sheet.save(dest / a["out"])
    if "proof" in a:
        proof(a["proof"], sheet)
    print("cast_attack_fit: %s/%s, scales %s" % (pitch, a["out"], ", ".join("%.3f" % k for k in scales)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
