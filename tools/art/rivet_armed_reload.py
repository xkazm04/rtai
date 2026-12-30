"""n45 armed-walk: Rivet changes the magazine in his own helmet (stand/rivet_reload_<gun>_body.png).

usage: python tools/art/rivet_armed_reload.py look <dir> <pitch> <gun> [left]   the cells: shipped, bare, new
       python tools/art/rivet_armed_reload.py pack                              the twins, their metal and their hip cuts
rivet_hips.py writes its table anew: run `pack` after it.

A reload cell keeps its arms, gun, magazine, chest and boots, in the metal of the bare walk of its facing.
Its helmet and painted neck go; those of the bare walk's passing step are laid there, as wide as the old helmet was. The game
draws the strip by that width (`size` in rivet_level.json), so the helmet has one size walking and reloading.
Spec: tools/art/rivet_armed_walk.json, <pitch>/reload/<gun>[_left]/<cell> or <pitch>/reload/<cell>[/left]:
  `keep`: polygons (texels from the cell's neck) of the gun and hands, which stay before his neck.
"""

import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_armed_bare as bare  # noqa: E402
import rivet_armed_walk as walk  # noqa: E402
import rivet_hips as hips  # noqa: E402

GUNS = ("pistol", "machine_pistol")
FACES = {"": (0, 1, 2, 3, 4, 1, 1, 1), "_left": (5, 6, 7)}  # the facing of each cell
TOP = {"p70": (78, 50), "p55": (56, 40)}  # rows over his neck that hold nothing but his helmet
SIZE = {("p70", ""): 0.987, ("p70", "_left"): 1, ("p55", ""): 0.959, ("p55", "_left"): 0.959}  # the cell's helmet to the walk's
SHADE = (30, 21, 18)  # where the strip's painted neck reaches lower and the bare walk has no chest
THIN = 13  # texels: what is narrower beside his neck is a shoulder
PASSING = 2  # the bare walk's column with both boots under him


