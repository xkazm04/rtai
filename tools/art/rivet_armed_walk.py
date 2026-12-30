"""n45 armed-walk: Rivet walks and runs with a gun in his own body (stand/rivet_<walk|run8>_eq_<gun>_body.png).

usage: python tools/art/rivet_armed_walk.py look <dir> <pitch> <run|walk> <gun> [rows]   pictures of the cells
       python tools/art/rivet_armed_walk.py pack [--only=<text>]                        the twins and their metal

The shipped armed grids were painted from the bare ones: the same step, lean and helmet. A twin has its
grid's cells. In each the armed cell stays where it is (so the muzzle table holds), the bare cell of the same
step is laid under it by the helmet, and only the side of the gun arm is taken from the armed one, in the
bare one's metal; the bare helmet, neck and hose lie over it.
Spec: tools/art/rivet_armed_walk.json, polygons in texels from the bare cell's neck (rivet_hips.json `at`).
  <pitch>/<run|walk>/<row>: `arm`: what comes from the armed cell; `over`: his own texels above it;
    `lay`: laid over him where the armed cell has metal; `front`: a gun before his neck;
    `clear`: emptied (the armed cell's claw); `lend`: {"from": bare column, "poly": [...], "by": [x, y]}: put
    there from that bare step, or with "armed": 1 or a gun
    from the armed one ("under": 1, as from an armed one always: below his own helmet and neck),
    or with "kind": "run" from his run (the bare grid changes fist and hose over in some steps; the gun hand is the fist).
  <pitch>/<run|walk>/<row>/<bare column>, <pitch>/<run|walk>/<gun>/<row>[/<column>]: the same, instead of the row's.
"""

import argparse
import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_armed_bare as bare  # noqa: E402
import rivet_hips as hips  # noqa: E402

SPEC = hips.ROOT / "tools/art/rivet_armed_walk.json"
SEATS = hips.ROOT / "build/armed_walk_seats.json"  # where the bare cells lie, kept: finding them is slow
LEVEL = hips.ROOT / "project/data/tables/rivet_level.json"
CUTS = hips.ROOT / "project/data/tables/rivet_hips.json"
GUNS = {"p70": ("pistol", "gloria", "machine_pistol"), "p55": ("pistol",)}
KINDS = {"run": ("rivet_run8", 8), "walk": ("rivet_walk", 4)}  # the armed grid's stem and columns
GROUND = (105, 97, 105, 255)
ARM = 600  # texels: his gun arm can stand free of him, what is smaller is left over from the armed cell


def seat(a: np.ndarray, b: np.ndarray) -> list:
    """How far (x, y) the bare cell `b` is moved to lie on the armed cell `a`."""
    m = np.eye(2, 3, dtype=np.float32)
    m[:, 2] = (b.shape[1] - a.shape[1]) / 2, b.shape[0] - a.shape[0]
    _, m = cv2.findTransformECC(bare.grey(a), bare.grey(b), m, cv2.MOTION_TRANSLATION, (3, 200, 1e-5), None, 5)
    return [-round(float(m[0, 2])), -round(float(m[1, 2]))]


def scaled(a: np.ndarray, tone: np.ndarray) -> np.ndarray:
    out = a.astype(np.float32)
    out[..., :3] = np.clip(out[..., :3] * tone, 0, 255)
    return np.round(out).astype(np.uint8)


