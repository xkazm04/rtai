"""Check a before/after pair without treating a pose sheet as a game trace.

python -I tools/acting_n42/pair.py before.jsonl after.jsonl [--from-tick=8830] [--out=pair.json]
For staged takes --frames caps the sample to encoded frames, excluding the drain.
All ticks are arena ticks. Counts marked onscreen use the card pivot, not visibility
through the scenery. A painted release is a specific cell in two known four-row sheets.
"""
from argparse import ArgumentParser
from collections import Counter, defaultdict
from hashlib import sha256
from itertools import zip_longest
from pathlib import Path
import json


LEADS = ("patrol_cop", "contractor", "robot_thug", "robot_gunner")
RELEASE = ("contractor", "robot_gunner")
LAB_SCHEMA = "gtai.acting-lab/1"


def events(path, start, frames):
    with path.open(encoding="utf-8") as trace:
        first = json.loads(next(trace))
        staged = first.get("schema") == LAB_SCHEMA
        if not staged:
            if "arena" not in first:
                raise ValueError(f"{path}: unknown trace")
            trace.seek(0)
        count = 0
        for line in trace:
            sample = json.loads(line)
            if sample["tick"] < start:
                continue
            if frames is not None and count == frames:
                break
            yield staged, sample
            count += 1


def signature(staged, data):
    if staged:
        names = ("id", "kind", "ground", "facing", "hp", "hurt", "tell", "shot")
        actors = [[a[k] for k in names] for a in data["actors"]]
        return [data["frame"], data["tick"], data["cam"], actors]
    state = {k: v for k, v in data.items() if k != "actors"}
    state["actors"] = [{k: v for k, v in a.items() if k not in ("card", "rig", "wreck")}
                       for a in data["actors"]]
    return state


class CueAudit:
    def __init__(self):
        self.stats = defaultdict(Counter)
        self.events = defaultdict(list)
        self.last = {}

    def record(self, staged, tick, frame, actor):
        kind = actor["kind"]
        if actor["hp"] <= 0 or kind not in LEADS:
            return
        stats = self.stats[kind]
        stats["living_frames"] += 1
        card = actor if staged else actor.get("card", {})
        if "cell" not in card:
            stats["without_card"] += 1
            return
        ident = (actor["id"], kind)
        if self.last.get(ident) == tick:
            return
        self.last[ident] = tick
        x, y = card["xf"][4:]
        if not (40 < x < 1240 and 80 < y < 690):
            return
        stats["onscreen_ticks"] += 1
        row = card["cell"][1]
        attack = card["sheet" if staged else "path"].endswith(kind + "_attack.png")
        if kind in RELEASE:
            painted = attack and row == 1
            if not staged and "shot_tick" not in actor and "state" not in actor:
                # A new wave can draw a card before the first AI update.
                stats["without_intent"] += 1
                stats["unscored_release"] += int(painted)
                return
            fired = actor["shot" if staged else "shot_tick"] == tick
            stats["shot"] += int(fired)
            stats["aligned"] += int(fired and painted)
            stats["off_tick"] += int(painted and not fired)
            if fired or painted:
                self.events[kind].append([actor["id"], tick, frame, row if attack else -1, fired])
        if kind == "robot_thug" and staged:
            # The second attack is explicitly interrupted on local frame 121.
            if 121 <= frame % 180 < 140 and attack and row in (1, 2):
                stats["thrust_after_cancel"] += 1

    def summary(self):
        return {"counts": self.stats, "id_tick_frame_row_fired": self.events}



def compare(before, after, start=0, frames=None):
    a, b = CueAudit(), CueAudit()
    digest = sha256()
    left = events(before, start, frames)
    right = events(after, start, frames)
    total = excluded = 0
    for i, (old, new) in enumerate(zip_longest(left, right)):
        if old is None or new is None or old[0] != new[0]:
            raise ValueError(f"source mismatch at pair frame {i}")
        sig = signature(*old)
        if sig != signature(*new):
            raise ValueError(f"simulation differs on pair frame {i}, tick {old[1]['tick']}")
        digest.update(json.dumps(sig, separators=(",", ":"), sort_keys=True).encode())
        staged, sample = old
        total += 1
        if not staged and sample["wave"] % 5 == 0:
            excluded += 1
            if old != new:
                raise ValueError(f"visual changed during idle or boss wave at {i}")
            continue
        tick = sample["tick" if staged else "arena"]
        for audit, (_, row) in ((a, old), (b, new)):
            for actor in row["actors"]:
                audit.record(staged, tick, row["frame"], actor)
    if total == 0 or (frames is not None and total != frames):
        raise ValueError(f"unexpected length: {total}")
    return {"schema": "gtai.acting-pair/1", "staged": staged, "from_tick": start, "count": total,
            "excluded_frames": excluded, "matched_digest": digest.hexdigest(),
            "before": a.summary(), "after": b.summary()}


if __name__ == "__main__":
    cli = ArgumentParser(description=__doc__)
    cli.add_argument("before", type=Path)
    cli.add_argument("after", type=Path)
    cli.add_argument("--from-tick", type=int, default=0)
    cli.add_argument("--frames", type=int)
    cli.add_argument("--out", type=Path)
    args = cli.parse_args()
    pair = compare(args.before, args.after, args.from_tick, args.frames)
    report = json.dumps(pair, indent=2, sort_keys=True) + "\n"
    if args.out:
        args.out.write_text(report, encoding="utf-8")
    else:
        print(report, end="")
