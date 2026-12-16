"""Sample a 352 × 240 boolean silhouette at screen scale over one recorded motion."""
from argparse import ArgumentParser
import json
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import measure


def sample_trace(path, kind, start):
    last = -1
    # Keep one origin. A step should also travel in the blind clip.
    origin = None
    measure.X = np.arange(-176, 176, dtype=np.float32)[None, :] + .5
    measure.Y = np.arange(-144, 96, dtype=np.float32)[:, None] + .5
    with path.open(encoding="utf-8") as f:
        header = json.loads(next(f))
        if (header["schema"], header["hz"], header["ppm"]) != ("gtai.acting-lab/1", 60, 32):
            raise ValueError(f"{path}: wrong trace or scale")
        for line in f:
            data = json.loads(line)
            if data["frame"] < start:
                continue
            index = data["frame"] - start
            if index >= 180:
                break
            actor, = [a for a in data["actors"] if a["kind"] == kind]
            if actor["hp"] <= 0 or actor["owners"] != 1 or index != last + 1:
                raise ValueError(f"{path} frame {index}: need exactly one live subject")
            if origin is None:
                origin = actor["ground"]
            body = measure.sample(dict(actor, ground=origin))
            if not body.any() or body[:, [0, -1]].any() or body[[0, -1], :].any():
                raise ValueError(f"{path} frame {index}: blank or cropped")
            yield np.packbits(body).tobytes()
            last = index
    if last != 179:
        raise ValueError("Incomplete source")


if __name__ == "__main__":
    cli = ArgumentParser()
    cli.add_argument("trace", type=Path)
    cli.add_argument("kind")
    cli.add_argument("start", type=int)
    args = cli.parse_args()
    for packed in sample_trace(args.trace, args.kind, args.start):
        sys.stdout.buffer.write(packed)
