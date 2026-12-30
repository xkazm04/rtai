"""n45 neck-stand: Rivet's bare stand with the hazard stripes painted on his neck.

usage: python tools/art/rivet_paint.py sheet <dir>    the picture to have painted, <dir>/refs/busts.png
       python tools/art/rivet_paint.py pack <dir> <painting.png>

sheet: the sixteen standing busts (eight facings, street rows first) on chroma green, the old band and
the top of the chest it hid cut out. busts.json says which cell lies where.
pack: lays each painted bust over its cell again (ECC, a shift) and takes from it only what was cut out:
neck, slope of the shoulders, top of the chest. Helmet, eyes, arms, hose, legs and their outline are the
shipped texels. Writes stand/rivet_frames_paint.png beside each stand; the game draws it with
--painted-neck-n45 (RivetPaint).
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
import rivet_hips as hips  # noqa: E402
import rivet_stand as stand  # noqa: E402

GREEN, SLOT, COLS = (0, 177, 64), (384, 256), 4
ARTS = {"p70": (1.85, 128), "p55": (2.3, 102)}  # pixels a texel, rows of a bust from the crown down
BELOW = {"p70": 9, "p55": 7}  # texels of the chest under the band that are painted anew too
INK = 3  # texels of an outline
BRIGHT = 1.05  # the paint over the band's orange: there is less of it to find him by
DIM = 85  # red of the band's orange in the helmet's shadow


def disc(n: int) -> np.ndarray:
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * n + 1, 2 * n + 1)) > 0


def cells(art: str) -> list:
    return hips.cells(hips.ART / art / "stand/rivet_frames.png", stand.CELLS, 1)[0][:8]


def crown(a: np.ndarray) -> int:
    return int(np.nonzero((a[..., 3] > 100).any(axis=1))[0].min())


def orange(a: np.ndarray, least: int = 150) -> np.ndarray:
    r, g, b = [a[..., k].astype(int) for k in range(3)]
    paint = (a[..., 3] > 128) & (r > least) & (g * 100 < r * 52) & (b * 100 < r * 30)
    return ndimage.binary_opening(paint, np.ones((3, 3)))


def band(a: np.ndarray) -> np.ndarray:
    """The striped band without its ink: its orange, closed over the black stripes."""
    paint = orange(a)
    pad = ndimage.binary_closing(np.pad(paint, 20), disc(8))[20:-20, 20:-20]
    lab, _ = ndimage.label(pad)
    return lab == 1 + int(np.argmax(np.bincount(lab.ravel())[1:]))


def helmet(a: np.ndarray, plate: np.ndarray) -> np.ndarray:
    """His head with its ink: the lit patches that lie above the band."""
    rows = np.nonzero(plate.any(axis=1))[0]
    lit = (a[..., 3] > 128) & (a[..., :3].max(axis=2) > 80) & ~ndimage.binary_dilation(plate, iterations=1)
    lit &= ~ndimage.binary_dilation(orange(a, DIM), iterations=1)
    lab, n = ndimage.label(lit)
    head = np.zeros(plate.shape, bool)
    for i in range(1, n + 1):
        ys = np.nonzero(lab == i)[0]
        if len(ys) > 60 and ys.mean() < rows.min() + 0.2 * len(rows) and ys.min() < rows.min():
            head |= lab == i
    head = ndimage.binary_fill_holes(ndimage.binary_closing(np.pad(head, 9), disc(5)))[9:-9, 9:-9]
    head = ndimage.binary_opening(np.pad(head, 9), disc(6))[9:-9, 9:-9]  # no scrap of the band on it
    dark = (a[..., :3].max(axis=2) < 80) & (a[..., 3] > 0)
    return (head | (ndimage.binary_dilation(head, disc(INK)) & dark)) & ~plate & ~ndimage.binary_dilation(orange(a, DIM) & ~head)


def gap(a: np.ndarray, art: str, plate: np.ndarray = None) -> np.ndarray:
    """What is painted anew: the band (`plate`), its ink and scraps, and the chest right under it."""
    plate = band(a) if plate is None else plate
    if not plate.any():
        return plate
    wide = ndimage.binary_dilation(plate, disc(INK + 1))
    ys, xs = np.nonzero(plate)
    core = plate.copy()  # the chest under it, not the shoulders beside it
    core[:, : int(np.percentile(xs, 12))] = False
    core[:, int(np.percentile(xs, 88)) :] = False
    down = np.zeros_like(plate)
    for k in range(BELOW[art] + 1):
        down |= np.roll(core, k, axis=0)
    out = wide | down
    head = helmet(a, plate)
    near = ndimage.binary_dilation(plate, disc(11))
    out |= ndimage.binary_dilation(orange(a, DIM) & near & ~head, disc(INK))  # its far corners
    left = (a[..., 3] > 128) & ~(out & ~head)
    thin = (a[..., 3] > 8) & ~ndimage.binary_dilation(ndimage.binary_opening(left, disc(3)), iterations=1)
    out |= thin & near
    for _ in range(4):  # the soft edge of what is gone
        out |= ndimage.binary_dilation(out) & (a[..., 3] > 0) & (a[..., 3] < 200) & near
    return out & ~head


def places() -> list:
    out = []
    for j, (art, (k, rows)) in enumerate(ARTS.items()):
        for i, a in enumerate(cells(art)):
            xs = np.nonzero((a[: crown(a) + rows, :, 3] > 100).any(axis=0))[0]
            at = [round((xs.min() + xs.max()) / 2 - SLOT[0] / k / 2), crown(a) - 4]
            out.append({"art": art, "cell": i, "k": k, "at": at, "rows": rows, "slot": [i % COLS * SLOT[0], (2 * j + i // COLS) * SLOT[1]]})
    return out


def shown(a: np.ndarray, p: dict) -> np.ndarray:
    """A cell in its slot of the picture, alpha multiplied in."""
    low = a.astype(np.float32)
    low[p["at"][1] + p["rows"] :] = 0
    low[..., :3] *= low[..., 3:] / 255
    k = p["k"]
    to = np.array([[k, 0, (k - 1) / 2 - p["at"][0] * k], [0, k, (k - 1) / 2 - p["at"][1] * k]])
    return np.clip(cv2.warpAffine(low, to, tuple(p.get("size", SLOT)), flags=cv2.INTER_CUBIC), 0, 255)


def onto(rgb: np.ndarray, green: tuple) -> np.ndarray:
    return rgb[..., :3] + np.array(green, np.float32) * (1 - rgb[..., 3:] / 255)


def picture(cut: bool) -> np.ndarray:
    out = np.empty((SLOT[1] * 4, SLOT[0] * COLS, 3), np.float32)
    for p in places():
        a = cells(p["art"])[p["cell"]].copy()
        if cut:
            a[gap(a, p["art"])] = 0
        x, y = p["slot"]
        out[y : y + SLOT[1], x : x + SLOT[0]] = onto(shown(a, p), GREEN)
    return np.round(np.clip(out, 0, 255)).astype(np.uint8)


def sheet(folder: Path) -> None:
    (folder / "refs").mkdir(parents=True, exist_ok=True)
    Image.fromarray(picture(True)).save(folder / "refs/busts.png")
    Image.fromarray(picture(False)).save(folder / "today_busts.png")
    (folder / "refs/busts.json").write_text(json.dumps(places()), encoding="utf-8")


def moved(new: np.ndarray, old: np.ndarray, hidden: np.ndarray) -> np.ndarray:
    """The shift that lays a painted slot over the cell's own picture; what was cut out is not looked at."""
    look = np.where(ndimage.binary_dilation(hidden, iterations=6), 0, 255).astype(np.uint8)
    grey = [cv2.cvtColor(a.astype(np.uint8), cv2.COLOR_RGB2GRAY).astype(np.float32) for a in (old, new)]
    _, m = cv2.findTransformECC(*grey, np.eye(2, 3, dtype=np.float32), cv2.MOTION_TRANSLATION, (3, 60, 1e-4), look, 5)
    if max(abs(m[0, 2]), abs(m[1, 2])) > 4:
        raise SystemExit(f"a painted bust moved by {m[0, 2]:.1f}, {m[1, 2]:.1f} pixels")
    return m


