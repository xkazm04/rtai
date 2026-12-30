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
import rivet_paint_neck as neck
import rivet_paint_poses as poses
import rivet_stand as stand

CRISP = 0.5
DRIFT = 0.12  # a cell's metal may be this far from the shade its facing has
ALIKE = 45  # a channel apart: beyond it the painter has drawn something else there, not another shade
CHIN = ("p55", "rivet_run8", 0)  # facing us he has a long chin over his neck there; on the stand and in the painting a short one
JOINT = {  # a limb that ended behind the band ends in the air now: cell's neck, the limb's end, and how far it goes on
    ("p55", "rivet_strike", 120, 82): ((143, 38, 166, 70), (-9, 14)), ("p70", "rivet_strike", 113, 115): ((140, 84, 160, 103), (-5, 9)),
}
EDGE = {"p70": 3, "p55": 2}  # texels: his outline
BIB = (0.78, 1.22)  # how far the painter's bare metal is drawn to the chest under it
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
    """Every painted slot of a picture in the texels of its cell: (place, cell, plate, hole, painting, what the slot shows)."""
    whole = stand.keyed(folder / "out" / f"{name}.png")
    if whole.shape[:2] != poses.SIZE[::-1]:
        whole = np.asarray(Image.fromarray(whole).resize(poses.SIZE, Image.LANCZOS))
    whole = whole.astype(np.float32)
    whole[..., :3] *= whole[..., 3:] / 255
    spots = [p for p in json.loads((folder / "refs" / f"{name}.json").read_text(encoding="utf-8")) if p["sheet"]]
    cut, out = np.asarray(Image.open(folder / "refs" / f"{name}.png").convert("RGB")), []
    for p in spots:
        box, old = poses.boxed(p), poses.cells(p["art"], p["sheet"])[p["cell"]]
        plate, gone = neck.hole(old, p["art"], p["sheet"], p["mid"])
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
        shown = poses.framed(np.full((*row[4].shape[:2], 4), 255, np.float32))
        shown = ndimage.binary_erosion(paint.back(shown, m, p, row[1].shape)[..., 3] > 250, iterations=1)
        new = np.clip(new + CRISP * (new - cv2.GaussianBlur(new, (0, 0), 0.8)), 0, 255)  # as crisp as his other sheets
        new[..., :3] = np.clip(new[..., :3] / np.maximum(new[..., 3:] / 255, 1 / 255), 0, 255)
        row[4:] = [new, shown]
    return out


def crumbs(new: np.ndarray, full: np.ndarray) -> np.ndarray:
    """What lies loose beside the new neck and hung on the old band before."""
    solid = new[..., 3] > 60
    held = neck.lumps(solid, solid, 40)
    return (new[..., 3] > 0) & ~ndimage.binary_dilation(held, iterations=2) & ndimage.binary_dilation(full, iterations=8)


def chin(old: np.ndarray, new: np.ndarray, plate: np.ndarray, mid: tuple) -> np.ndarray:
    """From the lower edge of his visor to the band."""
    out = np.zeros(plate.shape, bool)
    xs = np.nonzero(plate.any(axis=0))[0]
    slit = (old[: mid[1] - 8, xs.min() : xs.max(), 0] > 225) & (old[: mid[1] - 8, xs.min() : xs.max(), 1] > 125)
    slit = ndimage.binary_opening(slit & (old[: mid[1] - 8, xs.min() : xs.max(), 2] < 90), np.ones((2, 4)))
    top = np.nonzero(slit.any(axis=1))[0].max() + 5
    out[top : np.nonzero(plate.any(axis=1))[0].max(), xs.min() + 4 : xs.max() - 3] = True
    return out & (new[..., 3] > 128)


def rimmed(a: np.ndarray, full: np.ndarray, art: str) -> np.ndarray:
    """The outline where the painting was cut off in the open, as thick as his own."""
    solid = a[..., 3] > 128
    edge = solid & ~ndimage.binary_erosion(solid, paint.disc(EDGE[art] - 1), border_value=1) & full
    edge |= full & (a[..., 3] > 0) & ~solid
    out = a.copy()
    out[edge, :3] = np.minimum(a[edge, :3], (18, 11, 9))
    return out


