"""n45 cop-low: the patrol cop's walk, run and rest with the pistol low, out of the redrawn plates.

usage: python tools/art/cop_patrol_low.py <round folder> [--look=<folder>]

The shipped aiming sheets were laid on plates (kit_redraw.py pack), Codex image_gen redrew only the arms
and the pistol, and this puts every figure back into its own cell: slid to where cap and boots cover the
shipped ones (the arms are what changed, so they do not count), the navy and the skin at the shipped
medians of the facing, loose specks dropped. Same sheet size, same cells, same boots: the soles measured
for the aiming sheets (street_patrol_anchors.gd) hold for these too.
Later plates win: a row redrawn on a second plate replaces the first try.
--look: each low sheet beside the shipped one.
"""

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit_redraw import key  # noqa: E402

VIEW = Path(__file__).resolve().parents[2] / "project/features/characters/art/view"
NAMES = {
    "cop_patrol_planted8_armed_walk.png": "cop_patrol_planted8_low_walk.png",
    "cop_patrol_planted8_armed_run.png": "cop_patrol_planted8_low_run.png",
    "cop_patrol_planted_armed_walk.png": "cop_patrol_planted_low_walk.png",
}
PLATES = {"p70": ("walk70", "run70"), "p55": ("walk55", "run55")}
SLIDE = 6


def paints(px: np.ndarray) -> list:
    """Where the uniform's navy and where the skin is."""
    r, g, b = (px[..., i].astype(int) for i in range(3))
    ink = px[..., 3] > 200
    return [ink & (b > r + 15) & (b > 60), ink & (r > 180) & (r > b + 60)]


def toned(new: np.ndarray, old: np.ndarray) -> np.ndarray:
    out = new.copy()
    for own, ref in zip(paints(new), paints(old)):
        if own.sum() > 50 and ref.sum() > 50:
            k = np.median(old[ref][:, :3], axis=0) / np.median(new[own][:, :3], axis=0)
            out[own, :3] = np.clip(new[own, :3] * k, 0, 255).round().astype(np.uint8)
    return out


def whole(px: np.ndarray) -> np.ndarray:
    """The man alone: whatever does not hang together with him is a speck or a neighbour's edge."""
    labels, n = ndimage.label(px[..., 3] > 40)
    if n > 1:
        sizes = ndimage.sum_labels(np.ones_like(labels), labels, range(1, n + 1))
        px = px.copy()
        px[(labels > 0) & (labels != int(np.argmax(sizes)) + 1)] = 0
    return px


def seated(old: np.ndarray, new: np.ndarray) -> tuple:
    """`new` slid to the best cover of the shipped cap (upper third) and boots (lowest fifth)."""
    ys = np.nonzero((old[..., 3] > 128).any(axis=1))[0]
    top, tall = ys[0], ys[-1] - ys[0]
    rows = np.r_[max(top - SLIDE, 0) : top + tall // 3, top + tall * 4 // 5 : min(ys[-1] + SLIDE, len(old))]
    flat = lambda a: a[..., :3].astype(float) * (a[..., 3:] / 255.0) + 128.0 * (1 - a[..., 3:] / 255.0)
    want, best = flat(old)[rows], None
    for dy in range(-SLIDE, SLIDE + 1):
        for dx in range(-SLIDE, SLIDE + 1):
            miss = np.abs(flat(np.roll(new, (dy, dx), (0, 1)))[rows] - want).mean()
            if best is None or miss < best[0]:
                best = (miss, dx, dy)
    miss, dx, dy = best
    return np.roll(new, (dy, dx), (0, 1)), (round(float(miss), 1), dx, dy)


def main() -> None:
    folder = Path(sys.argv[1])
    look = next((Path(a[7:]) for a in sys.argv[2:] if a.startswith("--look=")), None)
    sheets, worst = {}, []
    for pitch, plates in PLATES.items():
        for plate in plates:
            art = folder / "out" / f"{plate}.png"
            if not art.exists():
                print(f"{plate}: not drawn, skipped")
                continue
            plan = json.loads((folder / "plates" / plate / "plan.json").read_text())
            image = Image.open(art).convert("RGB").resize(plan["size"], Image.Resampling.LANCZOS)
            keyed = Image.fromarray(key(np.asarray(image)))
            for k in plan["crops"]:
                name = Path(k["sheet"]).name
                old = np.asarray(Image.open(VIEW / pitch / name).convert("RGBA"))
                out = sheets.setdefault((pitch, name), np.zeros_like(old))
                x0, y0, x1, y1 = k["crop"]
                size = (x1 - x0, y1 - y0)
                new = whole(np.asarray(keyed.crop(k["place"]).resize(size, Image.Resampling.LANCZOS)))
                was = old[y0:y1, x0:x1]
                new, how = seated(was, new)
                out[y0:y1, x0:x1] = toned(new, was)
                worst.append((*how, plate, k["cell"]))
    for (pitch, name), px in sheets.items():
        Image.fromarray(px).save(VIEW / pitch / NAMES[name], optimize=True)
        if look:
            pair = np.concatenate([np.asarray(Image.open(VIEW / pitch / name).convert("RGBA")), px], axis=1)
            back = Image.new("RGBA", (pair.shape[1], pair.shape[0]), (150, 170, 160, 255))
            back.alpha_composite(Image.fromarray(pair))
            look.mkdir(parents=True, exist_ok=True)
            back.convert("RGB").save(look / f"{pitch}_{NAMES[name][:-4]}.jpg")
    for row in sorted(worst, reverse=True)[:8]:
        print("cap and boots off by %.1f, slid %d, %d: %s %s" % row)


if __name__ == "__main__":
    main()
