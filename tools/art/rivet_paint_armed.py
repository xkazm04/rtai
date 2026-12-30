"""n45 neck-stand: the painted neck in every armed sheet of his (stand/*_body.png), without a new image.

usage: python -W ignore tools/art/rivet_paint_armed.py [--only=<text>] [--from <dir>] [--to <dir>]

An armed cell holds his bare cell texel for texel (rivet_armed_body.py, _walk.py, _reload.py). So wherever it
still shows the shipped bare cell's texel and the painted bare sheet has another, it gets the painted one: gun,
arm and hand over his neck stay. Writes stand/<sheet>_body_paint.png beside each; a sheet whose bare one is not
painted yet is passed over. Run it after rivet_paint_poses.py. --from: painted sheets of a trial.
"""

import argparse
import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_armed_bare as bare  # noqa: E402
import rivet_armed_reload as reload  # noqa: E402
import rivet_hips as hips  # noqa: E402
import rivet_paint as paint  # noqa: E402

LEVEL = hips.ROOT / "project/data/tables/rivet_level.json"
HEAD = {"p70": 105, "p55": 88}  # rows under his crown a cell is known by
SURE = 0.25  # the share of those rows' texels that must be the bare cell's own
NEAR = 3  # a texel's channels may differ by this and be the same


def kind_of(name: str) -> str:
    return next((k for k, part in (("run", "_run8_"), ("walk", "_walk_"), ("walk", "_reload_")) if part in name), "stand")


def painted(art: str, kind: str, trial: Path) -> list:
    """The painted cells of a bare sheet, as rivet_armed_bare.cells has the shipped ones; None before it is painted."""
    own = hips.ART / bare.SHEETS[art, kind]
    path = own.parent.parent / art / "stand" / own.name if own.parent.name != "stand" else own
    path = path.with_name(f"{own.stem}_paint.png")
    if trial and (trial / f"{art}_{path.name}").exists():
        path = trial / f"{art}_{path.name}"
    if not path.exists():
        return None
    return hips.cells(path, 14, 1)[0][:8] if kind == "stand" else [c for row in hips.cells(path, 8, 8) for c in row]


def lies(a: np.ndarray, cell: np.ndarray, art: str) -> tuple:
    """Where `cell` lies in `a` (x, y) by his head, and the share of its texels that are the same there."""
    top, _ = bare.crown(cell)
    part = cell[top : top + HEAD[art]]
    xs = np.nonzero((part[..., 3] > 200).any(axis=0))[0]
    part = part[:, xs.min() : xs.max() + 1]
    room = 40
    wide = cv2.copyMakeBorder(a, room, room, room, room, cv2.BORDER_CONSTANT, value=(0, 0, 0, 0))
    if wide.shape[0] < part.shape[0] or wide.shape[1] < part.shape[1]:
        return (0, 0), 0.0
    solid = (part[..., 3] > 200).astype(np.float32)
    score = cv2.matchTemplate(wide[..., :3].astype(np.float32), part[..., :3].astype(np.float32), cv2.TM_SQDIFF, mask=cv2.merge([solid] * 3))
    x, y = cv2.minMaxLoc(score)[2]
    there = wide[y : y + part.shape[0], x : x + part.shape[1]].astype(int)
    same = (np.abs(there - part).max(axis=2) <= NEAR) & (solid > 0)
    return (x - room - int(xs.min()), y - room - top), float(same.sum() / solid.sum())


def moved(a: np.ndarray, by: tuple, shape: tuple) -> np.ndarray:
    return cv2.warpAffine(a, np.float32([[1, 0, by[0]], [0, 1, by[1]]]), shape[1::-1], flags=cv2.INTER_NEAREST)