def back(slot: np.ndarray, m: np.ndarray, p: dict, shape: tuple) -> np.ndarray:
    """The painted slot (alpha multiplied in) in the texels of its cell."""
    k = p["k"]
    to = np.array([[k, 0, (k - 1) / 2 - p["at"][0] * k + m[0, 2]], [0, k, (k - 1) / 2 - p["at"][1] * k + m[1, 2]]])
    soft = cv2.GaussianBlur(slot, (0, 0), 0.4 * k)
    return cv2.warpAffine(soft, to, shape[1::-1], flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)


def vivid(a: np.ndarray) -> np.ndarray:
    """How much of a texel is orange paint, 0 to 1."""
    r, b = a[..., 0], a[..., 2]
    return np.clip(((r - b) / np.maximum(r, 1) - 0.5) / 0.25, 0, 1)[..., None]


def gains(new: np.ndarray, old: np.ndarray, hole: np.ndarray, orange_: np.ndarray = None, strip: float = 0.7) -> np.ndarray:
    """What the painting is multiplied by: its metal, for the shade the cell has right beside the gap, and
    its paint, for the band's orange or `orange_`. `strip`: how far the metal in the gap is drawn to that shade."""
    solid = (new[..., 3] > 250) & (old[..., 3] > 250) & (old[..., :3].max(axis=2) > 90)
    ring = ndimage.binary_dilation(hole, iterations=14) & ~ndimage.binary_dilation(hole, iterations=1) & solid
    ring &= ~orange(old, DIM) & ~(old[..., 1] > 150)
    metal = np.median(old[ring][:, :3], axis=0) / np.median(new[ring][:, :3], axis=0)
    top = np.maximum(new[..., 0], 1)
    lit = hole & (new[..., 3] > 250) & (top > 150) & ((new[..., 0] - new[..., 2]) / top > 0.7)
    want = np.median(old[band(old) & orange(old)][:, :3], axis=0) * BRIGHT if orange_ is None else orange_
    paint = want / np.median(new[lit][:, :3], axis=0)
    paint[2] = max(paint[2], 0.7)  # the band had no blue at all: without it chips and edges go yellow
    bare = hole & (new[..., 3] > 250) & (vivid(new)[..., 0] == 0) & (top > 90)
    under = np.median(new[bare][:, :3], axis=0) * metal  # the strip under the paint came greyer than his chest
    return np.stack([metal * (np.median(old[ring][:, :3], axis=0) / under) ** strip, paint])