class Grid:
    """One armed grid with the bare one of the same step."""

    def __init__(self, art: str, kind: str, gun: str) -> None:
        stem, self.cols = KINDS[kind]
        self.art, self.kind, self.gun, self.stem = art, kind, gun, f"{stem}_eq_{gun}"
        self.armed = hips.cells(hips.ART / art / f"{self.stem}.png", self.cols, 8)
        self.bare = bare.cells(art, kind)
        self.spec = json.loads(SPEC.read_text(encoding="utf-8"))
        level = json.loads(LEVEL.read_text(encoding="utf-8"))["sheets"]
        self.gain = level[f"{art}/rivet_{kind}8"]["gain"]
        own = level.get(f"{art}/{self.stem}", {"gain": self.gain})["gain"]
        self.tone = [np.array(a) / np.array(b) for a, b in zip(own, self.gain)]
        cut = json.loads(CUTS.read_text(encoding="utf-8"))["legs"][f"{art}/rivet_{kind}8"]["cells"]
        self.at = [[cut[str(8 * r + c)]["at"] for c in range(8)] for r in range(8)]
        self.seats, self.lenders = self.found(), {}

    def found(self) -> list:
        kept = json.loads(SEATS.read_text(encoding="utf-8")) if SEATS.exists() else {}
        key = f"{self.art}/{self.stem}"
        if key not in kept:
            kept[key] = [[seat(self.armed[r][c], self.bare[r][c * 8 // self.cols]) for c in range(self.cols)] for r in range(8)]
            SEATS.parent.mkdir(exist_ok=True)
            SEATS.write_text(json.dumps(kept), encoding="utf-8")
        return kept[key]

    def told(self, row: int, col: int, key: str) -> list:
        """The polygons of `key`: the most particular the spec has."""
        rows, c = self.spec[self.art][self.kind], col * 8 // self.cols
        for name in (f"{self.gun}/{row}/{c}", f"{self.gun}/{row}", f"{row}/{c}", f"{row}"):
            if key in rows.get(name, {}):
                return rows[name][key]
        return []

    def other(self, gun: str) -> "Grid":
        return self.lender(self.kind, gun)

    def lender(self, kind: str, gun: str) -> "Grid":
        if (kind, gun) not in self.lenders:
            self.lenders[kind, gun] = Grid(self.art, kind, gun)
        return self.lenders[kind, gun]

    def neck(self, row: int, col: int) -> np.ndarray:
        """His neck's middle in the armed cell."""
        return np.array(self.at[row][col * 8 // self.cols]) + self.seats[row][col]

    def mask(self, row: int, col: int, polygons: list) -> np.ndarray:
        out = np.zeros(self.armed[row][col].shape[:2], np.uint8)
        for points in polygons:
            cv2.fillPoly(out, [np.array(points, np.int32) + self.neck(row, col).astype(np.int32)], 1)
        return out > 0

    def lent(self, row: int, col: int, layer: dict) -> np.ndarray:
        """Another bare step of the row with its neck on this one's."""
        c = layer["from"]
        x, y = self.neck(row, col) - self.at[row][c] + layer.get("by", (0, 0))
        shape = self.armed[row][col].shape
        source = self.bare[row][c]
        if "kind" in layer:
            other = self.lender(layer["kind"], self.gun)
            x, y = self.neck(row, col) - other.at[row][c] + layer.get("by", (0, 0))
            source = scaled(other.bare[row][c], np.array(other.gain[row]) / self.gain[row])
        elif layer.get("armed"):
            other = self if layer["armed"] == self.gun or layer["armed"] == 1 else self.other(layer["armed"])
            k = c * self.cols // 8
            x, y = self.neck(row, col) - other.neck(row, k) + layer.get("by", (0, 0))
            source = other.toned(row, k)
        return cv2.warpAffine(source, np.float32([[1, 0, x], [0, 1, y]]), shape[1::-1], flags=cv2.INTER_NEAREST)

    def under(self, row: int, col: int) -> np.ndarray:
        """The bare cell in the armed one's place."""
        a, b = self.armed[row][col], self.bare[row][col * 8 // self.cols]
        m = np.float32([[1, 0, self.seats[row][col][0]], [0, 1, self.seats[row][col][1]]])
        return cv2.warpAffine(b, m, a.shape[1::-1], flags=cv2.INTER_NEAREST)

    def toned(self, row: int, col: int) -> np.ndarray:
        return scaled(self.armed[row][col], self.tone[row])

    def head(self, him: np.ndarray, x: int, y: int) -> np.ndarray:
        """His helmet and neck: what is above the stripes' lower edge, between its ends."""
        paint = bare.closed(bare.patches(him, self.art, (x, y)), 15)
        lab, n = ndimage.label(paint)
        if n:
            paint = lab == 1 + int(np.argmax(ndimage.sum(paint, lab, range(1, n + 1))))
        hull = np.zeros(paint.shape, np.uint8)
        cv2.fillConvexPoly(hull, cv2.convexHull(np.argwhere(paint)[:, ::-1].astype(np.int32)), 1)
        out = ndimage.binary_dilation(hull > 0, iterations=3)
        for col in np.nonzero(out.any(axis=0))[0]:
            out[: np.nonzero(out[:, col])[0].min(), col] = True
        return out & (him[..., 3] > 0)

    def cell(self, row: int, col: int) -> np.ndarray:
        him, gun = self.under(row, col), self.toned(row, col)
        x, y = self.neck(row, col)
        top = self.head(him, x, y)
        for layer in self.told(row, col, "lend"):
            there = self.mask(row, col, [layer["poly"]]) & ~(top & bool(layer.get("armed") or layer.get("under")))
            him = np.where(there[..., None], self.lent(row, col, layer), him)
        mine = self.head(him, x, y)
        soft = bare.patches(self.armed[row][col], self.art, (x, y + 4))  # the armed cell's neck
        band = ndimage.binary_dilation(soft, iterations=2)
        mine |= (self.mask(row, col, self.told(row, col, "over")) | band) & (him[..., 3] > 128)
        out = np.where((self.mask(row, col, self.told(row, col, "arm")) & ~mine)[..., None], gun, him)
        metal = gun[..., 3] > 128
        lay = self.mask(row, col, self.told(row, col, "lay")) & metal & ~mine
        front = self.mask(row, col, self.told(row, col, "front")) & metal & ~ndimage.binary_dilation(soft)
        out = np.where((lay | front)[..., None], gun, out)
        out[self.mask(row, col, self.told(row, col, "clear")) & ~mine] = 0
        lab, n = ndimage.label(ndimage.binary_opening(out[..., 3] > 60, np.ones((4, 4))))
        him = 1 + np.nonzero(ndimage.sum(lab > 0, lab, range(1, n + 1)) > ARM)[0]
        out[~ndimage.binary_dilation(np.isin(lab, him), np.ones((3, 3)), iterations=3)] = 0
        return out


def shown(a: np.ndarray, gain: list, k: int) -> Image.Image:
    ground = Image.new("RGBA", a.shape[1::-1], GROUND)
    ground.alpha_composite(Image.fromarray(scaled(a, np.array(gain))))
    return ground.resize((ground.width * k, ground.height * k), Image.NEAREST)


def ruled(picture: Image.Image, neck: np.ndarray, k: int) -> Image.Image:
    """Lines every 20 texels from his neck, to read the polygons off."""
    pen = ImageDraw.Draw(picture)
    for axis in (0, 1):
        for v in range(-140, 141, 20):
            at = (neck[axis] + v) * k
            line = [(at, 0), (at, picture.height)] if axis == 0 else [(0, at), (picture.width, at)]
            pen.line(line, fill=(255, 255, 255, 255) if v == 0 else (150, 170, 190, 255))
            pen.text((at + 1, 0) if axis == 0 else (0, at + 1), str(v), fill=(255, 255, 255, 255))
    return picture


def look(folder: Path, art: str, kind: str, gun: str, rows: str, k: int, cols: str) -> None:
    """The rows' cells: the bare one, the shipped armed one and the new one below each other."""
    grid, folder = Grid(art, kind, gun), Path(folder)
    high, wide = [v * k for v in grid.armed[0][0].shape[:2]]
    picks, steps = [int(r) for r in rows], [int(c) for c in cols if int(c) < grid.cols]
    out = Image.new("RGB", (wide * len(steps), 3 * high * len(picks)))
    for i, r in enumerate(picks):
        for n, c in enumerate(steps):
            for j, a in enumerate((grid.under(r, c), grid.toned(r, c), grid.cell(r, c))):
                tile = shown(a, grid.gain[r], k)
                tile = ruled(tile, grid.neck(r, c), k) if k > 1 and j < 2 else tile
                out.paste(tile.convert("RGB"), (n * wide, (3 * i + j) * high))
    path = folder / f"look_{art}_{kind}_{gun}_{rows}_{cols}.png"
    out.save(path)
    print(path, out.size)


def pack(only: str) -> None:
    table = json.loads(LEVEL.read_text(encoding="utf-8"))
    for art, guns in GUNS.items():
        for kind in KINDS:
            for gun in guns:
                if only not in f"{art}/{kind}/{gun}":
                    continue
                grid = Grid(art, kind, gun)
                sheet = np.concatenate([np.concatenate([grid.cell(r, c) for c in range(grid.cols)], axis=1) for r in range(8)])
                path = hips.ART / art / "stand" / f"{grid.stem}_body.png"
                Image.fromarray(sheet).save(path, optimize=True)
                table["sheets"][f"{art}/stand/{grid.stem}_body"] = {"by": grid.cols, "gain": grid.gain}
                print(path.relative_to(hips.ROOT).as_posix(), sheet.shape[1::-1])
    LEVEL.write_text(json.dumps(hips.canonical(table), indent=2) + "\n", encoding="utf-8", newline="\n")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("look", "pack"))
    ap.add_argument("what", nargs="*", help="look: <dir> <pitch> <run|walk> <gun> [rows]")
    ap.add_argument("--only", default="")
    ap.add_argument("--zoom", type=int, default=1)
    ap.add_argument("--cols", default="01234567")
    args = ap.parse_args()
    if args.act == "pack":
        pack(args.only)
    else:
        look(*args.what[:4], args.what[4] if len(args.what) > 4 else "01234567", args.zoom, args.cols)


if __name__ == "__main__":
    main()
