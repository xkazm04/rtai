"""n33 foes b2: the robot thug claw strike's drawn width, the n32 b6/b9 rule on the attack sheet.

Strike row (2) of the 5 x 4 attack sheet, ink = alpha > 128, registration = cell centre x:
front (col 0) the claw edge lateral = centre - leftmost ink, back (col 4) = rightmost ink - centre,
side (col 2) the claw tip forward = rightmost ink - centre; the 3/4 cells give both edges.
Metres: n32's factor, 1.14 m per 112 p70 sheet px (b9's "drawn sweep 1.14 m"), p55 scaled by the
side tell body height ratio; half-width = lateral m / 2 (b9's claw 0.57 rule).
usage: python tools/art/claw_width.py <p70 sheet> <p55 sheet> [--json=<out>]
"""
import json
import math
import sys

import numpy as np
from PIL import Image

M_PER_PX_P70 = 1.14 / 112.0
NAMES = ["front", "front34", "side", "back34", "back"]


def ink(sheet, col, row):
    cw, ch = sheet.width // 5, sheet.height // 4
    a = np.asarray(sheet.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch)))[:, :, 3]
    ys, xs = np.nonzero(a > 128)
    return xs, ys, cw / 2.0


def edges(sheet, col, row):
    xs, ys, cx = ink(sheet, col, row)
    return {"left_px": round(cx - xs.min(), 1), "right_px": round(xs.max() - cx, 1),
            "height_px": int(ys.max() - ys.min())}


def measure(path):
    sheet = Image.open(path).convert("RGBA")
    cells = {NAMES[c]: edges(sheet, c, 2) for c in range(5)}
    lateral = {"front": cells["front"]["left_px"], "back": cells["back"]["right_px"]}
    return {"strike": cells, "lateral_px": lateral, "side_forward_px": cells["side"]["right_px"],
            "body_px": edges(sheet, 2, 0)["height_px"]}


def main(argv):
    out = {}
    m70 = measure(argv[0])
    k70 = M_PER_PX_P70
    for art, sheet in (("p70", argv[0]), ("p55", argv[1])):
        m = measure(sheet) if art == "p55" else m70
        k = k70 if art == "p70" else k70 * m70["body_px"] / m["body_px"]
        m["m_per_px"] = round(k, 6)
        m["half_width_m"] = {d: round(px * k / 2.0, 3) for d, px in m["lateral_px"].items()}
        m["strike_half_deg"] = round(math.degrees(math.atan2(m["lateral_px"]["front"], m["side_forward_px"])), 1)
        out[art] = m
    text = json.dumps(out, indent=2, sort_keys=True)
    for a in argv[2:]:
        if a.startswith("--json="):
            with open(a[7:], "w", encoding="utf-8") as f:
                f.write(text + "\n")
    print(text)


if __name__ == "__main__":
    main(sys.argv[1:])
