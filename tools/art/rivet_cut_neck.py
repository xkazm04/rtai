"""n45 mends-live: the bare stand's painted neck in the cells of the katana's cut (rivet_cut.py), whose
paintings have a bolted steel hoop there.

The hoop's place in a cell is filled with the stripes of the bare stand of that facing: the band is bent from
the stand's neck to the hoop's, so arm, blade, hilt and every ink line stay as painted.
Spec: tools/art/rivet_cut_neck.json, a row per pitch and facing (front to back), a cell per station, points in
sheet texels off his ground point: `top` the hoop's upper edge from left to right, `low` the way back along its
lower edge, or along the arm before it; `whole`: the cell whose hoop no arm covers, which tells how high it is.
The stand is the one rivet_armed_bare.py names: when his neck is painted anew, run rivet_cut.py again.
"""

import json
from pathlib import Path

import cv2
import numpy as np
from scipy import ndimage

import rivet_armed_bare as plain

SPEC = Path(__file__).with_suffix(".json")
LEVEL = Path(__file__).resolve().parents[2] / "project/data/tables/rivet_level.json"
END = 0.07  # of the stand's band left out at either end, where it runs out in a point
INK = 2.0  # texels of ink over and under the stand's stripes
LINE = {"p70": 34, "p55": 22}  # his ink is darker than this, the hoop's dark stripes are not
EDGE = 3  # texels: how far inside a cell's points the hoop's own ink may lie
DOT = 14  # texels: less ink than this is a fleck of the hoop, no outline


def curve(points: list) -> np.ndarray:
    xs, ys = np.array(points, float).T
    return np.polyfit(xs, ys, 2)


def stripes(cell: np.ndarray, art: str) -> tuple:
    """The painted band of the bare stand's neck: its two ends (x), its upper and lower edge."""
    paint = plain.closed(plain.patches(cell, art), 15)
    lab, n = ndimage.label(paint)
    paint = lab == 1 + int(np.argmax(ndimage.sum(paint, lab, range(1, n + 1))))
    xs = np.nonzero(paint.any(axis=0))[0]
    cut = END * (xs[-1] - xs[0])
    inner = [x for x in xs if xs[0] + cut <= x <= xs[-1] - cut]
    rows = [np.nonzero(paint[:, x])[0] for x in inner]
    up, low = [curve([(x, f(r)) for x, r in zip(inner, rows)]) for f in (np.min, np.max)]
    return inner[0], inner[-1], up, low


def spot(a: np.ndarray, art: str, points: list) -> np.ndarray:
    """The hoop's texels between `points`: all but the ink round it."""
    place = np.zeros(a.shape[:2], np.uint8)
    cv2.fillPoly(place, [np.round(np.array(points)).astype(np.int32)], 1)
    inner = cv2.erode(np.pad(place, EDGE), np.ones((2 * EDGE + 1, 2 * EDGE + 1), np.uint8))[EDGE:-EDGE, EDGE:-EDGE]
    ink = (a[..., :3].max(axis=2) < LINE[art]) & (place > 0) & (inner == 0)
    lab, n = ndimage.label(ink)
    line = np.isin(lab, 1 + np.nonzero(ndimage.sum(ink, lab, range(1, n + 1)) >= DOT)[0]) if n else ink
    rim = ndimage.binary_dilation(a[..., 3] < 110, iterations=3) & (a[..., :3].max(axis=2) < 64)  # his outline
    return (place > 0) & (a[..., 3] > 110) & ~line & ~rim


def neck(a: np.ndarray, art: str, face: int, col: int, ground: tuple) -> np.ndarray:
    """The cut's figure `a`, his ground point at `ground` (x, y) in it, with the stand's stripes for its hoop."""
    row = json.loads(SPEC.read_text(encoding="utf-8"))[f"{art}/{face}"]
    own, whole = row["cells"][col], row["cells"][row["whole"]]
    ys, xs = np.nonzero(spot(a, art, np.array(own["top"] + own["low"]) + ground))
    x, y = xs - ground[0], ys - ground[1]
    ends = np.array(whole["top"] + whole["low"])[:, 0]
    up = np.interp(x, *np.array(own["top"]).T)
    middle = np.clip(x, ends.min() + 4, ends.max() - 4)
    high = np.polyval(curve(whole["low"]), middle) - np.polyval(curve(whole["top"]), middle)
    v = np.clip((y - up) / np.maximum(high, 8), 0, 1)
    cell = plain.cells(art, "stand")[face]
    left, right, top, low = stripes(cell, art)
    sx = left + np.clip((x - ends.min()) / (ends.max() - ends.min()), 0, 1) * (right - left)
    sy = np.polyval(top, sx) + INK + v * (np.polyval(low, sx) - np.polyval(top, sx) - 2 * INK)
    out = a.copy()
    at = [m.astype(np.float32)[None] for m in (sx, sy)]
    # the game levels the stand's metal as it draws it, and draws the cut as it is
    gain = json.loads(LEVEL.read_text(encoding="utf-8"))["sheets"][f"{art}/stand/rivet_frames"]["gain"][face]
    paint = cv2.remap(cell[..., :3].astype(np.float32), *at, cv2.INTER_LINEAR)[0] * gain
    out[ys, xs, :3] = np.round(paint).clip(0, 255)
    return out