def toned(new: np.ndarray, metal: np.ndarray, paint: np.ndarray) -> np.ndarray:
    out, share = new.copy(), vivid(new)
    out[..., :3] = np.clip(new[..., :3] * (metal * (1 - share) + paint * share), 0, 255)
    return out


def leftover(old: np.ndarray, new: np.ndarray, hole: np.ndarray, plate: np.ndarray = None) -> np.ndarray:
    """The gap with what is left of the band round it: ink and dim orange on a shoulder or the hose,
    unlike the painting there, and scraps in the open, where the painting has nothing."""
    head = helmet(old, band(old) if plate is None else plate)
    near = ndimage.binary_dilation(hole, disc(9)) & (old[..., 3] > 0)
    unlike = np.abs(cv2.blur(old[..., :3].astype(np.float32), (2, 2)) - cv2.blur(new[..., :3], (2, 2))).max(axis=2) > 50
    gone = ndimage.binary_opening(near & unlike & (new[..., 3] > 128), np.ones((2, 2)))
    under = np.cumsum(hole, axis=0) == hole.sum(axis=0)  # his riveted plates, under the gap, stay
    smear = (old[..., :3].max(axis=2) < 75) & (old[..., 3] > 128)  # but not the band's shadow on them
    smear = ndimage.binary_dilation(ndimage.binary_opening(smear, np.ones((3, 3))), disc(2))
    gone &= ~(under & hole.any(axis=0) & ~hole & ~smear)
    red, green, blue = [old[..., k].astype(int) for k in range(3)]
    warm = near & (red > 70) & (green * 100 < red * 55) & (blue * 100 < red * 35)  # orange in any light
    gone |= ndimage.binary_dilation(warm & ~head, disc(1)) & near
    far = ndimage.binary_dilation(hole, disc(18)) & (old[..., 3] > 0) & ~head  # its end behind his chin
    far &= (red > 110) & (green * 100 < red * 46) & (blue * 100 < red * 22)
    gone |= ndimage.binary_dilation(ndimage.binary_opening(far, np.ones((2, 2))), disc(3)) & ~head & (old[..., 3] > 0)
    lab, n = ndimage.label(warm & unlike & head)  # a corner of the band at his chin
    big = 1 + np.nonzero(ndimage.sum(lab > 0, lab, range(1, n + 1)) >= 12)[0] if n else []
    corner = ndimage.binary_dilation(np.isin(lab, big), disc(1)) & unlike
    full = ndimage.binary_closing(np.pad(hole | gone, 5), disc(1))[5:-5, 5:-5] & ~head
    empty = new[..., 3] < 128
    full |= near & ~ndimage.binary_dilation(~empty, disc(2))
    return full | corner | ndimage.binary_dilation(warm & (empty | (new[..., :3].max(axis=2) < 75))) & near


