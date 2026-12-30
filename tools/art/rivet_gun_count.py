"""n45 guns-all: what goes wrong with each weapon in Rivet's hand, from the logs of dev/rivet_motion/gun_street.tscn and
gun_boss.tscn (GunLog).

usage: python -W ignore tools/art/rivet_gun_count.py <folder of .tsv> [--where=<weapon>]

A line a weapon; ticks in which he rolls, is hurt or dies do not count. bare: drawn from a sheet without the weapon
(a loose gun is laid on him). empty / two: the weapon is out and nobody draws it / the figure and a loose part both do (in a guard the pose has bare claws, so there it is right).
jump: the helmet moves more than JUMP m against his place in one tick; kick: the same on the tick
of a round, which is the recoil's own snap. turn: the drawing turns two facings or more in one
tick while the aim's facing stays. size: ticks whose helmet is over SIZE off his bare run's. shots, none: rounds that
left, and those with no drawn muzzle. off: rounds whose muzzle lies less than BEHIND m before his chest along
the aim (beside him or at his back). --where prints the tick and the two sheets of every jump, turn and bad shot.
"""

import csv
import json
import pickle
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from functools import cache
from pathlib import Path

import numpy as np
from PIL import Image

import rivet_hips as hips
import rivet_paint_band as band
import rivet_size_sheet as sizes

PX_PER_M, JUMP, SIZE, BEHIND = 32.0, 0.25, 0.06, 0.1
PLAYER = json.loads((hips.ROOT / "project/data/tables/player_scale.json").read_text(encoding="utf-8"))["k"]
CACHE = hips.ROOT / "build/guns/helmets.pickle"  # read once; delete it when a sheet changes
OUT = set("rhd")  # a roll, a hit and a death are their own drawings
BASE = [2, 1, 0, 7, 6, 3, 4, 5]
EQ = [2, 1, 0, 7, 6, 0, 2, 2]
DIAG = [1, 7, 3, 5]
KEYS = {"assault-rifle": "assault_rifle"}


@cache
def sheet(name: str) -> np.ndarray:
    at = hips.ROOT / name.replace("res:/", "project", 1) if name.startswith("res:") else hips.ART / name
    return np.asarray(Image.open(at).convert("RGBA"))


def cell(name: str, frame: int, cols: int, rows: int) -> np.ndarray:
    im = sheet(name)
    h, w = im.shape[0] // rows, im.shape[1] // cols
    y, x = divmod(frame, cols)
    return im[y * h : (y + 1) * h, x * w : (x + 1) * w]


def read(job: tuple) -> tuple:
    """Middle, width (0 = not to be read) and top of the helmet, texels."""
    name, frame, cols, rows = job
    a, art = cell(name, frame, cols, rows), "p55" if "p55/" in name else "p70"
    x, wide, top = band.helmet(a, art)
    stem = name.removesuffix(".png").removesuffix("_paint").removesuffix("_noflash")
    row = next((sizes.SHEETS[n] for n in (stem, stem.replace("stand/", "")) if n in sizes.SHEETS), {})
    res = 1.5 if rows > 1 else hips.density(stem.replace("stand/", "").replace("_body", ""), 1)
    told = float(np.median(run(art))) * row.get("size", 1.0) * res
    got, on = hips.girth(a, 0.82 * told, 1.18 * told)
    return x, (got if on > hips.SURE else 0.0), top


@cache
def run(art: str) -> list:
    return hips.run_girths(art)


def face(r: dict) -> int:
    name, col, row = Path(r["sheet"]).stem, r["frame"] % r["cols"], r["frame"] // r["cols"]
    if r["rows"] == 8:
        return BASE[row]
    out = -1
    if "_left" in name:
        return [3, 4, 5][col % 3] if r["cols"] == 3 else 4
    if "_diag" in name:
        out = DIAG[col % 4]
    elif "rivet_eq_" in name and r["cols"] == 8:
        out = EQ[col]
    elif "rivet_frames" in name and col < 8:
        out = BASE[col]
    return (4 - out) % 8 if r["flip"] and out >= 0 else out


def load(path: Path) -> list:
    with open(path, encoding="utf-8") as f:
        rows = [r for r in csv.DictReader(f, delimiter="\t") if r["art"]]
    words = {"want", "sim", "shown", "sheet", "busy", "art"}
    whole = {"tick", "frame", "cols", "rows", "flip", "oct", "owns", "loose", "shots", "age", "state"}
    return [{k: v if k in words else int(v) if k in whole else float(v) for k, v in r.items()} for r in rows]


