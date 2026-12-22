"""n44 stand: pack the repainted bare stand (chroma green, 4 x 2) as Rivet's base strip.

usage: python tools/art/rivet_stand.py <p55|p70> <generated.png> [--walk]

Writes project/features/characters/art/view/<pitch>/stand/rivet_frames.png: the shipped
rivet_frames.png with its eight standing cells (0 to 7) replaced. Cell size, texel density and foot
line stay, so everything that reads the base strip reads this one.
The generated figures run right, front right, front, front left / left, back left, back, back right.
Each is sized so his helmet is as large as in the bare walk and run of the same facing (a first
guess by rivet_hips.girth, then `larger`; at the boss pitch less RivetFit.K, which the game draws one-row strips larger by), stands with its
soles on the strip's foot line and has its collar where his walk carries it (mean of the stride).
--walk: the rival, no drawing: the walk grid's own passing step (column 2) as the stand.
The six other cells are drawn at his running size too (the median of the old stands' excess).
The metal is not touched here: rivet_metal.py levels every sheet, this one too.
"""

import argparse
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_hips as hips  # noqa: E402

CELLS, FOOT = 14, 2  # RivetFrames.BASE_CELLS, PAD_PX (texels)
RES = 1.5
HEAD = {"p70": 0.5, "p55": 0.36}  # his head, of his height


def figures(path: Path) -> list:
    """The eight figures, keyed off the green, in reading order."""
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    top = np.maximum(r, b)
    alpha = np.clip(1.0 - (g - top - 20.0) / 50.0, 0.0, 1.0)
    clean = np.where(alpha < 1.0, np.minimum(g, top + 6.0), g)
    rgba = np.dstack([r, clean, b, alpha * 255.0]).astype(np.uint8)
    labels, n = ndimage.label(ndimage.binary_opening(alpha > 0.5))
    found = [(s, i + 1) for i, s in enumerate(ndimage.find_objects(labels)) if (labels[s] == i + 1).sum() > 5000]
    if len(found) != 8:
        raise SystemExit(f"{path}: {len(found)} figures, not 8")
    found.sort(key=lambda f: f[0][0].start)
    rows = [sorted(found[k : k + 4], key=lambda f: f[0][1].start) for k in (0, 4)]
    out = []
    for (y, x), i in rows[0] + rows[1]:
        box = (slice(max(0, y.start - 3), y.stop + 3), slice(max(0, x.start - 3), x.stop + 3))
        part = rgba[box].copy()
        part[~ndimage.binary_dilation(labels[box] == i, iterations=3)] = 0
        out.append(Image.fromarray(part, "RGBA"))
    return out


