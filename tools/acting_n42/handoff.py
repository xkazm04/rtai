"""Audit the acting_lab cut side by side with the post-draw finale probe.

The runner adds .death records to the normal movie.jsonl stream. Compare final
living frame, first body and next frame. The flat fallback already begins to
move on frame one, so report its motion separately from the retained cards.
"""
from argparse import ArgumentParser
from collections import Counter
import csv
import json
import math
from pathlib import Path


# At 32 px/m the threshold is three metres from the simulated ground point.
# Flag a detached endpoint independently of copying that part successfully.
MAX_REACH_PX = 96


def frames(path, first, last):
    with path.open(encoding="utf-8") as file:
        for line in file:
            item = json.loads(line)
            if first <= item.get("frame", -1) <= last:
                yield item
            if item.get("frame") == last:
                break


def cell(card):
    x, y, cols, _ = card["cell"]
    return y * cols + x


def footprint(sprite):
    return (sprite["sheet"], sprite["cell"], sprite["mirror"], tuple(sprite["offset"]))


def match_parts(before, after):
    """Count every print, including the rim. Godot renames same-name halos when reparenting."""
    if not before or Counter(map(footprint, before)) != Counter(map(footprint, after)):
        return False, []
    copies = list(after)
    pairs = []
    # Match the named parts first. Same-name outlines use the nearest remaining
    # identical drawing. A derived position is not a proof of rig joint ownership.
    for spr in sorted(before, key=lambda x: x["name"] == "halo"):
        choices = [s for s in copies if footprint(s) == footprint(spr)]
        target = spr["name"].replace("@", "_")
        other = min(choices, key=lambda s: (spr["name"] != "halo" and s["name"] != target,
                                            math.dist(spr["xf"][4:], s["xf"][4:])))
        copies.remove(other)
        pairs.append((spr["xf"], other["xf"]))
    return not copies, pairs


def match_body(old, source, death):
    """Return copy identity and actual transform deltas apart from that identity."""
    fall = death.get("finale")
    if fall is not None:
        same = (fall["sheet"] == Path(old["sheet"]).name and fall["cell"] == cell(old)
                and fall["mirror"] == old["flip"][0] and old["offset"] == death["offset"]
                and old.get("region") == death.get("region") and fall["visible"] == 1)
        return "card", same, [(old["xf"], death["xf"])]
    flat = death["human"] + death["machine"]
    if "sheet" in old:
        expected = (old["sheet"], cell(old), old["flip"][0], tuple(old["offset"]))
        same = len(flat) == 1 and footprint(flat[0]) == expected
        return "flat card", same, [(old["xf"], flat[0]["xf"])] if flat else []
    same, pairs = match_parts(source["live"], flat)
    return "flat parts", same, pairs


def failures(row):
    issues = []
    if not row["parts_ok"]:
        issues.append("limb")
    if not row["owners_ok"]:
        issues.append("ownership")
    if not row["events_ok"]:
        issues.append("events")
    if not row["copy_ok"]:
        issues.append("identity")
    if row["mode"] == "card" and (row["origin_px"] > .01 or row["basis"] > .0001):
        issues.append("retention")
    return "+".join(issues) or "ok"


def audit(path):
    with path.open(encoding="utf-8") as file:
        header = json.loads(next(file))
        cut = next(v["frame"] for v in map(json.loads, file)
                   if all(a["hp"] <= 0 for a in v["actors"]))
    live, first, second = frames(path, cut - 1, cut + 1)
    probe = Path(str(path) + ".death")
    before, during, after = frames(probe, cut - 1, cut + 1)
    for a, b in zip([live, first, second], [before, during, after]):
        if a["tick"] != b["tick"] or a["frame"] != b["frame"]:
            raise ValueError(f"{path}: observers out of phase")
    for group in zip(*(data["actors"] for data in (live, first, second, before, during, after)),
                     strict=True):
        old, hit, following, source, death, next_pose = group
        if len({a["id"] for a in group}) != 1:
            raise ValueError(f"{path}: changed actor ID")
        mode, same, pairs = match_body(old, source, death)
        owners_ok = old["owners"] == 1 and old["hp"] > 0
        for actor, record in ((hit, death), (following, next_pose)):
            # One holder with many sprites is a single owner, e.g. turret and base.
            owners = actor["owners"] + int(bool(record["human"])) + int(bool(record["machine"]))
            owners_ok &= owners == 1 and actor["owners"] == 0
            if "finale" in record:
                owners_ok &= record["finale"]["visible"] == 1
        ends = old.get("parts", [])
        reach = max((math.dist(old["ground"], p) for p in ends if p), default=0)
        status = {
            "build": header["build"], "pitch": header["pitch"], "clip": path.with_suffix(".mp4").name,
            "cut": cut, "id": old["id"], "kind": old["kind"], "mode": mode,
            "route": death["sig"] or death["fx"], "visible_parts": len(pairs),
            "events_ok": [v["events"] for v in (source, death, next_pose)] == [0, 1, 1],
            "owners_ok": owners_ok, "copy_ok": same,
            "reach_px": round(reach, 6),
            "parts_ok": "sheet" in old or (len(ends) == 4 and all(ends) and reach <= MAX_REACH_PX),
            "origin_px": round(max((math.dist(a[4:], b[4:]) for a, b in pairs), default=0), 6),
            "basis": round(max((math.dist(a[:4], b[:4]) for a, b in pairs), default=0), 8),
            "ground_px": round(math.dist(old["ground"], hit["ground"]), 6),
        }
        status["status"] = failures(status)
        yield status


if __name__ == "__main__":
    cli = ArgumentParser(description=__doc__)
    cli.add_argument("folder", type=Path)
    args = cli.parse_args()
    reports = [row for trace in sorted(args.folder.glob("*.jsonl.death"))
               if trace.with_suffix("").with_suffix(".mp4").exists()
               for row in audit(trace.with_suffix(""))]
    if not reports:
        raise ValueError("No complete movies with death records")
    with (args.folder / "transitions.csv").open("w", newline="", encoding="utf-8") as out:
        writer = csv.DictWriter(out, list(reports[0]))
        writer.writeheader()
        writer.writerows(reports)
    for mode in sorted(set(r["mode"] for r in reports)):
        group = [r for r in reports if r["mode"] == mode]
        print(mode, dict(Counter(r["status"] for r in group)),
              "max px", max(r["origin_px"] for r in group))
    if any(r["status"] != "ok" for r in reports):
        raise SystemExit(1)
