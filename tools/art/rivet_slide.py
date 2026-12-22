"""n44 slide: pack the generated slide sheets (chroma green, 4 facings x 4 poses, front and back).

usage: python tools/art/rivet_slide.py <p55|p70> <front.png> <back.png>

Writes project/features/characters/art/view/<pitch>/rivet_slide.png: a row per facing in the
walk grid's order (RivetFrames.BASE_OCT), a column per pose (drop, slide, brake, rise), 1.5 texels
per figure pixel, the ground point he slides over at the middle of the cell, FOOT above its bottom.
Size: his helmet as wide as in the run of the same pitch (median over the upright poses).
Place: each figure is laid over the mannequin its pose was drawn from (rivet_slide_guide.py), whose
ground point is known, by the best overlap of the two silhouettes.
Metal: the helmet's median colour is levelled to the run's, one factor a channel for a sheet.
"""

import argparse
import math
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

import rivet_slide_guide as guide
from rivet_slide_collar import squeezed

ROOT = Path(__file__).resolve().parents[2]
VIEW = ROOT / "project/features/characters/art/view"
RES, FOOT, PAD, GROUND = 1.5, 72, 4, 140.0
TALL = {"p70": 1.65, "p55": 1.95}
# The run stands on its lowest sole, a pose here on the middle of its boots. So that he does not sink
# into the road as he drops nor hop as he rises, a pose is raised by this share of what it reaches
# under the foot line (drop, slide, brake, rise); SOLE = what the run's own boots reach.
RAISE, SOLE = (1.0, 0.0, 0.5, 1.0), 3
HEAD = {"p70": 0.52, "p55": 0.38}


# RivetFrames.BASE_OCT: the grid row of a screen octant (0 = right, then clockwise by 45 degrees)
BASE_OCT = [2, 1, 0, 5, 6, 7, 4, 3]


def figures(path: Path) -> list:
    """Sixteen figures in reading order, keyed off the green."""
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    top = np.maximum(r, b)
    alpha = np.clip(1.0 - (g - top - 20.0) / 50.0, 0.0, 1.0)
    rgba = np.dstack([r, np.where(alpha < 1.0, np.minimum(g, top + 6.0), g), b, alpha * 255.0])
    labels, _ = ndimage.label(ndimage.binary_opening(alpha > 0.5))
    found = [(s, i + 1) for i, s in enumerate(ndimage.find_objects(labels)) if (labels[s] == i + 1).sum() > 4000]
    if len(found) != 16:
        raise SystemExit(f"{path}: {len(found)} figures, not 16")
    found.sort(key=lambda f: f[0][0].start + f[0][0].stop)
    out = []
    for k in range(0, 16, 4):
        for (y, x), i in sorted(found[k : k + 4], key=lambda f: f[0][1].start):
            box = (slice(max(0, y.start - 3), y.stop + 3), slice(max(0, x.start - 3), x.stop + 3))
            part = rgba[box].astype(np.uint8)
            part[~ndimage.binary_dilation(labels[box] == i, iterations=3)] = 0
            out.append(part)
    return out


def resized(a: np.ndarray, k: float) -> np.ndarray:
    size = (max(1, round(a.shape[1] * k)), max(1, round(a.shape[0] * k)))
    im = Image.fromarray(a, "RGBA").convert("RGBa")
    return np.array(im.resize(size, Image.Resampling.LANCZOS).convert("RGBA"))


def flat(a: np.ndarray) -> np.ndarray:
    k = a[..., 3:4] / 255.0
    return (a[..., :3] * k + GROUND * (1.0 - k)).astype(np.uint8)


def helmet(a: np.ndarray, art: str) -> np.ndarray:
    ys = np.nonzero((a[..., 3] > 100).any(axis=1))[0]
    top = a[ys.min() : ys.min() + int(len(ys) * HEAD[art])]
    xs = np.nonzero((top[..., 3] > 100).any(axis=0))[0]
    return top[:, xs.min() : xs.max() + 1]


def head_scale(fig: np.ndarray, run: list, art: str) -> float:
    """The factor that brings his head in `fig` to its size in the run cells: the design is one, so
    each run head is laid over the figure at every size and the best fit counts."""
    ground = cv2.copyMakeBorder(flat(fig), 30, 30, 30, 30, cv2.BORDER_CONSTANT, value=(GROUND,) * 3)
    found = []
    for cell in run:
        top, best = flat(helmet(cell, art)), (-1.0, 1.0)
        for k in np.arange(0.9, 1.9, 0.01):
            s = cv2.resize(top, None, fx=k, fy=k, interpolation=cv2.INTER_LINEAR)
            if s.shape[0] < ground.shape[0] and s.shape[1] < ground.shape[1]:
                best = max(best, (float(cv2.matchTemplate(ground, s, cv2.TM_CCOEFF_NORMED).max()), k))
        found.append(best)
    return 1.0 / max(found)[1]


