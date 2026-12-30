"""n45 neck-arms: the painted neck on the sheets whose weapon is still held by Rivet's older drawing.

usage: python -W ignore tools/art/rivet_paint_old.py [--only=<text>,<text>] [--art=p70|p55] [--to <dir>]

No image is made and nothing is drawn: every texel is moved from a finished sheet. The old band is cut out as
for his bare poses (rivet_paint_band.py: arms, hose, gun and eyes over it stay). In its place come
  1. the neck of his painted bare stand of the same facing, at the size of this drawing's helmet, hung where the
     band hung under it;
  2. beside and behind that neck, where the band was wider than he is, plain metal off the same stand's chest,
     darker towards the helmet.
His outline against the air stays, so no silhouette, foot, muzzle or hip table changes. The metal takes the shade
of the plates round the cut; the paint gets the brightness it has in the game on the finished stand.
Writes stand/<sheet>_paint.png, which RivetPaint draws. Spec: rivet_paint_old.json (cells read by hand).
"""

import argparse
import json
import sys
from functools import cache
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_hips as hips  # noqa: E402
import rivet_paint as paint  # noqa: E402
import rivet_paint_band as old  # noqa: E402

LEVEL = hips.ROOT / "project/data/tables/rivet_level.json"
# a sheet's ending: the bare facing of each of its cells (right facings, then left)
STRIPS = {
    "_left_windup": (5,), "_left_strike": (5,), "_left_fire": (5,), "_windup": (1, 0), "_thrust_recover": (1, 0, 5),
    "_thrust": (1, 0, 5), "_left": (5, 6, 7), "_diag": (1, 3, 5, 7), "": (0, 1, 2, 3, 4, 1, 0, 1),
}
GRIDS = {"rivet_walk_eq_": 4, "rivet_run8_eq_": 8}
RIM = {"p70": 3, "p55": 2}  # texels: his outline against the air
ZOOM, EVEN = 1.4, 0.6
SIZES = (0.65, 1.3)
SHADE = (0.5, 0.03, 0.85)  # the metal beside the neck: at the helmet, more a texel away from it, at most


def layout(name: str) -> tuple:
    """The columns of a sheet, its rows, and the facing of each cell."""
    for grid, cols in GRIDS.items():
        if name.startswith(grid):
            return cols, 8, [f for f in range(8) for _ in range(cols)]
    name = name.removesuffix("_noflash")
    if name.startswith("rivet_reload_"):
        faces = (5, 6, 7) if name.endswith("_left") else (0, 1, 2, 3, 4, 1, 1, 1)
    else:
        faces = next(f for end, f in STRIPS.items() if name.endswith(end))
    return len(faces), 1, list(faces)


@cache
def gains(key: str) -> dict:
    return json.loads(LEVEL.read_text(encoding="utf-8"))["sheets"].get(key, {})