def worn(old: np.ndarray, new: np.ndarray, hole: np.ndarray) -> np.ndarray:
    """The cell with the painting where the band was cut out, and nowhere else. The seam is soft only
    where metal meets metal: in the open it would leave a ghost of the old outline."""
    solid = ndimage.minimum_filter(np.minimum(old[..., 3], new[..., 3]), 3) > 250
    soft = cv2.GaussianBlur(hole.astype(np.float32), (0, 0), 0.6)
    weight = np.where(solid, soft, 1.0)[..., None] * hole[..., None]
    was, now = old[..., 3:] / 255.0, new[..., 3:] / 255.0
    alpha = was * (1 - weight) + now * weight
    rgb = (old[..., :3] * was * (1 - weight) + new[..., :3] * now * weight) / np.maximum(alpha, 1 / 255)
    out = np.where(hole[..., None], np.dstack([rgb, alpha * 255]), old)
    body = np.pad(out[..., 3] > 128, 4)
    body = ndimage.binary_dilation(ndimage.binary_opening(body, disc(2)), disc(1))[4:-4, 4:-4]
    out[(ndimage.binary_dilation(hole, disc(9)) & ~body) | (out[..., 3] < 1)] = 0  # crumbs at the rim
    return np.round(np.clip(out, 0, 255)).astype(np.uint8)


def pack(folder: Path, painting: Path) -> None:
    whole, cut = stand.keyed(painting).astype(np.float32), picture(True)
    whole[..., :3] *= whole[..., 3:] / 255
    paths = {art: hips.ART / art / "stand/rivet_frames.png" for art in ARTS}
    out = {art: np.asarray(Image.open(p).convert("RGBA")).copy() for art, p in paths.items()}
    for p in json.loads((folder / "refs/busts.json").read_text(encoding="utf-8")):
        (x, y), art = p["slot"], p["art"]
        box, old = (slice(y, y + SLOT[1]), slice(x, x + SLOT[0])), cells(art)[p["cell"]]
        hole = gap(old, art)
        big = shown(np.dstack([hole * 255] * 4).astype(np.uint8), p)[..., 3] > 60
        m = moved(onto(whole[box], GREEN), cut[box], big)
        new = back(whole[box], m, p, old.shape)
        new[..., :3] = np.clip(new[..., :3] / np.maximum(new[..., 3:] / 255, 1 / 255), 0, 255)
        new, w = toned(new, *gains(new, old, hole)), old.shape[1]
        hole = leftover(old, new, hole)
        out[art][:, p["cell"] * w : (p["cell"] + 1) * w] = worn(old, new, hole)
        print(f"{art} cell {p['cell']}: shift {m[0, 2]:+.2f} {m[1, 2]:+.2f} px, {int(hole.sum())} texels")
    for art, a in out.items():
        Image.fromarray(a).save(paths[art].with_name("rivet_frames_paint.png"), optimize=True)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("sheet", "pack"))
    ap.add_argument("dir", type=Path)
    ap.add_argument("painting", type=Path, nargs="?")
    args = ap.parse_args()
    if args.act == "sheet":
        sheet(args.dir)
    else:
        pack(args.dir, args.painting)


if __name__ == "__main__":
    main()
