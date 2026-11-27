"""04b: the katana phase row from a move_measure phase_ticks.json, and every other move's cells.

python phase_row.py <before phase_ticks.json> <after phase_ticks.json>
Anticipation = ticks before the drawn contact that are off the rest pose; drawn contact = first
tick drawing the cut (the thrust strip, or the equipped strip's strike cell 5/6); sim contact =
first nominal_contact tick; follow = the lunge's last moving tick - drawn contact (04a's katana
rule, floored at 0) and the cut cell's ticks; recovery = first rest tick - max(lunge end, last cut
tick) - 1 ... as 04a: rest - forward end; longest hold = the longest run of one (texture, frame)
between the forward end and the rest tick; rest = 04a's rest rule.
"""
import json
import sys


def rest_pose(row, idle):
    return (all(row[k] == idle[k] for k in ("texture", "frame", "rotation", "origin32"))
            and not any(row.get(k) for k in ("swipe", "smear", "held", "spin_whirl_m")))


def cut(row):
    return row["texture"].endswith("_thrust.png") or (
        row["texture"] == "rivet_eq_katana.png" and row["frame"] in (5, 6))


def katana_row(rows):
    idle, active = rows[0], rows[1:]
    rest = 1 + max(r["t"] for r in active if not rest_pose(r, idle))
    contact = next(r["t"] for r in active if cut(r))
    antic = sum(1 for r in active if r["t"] < contact and not rest_pose(r, idle))
    sim = next(r["t"] for r in active if r["nominal_contact"])
    lunge_end = max(r["t"] for r, p in zip(active, rows) if r["ground_m"] != p["ground_m"])
    cut_ticks = [r["t"] for r in active if cut(r)]
    fwd = max(lunge_end, contact)
    hold, run, last = 0, 0, None
    for r in active:
        if not fwd < r["t"] < rest:
            continue
        key = (r["texture"], r["frame"])
        run = run + 1 if key == last else 1
        last = key
        hold = max(hold, run)
    cells = []
    for r in active[: rest + 1]:
        key = [r["texture"].removeprefix("rivet_eq_katana").removesuffix(".png") or "eq", r["frame"]]
        if not cells or cells[-1][1:] != key:
            cells.append([r["t"], *key])
    return {"anticipation": antic, "drawn_contact": contact, "sim_contact": sim,
            "follow_lunge": max(lunge_end - contact, 0), "cut_cell_ticks": len(cut_ticks),
            "recovery": rest - fwd, "longest_recovery_hold": hold, "rest": rest, "cells": cells}


def transitions(rows):
    out = []
    for r in rows:
        key = [r["texture"], r["frame"]]
        if not out or out[-1][1:] != key:
            out.append([r["t"], *key])
    return out


def main():
    before = json.load(open(sys.argv[1]))["moves"]
    after = json.load(open(sys.argv[2]))["moves"]
    print(json.dumps({"before": katana_row(before["katana"]), "after": katana_row(after["katana"])}, indent=1))
    for name in sorted(before):
        if name == "katana" or name not in after:
            continue
        same = transitions(before[name]) == transitions(after[name])
        print(f"{name}: cells {'unchanged' if same else 'CHANGED'}")
        if not same:
            print("  before", transitions(before[name]))
            print("  after ", transitions(after[name]))


if __name__ == "__main__":
    main()
