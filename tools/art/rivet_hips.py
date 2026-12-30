"""n43 halves: cut Rivet's drawn cells at the hips (project/data/tables/rivet_hips.json).

usage: python tools/art/rivet_hips.py [--check=<dir>] [--only=<text>]

RivetHalves draws one action cell's upper body on the legs of the walk or run cell he is in. Both
halves are the existing drawings: this tool only says which texels belong to which half. A painted
part (a boot, a thigh ring, a glove) is an island between ink lines, so the cell is split into
those islands first and every ink texel goes to its nearest one; the cut then runs along the ink.

Spec: tools/art/rivet_hips.json. For each sheet ("<art>/<file>"): cols, rows, `half` and `cells`:
  legs  (a walk or run grid)  every part whose centre lies under the hazard collar, less the parts
        whose centre is in one of the cell's `arms` boxes. `from` borrows another cell's legs
        (the two half-strides draw the same legs, one with an arm over them); `sheet` takes the
        cell from another grid of the same layout (a weapon's run that holds the arms clear).
  upper (an action sheet)     the whole figure less the parts whose centre is in a `legs` box, or
        (a standing pose: a reload) lower than the sheet's `hem` under the collar and in no
        `arms` box. `collar_y`: a long gun hides the collar, take the helmet's middle and this.
Boxes are [x0, y0, x1, y1] in cell texels; the key is "row,col". `at` overrules the measured
collar centre: the point both halves share. A cell without `at` whose two readings of the collar
disagree (AGREE) stops the run and is named: nothing is written. `shipped`: the point the game used
before n45, which it still uses with --whole-body-n45 off. A sheet's `mend`: the cells ("row,col")
whose waist shows a slit on the run; see waist(). `ink` overrules INK where two parts touch.
`cut_rows`, `cut_cols`: only these of the sheet (the others are drawn whole). A legs sheet's
`chest`: how far under the collar his chest reaches; what is painted beside it is an arm.
`size`: see sizes().
--check writes the cut cells beside each other. Deterministic.
"""

import json
import re
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "project/features/characters/art/view"
SPEC = ROOT / "tools/art/rivet_hips.json"
TABLE = ROOT / "project/data/tables/rivet_hips.json"
INK = 62  # a texel whose brightest channel is under this is ink
SPECK = 14  # smaller islands are print grain
UNDER = {"p70": 14, "p55": 6}  # legs: a part's centre this far under the collar's
COLLAR = {"p70": (66, 30, 65, 112), "p55": (56, 26, 52, 90)}  # window w, h, search from, to
AGREE = 8  # texels the window's collar and the whole cell's may differ by (|dx| + |dy|)
WAIST = {"p70": (26, 28), "p55": (22, 24)}  # a legs mend: half width and depth, texels
WAIST_UPPER = (17, 15)  # an upper mend: the same in 110-space units (cells differ in density)
STANCE = 46  # an upper sheet's `hem`: a boot stands no further off the collar's centre
BLADES = ("chainsaw", "electro_baton", "katana", "plasma_sword")  # steel in the running grid
RES = ROOT / "project/features/characters/rivet_res.gd"
VENT = 0.24  # the vent box on his crown, of his helmet's least width
SURE = 0.35  # the share of the outline a helmet's circle has to follow
OCT = (2, 1, 0, 5, 6, 7, 4, 3)  # RivetFrames.BASE_OCT, and the run grid's row of each octant
RUNS = {}  # art: his helmet in the bare run (run_girths)
HEAD = 45  # half his helmet, texels
DOME = 52  # from his crown down to the visor, texels
PLUG = 26  # half his width at the hips, texels
CROSSED = 0.8  # an arm this much inside the legs' outline is kept as shade
STAND_FIT = {"p70": 1.0, "p55": 1.15}  # RivetFit.K, which the game draws one-row strips larger by
GRAIN = 1.0  # outline simplification, texels
DOC = (
    "Where Rivet's drawn cells part at the hips (tools/art/rivet_hips.py from "
    "tools/art/rivet_hips.json). legs: the walk and run grids; upper: the action sheets. A cell: "
    "at = the hazard collar's centre in cell texels, the point both halves share (shipped = the "
    "point before n45, used with --whole-body-n45 off); cut = the half's "
    "outlines, x y pairs in cell texels; shade = the arms drawn across the legs, kept as dark "
    "metal so no hole shows; mend = hips added with --whole-body-n45 (dark under legs, painted on "
    "an upper half); from = the cell the legs are drawn from; bronze = "
    "the metal of the half in the sheet (r g b per row, 0 = not measured): a legs sheet's "
    "own legs, an action sheet's helmet; head = the helmet of a legs sheet: "
    "both halves are drawn in the metal of the run they interrupt; to = the armed run's legs and "
    "helmet, for a reload or a blade; size = how "
    "much larger than his run each cell of an action sheet is painted (helmet against helmet); "
    "starts = the same for the strips an action can start from: it is drawn at that size."
)


