"""g10: per p70 run sheet, per row/frame: lowest opaque pixel and lowest 'sole' (a flat run of
>= SOLE_W opaque texels in one row) against the floor line (cell bottom - PAD), in texels and in
screen px at 32 px/m (Rivet 1.65 m x PlayerScale 1.5 = 79.2 px per 110-space figure; grid
RES 1.5 -> 0.48 screen px per texel). Also RivetBob's code lift per frame (rivet_bob.json).
usage: python -I measure.py <repo> <out.json>"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

PAD = 2
RES = 1.5
SCREEN_PER_110 = 1.65 * 1.5 * 32.0 / 110.0
PX_PER_TEXEL = SCREEN_PER_110 / RES
SOLE_W = 12  # texels (~5.8 screen px): a boot sole's flat run
PLANTED = [0, 1, 2, 4, 5, 6]  # StrideMatch: contact 0/4, release 2/6, flight 3/7
BAR_PX = 4.0


def runs_max(row: np.ndarray) -> int:
    best = cur = 0
    for v in row:
        cur = cur + 1 if v else 0
        best = max(best, cur)
    return best


def bob_fit(row_tops, frame, cell_h, d):
    lift_max = d["lift_max_cell"]
    smin, smax, damp = d["stretch_min"], d["stretch_max"], d["damp_run"]
    hs = [cell_h - t for t in row_tops]
    lo = max(h * smin for h in hs)
    hi = min(h * smax + lift_max for h in hs)
    aim = (lo + hi) / 2 if lo > hi else min(max(sum(hs) / len(hs), lo), hi)
    at = hs[frame]
    goal = at + (aim - at) * damp
    k = min(max(goal / max(at, 1.0), smin), smax)
    return k, min(max(goal - at * k, 0.0), lift_max)


def measure(path: Path, bob: dict, bobd: dict) -> dict:
    im = np.asarray(Image.open(path).convert("RGBA"))
    a = im[:, :, 3] > 40
    cw, ch = a.shape[1] // 8, a.shape[0] // 8
    floor = ch - PAD  # first row below the floor line; lowest opaque row should be floor-1
    key = "p70/" + path.name
    cells = []
    for r in range(8):
        for c in range(8):
            m = a[r * ch : (r + 1) * ch, c * cw : (c + 1) * cw]
            ys = np.nonzero(m.any(1))[0]
            low = int(ys.max()) if len(ys) else -1
            sole = -1
            for y in range(ch - 1, -1, -1):
                if runs_max(m[y]) >= SOLE_W:
                    sole = y
                    break
            gap_low = floor - 1 - low
            gap_sole = floor - 1 - sole
            lift = 0.0
            if key in bob:
                _, lift = bob_fit(bob[key][r], c, ch / RES, bobd)
            cells.append({
                "row": r, "col": c, "planted": c in PLANTED,
                "gap_low_tx": gap_low, "gap_sole_tx": gap_sole,
                "gap_low_px": round(gap_low * PX_PER_TEXEL, 2),
                "gap_sole_px": round(gap_sole * PX_PER_TEXEL, 2),
                "code_lift_px": round(lift * SCREEN_PER_110, 2),
            })
    pl = [x for x in cells if x["planted"]]
    tot = [x["gap_sole_px"] + x["code_lift_px"] for x in pl]
    return {
        "sheet": path.name, "cell": [cw, ch], "cells": cells,
        "planted_low_worst_px": max(x["gap_low_px"] for x in pl),
        "planted_sole_worst_px": max(x["gap_sole_px"] for x in pl),
        "planted_sole_mean_px": round(float(np.mean([x["gap_sole_px"] for x in pl])), 2),
        "planted_code_lift_worst_px": max(x["code_lift_px"] for x in pl),
        "planted_total_worst_px": round(max(tot), 2),
        "planted_over_bar": sum(1 for t in tot if t > BAR_PX),
        "planted_over_bar_sole_only": sum(1 for x in pl if x["gap_sole_px"] > BAR_PX),
        "planted_n": len(pl),
    }


def legs_sig(path: Path) -> np.ndarray:
    im = np.asarray(Image.open(path).convert("RGBA")).astype(np.int16)
    ch, cw = im.shape[0] // 8, im.shape[1] // 8
    out = []
    for r in range(8):
        for c in range(8):
            cell = im[r * ch : (r + 1) * ch, c * cw : (c + 1) * cw]
            out.append(cell[int(ch * 0.78) :])  # lower ~22 %: boots and shins
    return np.stack(out)


def main() -> None:
    repo = Path(sys.argv[1])
    d = json.loads((repo / "project/data/tables/rivet_bob.json").read_text())
    sheets = sorted((repo / "project/features/characters/art/view/p70").glob("rivet_run8*.png"))
    res = [measure(p, d["grids"], d) for p in sheets]
    sigs = {p.name: legs_sig(p) for p in sheets}
    names = list(sigs)
    shared = []
    for i, n in enumerate(names):
        for m in names[i + 1 :]:
            if sigs[n].shape != sigs[m].shape:
                continue
            diff = float(np.abs(sigs[n] - sigs[m]).mean())
            if diff < 2.0:
                shared.append([n, m, round(diff, 3)])
    out = {"px_per_texel": PX_PER_TEXEL, "bar_px": BAR_PX, "sole_w_tx": SOLE_W,
           "planted_cols": PLANTED, "sheets": res, "shared_legs": shared}
    Path(sys.argv[2]).write_text(json.dumps(out, indent=1))
    print(f"{'sheet':44s} cell     lowW soleW soleM liftW totW over/48 soleOnly")
    for s in res:
        print(f"{s['sheet']:44s} {s['cell'][0]}x{s['cell'][1]} {s['planted_low_worst_px']:5.2f} "
              f"{s['planted_sole_worst_px']:5.2f} {s['planted_sole_mean_px']:5.2f} "
              f"{s['planted_code_lift_worst_px']:5.2f} {s['planted_total_worst_px']:5.2f} "
              f"{s['planted_over_bar']:3d} {s['planted_over_bar_sole_only']:3d}")
    print("shared legs:", shared)


if __name__ == "__main__":
    main()
