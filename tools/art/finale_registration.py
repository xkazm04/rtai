"""Measure the existing street fall drawings. Never read a GPU texture on the lethal tick.

The first pair follows the visible body. The other four values bound the central 94%
on each axis. Store cell-local coordinates before mirroring. The game already owns the
anchor, pitch, fitted scale and which way the actor faces. No images are changed.

python tools/art/finale_registration.py [--check]
"""
import argparse
import json
from pathlib import Path

import cv2 as cv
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
            # Keep tracking the chassis or jacket after the shield or pack comes
            # loose. Both pieces still contribute to the footprint for street placement.
            if ((path.name == "shield_robot_fall.png" and len(result) >= 10)
                    or (path.name.startswith("rocket_trooper_") and len(result) >= 5
                        and path.name.endswith(("_fall.png", "_blowback.png", "_snap.png",
                                                "_burst.png", "_stitch.png", "_shred.png")))):
                _, labels, stats, _ = cv.connectedComponentsWithStats((cell > 100).astype(np.uint8))
                y, x = np.where(labels == 1 + np.argmax(stats[1:, cv.CC_STAT_AREA]))
            result.append([round(x.mean() + 0.5), round(y.mean() + 0.5), left, top, right, bottom])
    return result


def signature_poses(actor, path):
    """Use only the grids bound to this victim and angle, with their actual row counts."""
    rows = json.loads((ROOT / "data/tables/signature_kills.json").read_text(encoding="utf-8"))
    cards = {"patrol_cop": "cop/head_cap", "riot_cop": "cop/head_helmet", "swat": "cop/head_swat"}
    for row in rows["kills"]:
        patch = row.get("variants", {}).get(actor, {})
        # SignatureKillTable.variant_data inherits the grids for timing-only overrides.
        cells = patch.get("cells", {})
        if "grids" not in cells:
            cells = {**row.get("cells", {}), **cells}
        grids = cells.get("grids", {}).get(path.parent.name, {})
        name = grids.get(cards.get(actor, "*"), grids.get("*"))
        if name and not name.endswith("_fall.png"):
            yield path.with_name(name), len(cells["at"])


def starts(actor, path):
    """Ink centres of live poses with the largest differences in reach and weight."""
    if actor in NEW:
        yield path.with_name(f"{actor}.png"), 8
        return
    if actor in POLICE and path.parent.name == "p55":
        # StreetWalkerHit.GRIDS uses the same recoil sheet at both street pitches.
        yield path.parent.parent / "p70" / f"{POLICE[actor]}_hit.png", 1
    if actor == "patrol_cop":
        # The held side view uses the four-row walk at rest.
        yield path.with_name("cop_patrol_planted_armed_walk.png"), 4
    if actor == "contractor":
        yield path.with_name("contractor_cast_hit.png"), 1
    name = POLICE.get(actor, actor)
    for suffix, rows in (("attack", 4), ("brace", 4), ("hit", 1), ("block_hit", 1), ("flinch_hit", 1),
                         ("planted8_armed_walk", 8), ("planted8_armed_run", 8)):
        source = path.with_name(f"{name}_{suffix}.png")
        if source.exists():
            yield source, rows
    if actor == "shield_robot":
        yield path.with_name("shield_robot_armed_walk.png"), 4


def generate(root):
    table = {}
    for key, path, rows in sheets(root):
        actor = key.removesuffix("_p55").removesuffix("_p70")
        if actor in POLICE or actor in ("contractor", "rocket_trooper"):
            for grid, count in signature_poses(actor, path):
                name = f"{path.parent.name}_{grid.stem}"
                table[name] = {"id": name, "sheet": grid.name, "cells": measure(grid, count), "starts": {}}
        poses = {}
        for source, count in starts(actor, path):
            poses[source.name] = [v for cell in measure(source, count) for v in cell[:2]]
        table[key] = {"id": key, "sheet": path.name, "cells": measure(path, rows), "starts": poses}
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
