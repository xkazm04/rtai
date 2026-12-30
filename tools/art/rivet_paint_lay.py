"""n45 neck-stand: the way back of rivet_paint_poses.py, from a painted picture into the sheets.

A slot is laid over its cell by a shift (ECC); one that does not fit gets the shift most of the picture has.
Metal and paint are brought to the sheet's own shade by one pair of gains a facing, so that the paint does
not flicker from step to step. The paint is as bright in the game as on the finished stand (rivet_level.json).
"""

import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

import rivet_hips as hips
import rivet_paint as paint
import rivet_paint_poses as poses
import rivet_stand as stand

DRIFT = 0.12  # a cell's metal may be this far from the shade its facing has
FAR = 4  # pixels a slot may have moved more than the rest of its picture


def table() -> dict:
    return json.loads((hips.ROOT / "project/data/tables/rivet_level.json").read_text(encoding="utf-8"))["sheets"]


def orange_of(art: str, done: Path) -> np.ndarray:
    """The finished stand's orange as the game shows it."""
    parts = [a[paint.orange(a)][:, :3] for a in poses.finished(done, art)]
    return np.median(np.concatenate(parts), axis=0) * table()[f"{art}/stand/rivet_frames"]["gain"][0]


def shade(art: str, sheet: str, cell: int) -> np.ndarray:
    row = table().get(f"{art}/{sheet}")
    return np.array(row["gain"][cell // row["by"]] if row else poses.GRADE.get((art, sheet), (1, 1, 1)))


def toned(new: np.ndarray, tone: np.ndarray) -> np.ndarray:
    """The painting in the sheet's shade. His rust is warm too: only what has little green is paint."""
    share = paint.vivid(new) * np.clip((0.62 - new[..., 1:2] / np.maximum(new[..., :1], 1)) / 0.12, 0, 1)
    out = new.copy()
    out[..., :3] = np.clip(new[..., :3] * (tone[0] * (1 - share) + tone[1] * share), 0, 255)
    return out


def shift(new: np.ndarray, old: np.ndarray, gone: np.ndarray):
    try:
        return paint.moved(new, old, gone)
    except (cv2.error, SystemExit):
        return None


def taken(folder: Path, name: str, done: Path) -> list:
    """Every painted slot of a picture in the texels of its cell: (place, cell, plate, hole, painting)."""
    whole = stand.keyed(folder / "out" / f"{name}.png")
    if whole.shape[:2] != poses.SIZE[::-1]:
        whole = np.asarray(Image.fromarray(whole).resize(poses.SIZE, Image.LANCZOS))
    whole = whole.astype(np.float32)
    whole[..., :3] *= whole[..., 3:] / 255
    spots = [p for p in json.loads((folder / "refs" / f"{name}.json").read_text(encoding="utf-8")) if p["sheet"]]
    cut, out = np.asarray(Image.open(folder / "refs" / f"{name}.png").convert("RGB")), []
    for p in spots:
        box, old = poses.boxed(p), poses.cells(p["art"], p["sheet"])[p["cell"]]
        plate, gone = poses.hole(old, p["art"], p["sheet"], p["mid"])
        big = paint.shown(np.dstack([gone * 255] * 4).astype(np.uint8), p)[..., 3] > 60
        out.append([p, old, plate, gone, whole[box], shift(paint.onto(whole[box], paint.GREEN), cut[box], big)])
    fits = np.array([m[-1][:, 2] for m in out if m[-1] is not None])
    usual = np.median(fits, axis=0)
    for row in out:
        m, p = row[-1], row[0]
        if m is None or np.abs(m[:, 2] - usual).max() > FAR / 2:
            print(f"{name}: {p['art']} {p['sheet']} {p['cell']} does not fit by itself, laid like the others")
            m = np.array([[1, 0, usual[0]], [0, 1, usual[1]]], np.float32)
        new = paint.back(row[4], m, p, row[1].shape)
        new[..., :3] = np.clip(new[..., :3] / np.maximum(new[..., 3:] / 255, 1 / 255), 0, 255)
        row[4:] = [new]
    return out


def crumbs(new: np.ndarray, full: np.ndarray) -> np.ndarray:
    """What lies loose beside the new neck and hung on the old band before."""
    solid = new[..., 3] > 60
    held = poses.lumps(solid, solid, 40)
    return (new[..., 3] > 0) & ~ndimage.binary_dilation(held, iterations=2) & ndimage.binary_dilation(full, iterations=8)


def tones(rows: list, bright: dict) -> dict:
    """The gains of each cell: one paint for a facing of a sheet, and metal near that facing's own."""
    found, out = {}, {}
    for p, old, _, gone, new in rows:
        want = bright[p["art"]] / shade(p["art"], p["sheet"], p["cell"])
        with np.errstate(all="ignore"):
            found.setdefault((p["art"], p["sheet"], p["row"]), []).append(paint.gains(new, old, gone, want))
    for key, v in found.items():
        usual = np.nanmedian(np.stack(v), axis=0)
        near = [np.clip(np.where(np.isfinite(g), g, usual), usual * (1 - DRIFT), usual * (1 + DRIFT)) for g in v]
        out[key] = [np.stack([g[0], usual[1]]) for g in near]
    return out


def pack(folder: Path, names: list, to: Path, done: Path) -> None:
    sheets = {}
    bright = {art: orange_of(art, done) for art in paint.ARTS}
    for name in names:
        rows = taken(folder, name, done)
        tone = tones(rows, bright)
        for p, old, plate, gone, new in rows:
            key, seen = (p["art"], p["sheet"]), new[..., 3] > 128
            if key not in sheets:
                sheets[key] = np.asarray(Image.open(poses.source(*key)).convert("RGBA")).copy()
            new = toned(new, tone[(*key, p["row"])].pop(0))
            full = paint.leftover(old, new, gone, plate) & ~poses.over(old, *key, p["mid"]) & ~poses.eyes(old, key[1])
            worn = np.where(full[..., None], paint.worn(old, new, full), old)  # a thin hose beside it stays
            worn[crumbs(worn, full)] = 0
            torn = int((gone & (old[..., 3] > 200) & ~seen).sum())
            if torn > 0.25 * gone.sum():
                print(f"{name}: {key[0]} {key[1]} {p['cell']}: {torn} of {int(gone.sum())} texels came back empty")
            (h, w), cols = old.shape[:2], poses.GRIDS[p["sheet"]][0]
            y, x = p["cell"] // cols * h, p["cell"] % cols * w
            sheets[key][y : y + h, x : x + w] = worn
    for (art, sheet), a in sheets.items():
        path = to / f"{art}_{sheet}_paint.png" if to else hips.ART / art / "stand" / f"{sheet}_paint.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        Image.fromarray(a).save(path, optimize=True)
        print(path.as_posix())