class Strip:
    """One reload strip with the bare walk's cells of the same facings."""

    def __init__(self, art: str, gun: str, end: str) -> None:
        self.art, self.name, self.faces = art, f"rivet_reload_{gun}{end}", FACES[end]
        self.key, self.end = gun + end, end
        self.cells = hips.cells(hips.ART / art / f"{self.name}.png", len(self.faces), 1)[0]
        self.bare = bare.cells(art, "walk")
        self.spec = json.loads(walk.SPEC.read_text(encoding="utf-8"))[art].get("reload", {})
        level = json.loads(walk.LEVEL.read_text(encoding="utf-8"))["sheets"]
        self.gain = level[f"{art}/rivet_walk8"]["gain"]
        self.own = np.array(level[f"{art}/{self.name}"]["gain"][0])
        cuts = json.loads(walk.CUTS.read_text(encoding="utf-8"))
        row = cuts["upper"][f"{art}/{self.name}"]
        self.at = [row["cells"][str(i)]["at"] for i in range(len(self.faces))]
        legs = cuts["legs"][f"{art}/rivet_walk8"]["cells"]
        self.neck = [legs[str(8 * r + PASSING)]["at"] for r in range(8)]
        self.size = SIZE[art, end]

    def told(self, cell: int, key: str) -> list:
        for name in (f"{self.key}/{cell}", f"{cell}{'/left' if self.end else ''}"):
            if key in self.spec.get(name, {}):
                return self.spec[name][key]
        return []

    def toned(self, cell: int) -> np.ndarray:
        return walk.scaled(self.cells[cell], self.own / np.array(self.gain[self.faces[cell]]))

    def helmet(self, cell: int) -> np.ndarray:
        """The bare helmet and neck on the cell's own: as wide, one middle, neck over neck."""
        a, face, k = self.cells[cell], self.faces[cell], self.size
        him, neck, at = self.bare[face][PASSING], self.neck[face], self.at[cell]
        part = him.copy()
        part[~topped(him, self.art, neck)] = 0
        (left, right), (l, r) = span(a, at, self.art), span(him, neck, self.art)
        x = (left + right) / 2 - k * (l + r) / 2
        soft, best = self.soft(cell) & ~self.kept(cell), None
        crown = np.nonzero(part[..., 3].any(axis=1))[0].min()
        for low in range(-3, 7):
            y = max(at[1] - k * neck[1] + low, 1 - k * crown)
            out = lay(part, np.float32([[k, 0, x], [0, k, y]]), a.shape)
            bad = int((soft & (out[..., 3] < 128)).sum()) + 8 * abs(low)
            if best is None or bad < best[0]:
                best = bad, out, low
        y = max(at[1] - k * neck[1] + best[2], 1 - k * crown)
        self.laid = np.float32([[k, 0, x], [0, k, y]])  # rivet_paint_armed.py lays his painted neck so too
        self.chest = lay(him, self.laid, a.shape)
        self.said = f"{cell}: lowered {best[2]}, its own neck beside the new one {best[0] - 8 * abs(best[2])}"
        return best[1]

    def soft(self, cell: int) -> np.ndarray:
        x, y = self.at[cell]
        return bare.closed(ndimage.binary_dilation(bare.patches(self.cells[cell], self.art, (x, y)), iterations=2), 9)

    def kept(self, cell: int) -> np.ndarray:
        out = np.zeros(self.cells[cell].shape[:2], np.uint8)
        for points in self.told(cell, "keep"):
            cv2.fillPoly(out, [np.array(points, np.int32) + self.at[cell]], 1)
        return (out > 0) & ~bare.patches(self.cells[cell], self.art, tuple(self.at[cell]))

    def cell(self, cell: int) -> np.ndarray:
        out, helmet, keep = self.toned(cell), self.helmet(cell), self.kept(cell)
        gone = ndimage.binary_dilation(helmet[..., 3] > 60, iterations=5) & (np.indices(keep.shape)[0] < self.at[cell][1] - 6)
        gone[: self.at[cell][1] - TOP[self.art][1]] = True
        out[gone & ~keep] = 0
        low = self.soft(cell) & ~keep & (out[..., 3] > 0)
        out[low, :3] = np.where((self.chest[..., 3] > 200)[..., None], self.chest[..., :3], SHADE)[low]
        over = helmet[..., 3:].astype(np.float32) / 255 * ~(keep & (out[..., 3] > 128))[..., None]
        low = out[..., 3:].astype(np.float32) / 255
        alpha = over + low * (1 - over)
        rgb = (helmet[..., :3] * over + out[..., :3] * low * (1 - over)) / np.maximum(alpha, 1 / 255)
        out = np.round(np.dstack([rgb, alpha * 255])).astype(np.uint8)
        lab, n = ndimage.label(ndimage.binary_opening(out[..., 3] > 60, np.ones((3, 3))))
        big = 1 + np.nonzero(ndimage.sum(lab > 0, lab, range(1, n + 1)) > 60)[0]  # him, and a falling magazine
        out[~ndimage.binary_dilation(np.isin(lab, big), np.ones((3, 3)), iterations=2)] = 0
        return out


def span(him: np.ndarray, at: tuple, art: str) -> tuple:
    """His helmet's left and right side, above his hands."""
    y = round(at[1])
    seen = np.nonzero((him[max(0, y - TOP[art][0]) : y - TOP[art][1], :, 3] > 128).any(axis=0))[0]
    return int(seen.min()), int(seen.max()) + 1


def lay(part: np.ndarray, m: np.ndarray, shape: tuple) -> np.ndarray:
    a = part.astype(np.float32)
    a[..., :3] *= a[..., 3:] / 255
    a = cv2.warpAffine(a, m, shape[1::-1], flags=cv2.INTER_CUBIC)
    a = np.clip(a, 0, 255)
    a[..., :3] = np.clip(a[..., :3] * 255 / np.maximum(a[..., 3:], 1), 0, 255)
    return np.round(a).astype(np.uint8)


