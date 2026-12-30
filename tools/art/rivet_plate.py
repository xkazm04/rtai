"""n45 walk-collar: one steel collar on Rivet's bare stand, walk and run.

usage: python tools/art/rivet_plate.py sheets <dir>              the pictures to have painted, into <dir>/refs
       python tools/art/rivet_plate.py pack <p55|p70> <dir>      from <dir>/out/<the same names>.png

sheets: every cell of the bare walk and run, and the stand, on chroma green, as SHEETS lists them; beside
each picture a .json says which cell lies where. The street walk and the stand are whole busts; the others
are close-ups of his neck, 64 a picture, as large (1.5 pixels a texel).
pack: takes the pictures painted again with a steel hoop for a collar and writes the twins the game draws
with --walk-collar-n45, stand/rivet_{frames,walk8,run8}_plate.png. A painting is laid over its cell again
(ECC, a shift) and used only where the old collar was and where the hoop is; every other texel is the
shipped one. The hoop's colour is divided by the metal factor the game gives that row (rivet_level.json),
so it has one orange standing, walking and running.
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

SIZE, GREEN, UP = (1659, 948), (0, 177, 64, 255), 1.5
BUST, CLOSE = (138, 158), (132, 76)  # texels of a cell in a picture
BUST_TOP, CLOSE_TOP = -6, {"p70": 34, "p55": 20}  # its first row under his crown
FILES = {"stand": "stand/rivet_frames", "walk": "rivet_walk8", "run": "rivet_run8"}
# picture: pitch, whole busts or not, and what each of its rows holds: a sheet and a row of it, or for
# the keys a sheet and None (a column a facing, the cell whose collar is hidden least)
SHEETS = {
    "keys_70": ("p70", True, [("stand", None), ("walk", None), ("run", None), ("run", None)]),
    "keys_55": ("p55", True, [("stand", None), ("walk", None), ("run", None), ("run", None)]),
    "walk_a": ("p70", True, [("walk", r) for r in (0, 2, 4, 6)]),
    "walk_b": ("p70", True, [("walk", r) for r in (1, 3, 5, 7)]),
    "run_70": ("p70", False, [("run", r) for r in range(8)]),
    "walk_55": ("p55", False, [("walk", r) for r in range(8)]),
    "run_55": ("p55", False, [("run", r) for r in range(8)]),
}
LEVEL = hips.ROOT / "project/data/tables/rivet_level.json"
LO, HI = {"p70": 48, "p55": 40}, {"p70": 108, "p55": 92}  # the collar's rows under his crown, texels
ORANGE = np.array([242.0, 105.0, 5.0])  # the hoop's paint before the game's factor for the row
EDGE = 3  # texels round the old collar that are the painting's too: its ink
REACH = 8  # the hoop passes the old collar by no more, texels
OTHER = 30  # grey levels by which a painted texel is not the shipped one


def disc(n: int) -> np.ndarray:
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n, n))


def crown(a: np.ndarray) -> tuple:
    """The first row of his figure, and the middle of his helmet."""
    return int(np.nonzero((a[..., 3] > 100).any(axis=1))[0].min()), hips.dome(a)


def source(art: str, name: str) -> Path:
    graded = art == "p55" and name == "run"  # n44: the run the game draws has one row graded
    return hips.ART / art / (("stand/" if graded else "") + FILES[name] + ".png")


def grid(art: str, name: str) -> list:
    if name == "stand":
        return [[c] for c in hips.cells(source(art, name), stand.CELLS, 1)[0][:8]]
    return hips.cells(source(art, name), 8, 8)


def orange(a: np.ndarray) -> np.ndarray:
    """The collar's paint (and rust seams, which are thin)."""
    r, g, b = [a[..., k].astype(np.float32) for k in range(3)]
    hi = np.maximum(np.maximum(r, g), b)
    sat = (hi - np.minimum(np.minimum(r, g), b)) / np.maximum(hi, 1)
    hue = (g - b) / np.maximum(r - b, 1)
    return (a[..., 3] > 110) & (r == hi) & (hi > 92) & (sat > 0.66) & (hue < 0.62)


