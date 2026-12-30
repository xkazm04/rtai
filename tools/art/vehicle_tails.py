"""Where the tail lamps of every car card are: measures project/features/vehicles/art/<p70|p55>/
traffic_cards.png (cut by vehicle_cards.py) and writes project/data/tables/vehicle_tails.json, which
VehicleTails draws the brake and reversing lamps from. A cell's numbers are px from its centre:
  lamps  the amber lenses of the tail, [x, y, half long axis x, y, half short axis]; none where the
         car's back is turned away from the camera (the nose toward it: columns 0, 1, 5, 6)
  edge   how far behind the centre the drawing ends, SIDE_PX to the left and right of its axis

Usage: python tools/art/vehicle_tails.py [--check | --sheet=<png>]
  --check   exit 1 when the table is not what the art says; --sheet draws the numbers on the art
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "project/data/tables/vehicle_tails.json"
CELL = 448
ROWS = 9
TAXI = 3
SEEN = (2, 3, 4, 7, 8)
SIDE_PX = 22
JOIN_PX = 6  # the lit and the unlit half of one lamp stand this near
MIN_PX = 60
DEEP_PX = 85  # a lens further from the tail than this is the light bar or a head lamp
SIDE_DEEP_PX = 24  # the same seen from the side
LENS_PX = 46  # no lens is longer
DOC = (
    "Where a car card's tail lamps are drawn (VehicleTails), measured on the atlas by"
    " tools/art/vehicle_tails.py; never by hand. px from the cell's centre (448 = 7 m)."
    " arts.<view art>[car art id][column]: edge = the drawing's end behind the centre, side_px left"
    " and right of the axis; lamps = [x, y, half long axis x, y, half short axis], none where the"
    " back is turned away."
)


def nose(col: int) -> np.ndarray:
    a = np.radians(90 - 45 * col if col < 5 else 67.5 - 45 * (col - 5))
    return np.array([np.cos(a), np.sin(a)])


def lenses(px: np.ndarray, row: int) -> np.ndarray:
    r, g, b, a = (px[..., i] for i in range(4))
    top = np.maximum(np.maximum(r, g), b)
    span = np.maximum(top - np.minimum(np.minimum(r, g), b), 1)
    hue = 60 * (g - b) / span
    lit = top > 90
    if row == TAXI:
        lit = ((top > 205) & (hue < 49)) | ((top > 165) & (hue < 47.4))
    got = (a > 128) & (r >= g) & (g > b) & (span / np.maximum(top, 1) > 0.75) & lit & (hue > 25) & (hue < 56)
    if row == TAXI:  # its paint is amber too: only a solid block of the lens's own hue
        solid = np.array(Image.fromarray(got.astype(np.uint8) * 255).filter(ImageFilter.MinFilter(5))) > 0
        got = np.array(Image.fromarray(solid.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(5))) > 0
    return got


def groups(mask: np.ndarray) -> list:
    left = set(zip(*(v.tolist() for v in np.nonzero(mask))))
    out = []
    while left:
        todo, got = [left.pop()], []
        while todo:
            y, x = todo.pop()
            got.append((x, y))
            for dy in range(-JOIN_PX, JOIN_PX + 1):
                for dx in range(-JOIN_PX, JOIN_PX + 1):
                    if (y + dy, x + dx) in left:
                        left.discard((y + dy, x + dx))
                        todo.append((y + dy, x + dx))
        out.append(np.array(got, dtype=float) - CELL / 2 + 0.5)
    return out


def box(pts: np.ndarray) -> list:
    """The smallest turned rectangle round `pts`."""
    best = None
    for deg in range(0, 90, 3):
        u = np.array([np.cos(np.radians(deg)), np.sin(np.radians(deg))])
        v = np.array([-u[1], u[0]])
        p, q = pts @ u, pts @ v
        (p0, p1), (q0, q1) = np.percentile(p, [3, 97]), np.percentile(q, [3, 97])
        size = (p1 - p0 + 1) * (q1 - q0 + 1)
        if best is None or size < best[0]:
            mid = u * (p0 + p1) / 2 + v * (q0 + q1) / 2
            best = (size, mid, u * (p1 - p0 + 1) / 2, v * (q1 - q0 + 1) / 2)
    _, mid, a, b = best
    if np.hypot(*a) < np.hypot(*b):
        a, b = b, a
    return [round(float(n), 1) for n in (*mid, *a, np.hypot(*b))]


def streak(b: list, n: np.ndarray) -> bool:
    """A side marker or a line of the paint: long and thin along the car."""
    long = float(np.hypot(b[2], b[3]))
    return long > 2 * b[4] and abs(b[2] * n[0] + b[3] * n[1]) > 0.8 * long


def cell(px: np.ndarray, row: int, col: int) -> dict:
    n = nose(col)
    ys, xs = np.nonzero(px[..., 3] > 128)
    body = np.stack([xs, ys], 1) - CELL / 2 + 0.5
    along, across = body @ n, body @ np.array([-n[1], n[0]])
    edge = [round(float(-along[np.abs(across - s) < 4].min()), 1) for s in (-SIDE_PX, SIDE_PX)]
    lamps = []
    if col in SEEN:
        found = [g for g in groups(lenses(px, row)) if len(g) >= (30 if col in (2, 7) else MIN_PX)]
        deep = [(g @ n).mean() - along.min() for g in found]
        reach = SIDE_DEEP_PX if col == 2 else DEEP_PX
        found = [g for g, d in zip(found, deep) if d < reach and np.ptp(g, axis=0).max() < LENS_PX]
        boxes = [box(g) for g in sorted(found, key=len, reverse=True)]
        lamps = [b for b in boxes if col not in (2, 7) or not streak(b, n)][:2]
    return {"edge": edge, "lamps": sorted(lamps)}


def measure() -> tuple[dict, dict]:
    arts, sheets = {}, {}
    for key in ("p55", "p70"):
        im = Image.open(ROOT / f"project/features/vehicles/art/{key}/traffic_cards.png").convert("RGBA")
        px = np.array(im).astype(float)
        cols = im.width // CELL
        cut = lambda r, c: px[r * CELL : (r + 1) * CELL, c * CELL : (c + 1) * CELL]
        arts[key] = [[cell(cut(r, c), r, c) for c in range(cols)] for r in range(ROWS)]
        sheets[key] = im
    return arts, sheets


def draw(arts: dict, sheets: dict, path: str) -> None:
    im = Image.new("RGBA", sheets["p70"].size, (110, 110, 110, 255))
    im.alpha_composite(sheets["p70"])
    pen = ImageDraw.Draw(im)
    for r, line in enumerate(arts["p70"]):
        for c, one in enumerate(line):
            mid = np.array([c + 0.5, r + 0.5]) * CELL
            n = nose(c)
            for s, e in zip((-SIDE_PX, SIDE_PX), one["edge"]):
                x, y = mid - n * e + np.array([-n[1], n[0]]) * s
                pen.ellipse((x - 5, y - 5, x + 5, y + 5), fill=(0, 255, 255))
            for x, y, ax, ay, b in one["lamps"]:
                a = np.array([ax, ay])
                v = np.array([-ay, ax]) / np.hypot(ax, ay) * b
                m = mid + (x, y)
                pen.polygon([tuple(m + p) for p in (a + v, a - v, -a - v, -a + v)], outline=(255, 0, 255), width=3)
    im.crop((0, 0, im.width, ROWS * CELL)).resize((2000, 2000 * ROWS * CELL // im.width)).convert("RGB").save(path)


def plain(v: object) -> object:
    """Whole numbers without ".0", as the repo's canonical JSON has them."""
    if isinstance(v, dict):
        return {k: plain(x) for k, x in v.items()}
    if isinstance(v, list | tuple):
        return [plain(x) for x in v]
    return int(v) if isinstance(v, float) and v == int(v) else v


def main() -> int:
    arts, sheets = measure()
    table = {"arts": arts, "doc": DOC, "schema": "gtai.vehicle_tails/1", "side_px": SIDE_PX}
    text = json.dumps(plain(table), indent=2, sort_keys=True) + "\n"
    for arg in sys.argv[1:]:
        if arg.startswith("--sheet="):
            draw(arts, sheets, arg[8:])
    if "--check" in sys.argv:
        same = OUT.exists() and OUT.read_text(encoding="utf-8") == text
        print("vehicle_tails: " + ("ok" if same else "the table is not what the art says; run tools/art/vehicle_tails.py"))
        return 0 if same else 1
    OUT.write_text(text, encoding="utf-8", newline="\n")
    print(f"vehicle_tails: {OUT.relative_to(ROOT)} written, {len(text)} bytes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