def crown(r: dict, seen: dict) -> np.ndarray:
    """The helmet's top on the screen against his place in the world, metres."""
    x, _, top = seen[ident(r)]
    w = sheet(r["sheet"]).shape[1] // r["cols"]
    at = np.array([r["ox"] + (w - x if r["flip"] else x), r["oy"] + top])
    at[1] = at[1] * r["press"] if at[1] >= r["neck"] and r["press"] < 1 else at[1] + r["neck"] * (r["press"] - 1)
    at = at * (r["sx"], r["sy"])
    c, s = np.cos(r["rot"]), np.sin(r["rot"])
    return (np.array([at[0] * c - at[1] * s, at[0] * s + at[1] * c]) + (r["dx"], r["dy"])) / PX_PER_M


def ident(r: dict) -> tuple:
    return r["sheet"], r["frame"], r["cols"], r["rows"]


def count(rows: list, seen: dict, unit: dict, tell: list) -> Counter:
    c = Counter(ticks=len(rows))
    shot = rows[0]["shots"]
    for a, b in zip(rows, rows[1:]):
        free = b["shown"] and not OUT & set(b["busy"])
        c["held"] += b["sim"] == b["want"]
        if free:
            key = KEYS.get(b["shown"], b["shown"])
            c["out"] += 1
            c["bare"] += key not in b["sheet"]
            c["empty"] += not b["owns"] and not b["loose"]
            c["two"] += b["owns"] and b["loose"] and "g" not in b["busy"]
            wide = seen[ident(b)][1] * b["sx"] / unit[b["art"]]
            c["read"] += wide > 0
            c["size"] += wide > 0 and abs(wide - 1) > SIZE
        if b["shots"] > shot:
            shot = b["shots"]
            c["shots"] += 1
            bad = muzzle(b, seen)
            c[bad] += 1
            if bad:
                tell.append((b["tick"], bad, b["sheet"], b["frame"], b["aim"]))
        if not free or OUT & set(a["busy"]) or a["sheet"][:3] != b["sheet"][:3]:
            continue
        far = float(np.hypot(*(crown(b, seen) - crown(a, seen))))
        if far > JUMP and 0 <= b["age"] <= 2 and not 0 <= a["age"] <= b["age"]:
            c["kick"] += 1
        elif far > JUMP:
            c["jump"] += 1
            tell.append((b["tick"], f"jump {far:.2f}", f"{a['sheet']}:{a['frame']}", f"{b['sheet']}:{b['frame']}", b["busy"]))
        f, g = face(a), face(b)
        if f >= 0 and g >= 0 and a["oct"] == b["oct"] and abs((g - f + 4) % 8 - 4) >= 2:
            c["turn"] += 1
            tell.append((b["tick"], f"turn {f}>{g}", f"{a['sheet']}:{a['frame']}", f"{b['sheet']}:{b['frame']}", b["busy"]))
    return c


def muzzle(b: dict, seen: dict) -> str:
    if not np.isfinite(b["mx"]):
        return "none"
    if not np.isfinite(b["aim"]):
        return ""
    head = crown(b, seen)
    chest = np.array([head[0], head[1] * 0.6])
    way = np.array([np.cos(np.radians(b["aim"])), np.sin(np.radians(b["aim"]))])
    to = np.array([b["mx"], b["my"]]) / PX_PER_M - chest
    return "off" if to @ way < BEHIND else ""


def main() -> None:
    folder = Path(sys.argv[1])
    where = next((a.split("=")[1] for a in sys.argv if a.startswith("--where=")), "")
    fights = {p.stem: load(p) for p in sorted(folder.glob("*.tsv")) if where in ("", p.stem)}
    jobs = sorted({ident(r) for rows in fights.values() for r in rows if r["shown"]} | {ident(r) for rows in fights.values() for r in rows})
    kept = pickle.loads(CACHE.read_bytes()) if CACHE.exists() else {}
    new = [j for j in jobs if j not in kept]
    with ProcessPoolExecutor(4) as pool:
        kept |= dict(zip(new, pool.map(read, new, chunksize=8)))
    CACHE.parent.mkdir(parents=True, exist_ok=True)
    CACHE.write_bytes(pickle.dumps(kept))
    seen = kept
    unit = {}
    for art, k in (("p70", 1.65), ("p55", 1.95)):
        unit[art] = float(np.median(run(art))) * k * PX_PER_M / 110 * PLAYER
    heads = ("held", "out", "bare", "empty", "two", "jump", "kick", "turn", "size", "shots", "none", "off")
    print(f"{folder.name:16}" + "".join(f"{h:>7}" for h in heads))
    for gun, rows in fights.items():
        tell = []
        c = count(rows, seen, unit, tell)
        print(f"{gun:16}" + "".join(f"{c[h]:7}" for h in heads))
        for line in tell if where else []:
            print("  ", *line)


if __name__ == "__main__":
    main()
