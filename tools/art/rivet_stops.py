"""Counts how Rivet stops, from the logs of dev/rivet_motion/stop_count.tscn (n45 stop-turn).

    python tools/art/rivet_stops.py <folder of .tsv> [<another folder>] [--same]

--same: do the first two folders hold the same fights? Place, pace, aim and gun on every tick.

A stop: he falls under SLOW m/s and is drawn standing before he is faster again. Held = a tick under
SLOW whose drawing has one leg out (no passing drawing). Snap = the drawn facing changes in one tick
although the aim's own facing did not. Ticks in which he hits, shoots, rolls, reloads or is hurt do not
count.
"""
import csv
import glob
import os
import sys
from collections import Counter

SLOW = 1.5
PASSING = {4: (1, 3), 8: (2, 6)}


def load(path):
    with open(path, encoding="utf-8") as f:
        rows = [r for r in csv.DictReader(f, delimiter="\t") if r["flip"]]  # a run cut short ends in half a line
    for r in rows:
        r["mps"] = float(r["mps"])
        for k in ("tick", "col", "row", "face", "oct", "cols"):
            r[k] = int(r[k])
        r["grid"] = r["strip"].startswith(("rivet_walk", "rivet_run"))
        r["run"] = r["strip"].startswith("rivet_run")
        r["out"] = r["grid"] and r["col"] not in PASSING[r["cols"]]
    return rows


def turn(a, b):
    return abs((b - a + 4) % 8 - 4)


def count(rows):
    c = Counter(ticks=len(rows))
    held = []
    stretch = 0
    slow_from = None
    for a, b in zip(rows, rows[1:]):
        free = a["busy"] == "-" and b["busy"] == "-"
        c["walk_ticks"] += b["grid"] and b["busy"] == "-"
        if a["mps"] >= SLOW > b["mps"]:
            slow_from = b["tick"]
        if b["mps"] >= SLOW:
            slow_from = None
        if slow_from is not None and a["grid"] and not b["grid"] and free:
            c["stops"] += 1
            c["stop_ticks"] += b["tick"] - slow_from
            c["stops_leg_out"] += a["out"]
            slow_from = None
        if b["mps"] < SLOW and b["busy"] == "-":
            c["slow_ticks"] += b["grid"]
            c["held"] += b["out"]
        same = b["out"] and b["mps"] < SLOW and b["busy"] == "-"
        if same and a["out"] and (a["col"], a["row"], a["strip"]) == (b["col"], b["row"], b["strip"]):
            stretch += 1
        else:
            if stretch:
                held.append(stretch)
            stretch = 1 if same else 0
        if free and a["face"] >= 0 and b["face"] >= 0 and a["oct"] == b["oct"]:
            d = turn(a["face"], b["face"])
            where = "stop" if a["grid"] and not b["grid"] else ("start" if b["grid"] and not a["grid"] else "walk")
            if d:
                c[f"snap{min(d, 2)}_{where}"] += 1
        if free and a["run"] and b["strip"].startswith("rivet_walk"):
            c["run_to_walk"] += 1
    c["held_over_10"] = sum(1 for h in held if h > 10)
    c["held_max"] = max(held, default=0)
    return c


KEYS = ["ticks", "walk_ticks", "stops", "stops_leg_out", "stop_ticks", "slow_ticks", "held", "held_over_10", "held_max",
        "snap1_stop", "snap2_stop", "snap1_start", "snap2_start", "snap1_walk", "snap2_walk", "run_to_walk"]


def same(a, b):
    """Prints, fight by fight, on how many ticks two folders' Rivet is the same man."""
    for path in sorted(glob.glob(os.path.join(a, "*.tsv"))):
        name = os.path.basename(path)
        one, two = load(path), load(os.path.join(b, name))
        n = min(len(one), len(two))
        off = sum(any(one[i][k] != two[i][k] for k in ("tick", "mps", "x", "y", "aim", "gun")) for i in range(n))
        print(f"same {name}: {n} ticks, {off} differ, lengths {len(one)} {len(two)}")


def main(argv):
    folders = [a for a in argv if not a.startswith("--")]
    for folder in folders:
        total = {}
        for path in sorted(glob.glob(os.path.join(folder, "*.tsv"))):
            name = os.path.basename(path)[:-4]
            rows = load(path)
            c = count(rows)
            gun = name.split("_")[0]
            t = total.setdefault(gun, Counter())
            longest = max(t["held_max"], c["held_max"])
            t.update(c)
            t["held_max"] = longest
            print(folder, name, " ".join(f"{k}={c[k]}" for k in KEYS), dict(Counter(r["gun"] or "bare" for r in rows)))
        for gun, c in total.items():
            print(f"== {folder} {gun}: " + " ".join(f"{k}={c[k]}" for k in KEYS))
    if "--same" in argv:
        same(*folders[:2])


if __name__ == "__main__":
    main(sys.argv[1:])
