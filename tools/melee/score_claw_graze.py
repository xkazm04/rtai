"""Score ten move_measure traces using the 04a geometry and optional observed reactions."""
import argparse
from collections import defaultdict
from contextlib import nullcontext
import json
from pathlib import Path
import sys
from zipfile import Path as ZipPath, ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "evidence/n33-fight/04-moves"))
from score_streets import counts, swing_score


def reaction_end(states, hit, target, families):
    """Follow the pose that started on the contact tick, through its last sampled tick."""
    key = str(target)
    first = states.get(hit, {}).get(key)
    if not first or first[0] not in families:
        return hit
    prior = states.get(hit - 1, {}).get(key)
    if prior and prior[0] == first[0] and prior[1] <= first[1]:
        return hit  # This family was already playing and its clock did not restart.
    end, elapsed = hit, first[1]
    while pose := states.get(end + 1, {}).get(key):
        if pose[0] != first[0] or pose[1] < elapsed:
            break
        end += 1
        elapsed = pose[1]
    return end


def reaction_misses(swing, scored):
    if any("reactions" not in frame for frame in swing["frames"]):
        raise ValueError("--reaction-window requires move_measure traces with frames[].reactions")
    states = {frame["tick"]: frame["reactions"] for frame in swing["frames"]}
    contacts = defaultdict(set)
    for event in swing["events"]:
        contacts[event["tick"], event["id"]].add(event["event"])
    windows = defaultdict(list)
    for (hit, who), events in contacts.items():
        if "melee_shield_block" in events:
            families = {"shield", "flinch", "stagger"}
        elif {"hits_melee", "sweep_struck", "kill", swing["weapon"]}.intersection(events):
            families = {"flinch", "stagger"}
        else:
            continue
        end = reaction_end(states, hit, who, families)
        windows[who].append((hit - 4, end))
    return [miss for miss in scored["misses"]
            if not any(lo <= miss["tick"] <= hi for lo, hi in windows[miss["target"]])]


def score(directory, use_reactions):
    swings, remaining, commits = [], [], set()
    for seed in range(1, 11):
        doc = json.loads((directory / f"seed_{seed:02}.json").read_text(encoding="utf-8"))
        if doc["seed"] != seed or doc["wave_reached"] != 3:
            raise ValueError(f"incomplete wave-three trace for seed {seed}")
        commits.add(doc["measured_commit"])
        for swing in doc["swings"]:
            if swing["weapon"] != "claw":
                continue
            scored = swing_score(swing, seed)
            swings.append(scored)
            if use_reactions:
                misses = reaction_misses(swing, scored)
                if misses:
                    remaining.append({"seed": seed, "wave": swing["wave"], "start": swing["start"],
                                      "target_ticks": [[m["target"], m["tick"]] for m in misses]})
    if len(commits) != 1:
        raise ValueError("the ten traces must share their measured commit")
    result = {"measured_commit": commits.pop(), "within_3": counts(swings)}
    if use_reactions:
        result["reaction_window"] = {
            "untouched_entire_swing": result["within_3"]["untouched_entire_swing"],
            "unanswered_swings": len(remaining),
            "unanswered_ticks": sum(len({t for _, t in s["target_ticks"]}) for s in remaining),
            "remaining": remaining,
        }
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("traces", type=Path, help="seed_01..10.json directory or ZIP")
    parser.add_argument("--reaction-window", action="store_true",
                        help="also credit the same swing's hit or block through its observed reaction")
    args = parser.parse_args()
    with ZipFile(args.traces) if args.traces.is_file() else nullcontext() as archive:
        print(json.dumps(score(ZipPath(archive) if archive else args.traces, args.reaction_window),
                         indent=2))
