"""From this directory run python score_streets.py [directory containing seed_01..10.json]."""
import json
import math
import sys
from collections import defaultdict
from pathlib import Path

from score_geometry import DrawnWeapon, HERE

MELEE = ("claw", "katana", "electro_baton", "plasma_sword", "chainsaw")


def off_arc(frame, body, cut):
    dx, dy = (a - b for a, b in zip(body, frame["rivet"]))
    angle = math.atan2(dy, dx) - cut["yaw"]
    lo, hi = sorted(cut["span"])
    mid = (lo + hi) * .5
    delta = math.remainder(angle - mid, 2 * math.pi)
    return max(0, math.degrees(abs(delta) - (hi - lo) * .5))


def swing_score(swing, seed):
    contacts = defaultdict(dict)
    for event in swing["events"]:
        key = (event["id"], event["tick"])
        contacts[key].setdefault(event["event"], event)
    hits, misses, overlap_ticks, never_ticks = [], [], set(), set()
    frames = swing["frames"]
    cuts = [f for f in frames if f["cut"]]
    attributed = defaultdict(list)
    for who, tick in contacts:
        attributed[who].append(tick)
    for frame in frames:
        tick = frame["tick"]
        weapon = DrawnWeapon(frame["layers"])
        for who, kind, radius, pos in frame["targets"]:
            gap = weapon.gap(pos, radius, frame["lift"])
            if gap is None or gap > 0 or any(abs(t - tick) <= 3 for t in attributed[who]):
                continue
            overlap_ticks.add(tick)
            if not attributed[who]:
                never_ticks.add(tick)
            cut = min(cuts, key=lambda f: abs(f["tick"] - tick)) if cuts else None
            misses.append({
                "tick": tick, "target": who, "kind": kind, "body_radius_m": radius,
                "distance_m": round(math.dist(frame["rivet"], pos), 4), "gap_m": round(gap, 4),
                "off_arc_deg": round(off_arc(frame, pos, cut), 2) if cut else None,
                "arc_tick": cut["tick"] if cut else None, "target_events": attributed[who],
                "cut": frame["cut"], "cell": frame["layers"].get("cell"),
            })
        for (who, time), group in contacts.items():
            if time != tick:
                continue
            e = group.get("hits_melee") or group.get("kill") or next(iter(group.values()))
            gap = weapon.gap(e["at"], e["r"], frame["lift"])
            hits.append({"tick": time, "target": who, "kind": e["kind"], "events": sorted(group),
                         "gap_m": round(gap, 4) if gap is not None else None,
                         "absent": gap is None, "beyond": gap is not None and gap > .5})
    return {
        "seed": seed, "wave": swing["wave"], "start": swing["start"], "weapon": swing["weapon"],
        "drawn_without_event_ticks": sorted(overlap_ticks), "never_hit_ticks": sorted(never_ticks),
        "misses": misses, "contacts": hits, "land_ticks": swing["land_ticks"],
    }


def counts(swings):
    hits = [h for swing in swings for h in swing["contacts"]]
    return {
        "swings": len(swings),
        "unanswered_within_3_swings": sum(bool(s["misses"]) for s in swings),
        "unanswered_within_3_ticks": sum(len(s["drawn_without_event_ticks"]) for s in swings),
        "untouched_entire_swing": sum(bool(s["never_hit_ticks"]) for s in swings),
        "untouched_entire_swing_ticks": sum(len(s["never_hit_ticks"]) for s in swings),
        "damaging_hits": sum("hits_melee" in h["events"] for h in hits),
        "damaging_hits_over_half_metre": sum(h["beyond"] and "hits_melee" in h["events"] for h in hits),
        "blocks": sum("melee_shield_block" in h["events"] for h in hits),
        "blocks_over_half_metre": sum(h["beyond"] and "melee_shield_block" in h["events"] for h in hits),
    }


def main(directory):
    records, seeds = [], []
    commits = set()
    for seed in range(1, 11):
        d = json.loads((directory / f"seed_{seed:02}.json").read_text())
        commits.add(d["measured_commit"])
        assert d["seed"] == seed and d["wave_reached"] == 3
        scored = [swing_score(swing, seed) for swing in d["swings"]]
        records.extend(scored)
        seeds.append({"seed": seed, "waves": d["wave_reached"], "last_tick": d["last_tick"],
                      "death": d.get("death"), **counts(scored)})
    assert len(commits) == 1
    by_weapon = {w: counts([s for s in records if s["weapon"] == w]) for w in MELEE}
    out = {"measured_commit": commits.pop(), "profile": "average", "pick": "random",
           "by_weapon": by_weapon, "seeds": seeds, "swings": records}
    (HERE / "pass_through.json").write_text(json.dumps(out, separators=(",", ":")) + "\n")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "raw")