def joined(a: np.ndarray, key: tuple) -> np.ndarray:
    """A limb drawn on, under what is there."""
    if key not in JOINT:
        return a
    (x0, y0, x1, y1), (dx, dy) = JOINT[key]
    part = np.zeros_like(a)
    for k in (1, 0.5):  # the longer step first, so that the nearer one lies over it
        step = part[y0 + round(k * dy) : y1 + round(k * dy), x0 + round(k * dx) : x1 + round(k * dx)]
        step[:] = np.where(a[y0:y1, x0:x1, 3:] > 128, a[y0:y1, x0:x1], step)
    return np.where(a[..., 3:] < 128, part, a)


def metal(rows: list) -> np.ndarray:
    """What the painter's bare metal is multiplied by to be the lit chest right under it, in one facing."""
    chest, bare = [], []
    for _, old, plate, gone, new, _ in rows:
        ys, xs = np.nonzero(plate)
        low, (left, right) = ys.max(), np.percentile(xs, (15, 85)).astype(int)
        under = np.zeros(plate.shape, bool)
        under[low : low + 26, left:right] = True
        lit = [(a[..., 3] > 250) & (a[..., :3].max(axis=2) > 125) & (paint.vivid(a)[..., 0] == 0) for a in (old, new)]
        chest.append(old[under & ~gone & lit[0]][:, :3])
        bare.append(new[gone & lit[1] & (new[..., 1] < 170)][:, :3])
    ratio = np.median(np.concatenate(chest), axis=0) / np.median(np.concatenate(bare), axis=0)
    return np.clip(ratio, *BIB)


def tones(rows: list, bright: dict) -> dict:
    """The gains of each cell: one paint for a facing of a sheet, and metal near that facing's own."""
    found, out = {}, {}
    for p, old, _, gone, new, _ in rows:
        want = bright[p["art"]] / shade(p["art"], p["sheet"], p["cell"])
        same = old * (np.abs(old[..., :3] - new[..., :3]).max(axis=2) < ALIKE)[..., None]
        with np.errstate(all="ignore"):
            found.setdefault((p["art"], p["sheet"], p["row"]), []).append(paint.gains(new, same, gone, want, 0.0))
    for key, v in found.items():
        usual = np.nanmedian(np.stack(v), axis=0)
        near = [np.clip(np.where(np.isfinite(g), g, usual), usual * (1 - DRIFT), usual * (1 + DRIFT)) for g in v]
        out[key] = [np.stack([g[0], usual[1]]) for g in near]
        if key[1] not in neck.STRIDES + neck.LYING:
            same = metal([r for r in rows if (r[0]["art"], r[0]["sheet"], r[0]["row"]) == key])
            out[key] = [np.stack([same, usual[1]]) for _ in near]
    return out


def pack(folder: Path, names: list, to: Path, done: Path) -> None:
    sheets = {}
    bright = {art: orange_of(art, done) for art in paint.ARTS}
    for name in names:
        rows = taken(folder, name, done)
        tone = tones(rows, bright)
        for p, old, plate, gone, new, shown in rows:
            key, seen = (p["art"], p["sheet"]), new[..., 3] > 128
            if key not in sheets:
                sheets[key] = np.asarray(Image.open(poses.source(*key)).convert("RGBA")).copy()
            new = toned(new, tone[(*key, p["row"])].pop(0))
            full = paint.leftover(old, new, gone, plate) & ~neck.over(old, *key, p["mid"]) & ~neck.eyes(old, key[1])
            if (*key, p["row"]) == CHIN:
                full |= chin(old, new, plate, p["mid"])
            ink = (new[..., 3] > 128) & (new[..., :3].max(axis=2) < 80) & (old[..., 3] < 200)
            full |= ink & ndimage.binary_dilation(full, paint.disc(paint.INK + 1))  # his new outline, in the open
            full &= shown
            worn = np.where(full[..., None], paint.worn(old, new, full), old)  # a thin hose beside it stays
            worn[crumbs(worn, full)] = 0
            worn = joined(rimmed(worn, full, key[0]), (*key, *p["mid"]))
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