def topped(him: np.ndarray, art: str, at: tuple) -> np.ndarray:
    """His helmet with its ears, and his neck."""
    x, y = [round(v) for v in at]
    paint = bare.patches(him, art, (x, y, 48, 20))
    hull = np.zeros(paint.shape, np.uint8)
    cv2.fillConvexPoly(hull, cv2.convexHull(np.argwhere(paint)[:, ::-1].astype(np.int32)), 1)
    out = ndimage.binary_dilation(hull > 0, iterations=3)
    ends = [np.nonzero(out[:, c])[0].min() for c in np.nonzero(out.any(axis=0))[0]]
    low = 8 if art == "p70" else -3
    out[: min(ends[0], ends[-1]) - low] = True  # his ears and visor; his shoulders are lower
    for col, top in zip(np.nonzero(out.any(axis=0) & (hull.any(axis=0)))[0], ends[3:-3]):
        out[:top, col] = True
    out &= him[..., 3] > 0
    whole = cv2.morphologyEx(np.pad(out.astype(np.uint8), 12), cv2.MORPH_OPEN, bare.disc(THIN))[12:-12, 12:-12] > 0
    return out & ndimage.binary_dilation(whole, iterations=2)  # without the tips of his shoulders


def look(folder: Path, art: str, gun: str, end: str = "") -> None:
    strip, k = Strip(art, gun, "_left" if end else ""), 3
    high, wide = [v * k for v in strip.cells[0].shape[:2]]
    out = Image.new("RGB", (wide * len(strip.faces), high * 2))
    for i, face in enumerate(strip.faces):
        for j, a in enumerate((strip.toned(i), strip.cell(i))):
            tile = walk.shown(a, strip.gain[face], k)
            tile = walk.ruled(tile, np.array(strip.at[i]), k) if j == 0 else tile
            out.paste(tile.convert("RGB"), (i * wide, j * high))
        print(strip.said)
    path = Path(folder) / f"reload_{art}_{strip.key}.png"
    out.save(path)
    print(path, out.size, "size", strip.size)


def opened(strip: Strip, cells: list, row: dict) -> dict:
    """The strip's upper half on running legs (rivet_hips.json) with the new helmet inside its outlines."""
    out = json.loads(json.dumps(row))
    for i, a in enumerate(cells):
        cut = out["cells"][str(i)]
        m = np.zeros(a.shape[:2], np.uint8)
        for line in cut["cut"]:
            cv2.fillPoly(m, [np.array(line.split(), np.int32).reshape(-1, 2)], 1)
        head = (a[..., 3] > 60) & (np.indices(m.shape)[0] < strip.at[i][1] + 10)
        cut["cut"] = hips.outlines(hips.joined(((m > 0) | head).astype(np.uint8)))
    return out


def pack() -> None:
    table = json.loads(walk.LEVEL.read_text(encoding="utf-8"))
    cuts = json.loads(walk.CUTS.read_text(encoding="utf-8"))
    for art in ("p70", "p55"):
        for gun in GUNS:
            for end in FACES:
                strip = Strip(art, gun, end)
                cells = [strip.cell(i) for i in range(len(strip.faces))]
                sheet = np.concatenate(cells, axis=1)
                row = cuts["upper"][f"{art}/{strip.name}"]
                cuts["upper"][f"{art}/stand/{strip.name}_body"] = opened(strip, cells, row)
                path = hips.ART / art / "stand" / f"{strip.name}_body.png"
                Image.fromarray(sheet).save(path, optimize=True)
                gain = [strip.gain[face] for face in strip.faces]
                table["sheets"][f"{art}/stand/{strip.name}_body"] = {"by": 1, "gain": gain, "size": [strip.size]}
                print(path.relative_to(hips.ROOT).as_posix(), sheet.shape[1::-1])
    for path, rows in ((walk.LEVEL, table), (walk.CUTS, cuts)):
        path.write_text(json.dumps(hips.canonical(rows), indent=2) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    if sys.argv[1:2] == ["look"]:
        look(*sys.argv[2:])
    elif sys.argv[1:] == ["pack"]:
        pack()
    else:
        raise SystemExit(__doc__)