def stencil(art: str, pose: int, deg: int) -> tuple:
    """The mannequin's silhouette at the sheet's scale and its ground point in it."""
    build = guide.BUILD[int(art[1:])]
    k = 110.0 * RES / TALL[art]
    parts = guide.project(guide.balls(guide.faced(guide.POSES["hip"][pose], deg), build), math.radians(deg), build["cam"])
    img = np.zeros((480, 480, 3), float)
    img[:] = -1.0
    guide.draw(img, parts, 240, 240, k)
    return img[..., 0] >= 0.0, (240.0, 240.0)


def ground_point(fig: np.ndarray, art: str, pose: int, deg: int) -> tuple:
    mask, at = stencil(art, pose, deg)
    ours = np.pad((fig[..., 3] > 128).astype(np.float32), 0)
    hit = cv2.matchTemplate(mask.astype(np.float32), ours, cv2.TM_CCORR)
    _, best, _, (x, y) = cv2.minMaxLoc(hit)
    share = 2.0 * best / (ours.sum() + mask.sum())
    return at[0] - x, at[1] - y, share


def metal(cells: list) -> np.ndarray:
    """The median colour of his helmets' lit plates."""
    px = np.concatenate([c[c[..., 3] > 240][:, :3] for c in cells]).astype(int)
    lum, warm = px.sum(axis=1), px[:, 0] - px[:, 2]
    return np.median(px[(lum > 200) & (lum < 560) & (warm > 15) & (warm < 130)], axis=0)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("art", choices=("p55", "p70"))
    ap.add_argument("front", type=Path)
    ap.add_argument("back", type=Path)
    args = ap.parse_args()
    grid = np.asarray(Image.open(VIEW / args.art / "rivet_run8.png").convert("RGBA"))
    ch, cw = grid.shape[0] // 8, grid.shape[1] // 8
    run = [[grid[r * ch : (r + 1) * ch, c * cw : (c + 1) * cw] for c in range(8)] for r in range(8)]
    figs = figures(args.front) + figures(args.back)
    sheet_of = lambda octant, pose: figs[(octant // 4) * 16 + pose * 4 + octant % 4]
    scales = [head_scale(sheet_of(o, p), run[BASE_OCT[o]][::2], args.art) for o in range(8) for p in (0, 2, 3)]
    scale = [float(np.median(scales[:12])), float(np.median(scales[12:]))]
    want = metal([helmet(c, args.art) for row in run for c in row[::2]])
    if args.art == "p55":
        want = want * np.array([0.78, 0.83, 0.75])  # RivetBeatsDraw.GRADE: the game darkens that grid
    placed, worst = [], 1.0
    for half in (0, 1):
        have = metal([helmet(figs[half * 16 + i], args.art) for i in (*range(0, 4), *range(8, 16))])
        print("half", half, "scale", round(scale[half], 3), "metal", (want / have).round(3))
        for octant in range(half * 4, half * 4 + 4):
            for pose in range(4):
                a = resized(sheet_of(octant, pose), scale[half])
                a[..., :3] = np.clip(a[..., :3] * (want / have), 0, 255).astype(np.uint8)
                if half == 1 and args.art == "p55":
                    a = squeezed(a)
                x, y, share = ground_point(a, args.art, pose, octant * 45)
                worst = min(worst, share)
                under = a.shape[0] - y - SOLE
                y += max(under, 0.0) * RAISE[pose]
                placed.append((a, x, y, share))
    half_w = max(max(x, a.shape[1] - x) for a, x, _, _ in placed)
    under = max(a.shape[0] - y for a, _, y, _ in placed)
    if under > FOOT - PAD:
        raise SystemExit(f"a figure reaches {under:.0f} px under its ground point, FOOT is {FOOT}")
    w = (int(2 * half_w) + 2 * PAD + 3) // 4 * 4
    h = (int(max(y for _, _, y, _ in placed)) + FOOT + PAD + 3) // 4 * 4
    out = Image.new("RGBA", (w * 4, h * 8))
    for i, (a, x, y, share) in enumerate(placed):
        octant, col = divmod(i, 4)
        row = BASE_OCT[octant]
        out.alpha_composite(Image.fromarray(a, "RGBA"), (round(col * w + w / 2 - x), round((row + 1) * h - FOOT - y)))
        print(octant, col, "overlap", round(share, 2), "under", round(a.shape[0] - y), end="; " if col < 3 else "\n")
    out.save(VIEW / args.art / "rivet_slide.png", optimize=True)
    print("cell", w, h, "foot", FOOT, "worst overlap", round(worst, 2), "scales", np.round(scales, 2))


if __name__ == "__main__":
    main()
