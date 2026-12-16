"""Upper silhouette motion, in pixels after subtracting the projected foot point.

Use a 1,440-frame acting_lab clip. This is a mass statistic, not a landmark:
an arm that crosses the body moves the centroid even with the same torso.
"""
from argparse import ArgumentParser
from collections import defaultdict
from functools import lru_cache
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2] / "project"
LEADS = ("patrol_cop", "contractor", "robot_thug", "robot_gunner")
WINDOWS = {"rest": (2, 9), "go": (18, 24), "focus": (45, 53), "fold": (71, 74),
           "strike": (75, 77), "arc": (70, 87), "aim": (91, 106), "hit": (120, 126),
           "cancelled": (127, 136), "out": (139, 145), "plant": (166, 177)}


@lru_cache(maxsize=48)
def channel(path):
    art = (ROOT / path.removeprefix("res://")).resolve()
    if not art.is_relative_to(ROOT):
        raise ValueError(f"{path}: invalid sheet path")
    with Image.open(art) as source:
        return np.asarray(source.getchannel("A"))


@lru_cache(maxsize=512)
def upper(path, col, row, cols, rows, left, span):
    alpha = channel(path)
    w, h = (span or alpha.shape[1]) // cols, alpha.shape[0] // rows
    x0 = left + col * w
    y0 = row * h
    cell = alpha[y0:y0 + h, x0:x0 + w]
    if cell.shape != (h, w):
        raise ValueError(f"{path}: cell outside texture")
    # Use the walk ruler in tools/art/contact_pixels.py on registered walk
    # drawings. Other sheets use 15..50% of the occupied rows inclusively at top.
    if rows == 8:
        mask = cell > 128
        y, x = np.nonzero(mask)
        height = y.max() - y.min() + 1
        start = round(y.min() + .15 * height)
        stop = round(y.min() + .50 * height)
        y, x = np.nonzero(mask[start:stop])
        y = y + start
    else:
        y, x = np.nonzero(cell >= 128)
        height = y.max() - y.min()
        select = (y >= y.min() + .15 * height) & (y < y.min() + .50 * height)
        x, y = x[select], y[select]
    return float(x.mean()) + .5, float(y.mean()) + .5, w, h


def project(row):
    x, y, width, height = upper(row["sheet"], *row["cell"],
                                 *map(int, row.get("region", (0, 0))))
    dx, dy = row["offset"]
    x = dx + (width - x if row["flip"][0] else x)
    y = dy + (height - y if row["flip"][1] else y)
    a, b, c, d, tx, ty = row["xf"]
    gx, gy = row["ground"]
    return a * x + c * y + tx - gx, b * x + d * y + ty - gy


def steps(path):
    prev = {}
    count = 0
    observations = defaultdict(lambda: defaultdict(list))
    with path.open(encoding="utf-8") as file:
        header = json.loads(next(file))
        if header["schema"] != "gtai.acting-lab/1" or header["pitch"] not in (55, 70):
            raise ValueError(f"{path}: use a tilted acting_lab take")
        for frame, line in enumerate(file):
            # The writer records a final drain sample after the last movie frame.
            if frame >= 1440:
                break
            entry = json.loads(line)
            count += 1
            kinds = [row['kind'] for row in entry['actors'] if row['kind'] in LEADS]
            if sorted(kinds) != sorted(LEADS):
                raise ValueError(f'{path}:{frame}: expected one actor per role')
            if frame != entry["frame"]:
                raise ValueError("Trace gap")
            for row in entry["actors"]:
                kind = row["kind"]
                if kind not in LEADS:
                    continue
                if row["hp"] <= 0 or row["owners"] != 1 or "sheet" not in row:
                    raise ValueError(f"{frame} {kind}: no single live card")
                point = project(row)
                for name, (start, end) in WINDOWS.items():
                    if start <= frame % 180 <= end:
                        dist = math.dist(prev[kind], point)
                        observations[kind][name].append((round(dist, 3), frame))
                prev[kind] = point

    if count != 1440:
        raise ValueError(f'{path}: only {count} of 1440 frames')

    def summary(data):
        return {"worst": max(data), "p95": round(float(np.percentile([d for d, _ in data], 95)), 3)}

    result = {k: {name: summary(values) for name, values in windows.items()}
              for k, windows in observations.items()}
    return {"schema": "gtai.acting-steps/1", "header": header, "upper_px_frame": result}


if __name__ == "__main__":
    cli = ArgumentParser(description=__doc__)
    cli.add_argument("trace", type=Path)
    cli.add_argument("--out", type=Path)
    args = cli.parse_args()
    output = json.dumps(steps(args.trace), indent=2, sort_keys=True) + "\n"
    if args.out:
        args.out.write_text(output, encoding="utf-8")
    else:
        print(output, end="")
