"""Read the N42 staged trace. Geometry is a proxy, never a recognition verdict.

python -I tools/acting_n42/measure.py <lab.jsonl> [--out=summary.json]
Sample alpha>=128 at screen pixel centres relative to the simulated foot point.
Measure body geometry only. Excludes shaders, overlays, particles and shadows.
"""
from argparse import ArgumentParser
from collections import Counter, defaultdict
from functools import lru_cache
from hashlib import sha256
from pathlib import Path
import json
import math
import statistics

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2] / "project"
CYCLE = 180
KEYS = {"idle": 14, "walk": 34, "lock": 74, "act": 76, "recover": 81,
        "interrupted": 120, "hit": 123, "out": 139, "step": 144}
PAIRS = (("patrol_cop", "contractor"), ("robot_thug", "robot_gunner"),
         ("patrol_cop", "swat"), ("contractor", "rocket_trooper"))
# The reach at 55 degrees extends 125 pixels beyond the ground point.
X = np.arange(-144, 144, dtype=np.float32)[None, :] + .5
Y = np.arange(-120, 55, dtype=np.float32)[:, None] + .5


@lru_cache(maxsize=60)
def alpha(path):
    if not path.startswith("res://"):
        raise ValueError(f"unregistered sprite {path}")
    file = (ROOT / path[6:]).resolve()
    if not file.is_relative_to(ROOT):
        raise ValueError(path)
    with Image.open(file) as im:
        return np.array(im.getchannel("A")) >= 128


def sample(actor):
    """Inverse of sprite -> canvas, then explicit UV flip within the selected cell."""
    sheet = alpha(actor["sheet"])
    col, row, cols, rows = actor["cell"]
    left, span = map(int, actor.get("region", (0, sheet.shape[1])))
    h, w = sheet.shape[0] // rows, span // cols
    xx, xy, yx, yy, ox, oy = actor["xf"]
    gx, gy = actor["ground"]
    inv_det = 1.0 / (xx * yy - xy * yx)
    u, v = X + (gx - ox), Y + (gy - oy)
    dx, dy = actor["offset"]
    x = np.floor((yy * u - yx * v) * inv_det - dx).astype(np.int32)
    y = np.floor((xx * v - xy * u) * inv_det - dy).astype(np.int32)
    ok = (x >= 0) & (x < w) & (y >= 0) & (y < h)
    if actor["flip"][0]:
        x = w - x - 1
    if actor["flip"][1]:
        y = h - y - 1
    mask = np.zeros_like(ok)
    mask[ok] = sheet[row * h + y[ok], left + col * w + x[ok]]
    return mask


def median(values):
    return round(float(statistics.median(values)), 3) if values else None


def measure_pair(a, b):
    # Align the centres, retain true scale. Neither equipment nor silhouette is labelled.
    ya, xa = np.where(a)
    yb, xb = np.where(b)
    yb += round(ya.mean() - yb.mean())
    xb += round(xa.mean() - xb.mean())
    h, w = a.shape
    inside = (yb >= 0) & (yb < h) & (xb >= 0) & (xb < w)
    # Off-screen ink still contributes to the union. Never wrap it to the other edge.
    shared = int(a[yb[inside], xb[inside]].sum())
    return 1.0 - shared / (len(xa) + len(xb) - shared)


def stats(path):
    probes = defaultdict(Counter)
    changes = defaultdict(lambda: defaultdict(list))
    keys = defaultdict(dict)
    pair_differences = defaultdict(lambda: defaultdict(list))
    signature = sha256()
    previous = {}
    worst = {}
    with path.open(encoding="utf-8") as src:
        head = json.loads(next(src))
        assert head["schema"] == "gtai.acting-lab/1"
        for index, line in enumerate(src):
            data = json.loads(line)
            assert index == data["frame"]
            t = data["frame"] % CYCLE
            for actor in data["actors"]:
                fields = ("id", "kind", "ground", "facing", "hp", "hurt", "tell", "shot")
                signature.update(json.dumps([data["tick"]] + [actor[k] for k in fields]).encode())
                k = actor["kind"]
                counts = probes[k]
                if actor["hp"] <= 0:
                    counts["dead"] += 1
                    continue
                counts["live"] += 1
                if actor["owners"] != 1:
                    counts["ownership_errors"] += 1
                if "sheet" not in actor:
                    if "parts" in actor:
                        counts["part_rig"] += 1
                        if not all(actor["parts"]):
                            counts["missing_part_marks"] += 1
                    else:
                        counts["missing"] += 1
                    continue
                mask = sample(actor)
                y, x = np.where(mask)
                if not x.size:
                    counts["empty"] += 1
                    continue
                if x.min() == 0 or y.min() == 0 or x.max() >= mask.shape[1] - 1 or y.max() >= mask.shape[0] - 1:
                    raise ValueError(f"{path}: {k} meets the probe boundary, frame {index}")
                if t in KEYS.values():
                    keys[k][t] = mask
                centre = (x.mean(), y.mean())
                if t > 10 and k in previous:
                    dist = math.dist(centre, previous[k])
                    if k not in worst or dist > worst[k][0]:
                        worst[k] = (round(dist, 3), data["frame"])
                previous[k] = centre
            if t == CYCLE - 1:
                for k, masks in keys.items():
                    for start, end in (("idle", "lock"), ("lock", "act"), ("act", "recover"),
                                       ("interrupted", "hit"), ("hit", "out"), ("out", "step")):
                        if KEYS[start] in masks and KEYS[end] in masks:
                            diff = (masks[KEYS[start]] ^ masks[KEYS[end]]).sum()
                            changes[k][start + "_" + end].append(int(diff))
                for a, b in PAIRS:
                    for label, frame in KEYS.items():
                        if frame in keys[a] and frame in keys[b]:
                            pair_differences[a + "/" + b][label].append(
                                measure_pair(keys[a][frame], keys[b][frame]))
                keys.clear()
    result = {"schema": "gtai.acting-measures/1", "source": path.name, "header": head,
              "digest": signature.hexdigest(), "frames": index + 1, "counts": probes,
              "max_centroid_px_frame": worst,
              "median_pixel_change": medians(changes), "median_pair_distance": medians(pair_differences)}
    return result


def medians(rows):
    return {k: {key: median(distances) for key, distances in v.items()} for k, v in rows.items()}


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("trace", type=Path)
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    measured = stats(args.trace)
    summary = json.dumps(measured, indent=2, sort_keys=True) + "\n"
    if args.out:
        args.out.write_text(summary, encoding="utf-8")
    else:
        print(summary, end="")
