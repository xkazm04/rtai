"""Measure outside ink in pixel centres against a separate GPU alpha-cut matte."""
import json
import sys
from functools import cache
from pathlib import Path

import numpy as np
from PIL import Image


def image(path):
    with Image.open(path) as frame:
        return np.array(frame.convert("RGB"))


@cache
def atlas_stats(path):
    with Image.open(Path("project") / path.removeprefix("res://")) as atlas:
        alpha = np.array(atlas.convert("RGBA"))[:, :, 3]
        return atlas.size, float(np.mean((alpha > 0) & (alpha < 128)))


def widths(silhouette, band):
    # The band can fill entire gaps. Include their deepest point in the maximum,
    # even when it lies inside the joined shape and has no exposed outer edge.
    if not band.any():
        return 0.0, 0.0
    combined = silhouette | band
    padded = np.pad(combined, 1, constant_values=False)
    interior = (padded[:-2, 1:-1] & padded[2:, 1:-1]
                & padded[1:-1, :-2] & padded[1:-1, 2:])
    outer = combined & ~interior
    sy, sx = np.where(silhouette & ~(
        np.roll(silhouette, 1, 0) & np.roll(silhouette, -1, 0)
        & np.roll(silhouette, 1, 1) & np.roll(silhouette, -1, 1)))
    by, bx = np.where(band)
    distances = np.zeros(band.shape)
    for y, x in zip(by, bx):
        distances[y, x] = np.sqrt(np.min((sy - y) ** 2 + (sx - x) ** 2))
    return float(np.median(distances[outer])), float(distances.max())


def measure(folder, row):
    directory = folder / row["weapon"]
    filename = row["kind"] + ".png"
    # FlashTake saves -1, +0, +1, +2 and +4 at native resolution.
    x = 192 * (1 + row["age"])
    shown, matte, tag = (image(directory / arm / filename)[:, x:x + 192]
                         for arm in (row["arm"], "mask", "tag_" + row["arm"]))
    r, g, b = matte.transpose(2, 0, 1).astype(int)
    silhouette = (g > 2 * r + 30) & (g > 2 * b + 30)
    if silhouette.sum() < 100:
        raise ValueError(f"Missing victim silhouette in {directory}/{filename} at +{row['age']}")
    # The tag recolours only the live shader's ink return. Street, blood, bullets,
    # underlying art and overlaid effects can be dark in both real takes.
    tr, tg, tb = tag.transpose(2, 0, 1).astype(int)
    marked = (tr > tg * 2 + 40) & (tb > tg * 2 + 40)
    band = ~silhouette & marked & (shown != tag).any(axis=2)
    median, maximum = widths(silhouette, band)
    size, fringe = atlas_stats(row["atlas"])
    basis = np.array(row["basis"]).reshape(2, 2).T
    scale = np.linalg.norm(basis, axis=0)
    uv = np.linalg.inv(basis) / np.array(size)[:, None]
    scalar = np.linalg.norm(uv, axis=0).max()
    return {**row, "screen_px_per_texel": scale.tolist(), "scalar_uvp": scalar,
            "scalar_uvp_screen_px": (scalar * scale * size).tolist(), "fringe": fringe,
            "outside_pixels": int(band.sum()), "median_px": median, "max_px": maximum}


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    rows = [measure(folder, row) for weapon in sys.argv[2].split(",")
            for row in json.loads((folder / (weapon + ".json")).read_text())]
    (folder / "widths.json").write_text(json.dumps(rows, indent=2) + "\n")
    for row in rows:
        print("{weapon} {kind} {arm} +{age} edge {hit_edge} "
              "band {median_px:.2f}/{max_px:.2f} ({outside_pixels} px)".format(**row))
