"""Count control swings that even an optimally timed legal graze cannot answer within ±3."""
import json
import math
from collections import Counter, defaultdict
from pathlib import Path
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
HITS = {"sweep_struck", "kill", "hits_melee", "melee_shield_block"}


def eligible_ticks(swing):
    prior_hits = {(e["id"], e["tick"]) for e in swing["events"] if e["event"] in HITS}
    eligible = defaultdict(dict)
    # Collision precedes movement and posing. Use the last positions with this cut's aim.
    for prev, cut in zip(swing["frames"], swing["frames"][1:]):
        if not cut["cut"]:
            continue
        lo, hi = sorted(cut["span"])
        for who, _, radius, pos in prev["targets"]:
            dx, dy = (p - r for p, r in zip(pos, prev["rivet"]))
            distance = math.hypot(dx, dy)
            if distance <= 1.4 + radius or any(i == who and t < cut["tick"] for i, t in prior_hits):
                continue
            offset = math.remainder(math.atan2(dy, dx) - cut["yaw"] - (lo + hi) / 2, math.tau)
            if abs(offset) <= (hi - lo) / 2 + math.asin(radius / distance):
                eligible[who][cut["tick"]] = distance - radius
    return eligible


def score(swing, control, totals):
    eligible = eligible_ticks(swing)
    predicted = {(who, min(t for t, d in times.items() if d <= 2.0))
                 for who, times in eligible.items() if any(d <= 2.0 for d in times.values())}
    actual = {(e["id"], e["tick"]) for e in swing["events"] if e["event"] == "graze"}
    assert predicted == actual, (swing["wave"], swing["start"])
    totals["verified grazes"] += len(actual)
    missed = defaultdict(list)
    for overlap in control["misses"]:
        missed[overlap["target"]].append(overlap["tick"])
    for reach in (2.0, math.inf):
        fails = any(not any(d <= reach and all(abs(t - q) <= 3 for q in overlaps)
                            for t, d in eligible[who].items()) for who, overlaps in missed.items())
        totals[f"swings with no event within ±3 even with ideal timing, reach {reach}"] += fails


if __name__ == "__main__":
    scores = json.loads((HERE.parent / "04g/score.json").read_text())
    control = {(s["seed"], s["start"]): s for s in scores["swings"]}
    totals = Counter()
    with ZipFile(HERE / "raw.zip") as archive:
        for seed in range(1, 11):
            for swing in json.loads(archive.read(f"seed_{seed:02d}.json"))["swings"]:
                score(swing, control[seed, swing["start"]], totals)
    for label, n in totals.items():
        print(f"{label}: {n}")
