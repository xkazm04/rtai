"""Measure the existing street fall drawings. Never read a GPU texture on the lethal tick.

The first pair is the centre of visible ink, the other four values bound the central 94%
on each axis. Store cell-local coordinates before mirroring. The game already owns the
anchor, pitch, fitted scale and which way the actor faces. No images are changed.

python tools/art/finale_registration.py [--check]
"""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2] / "project"
TABLE = ROOT / "data/tables/finale_registration.json"
CAST = ("contractor", "rocket_trooper", "robot_thug", "robot_gunner", "shield_robot")
POLICE = {"patrol_cop": "cop_patrol", "riot_cop": "cop_riot", "swat": "swat"}
NEW = ("pouncer", "winch", "lobber", "snapper")


def sheets(root):
    cast = json.loads((root / "data/tables/cast_cards.json").read_text(encoding="utf-8"))["archetypes"]
    for pitch in ("p55", "p70"):
        folder = root / "features/characters/art/view" / pitch
        for actor in CAST:
            yield f"{actor}_{pitch}", folder / cast[actor][pitch]["fall"], 3
        for actor, name in POLICE.items():
            suffix = "long" if pitch == "p55" else "between"
            yield f"{actor}_{pitch}", folder / f"{name}_{suffix}_fall.png", 3 if pitch == "p55" else 5
    for actor in NEW:
        yield actor, root / f"features/combat/foes/art/{actor}_down.png", 4


def bounds(samples):
    ordered = np.sort(samples)
    trim = len(samples) * 3 // 100
    return int(ordered[trim]), int(ordered[-trim - 1]) + 1


def measure(path, rows):
    with Image.open(path) as im:
        alpha = np.asarray(im.convert("RGBA").getchannel("A"))
    h, w = alpha.shape
    if w % 5 or h % rows:
        raise ValueError(f"{path} is not a five-facing sheet of {rows} rows")
    cells = alpha.reshape(rows, h // rows, 5, w // 5).transpose(0, 2, 1, 3)
    result = []
    for row in cells:
        for cell in row:
            y, x = np.where(cell > 100)
            if not len(x):
                raise ValueError(f"empty pose in {path}")
            left, right = bounds(x)
            top, bottom = bounds(y)
            result.append([round(x.mean() + 0.5), round(y.mean() + 0.5), left, top, right, bottom])
    return result


def generate(root):
    table = {}
    for key, path, rows in sheets(root):
        table[key] = {"id": key, "sheet": path.name, "cells": measure(path, rows)}
    return {"schema": "gtai.finale_registration/1", "sheets": table}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = json.dumps(generate(ROOT), sort_keys=True, indent=2) + "\n"
    if args.check:
        if not TABLE.is_file() or TABLE.read_text(encoding="utf-8") != content:
            raise SystemExit("stale registration: run python tools/art/finale_registration.py")
    else:
        TABLE.write_text(content, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