def scaled(fig: Image.Image, k: float) -> np.ndarray:
    size = (max(1, round(fig.width * k)), max(1, round(fig.height * k)))
    return np.asarray(fig.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA"))


def fitted(fig: Image.Image, want: float) -> np.ndarray:
    """`fig` resized until his helmet is `want` texels wide."""
    solid = np.asarray(fig)[: round(0.34 * fig.height), :, 3] > 128
    k = want / float(solid.sum(axis=1).max())  # the widest line of his upper third, ear discs and all
    for _ in range(4):
        a = scaled(fig, k)
        wide, sure = hips.girth(a, 0.7 * want, 1.5 * want)
        if sure < hips.SURE:
            raise SystemExit(f"no helmet circle found ({wide:.0f} of {want:.0f}, {sure:.2f})")
        k *= want / wide
    return a


def flat(a: np.ndarray) -> np.ndarray:
    k = a[..., 3:4] / 255.0
    return (a[..., :3] * k + 140.0 * (1.0 - k)).astype(np.uint8)


def larger(a: np.ndarray, art: str, grid: list) -> float:
    """How much larger than in `grid`'s cells his head is drawn in `a`: the drawings are the same
    design, so the head is laid over each cell at every size and the best fit counts (median)."""
    ys = np.nonzero((a[..., 3] > 100).any(axis=1))[0]
    top = a[ys.min() : ys.min() + int(len(ys) * HEAD[art])]
    xs = np.nonzero((top[..., 3] > 100).any(axis=0))[0]
    top, found = flat(top[:, xs.min() : xs.max() + 1]), []
    for cell in grid:
        ground = cv2.copyMakeBorder(flat(cell), 30, 30, 30, 30, cv2.BORDER_CONSTANT, value=(140,) * 3)
        best = (-1.0, 1.0)
        for k in np.arange(0.7, 1.4, 0.01):
            s = cv2.resize(top, None, fx=k, fy=k, interpolation=cv2.INTER_AREA)
            if s.shape[0] < ground.shape[0] and s.shape[1] < ground.shape[1]:
                best = max(best, (float(cv2.matchTemplate(ground, s, cv2.TM_CCOEFF_NORMED).max()), k))
        found.append(best[1])
    return 1.0 / float(np.median(found))


def lit(a: np.ndarray) -> np.ndarray:
    """The collar's orange as bright as the shipped sheets paint it, so rivet_hips finds it."""
    r, g = a[..., 0].astype(int), a[..., 1].astype(int)
    orange = r[(a[..., 3] > 200) & (r > 150) & (r - g > 75)]
    k = 235.0 / float(np.percentile(orange, 80))
    out = a.copy()
    out[..., :3] = np.clip(a[..., :3] * k, 0, 255)
    return out


def soles(a: np.ndarray) -> int:
    return int(np.nonzero((a[..., 3] > 128).any(axis=1))[0].max()) + 1


def shrink(base: Image.Image, w: int, k: float) -> None:
    """The roll, the sprawl and the other old cells at his running size, about the foot line."""
    for c in range(8, CELLS):
        box = (c * w, 0, (c + 1) * w, base.height)
        cell = base.crop(box).convert("RGBa")
        small = cell.resize((round(w * k), round(base.height * k)), Image.LANCZOS).convert("RGBA")
        base.paste((0, 0, 0, 0), box)
        x = c * w + round((w - small.width) / 2)
        y = base.height - FOOT - round((base.height - FOOT) * k)
        cut = (max(0, c * w - x), max(0, -y), min(small.width, (c + 1) * w - x), min(small.height, base.height - y))
        base.alpha_composite(small.crop(cut), (x + cut[0], y + cut[1]))


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("art", choices=sorted(hips.STAND_FIT))
    ap.add_argument("src", type=Path)
    ap.add_argument("--walk", action="store_true")
    args = ap.parse_args()
    folder = hips.ART / args.art
    base = Image.open(folder / "rivet_frames.png").convert("RGBA")
    walk = hips.cells(folder / "rivet_walk8.png", 8, 8)
    runs = hips.cells(folder / "rivet_run8.png", 8, 8)
    w, h = base.width // CELLS, base.height
    run, k = hips.run_girths(args.art), 1.0 / hips.STAND_FIT[args.art]
    figs = [] if args.walk else figures(args.src)
    old = hips.stand_sizes(args.art)
    shrink(base, w, 1.0 / (float(np.median(old)) * hips.STAND_FIT[args.art]))
    for o, row in enumerate(hips.OCT):
        want = run[row] * RES * k
        if args.walk:
            step = Image.fromarray(walk[row][2])
            step = step.crop(step.getbbox())
            size = (round(step.width * k), round(step.height * k))
            a = np.asarray(step.resize(size, Image.LANCZOS))
        else:
            a = fitted(figs[o], want)
            k_walk, k_run = [larger(a, args.art, g[row]) / k for g in (walk, runs)]
            a = scaled(figs[o], a.shape[1] / figs[o].width / (k_walk * k_run) ** 0.5)
        at = hips.collar(lit(a), args.art)
        stride = [(hips.collar(c, args.art), soles(c)) for c in walk[row]]
        side = float(np.mean([p[0] for p, _ in stride])) - walk[row][0].shape[1] / 2.0
        up = float(np.mean([s - p[1] for p, s in stride])) * k
        x, y = round(row * w + w / 2.0 + side * k - at[0]), h - FOOT - soles(a)
        left, right = x - row * w, x - row * w + a.shape[1]
        if left < 0 or right > w or y < 0:
            raise SystemExit(f"octant {o}: out of its cell ({left} to {right} of {w}, top {y})")
        base.paste((0, 0, 0, 0), (row * w, 0, (row + 1) * w, h))
        base.alpha_composite(Image.fromarray(a), (x, y))
        print(f"octant {o}: {a.shape[1]}x{a.shape[0]}, collar {soles(a) - at[1]} up (walk {up:.0f}), side {side * k:+.1f}")
    out = folder / "stand" / "rivet_frames.png"
    out.parent.mkdir(exist_ok=True)
    base.save(out, optimize=True)
    print(out.relative_to(hips.ROOT).as_posix(), base.size)


if __name__ == "__main__":
    main()