def cells(path: Path, cols: int, rows: int) -> list:
    im = np.asarray(Image.open(path).convert("RGBA"))
    h, w = im.shape[0] // rows, im.shape[1] // cols
    return [[im[r * h : (r + 1) * h, c * w : (c + 1) * w] for c in range(cols)] for r in range(rows)]


def parts(a: np.ndarray, ink: int) -> np.ndarray:
    """Every texel's painted part: 1.. by nearest island (the clear ground too)."""
    body = ((a[..., 3] > 120) & (a[..., :3].max(axis=2) > ink)).astype(np.uint8)
    n, lab, stats, _ = cv2.connectedComponentsWithStats(body, connectivity=4)
    small = np.isin(lab, [i for i in range(1, n) if stats[i, cv2.CC_STAT_AREA] < SPECK])
    lab[small] = 0
    _, near = cv2.distanceTransformWithLabels(
        (lab == 0).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL
    )
    of_pixel = np.zeros(near.max() + 1, np.int32)
    of_pixel[near[lab > 0]] = lab[lab > 0]
    return of_pixel[near]


def collar(a: np.ndarray, art: str, anywhere: bool = False):
    """The centre of the orange-striped collar: the fullest window of its orange, then its edges.
    Looked for in a band under the figure's top, or `anywhere` in the cell; None when not there."""
    r, g, b, al = [a[..., i].astype(int) for i in range(4)]
    m = ((al > 200) & (r > 195) & (g > 55) & (g < 150) & (b < 75) & (r - g > 75)).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(np.float32)
    w, h, lo, hi = COLLAR[art]
    top = int(np.nonzero((al > 100).any(axis=1))[0].min())
    k = cv2.boxFilter(m, -1, (w, h), borderType=cv2.BORDER_CONSTANT)
    if not anywhere:
        k[: top + lo] = 0
        k[top + hi :] = 0
    cy, cx = np.unravel_index(int(np.argmax(k)), k.shape)
    for _ in range(4):
        y0, x0 = max(0, int(cy - h / 2 - 3)), max(0, int(cx - w / 2 - 4))
        s = m[y0 : int(cy + h / 2 + 4), x0 : int(cx + w / 2 + 5)]
        ys, xs = np.nonzero(s)
        if len(xs) < 20:
            return None
        cy = y0 + ys.mean()
        cx = x0 + (np.percentile(xs, 4) + np.percentile(xs, 96)) / 2
    return round(float(cx)), round(float(cy))


def point_of(a: np.ndarray, art: str, row: dict, src: dict) -> tuple:
    """(the join point, "") or (None, why): given by the spec, or the collar read twice. A raised
    claw moves the figure's top, the band with it, and the band then holds nothing or a claw."""
    if "collar_y" in row:
        return (dome(a), row["collar_y"]), ""
    if "at" in src:
        return tuple(src["at"]), ""
    near, far = collar(a, art), collar(a, art, True)
    if near is None or far is None or abs(near[0] - far[0]) + abs(near[1] - far[1]) > AGREE:
        return None, f"under the crown {near}, in the whole cell {far}"
    return near, ""


def dome(a: np.ndarray) -> int:
    """The middle of his helmet: where the collar is when a long gun hides half of it."""
    top = int(np.nonzero((a[..., 3] > 100).any(axis=1))[0].min())
    xs = [np.nonzero(line > 100)[0] for line in a[top + 14 : top + 34, :, 3]]
    return round(float(np.mean([(x.min() + x.max()) / 2 for x in xs])))