def dressed(a: np.ndarray, was: np.ndarray, now: np.ndarray, by: tuple) -> np.ndarray:
    """The armed cell `a` with the painted cell's neck where it shows the bare one's."""
    was, now = [moved(c, by, a.shape) for c in (was, now)]
    new = np.abs(was.astype(int) - now).max(axis=2) > 0
    his = (np.abs(a.astype(int) - was).max(axis=2) <= NEAR) | ((a[..., 3] < 60) & (was[..., 3] < 60))
    his = his | (new & ndimage.binary_closing(his & new, np.ones((3, 3))) & (np.abs(a.astype(int) - was).max(axis=2) < 40))
    out = np.where((new & his)[..., None], now, a)
    alike = np.abs(out.astype(int) - now).max(axis=2) <= NEAR  # an end of the old band out of the armed drawing
    scrap = paint.orange(out) & ~alike & ndimage.binary_dilation(new, paint.disc(7)) & (was[..., 3] > 60)
    out = np.where(ndimage.binary_dilation(scrap, paint.disc(2))[..., None] & (new | scrap)[..., None], now, out)
    solid = out[..., 3] > 60
    lab, n = ndimage.label(solid)
    small = 1 + np.nonzero(ndimage.sum(solid, lab, range(1, n + 1)) < 40)[0]
    out[np.isin(lab, small) & ndimage.binary_dilation(new, paint.disc(10)) & ~(a[..., 3] < 1)] = 0
    return out


def reloads(path: Path, now: list) -> tuple:
    """A reload strip: his walking helmet and neck at the strip's own size."""
    art, name = path.parent.parent.name, path.stem.removeprefix("rivet_reload_").removesuffix("_body")
    end = "_left" if name.endswith("_left") else ""
    strip, out, seen = reload.Strip(art, name.removesuffix(end), end), [], []
    for i, a in enumerate(hips.cells(path, len(strip.faces), 1)[0]):
        strip.helmet(i)
        was, new = strip.chest, reload.lay(now[8 * strip.faces[i] + reload.PASSING], strip.laid, a.shape)
        solid = was[..., 3] > 200
        solid[strip.at[i][1] :] = False
        seen.append(float((np.abs(a.astype(int) - was).max(axis=2) <= NEAR)[solid].mean()))
        out.append(dressed(a, was, new, (0, 0)))
    return np.concatenate(out, axis=1), f"{len(out)} cells, {min(seen):.0%} to {max(seen):.0%} his own"


def sheet(path: Path, row: dict, trial: Path) -> tuple:
    art, kind = path.parent.parent.name, kind_of(path.stem)
    now = painted(art, kind, trial)
    if now is None:
        return None, f"the bare {kind} is not painted yet"
    if "_reload_" in path.stem:
        return reloads(path, now)
    was = bare.cells(art, kind)
    was = was if kind == "stand" else [c for r in was for c in r]
    cols, high = (row["by"], 8) if row["by"] > 1 else (len(row["gain"]), 1)
    out, seen = [], []
    for r, line in enumerate(hips.cells(path, cols, high)):
        for c, a in enumerate(line):
            known = [r * 8 + c * 8 // cols] if high > 1 else range(len(was))
            tries = [(*lies(a, was[k][:, ::w], art), k, w) for k in known for w in ((1, -1) if high == 1 else (1,))]
            by, share, k, way = max(tries, key=lambda t: t[1])
            seen.append(share)
            out.append(dressed(a, was[k][:, ::way], now[k][:, ::way], by) if share > SURE else a)
    rows = [np.concatenate(out[i * cols : (i + 1) * cols], axis=1) for i in range(high)]
    lost = [i for i, s in enumerate(seen) if s <= SURE]
    return np.concatenate(rows), f"{len(out)} cells, {min(seen):.0%} to {max(seen):.0%} his own" + (f", NOT FOUND {lost}" if lost else "")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--only", default="")
    ap.add_argument("--from", dest="trial", type=Path)
    ap.add_argument("--to", type=Path)
    args = ap.parse_args()
    table = json.loads(LEVEL.read_text(encoding="utf-8"))["sheets"]
    for path in sorted(hips.ART.glob("p[57][05]/stand/*_body.png")):
        art = path.parent.parent.name
        if args.only not in f"{art}/{path.stem}":
            continue
        out, told = sheet(path, table[f"{art}/stand/{path.stem.replace('_noflash', '')}"], args.trial)
        print(f"{art} {path.stem}: {told}", flush=True)
        if out is not None:
            to = args.to / f"{art}_{path.stem}_paint.png" if args.to else path.with_name(f"{path.stem}_paint.png")
            to.parent.mkdir(parents=True, exist_ok=True)
            Image.fromarray(out).save(to, optimize=True)


if __name__ == "__main__":
    main()