def level(art: str, name: str, cell: int) -> np.ndarray:
    row = gains(f"{art}/{name.replace('_noflash', '')}")
    return np.array(row["gain"][cell // row["by"]] if row else (1, 1, 1), np.float32)


def top(band: np.ndarray) -> tuple:
    """The band's upper edge without its ends: columns and rows."""
    xs = np.nonzero(band.any(axis=0))[0]
    end = 0.05 * (xs[-1] - xs[0]) + 1
    xs = xs[(xs >= xs[0] + end) & (xs <= xs[-1] - end)]
    return xs, np.array([np.nonzero(band[:, x])[0][0] for x in xs])


def hung(shape: tuple, band: np.ndarray, at: tuple, size: float, art: str, face: int) -> np.ndarray:
    """The stand's neck in the texels of this cell: by the helmet's middle and the band's upper edge."""
    now, own, (mid, _, _) = old.stand(art, face)
    xs, ys = top(band)
    over = mid + (xs - at[0]) / size
    ox, oy = top(own)
    ok = (over > ox[0]) & (over < ox[-1])
    if ok.sum() < 6:  # only an end of it shows: middle over middle
        over, ok = np.clip(over, ox[0], ox[-1]), np.ones(len(xs), bool)
    down = float(np.median(ys[ok] - size * np.polyval(np.polyfit(ox, oy, 2), over[ok])))
    y, x = np.indices(shape[:2], np.float32)
    new = cv2.remap(now, (mid + (x - at[0]) / size).astype(np.float32), ((y - down) / size).astype(np.float32), cv2.INTER_LINEAR)
    new[..., :3] /= np.maximum(new[..., 3:] / 255, 1 / 255)
    return new


def plates(a: np.ndarray, hole: np.ndarray) -> np.ndarray:
    """The colour of his lit metal round the cut."""
    ring = ndimage.binary_dilation(hole, paint.disc(12)) & ~ndimage.binary_dilation(hole, paint.disc(2)) & (a[..., 3] > 250)
    ring &= (a[..., :3].max(axis=2) > 95) & (a[..., 1] < 150) & ~paint.orange(a, paint.DIM)
    return np.median(a[ring][:, :3], axis=0) if ring.sum() > 40 else np.array((128.0, 92, 72))


def metal(shape: tuple, art: str, face: int) -> np.ndarray:
    """The bare chest under his painted neck, laid side by side over a whole cell."""
    now, own, _ = old.stand(art, face)
    ys, xs = np.nonzero(own)
    x, y = int(np.median(xs)), ys.max() + 3
    tile = cv2.GaussianBlur(now[y : y + 16, x - 12 : x + 12, :3], (0, 0), 1.0)
    tile = np.hstack([tile, tile[:, ::-1]])
    tile = np.vstack([tile, tile[::-1]])
    return np.tile(tile, (shape[0] // tile.shape[0] + 1, shape[1] // tile.shape[1] + 1, 1))[: shape[0], : shape[1]]


def seen(whole: np.ndarray, art: str, name: str, cell: int, face: int, size: float, zoom: float = 1) -> np.ndarray:
    """A cell with its painted neck; the very same array where there is none to be seen. Only the window round his
    helmet is worked on."""
    key = old.key_of(art, name, cell)
    face, crown = old.SPEC["faces"].get(key, face), old.SPEC["crowns"].get(key)
    if crown == 0:
        return whole
    x, _, y = old.helmet(whole, art, crown and [round(v * zoom) for v in crown])
    wide = size * old.stand(art, face)[2][1]
    left, up = max(int(x - 1.7 * wide), 0), max(int(y - 8), 0)
    box = (slice(up, int(y + 2.4 * wide)), slice(left, int(x + 1.7 * wide)))
    glow = level(art, "stand/rivet_frames", face) / level(art, name, cell)
    part = dressed(whole[box], art, name, (x - left, y - up), face, size, glow)
    if part is None:
        return whole
    out = whole.copy()
    out[box] = part
    return out


def enlarged(whole: np.ndarray, art: str, name: str, cell: int, face: int, size: float) -> np.ndarray:
    """seen() for a neck too small for it: worked on ZOOM times larger; only the cut comes back."""
    high, wide = whole.shape[:2]
    soft = whole.astype(np.float32)
    soft[..., :3] *= soft[..., 3:] / 255
    big = cv2.resize(soft, None, fx=ZOOM, fy=ZOOM, interpolation=cv2.INTER_CUBIC).clip(0, 255)
    big[..., :3] = (big[..., :3] / np.maximum(big[..., 3:] / 255, 1 / 255)).clip(0, 255)
    big = big.round().astype(np.uint8)
    done = seen(big, art, name, cell, face, size * ZOOM, ZOOM)
    if done is big:
        return whole
    new = (np.abs(done.astype(int) - big).max(axis=2) > 0).astype(np.float32)
    new = cv2.resize(new, (wide, high), interpolation=cv2.INTER_AREA)
    small, out = cv2.resize(done, (wide, high), interpolation=cv2.INTER_AREA), whole.copy()
    at = (new > 0.5) & (whole[..., 3] > 0)
    out[at, :3] = small[at, :3]
    return out


def dressed(a: np.ndarray, art: str, name: str, at: tuple, face: int, size: float, glow: np.ndarray) -> np.ndarray:
    band, hole = old.cut(a, art, name, at, face, size)
    if band is None:
        return None
    new = hung(a.shape, band, at, size, art, face)
    want, share = plates(a, hole), paint.vivid(new)
    plain = hole & (new[..., 3] > 250) & (share[..., 0] == 0) & (new[..., 0] > 90)
    shade = np.clip(want / np.median(new[plain][:, :3], axis=0), 0.65, 1.3) if plain.sum() > 20 else np.ones(3)
    new[..., :3] = np.clip(new[..., :3] * (shade * (1 - share) + glow * share), 0, 255)
    dark = (a[..., :3].max(axis=2) < 70) & (a[..., 3] > 0)
    rim = hole & dark & ndimage.binary_dilation(a[..., 3] < 110, paint.disc(RIM[art]))
    head = ~hole & (a[..., 3] > 200) & (np.indices(a.shape[:2])[0] < np.median(np.nonzero(band)[0]) - 6)
    rim |= hole & dark & ndimage.binary_dilation(head & ~dark, paint.disc(RIM[art]))  # and the helmet's
    got = hole & (new[..., 3] > 128) & ~rim
    side = hole & ~got & ~rim & (a[..., 3] > 60)
    tile = metal(a.shape, art, face)
    tile = tile * (want / np.maximum(np.median(tile.reshape(-1, 3), axis=0), 1))
    lit = np.clip(SHADE[0] + SHADE[1] * ndimage.distance_transform_edt(~head), 0, SHADE[2])[..., None]
    out = a.copy()
    out[got, :3] = new[got][:, :3]
    out[side, :3] = np.clip(tile * lit, 0, 255)[side]
    return out


def sized(cells: list, art: str, name: str, faces: list) -> float:
    """How much larger his helmet is drawn here than on the bare stand: one figure for a sheet."""
    crowns = [old.SPEC["crowns"].get(old.key_of(art, name, i)) for i in range(len(cells))]
    found = [old.helmet(a, art, c)[1] / old.stand(art, f)[2][1] for a, c, f in zip(cells, crowns, faces) if c != 0]
    return float(np.clip(np.median(found), *SIZES))


def shares(cells: list, out: list, cols: int) -> np.ndarray:
    """How many texels of each step changed, against the better steps of its facing."""
    many = np.array([(a != b).any(axis=2).sum() for a, b in zip(cells, out)], float).reshape(-1, cols)
    return (many / np.maximum(np.percentile(many, 75, axis=1, keepdims=True), 1)).ravel()


def evened(cells: list, out: list, other: list, cols: int) -> list:
    """Steps of a run in which much less was found than in the rest: the larger scale's, if it found more."""
    was, now = shares(cells, out, cols), shares(cells, other, cols)
    return [b if was[i] < now[i] < 1 / EVEN else a for i, (a, b) in enumerate(zip(out, other))]


def cells_of(path: Path) -> list:
    return [c for row in hips.cells(path, *layout(path.stem)[:2]) for c in row]


def sheet(path: Path) -> np.ndarray:
    art, name = path.parent.name, path.stem
    cols, rows, faces = layout(name)
    cells = cells_of(path)
    size = old.SPEC["sizes"].get(f"{art}/{name.replace('_noflash', '')}") or sized(cells, art, name, faces)
    out = [seen(a, art, name, i, faces[i], size) for i, a in enumerate(cells)]
    out = [enlarged(a, art, name, i, faces[i], size) if a is b else b for i, (a, b) in enumerate(zip(cells, out))]
    if rows > 1:
        few = shares(cells, out, cols) < EVEN
        big = [enlarged(a, art, name, i, faces[i], size) if few[i] else out[i] for i, a in enumerate(cells)]
        out = evened(cells, out, big, cols)
    still = [i for i, (a, b) in enumerate(zip(cells, out)) if a is b]
    print(f"{art} {name}: {len(cells)} cells, size {size:.2f}" + (f", as they were: {still}" if still else ""), flush=True)
    return np.concatenate([np.concatenate(out[k * cols : (k + 1) * cols], axis=1) for k in range(rows)])


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--only", default="")
    ap.add_argument("--art", default="p70,p55")
    ap.add_argument("--to", type=Path)
    args = ap.parse_args()
    for path in sorted(p for art in args.art.split(",") for p in (hips.ART / art).glob("rivet_*.png")):
        gun = next((g for g in old.SPEC["weapons"] if f"_{g}" in path.stem), "")
        if not gun or path.stem.startswith("rivet_cut_") or not any(t in path.stem for t in args.only.split(",")):
            continue
        folder = args.to or path.parent / "stand"
        to = folder / (f"{path.parent.name}_{path.stem}_paint.png" if args.to else f"{path.stem}_paint.png")
        to.parent.mkdir(parents=True, exist_ok=True)
        Image.fromarray(sheet(path)).save(to, optimize=not args.to)


if __name__ == "__main__":
    main()