def girth(a: np.ndarray, lo: float, hi: float) -> tuple:
    """His helmet's width in texels and how much of the outline agrees: the circle (width between
    lo and hi) most points of the outline round his crown lie on, its own top just under the crown
    (the vent box) and in the middle: arms, ear discs and a blade overhead do not qualify."""
    solid = a[..., 3] > 110
    top, x = int(np.nonzero(solid.any(axis=1))[0].min()), dome(a)
    p = []
    for y in range(top + 8, min(top + 80, a.shape[0])):
        if solid[y, x]:
            gaps = np.nonzero(~solid[y])[0]
            left, right = gaps[gaps < x], gaps[gaps > x]
            p.append((left.max() + 1 if len(left) else 0, y))
            p.append((right.min() - 1 if len(right) else a.shape[1] - 1, y))
    p = np.array(p, float)
    best, rng = (0.0, 0.0), np.random.default_rng(1)
    for _ in range(1500):
        q = p[rng.choice(len(p), 3, replace=False)]
        m = np.c_[2 * q, np.ones(3)]
        if abs(np.linalg.det(m)) < 1:
            continue
        cx, cy, k = np.linalg.solve(m, (q**2).sum(axis=1))
        rad = np.sqrt(max(k + cx * cx + cy * cy, 0))
        under = cy - rad - top
        if lo < 2 * rad < hi and -2 < under < VENT * lo and abs(cx - x) < 0.3 * lo:
            on = (np.abs(np.hypot(p[:, 0] - cx, p[:, 1] - cy) - rad) < 1.5).mean()
            best = max(best, (float(on), float(2 * rad)))
    return best[1], best[0]


def density(name: str, rows: int) -> float:
    """The sheet's texels per 110-space px (RivetWalk.RES for a grid, RivetRes for a strip)."""
    return 1.5 if rows == 8 or f'"{name}.png"' in RES.read_text(encoding="utf-8") else 1.0


def run_girths(art: str) -> list:
    """His helmet's width in each facing of the bare run, 110-space px: the size he is."""
    if art not in RUNS:
        grid = cells(ART / art / "rivet_run8.png", 8, 8)
        RUNS[art] = [float(np.median([girth(a, 48, 132)[0] for a in row])) / 1.5 for row in grid]
    return RUNS[art]


def sizes(name: str, grid: list, told) -> list:
    """How much larger than the run each cell of an action sheet is painted. A row has one size,
    the median of its cells: a grid's row is one facing, a strip or a beat row holds the known
    facings (0 to 4 from the left, or 5 to 7 on a `_left` sheet). `told` (the spec's `size`, one
    a sheet or a row) overrules it where an arm, a blade or a pack hides the helmet."""
    run = run_girths(name.split("/")[0])
    res, out = density(name, len(grid)), []
    for r, row in enumerate(grid):
        if told is not None:
            out += [told[r] if isinstance(told, list) else told] * len(row)
            continue
        if len(grid) == 8:
            want = [run[r]] * len(row)
        elif "_left" in name:
            want = run[5:] if len(row) == 3 else [float(np.median(run[5:]))] * len(row)
        else:
            want = run[:5] if len(row) >= 5 else [float(np.median(run[:5]))] * len(row)
        near = [(girth(a, 0.75 * w * res, 1.6 * w * res), w * res) for a, w in zip(row, want)]
        sure = [wide / w for (wide, on), w in near if on > SURE]
        mid = float(np.median(sure)) if len(sure) * 2 >= len(row) else 1.0
        out += [round(mid, 3)] * len(row)
    return [int(v) if v == int(v) else v for v in out]


def width_of(name: str, row: dict) -> float:
    """A one-row sheet's helmet, texels: the run's median at the sheet's density and size."""
    run, size = run_girths(name.split("/")[0]), row.get("size", 1)
    return float(np.median(run)) * density(name, row["rows"]) * size


def stand_sizes(art: str) -> list:
    """The shipped bare stand against his run, per octant."""
    run = run_girths(art)
    stand = cells(ART / art / "rivet_frames.png", 14, 1)[0]
    res = density(f"{art}/rivet_frames", 1)
    wide = [girth(stand[c], 0.75 * run[c] * res, 1.6 * run[c] * res)[0] for c in OCT]
    return [w / (run[r] * res) for w, r in zip(wide, OCT)]