def eyes(a: np.ndarray) -> np.ndarray:
    """The lit slits of his visor and their edges, which are orange too."""
    r, g, b = [a[..., k].astype(int) for k in range(3)]
    warm = (g > 130) & (g * 100 > r * 58) & (b < 130) & (a[..., 3] > 110)
    lab, n = ndimage.label(warm)
    yellow = ndimage.sum(warm & (g > 150) & (g * 100 > r * 76) & (b < 110), lab, range(1, n + 1)) if n else []
    return ndimage.binary_dilation(np.isin(lab, 1 + np.nonzero(np.asarray(yellow) >= 12)[0]), iterations=4)


def patches(a: np.ndarray, art: str, at: tuple = None) -> np.ndarray:
    """The thick patches of orange where a cell can have its collar: its stripes, and rust on his helmet.
    `at`: the collar's centre, for a cell whose crown is not his highest texel (a raised claw), and how far
    round it to look (60 texels to a side and 30 up and down, unless it says)."""
    zone = np.zeros(a.shape[:2], np.uint8)
    if at:
        x, y, wide, high = (*at, 60, 30)[:4] if len(at) == 2 else at
        zone[max(0, y - high) : y + high, max(0, x - wide) : x + wide] = 1
    else:
        top, cx = crown(a)
        zone[top + LO[art] : top + HI[art], max(0, cx - 68) : cx + 68] = 1
    paint = (orange(a) & ~eyes(a)).astype(np.uint8) * zone
    core = cv2.morphologyEx(paint, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    n, lab, stats, _ = cv2.connectedComponentsWithStats(cv2.dilate(core, np.ones((3, 3), np.uint8)) & paint)
    return np.isin(lab, [i for i in range(1, n) if stats[i, cv2.CC_STAT_AREA] >= 14])


def changed(patch: np.ndarray, other: np.ndarray) -> np.ndarray:
    """The patches the painting changed: rust on his helmet is the same in both."""
    lab, n = ndimage.label(patch)
    share = ndimage.mean(other, lab, range(1, n + 1)) if n else []
    return np.isin(lab, 1 + np.nonzero(np.asarray(share) > 0.25)[0])


def closed(mask: np.ndarray, n: int) -> np.ndarray:
    pad = np.pad(mask.astype(np.uint8), 2 * n)
    return cv2.morphologyEx(pad, cv2.MORPH_CLOSE, disc(n))[2 * n : -2 * n, 2 * n : -2 * n] > 0


def picked(cells: list, art: str, second: bool) -> int:
    """The cell of a row whose collar is hidden least; `second`: of its later half."""
    seen = [int(closed(patches(c, art), 13).sum()) for c in cells]
    half = len(seen) // 2
    return half + int(np.argmax(seen[half:])) if second else int(np.argmax(seen))


def sheets(folder: Path) -> None:
    (folder / "refs").mkdir(parents=True, exist_ok=True)
    for name, (art, whole, rows) in SHEETS.items():
        picture, places = Image.new("RGBA", SIZE, GREEN), []
        cells = {n: grid(art, n) for n in FILES}
        size, pitch = (BUST, 237) if whole else (CLOSE, 118)
        for j, (sheet, row) in enumerate(rows):
            for c in range(8):
                r = c if row is None else row
                cell = c if row is not None else picked(cells[sheet][r], art, (sheet, j) == ("run", 3))
                fig, k = Image.fromarray(cells[sheet][r][cell]), hips.STAND_FIT[art] if sheet == "stand" else 1.0
                fig = Image.fromarray(stand.scaled(fig, k)) if k != 1.0 else fig
                top, cx = crown(np.asarray(fig))
                x, y = round(cx - size[0] / 2), top + (BUST_TOP if whole else CLOSE_TOP[art])
                box = [c * 207 + (0 if whole else 4), j * pitch + (0 if whole else 2)]
                part = fig.crop((x, y, x + size[0], y + size[1])).convert("RGBa")
                big = part.resize((round(size[0] * UP), round(size[1] * UP)), Image.LANCZOS)
                picture.alpha_composite(big.convert("RGBA"), tuple(box))
                places.append({"sheet": sheet, "row": r, "cell": cell, "at": [x, y], "k": k, "slot": box + list(big.size)})
        picture.convert("RGB").save(folder / "refs" / f"{name}.png")
        (folder / "refs" / f"{name}.json").write_text(json.dumps(places), encoding="utf-8")


def grey(a: np.ndarray) -> np.ndarray:
    return cv2.cvtColor(stand.flat(a), cv2.COLOR_RGB2GRAY).astype(np.float32)


def laid(new: np.ndarray, old: np.ndarray, hidden: np.ndarray) -> np.ndarray:
    """The painted slot moved back over the picture it was painted from, the collar not looked at."""
    m = np.eye(2, 3, dtype=np.float32)
    look = np.where(ndimage.binary_dilation(hidden, iterations=8), 0, 255).astype(np.uint8)
    _, m = cv2.findTransformECC(grey(old), grey(new), m, cv2.MOTION_TRANSLATION, (3, 60, 1e-4), look, 5)
    if max(abs(m[0, 2]), abs(m[1, 2])) > 6:
        raise SystemExit(f"a painted bust moved by {m[0, 2]:.1f}, {m[1, 2]:.1f} pixels")
    return m


def onto(new: np.ndarray, m: np.ndarray, place: dict, shape: tuple) -> np.ndarray:
    """The painted slot in the texels of its cell, alpha multiplied in so no green comes along."""
    a = new.astype(np.float32)
    a[..., :3] *= a[..., 3:] / 255
    a = cv2.GaussianBlur(a, (0, 0), 0.45 * place["k"])
    k, half = UP * place["k"], (UP - 1) / 2
    to = np.array([[k, 0, half - place["at"][0] * UP], [0, k, half - place["at"][1] * UP]]) + np.array([[0, 0, m[0, 2]], [0, 0, m[1, 2]]])
    out = cv2.warpAffine(a, to, (shape[1], shape[0]), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
    out[..., :3] = np.clip(out[..., :3] / np.maximum(out[..., 3:] / 255, 1 / 255), 0, 255)
    return out


def dyed(old: np.ndarray, new: np.ndarray) -> np.ndarray:
    """The orange of the hoops of a painting: its middle value where the old collars' orange was."""
    core = [cv2.morphologyEx(orange(a).astype(np.uint8), cv2.MORPH_OPEN, disc(7)) > 0 for a in (old, new)]
    return np.median(new[core[1] & ndimage.binary_dilation(core[0], iterations=12)][:, :3], axis=0)


def worn(cell: np.ndarray, new: np.ndarray, inside: np.ndarray, art: str, tone: np.ndarray, dye: np.ndarray, at: tuple = None) -> np.ndarray:
    """`cell` with the painting's collar: only where the old one was and where the hoop is. `tone` for its
    steel, `tone` times `dye` for its orange; `inside`: the texels the picture showed."""
    paint = np.round(new).astype(np.uint8)
    other = cv2.blur(np.abs(grey(paint) - grey(cell)), (3, 3)) > OTHER
    old = closed(changed(patches(cell, art, at), other), 13)
    core = cv2.morphologyEx(orange(paint).astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)) > 0
    hoop = closed(changed(core & ndimage.binary_dilation(old, iterations=2 * REACH), other), 11)
    near = ndimage.binary_dilation(old | hoop, iterations=REACH)
    inked = ndimage.binary_dilation(hoop, iterations=EDGE)
    take = ndimage.binary_dilation(old, iterations=EDGE) | inked
    rim = ndimage.binary_dilation(hoop, iterations=2 * EDGE) & other  # its bevel, over a chin too
    # what is left of the old collar and its outline: ink beside his neck, or on a shoulder
    dark = cell[..., :3].max(axis=2) < 90
    wide = inside & ndimage.binary_dilation(old, iterations=2 * REACH)
    gone = wide & ~ndimage.binary_dilation(new[..., 3] > 128, iterations=2)
    lit = eyes(cell)
    tip = orange(cell) & other & ((new[..., 3] < 128) | (paint[..., :3].max(axis=2) < 120))
    gone |= wide & ndimage.binary_dilation(tip & ~lit, iterations=2) & ~lit
    bare = inside & ~ndimage.binary_dilation(new[..., 3] > 128) & dark
    rest = ndimage.binary_dilation((orange(cell) | dark) & other & ~lit) & ~lit
    take = (closed((take & near) | rim, 5) | ((bare | rest) & near) | gone) & (new[..., 3] + cell[..., 3] > 0) & ~lit
    # the metal beside the hoop in the cell's own shade: the painting browned the redder rows
    metal = ndimage.binary_dilation(take, iterations=10) & ~take & ~other & (cell[..., 3] > 200) & (cell[..., :3].max(axis=2) > 90)
    shade = np.ones(3)
    if metal.sum() > 60:
        shade = np.clip(np.median(cell[metal][:, :3], axis=0) / np.median(new[metal][:, :3], axis=0), 0.8, 1.25)
    ring = cv2.GaussianBlur(ndimage.binary_dilation(hoop, iterations=EDGE).astype(np.float32), (0, 0), 0.8)[..., None]
    r, b = new[..., 0], new[..., 2]
    vivid = np.clip(((r - b) / np.maximum(r, 1) - 0.45) / 0.3, 0, 1)[..., None]
    steel = ring * tone * (1 + vivid * (dye - 1)) + (1 - ring) * shade
    rgb = np.clip(new[..., :3] * steel, 0, 255)
    weight = cv2.GaussianBlur(take.astype(np.float32), (0, 0), 0.7)[..., None]
    weight = np.where(take[..., None], np.maximum(weight, ndimage.binary_erosion(take)[..., None]), 0)
    was, now = cell[..., 3:] / 255.0, new[..., 3:] / 255.0
    alpha = was * (1 - weight) + now * weight
    mixed = (cell[..., :3] * was * (1 - weight) + rgb * now * weight) / np.maximum(alpha, 1 / 255)
    out = np.where(weight > 0, np.dstack([mixed, alpha * 255]), cell)
    return np.round(np.clip(out, 0, 255)).astype(np.uint8)


def tones(art: str) -> dict:
    """Per sheet and row, what the hoop's colour is multiplied by so that the game shows one orange."""
    table = json.loads(LEVEL.read_text(encoding="utf-8"))["sheets"]
    gain = {}
    for name, file in FILES.items():
        rows = table[f"{art}/{file}"]
        for r in range(8):
            cell = r if name == "stand" else r * 8
            gain[name, r] = np.array(rows["gain"][min(cell // rows["by"], len(rows["gain"]) - 1)])
    mean = np.mean(list(gain.values()), axis=0)
    return {k: mean / g for k, g in gain.items()}


def pack(art: str, folder: Path) -> None:
    out = {n: np.asarray(Image.open(source(art, n)).convert("RGBA")).copy() for n in FILES}
    cells, tone = {n: grid(art, n) for n in FILES}, tones(art)
    for name, (pitch, _, _) in SHEETS.items():
        if pitch != art:
            continue
        old, new = [stand.keyed(folder / d / f"{name}.png") for d in ("refs", "out")]
        new = np.asarray(Image.fromarray(new).resize(old.shape[1::-1], Image.LANCZOS))  # a pixel off at times
        dye = np.append(ORANGE[:2] / dyed(old, new)[:2], 1.0)
        print(f"{name}: red and green times {np.round(dye[:2], 2)}")
        for place in json.loads((folder / "refs" / f"{name}.json").read_text(encoding="utf-8")):
            sheet, r, c = place["sheet"], place["row"], place["cell"]
            if name.startswith("keys") and sheet != "stand":
                continue
            x, y, w, h = place["slot"]
            box, cell = (slice(y, y + h), slice(x, x + w)), cells[sheet][r][c]
            m = laid(new[box], old[box], orange(old[box]) | orange(new[box]))
            (u, v), k = place["at"], place["k"]
            row, col = np.indices(cell.shape[:2])
            inside = (col * k > u + 2) & (col * k < u + w / UP - 3) & (row * k > v + 2) & (row * k < v + h / UP - 3)
            done = worn(cell, onto(new[box], m, place, cell.shape), inside, art, tone[sheet, r], dye)
            h, w = cell.shape[:2]
            y, x = (0, r * w) if sheet == "stand" else (r * h, c * w)
            out[sheet][y : y + h, x : x + w] = done
    for name, picture in out.items():
        path = hips.ART / art / "stand" / (Path(FILES[name]).name + "_plate.png")
        Image.fromarray(picture).save(path, optimize=True)
        print(path.relative_to(hips.ROOT).as_posix(), picture.shape[1::-1])


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("sheets", "pack"))
    ap.add_argument("what", nargs="+", help="<dir>, or <p55|p70> <dir>")
    args = ap.parse_args()
    if args.act == "sheets":
        sheets(Path(args.what[0]))
    else:
        pack(args.what[0], Path(args.what[1]))


if __name__ == "__main__":
    main()