def starts(art: str) -> dict:
    """The strips an action can start from, against his run as in sizes(): the bare stand per
    octant (0 = right, 2 = to the camera), a weapon's stand or run one number."""
    run, out = run_girths(art), {}
    out[f"{art}/rivet_frames"] = stand_sizes(art)
    # n44: the repainted stand is packed at his running size (rivet_stand.py)
    out[f"{art}/stand/rivet_frames"] = [1.0 / STAND_FIT[art]]
    for path in sorted((ART / art).glob("rivet_*eq_*.png")):
        name = f"{art}/{path.stem}"
        if re.search("diag|_fire|windup|strike|noflash|thrust", name):
            continue
        if "run8" in name:
            pairs = [(row[c], w) for row, w in zip(cells(path, 8, 8), run) for c in (0, 4)]
            res = density(name, 8)
        elif "rivet_eq_" in name:
            left = name.endswith("_left")
            mid = float(np.median(run[5:] if left else run[:5]))
            pairs = [(a, mid) for a in cells(path, 3 if left else 8, 1)[0][:5]]
            res = density(name, 1)
        else:
            continue
        got = [(girth(a, 0.75 * w * res, 1.6 * w * res), w * res) for a, w in pairs]
        sure = [wide / w for (wide, on), w in got if on > SURE]
        out[name] = [float(np.median(sure)) if len(sure) > 1 else 1.0]
    for grid in ("rivet_run8", "rivet_walk8"):
        out[f"{art}/{grid}"] = [1.0]
    return {k: [int(x) if x == int(x) else round(x, 3) for x in v] for k, v in out.items()}


def inside(box: list, x: float, y: float) -> bool:
    return box[0] <= x <= box[2] and box[1] <= y <= box[3]


def mask_of(a: np.ndarray, half: str, row: dict, at: tuple, under: int, chest: int = 0) -> tuple:
    """The half's texels, and (legs) the arms drawn across them: a dark plug, never a hole."""
    lab = parts(a, row.get("ink", INK))
    solid = a[..., 3] > 120
    keep, arms = [], []
    for i in np.unique(lab):
        ys, xs = np.nonzero((lab == i) & solid)
        if i == 0 or not len(xs):
            continue
        x, y = xs.mean(), ys.mean()
        if half == "upper":
            low = under > 0 and y > at[1] + under and abs(x - at[0]) < STANCE
            low = low and not any(inside(b, x, y) for b in row.get("arms", []))
            if not low and not any(inside(b, x, y) for b in row.get("legs", [])):
                keep.append(i)
        elif y > at[1] + under:
            arm = any(inside(b, x, y) for b in row.get("arms", []))
            arm = arm or (y < at[1] + chest and abs(x - at[0]) > PLUG)
            (arms if arm else keep).append(i)
    m = np.isin(lab, keep).astype(np.uint8)
    near = cv2.dilate((a[..., 3] > 8).astype(np.uint8), np.ones((5, 5), np.uint8))
    plug = np.zeros_like(m)
    if arms and m.any():
        ys, xs = np.nonzero(m & solid)
        hips = [[at[0] - PLUG, at[1]], [at[0] + PLUG, at[1]]]
        hull = cv2.convexHull(np.concatenate([np.stack([xs, ys], 1), hips]).astype(np.int32))
        hull = cv2.fillConvexPoly(np.zeros_like(m), hull, 1)
        for i in arms:
            part = (lab == i) & solid
            if hull[part].mean() > CROSSED:
                plug |= part.astype(np.uint8)
        for y in np.nonzero(plug.any(axis=1))[0]:  # only between his legs, never beside them
            own = np.nonzero(m[y])[0]
            lo, hi = (own.min(), own.max()) if len(own) else (at[0], at[0])
            plug[y, : max(lo, 0)] = 0
            plug[y, hi + 1 :] = 0
    return filled(m & near, a), plug


def waist(a: np.ndarray, m: np.ndarray, at: tuple, art: str, half: str, texels: float) -> list:
    """Outlines of the cell's own painted texels in a rounded patch under the collar that this half
    does not hold: the hips a crossing arm (legs) or a low `legs` box (upper) took with it. Legs:
    only inside their outline with the hips' two corners, drawn dark under them; upper: as
    painted, from the collar down, WAIST_UPPER in figure units (`texels` of this cell each)."""
    wide, deep = WAIST[art] if half == "legs" else (round(v * texels) for v in WAIST_UPPER)
    top = at[1] + (UNDER[art] if half == "legs" else 0)
    patch = np.zeros_like(m)
    out = cv2.ellipse(patch, (at[0], top), (wide, deep), 0, 0, 180, 1, -1)
    out &= (a[..., 3] > 120).astype(np.uint8) & (1 - m)
    if half == "legs" and m.any():
        ys, xs = np.nonzero(m)
        hips = [[at[0] - wide, top], [at[0] + wide, top]]
        hull = cv2.convexHull(np.concatenate([np.stack([xs, ys], 1), hips]).astype(np.int32))
        out &= cv2.fillConvexPoly(np.zeros_like(m), hull, 1)
    out = cv2.morphologyEx(out, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    return outlines(out) if out.any() else []


def filled(m: np.ndarray, a: np.ndarray) -> np.ndarray:
    """A hole that is clear in the drawing too (inside a hose's loop) belongs to the half."""
    m = np.pad(m, 1)
    ink = np.pad(a[..., 3] > 120, 1)
    n, lab = cv2.connectedComponents((m == 0).astype(np.uint8), connectivity=4)
    for i in range(1, n):
        if i != lab[0, 0] and ink[lab == i].mean() < 0.3:
            m[lab == i] = 1
    return m[1:-1, 1:-1]


def slit(m: np.ndarray) -> np.ndarray:
    """A hole (an arm drawn across a thigh) opened to the outside, so every outline is simple."""
    m = np.pad(m, 1)
    while True:
        n, lab = cv2.connectedComponents((m == 0).astype(np.uint8), connectivity=4)
        if n <= 2:
            return m[1:-1, 1:-1]
        hole = lab == next(i for i in range(1, n) if i != lab[0, 0])
        ys, xs = np.nonzero(hole)
        out = np.argwhere(lab == lab[0, 0])
        d = ((out[:, None, :] - np.stack([ys, xs], 1)[None, ::7, :]) ** 2).sum(-1)
        o, i = np.unravel_index(int(np.argmin(d)), d.shape)
        a, b = out[o], (ys[::7][i], xs[::7][i])
        cv2.line(m, (int(a[1]), int(a[0])), (int(b[1]), int(b[0])), 0, 3)


def crosses(p: np.ndarray) -> bool:
    """True when the outline touches or crosses itself (the game could not fill it)."""
    n = len(p)
    if len({(int(x), int(y)) for x, y in p}) < n:
        return True
    a, b = p.astype(float), np.roll(p, -1, axis=0).astype(float)

    def side(o, q, r):
        return np.sign((q[0] - o[0]) * (r[1] - o[1]) - (q[1] - o[1]) * (r[0] - o[0]))

    for i in range(n):
        for j in range(i + 2, n):
            if i == 0 and j == n - 1:
                continue
            s = [side(a[i], b[i], a[j]), side(a[i], b[i], b[j])]
            t = [side(a[j], b[j], a[i]), side(a[j], b[j], b[i])]
            if s[0] * s[1] < 0 and t[0] * t[1] < 0:
                return True
            touch = [(s[0], a[i], b[i], a[j]), (s[1], a[i], b[i], b[j])]
            touch += [(t[0], a[j], b[j], a[i]), (t[1], a[j], b[j], b[i])]
            if any(k == 0 and (np.minimum(o, q) <= r).all() and (r <= np.maximum(o, q)).all() for k, o, q, r in touch):
                return True
    return False


def outlines(m: np.ndarray) -> list:
    """Simple outlines of `m`; necks too thin to fill are opened a little wider until all are."""
    whole = slit(m)
    for k in (3, 4, 5, 7):
        square = np.ones((k, k), np.uint8)
        m = cv2.morphologyEx(whole, cv2.MORPH_OPEN, square)
        out = traced(cv2.morphologyEx(slit(m), cv2.MORPH_OPEN, square))
        if out is not None:
            return out
    raise SystemExit("an outline crosses itself at every grain")


def joined(m: np.ndarray) -> np.ndarray:
    """No two texels that touch by a corner only (an outline through them meets itself)."""
    m = m.copy()
    while True:
        a, b, c, d = m[:-1, :-1], m[:-1, 1:], m[1:, :-1], m[1:, 1:]
        down = (a & d & (1 - b) & (1 - c)) > 0
        up = (b & c & (1 - a) & (1 - d)) > 0
        if not down.any() and not up.any():
            return m
        b[down] = 1
        a[up] = 1


def traced(m: np.ndarray):
    out = []
    found, _ = cv2.findContours(joined(m), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    for c in sorted(found, key=cv2.contourArea, reverse=True):
        if cv2.contourArea(c) < 40:
            continue
        for grain in (GRAIN, GRAIN * 0.6, GRAIN * 0.3, 0.0):
            p = cv2.approxPolyDP(c, grain, True)[:, 0, :]
            if len(p) >= 3 and not crosses(p):
                break
        else:
            return None
        out.append(" ".join(f"{x} {y}" for x, y in p))
    return out


def helmet(a: np.ndarray, at=None, wide: float = 0) -> np.ndarray:
    """The metal of his helmet, the one part every drawing shows whole: its texels. With the
    collar's centre and the helmet's width it is looked for over the collar: a blade's wind-up
    holds an arm or the blade above his crown."""
    if at is None:
        top, x = int(np.nonzero((a[..., 3] > 100).any(axis=1))[0].min()), dome(a)
        b = a[top : top + DOME, max(0, x - HEAD) : x + HEAD]
    else:
        (x, y), r = at, round(0.4 * wide)
        b = a[max(0, round(y - 1.1 * wide)) : round(y - 0.4 * wide), max(0, x - r) : x + r]
    rgb = b[..., :3].astype(float)
    warm = rgb[..., 0] - rgb[..., 1]
    return rgb[(b[..., 3] > 200) & (rgb.max(axis=2) > 60) & (warm > 12) & (warm < 70)]


def bronze(a: np.ndarray, m: np.ndarray) -> tuple:
    rgb = a[..., :3].astype(float)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    ok = (m > 0) & (a[..., 3] > 200) & (rgb.max(axis=2) > 80) & (r - g < 110) & (r - g > 25)
    return rgb[ok].sum(axis=0), int(ok.sum())


def armed(art: str, gun: str) -> tuple:
    """The legs' and the helmet's metal in the gun's own running grid: what a reload or a blade on the run is drawn in."""
    path = ART / art / f"rivet_run8_eq_{gun}.png"
    if not path.exists():
        path = ART / art / "rivet_run8_eq_pistol.png"
    total, count, head = np.zeros(3), 0, []
    for a in [a for row in cells(path, 8, 8) for a in row]:
        head.append(helmet(a))
        ys = np.nonzero((a[..., 3] > 100).any(axis=1))[0]
        m = np.zeros(a.shape[:2])
        m[int(ys.min() + 0.7 * (ys.max() - ys.min())) :] = 1
        s, n = bronze(a, m)
        total, count = total + s, count + n
    return np.round(total / count, 1).tolist(), np.round(np.median(np.concatenate(head), axis=0), 1).tolist()


def whole(mean: np.ndarray) -> list:
    """Rows of r g b to one place, 90 and not 90.0 (canonical JSON)."""
    return [[int(v) if v == int(v) else v for v in row] for row in np.round(mean, 1).tolist()]


def build(spec: dict, only: str) -> tuple:
    table = {"legs": {}, "upper": {}}
    shown, tones, heads, lost = {}, {}, {}, []
    for name, row in spec["sheets"].items():
        if only not in name:
            continue
        art, half = name.split("/")[0], row["half"]
        grid = cells(ART / (name + ".png"), row["cols"], row["rows"])
        out, masks, sums = {}, {}, [np.zeros(3)] * row["rows"]
        grown = sizes(name, grid, row.get("size")) if half == "upper" else []
        tops = [np.zeros(3)] * row["rows"]
        for r in row.get("cut_rows", range(row["rows"])):
            total, count, head = np.zeros(3), 0, []
            for c in row.get("cut_cols", range(row["cols"])):
                own = row["cells"].get(f"{r},{c}", {})
                fr, fc = own.get("from", [r, c])
                src = row["cells"].get(f"{fr},{fc}", {}) if "from" in own else own
                a = grid[fr][fc]
                if "sheet" in own:  # the same step in a sibling grid, where no arm hides it
                    b = cells(ART / (own["sheet"] + ".png"), row["cols"], row["rows"])[fr][fc]
                    y, x = a.shape[0] - b.shape[0], (a.shape[1] - b.shape[1]) // 2
                    a, src = np.zeros_like(a), own  # both stand on the cell's lower edge, centred
                    a[y:, x : x + b.shape[1]] = b
                at, why = point_of(a, art, row, src)
                if at is None:
                    lost.append(f"  {name} {r},{c}: {why}")
                    continue
                under = UNDER[art] if half == "legs" else row.get("hem", 0)
                m, plug = mask_of(a, half, src, at, under, row.get("chest", 0))
                cell = {"at": list(at), "cut": outlines(m)}
                if plug.any() and outlines(plug):
                    cell["shade"] = outlines(plug)
                if f"{r},{c}" in row.get("mend", []):
                    claw = name.endswith(("rivet_blows", "rivet_grab"))  # drawn at the run's density
                    res = 1.5 if claw else density(name, row["rows"])
                    texels = res * grown[r * row["cols"] + c] if grown else 1.0
                    cell["mend"] = waist(a, m, at, art, half, texels)
                if "shipped" in own:
                    cell["shipped"] = own["shipped"]
                if (fr, fc) != (r, c):
                    cell["from"] = fr * row["cols"] + fc
                out[str(r * row["cols"] + c)] = cell
                masks[(r, c)] = (a, m, at)
                s, n = bronze(a, m)
                if "sheet" in own:
                    cell["sheet"], cell["bronze"] = own["sheet"], whole(np.array([s / n]))[0]
                    continue
                total, count = total + s, count + n
                blade = half == "upper" and "/rivet_eq_" in name
                head.append(helmet(a, at, width_of(name, row)) if blade else helmet(a))
            sums[r] = total / max(count, 1)
            tops[r] = np.median(np.concatenate(head), axis=0) if head else tops[r]  # a row all lost
        tones[name] = np.array(sums if half == "legs" else tops)
        heads[name] = np.array(tops)
        table[half][name] = {"cells": out, "cols": row["cols"], "rows": row["rows"]}
        if half == "upper":
            table[half][name]["size"] = grown
        shown[name] = masks
    if lost:
        raise SystemExit("no collar measured, give `at` in tools/art/rivet_hips.json:\n" + "\n".join(lost))
    for name, mean in tones.items():
        half = spec["sheets"][name]["half"]
        table[half][name]["bronze"] = whole(mean)
        if half == "legs":
            table[half][name]["head"] = whole(heads[name])
        gun = re.sub(".*/rivet_(reload|eq)_|_left|_windup|_strike", "", name)
        if "/rivet_reload_" in name or "/rivet_eq_" in name:
            art = name.split("/")[0]
            to = np.array(armed(art, "pistol" if gun in BLADES else gun))
            if gun in BLADES:  # its grid's legs have steel over them: the pistol's, by the helmets
                own = np.array(armed(art, gun)[1])
                to = np.array([to[0] * own / to[1], own])
            table["upper"][name]["to"] = whole(to)
    return table, shown


def sheet(masks: dict, cols: int, rows: int, z: int = 2) -> Image.Image:
    h, w = next(iter(masks.values()))[0].shape[:2]
    im = Image.new("RGB", (w * cols * z, h * rows * z))
    for (r, c), (a, m, at) in masks.items():
        al = a[..., 3:4] / 255.0
        rgb = np.full((h, w, 3), (200, 196, 186), float) * (1 - al) + a[..., :3] * al
        rgb = np.where(m[..., None] > 0, rgb, rgb * 0.35 + np.array([150, 160, 255]) * 0.65)
        t = Image.fromarray(rgb.astype(np.uint8))
        t.putpixel(at, (0, 0, 255))
        im.paste(t.resize((w * z, h * z), Image.NEAREST), (c * w * z, r * h * z))
    return im


def canonical(v):
    """Keys as tools/lib/canonical_json.mjs sorts them: numbers by value, then names."""
    if isinstance(v, dict):
        keys = sorted(v, key=lambda k: (0, int(k), "") if k.isdigit() else (1, 0, k))
        return {k: canonical(v[k]) for k in keys}
    return [canonical(x) for x in v] if isinstance(v, list) else v


def main() -> None:
    args = dict(a.lstrip("-").split("=", 1) for a in sys.argv[1:])
    spec = json.loads(SPEC.read_text(encoding="utf-8"))
    table, shown = build(spec, args.get("only", ""))
    if "check" in args:
        for name, masks in shown.items():
            row = spec["sheets"][name]
            sheet(masks, row["cols"], row["rows"]).save(
                Path(args["check"]) / (name.replace("/", "_") + "_cut.png")
            )
        return
    table["starts"] = {**starts("p70"), **starts("p55")}
    out = {"doc": DOC, **table, "schema": "gtai.rivet-hips/1"}
    TABLE.write_text(json.dumps(canonical(out), indent=2) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
