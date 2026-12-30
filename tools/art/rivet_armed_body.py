"""n45 armed-body: the armed stand and shot on the bare Rivet's own body (stand/rivet_eq_<gun>*_body.png).

usage: python tools/art/rivet_armed_body.py refs <dir>                       the pictures to have painted
       python tools/art/rivet_armed_body.py pack <dir> [--only=<text>]   the twins, and their rows of rivet_level.json
       python tools/art/rivet_armed_body.py look <dir> <gun> <pitch>     a picture of its cells beside the shipped ones

A twin has its shipped strip's cells, muzzle points and foot line (with `rise` more rows on top where he
needs them). In every cell stands the bare stand of that facing (rivet_frames_plate.png), texel for texel;
only his arm is another one: what the bare arm covered comes from <dir>/out/armless.png, and the arm with
the gun from the shipped cell, at its own place, in the bare stand's metal. The flash is the shipped one.
Spec: tools/art/rivet_armed_body.json, polygons in cell texels.
  bare/<pitch>/<facing>: `fore`: round his right arm under the shoulder, `left`: round the hose.
  hoop/<pitch>/<facing>: points of his collar that its colours do not show.
  guns/<pitch>/<gun>/<cell>: `face` the bare facing; `flip`: 1 mirrored; `drop` the bare arms (or
    polygons) taken off (default fore);
    `arm`: layers, bottom first: {"poly": [...], "from": cell (default its own), "by": [x, y] moved,
    "over": 1 before the collar too (else his helmet and collar lie over it), "under": 1 behind his body,
    "whole": 1 on a cell: the painting's whole figure, under the bare stand's helmet and collar; its `arm`
    then makes only the picture to paint, and a cell without is painted from the shipped one;
    "of": another gun, "but": [...]: all of that gun's finished cell but there (its gun and hand;
    "body": 1: there he is the bare one);
    `near`: 1: a gun lies at the collar, so only the painted collar itself is taken off; `trim`: polygons emptied on a `whole` one, `patch`: a gun from the other pitch's
    painting; `swap`: polygons of it from another gun's finished cell;
    "new": 1 from the painting <dir>/out/<gun>_<pitch>.png, laid with its gun over the shipped one}.
Cells 0 to 7 are the strip, 8 to 10 the left strip, 11 to 14 the diagonals.
"""

import argparse
import json
import re
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_armed as armed  # noqa: E402
import rivet_hips as hips  # noqa: E402
import rivet_plate as plate  # noqa: E402
import rivet_stand as stand  # noqa: E402

SPEC = hips.ROOT / "tools/art/rivet_armed_body.json"
LEVEL = hips.ROOT / "project/data/tables/rivet_level.json"
CODE = hips.ROOT / "project/features/characters"
SIZE, GREEN = (1659, 948), (0, 177, 64, 255)
UP = {"p70": 1.5, "p55": 2.0}
FLOOR = {"p70": 460, "p55": 850}  # the picture's line under his boots
ROOM = {"p70": 1.6, "p55": 1.75}  # pixels a texel in a gun's picture, five cells a row
FACES = (0, 1, 2, 3, 4, 1, 0, 1, 5, 6, 7, 1, 3, 5, 7)  # the bare facing of a gun's cell in that picture
STRIPS = {"": (8, 0), "_left": (3, 8), "_diag": (4, 11)}  # suffix: cells, the first one's number
NECK = 4  # texels a painted neck may be off the bare stand's before his helmet follows it (a braced stance)
CRUMB = 60  # texels: what is smaller and hangs in the air is left over from the painted helmet
MESH = 4  # points a side by which a texel of the painting is measured
PAD = 3  # texels under his boots in a strip (RivetFrames.PAD_PX x RES)


def bare(art: str) -> list:
    return hips.cells(hips.ART / art / "stand/rivet_frames_plate.png", stand.CELLS, 1)[0][:8]


def refs(folder: Path) -> None:
    """The pictures to have painted: the bare stands, and for each gun its cells (<gun>_<pitch>.png, with
    where they lie in a .json) and the bare stands in the same places (bare_<pitch>.png)."""
    (folder / "refs").mkdir(parents=True, exist_ok=True)
    spec = json.loads(SPEC.read_text(encoding="utf-8"))["guns"]
    picture = Image.new("RGBA", SIZE, GREEN)
    for art, k in UP.items():
        for c, cell in enumerate(bare(art)):
            put(picture, cell, (104 + 207 * c, FLOOR[art]), k)
        for gun in spec[art]:
            calm, sheet, model, places = shipped(art, gun)[0], *[Image.new("RGBA", SIZE, GREEN) for _ in "ab"], []
            bench = Bench(art, folder) if any("arm" in r and r.get("whole") for r in spec[art][gun].values()) else None
            for n, cell in calm.items():
                row = spec[art][gun].get(str(n), {})
                if bench and "arm" in row and row.get("whole"):
                    end = next(e for e, (count, first) in STRIPS.items() if first <= n < first + count)
                    cell = bench.cell(gun, n, row, calm, bench.spec["rise"].get(f"{art}/{gun}{end}", 0), False)
                at = (166 + 331 * (n % 5), 300 + 314 * (n // 5))
                places.append({"name": f"{art}/{n}", **put(sheet, cell, at, ROOM[art])})
                put(model, bare(art)[FACES[n]], at, ROOM[art])
            sheet.convert("RGB").save(folder / f"refs/{gun}_{art[1:]}.png")
            model.convert("RGB").save(folder / f"refs/bare_{art[1:]}.png")
            (folder / f"refs/{gun}_{art[1:]}.json").write_text(json.dumps(places), encoding="utf-8")
    picture.convert("RGB").save(folder / "refs/bare_all.png")


def put(picture: Image.Image, cell: np.ndarray, at: tuple, k: float) -> dict:
    """The figure of `cell`, `k` times as large, its boots' middle at `at`."""
    fig = Image.fromarray(cell)
    box = fig.getbbox()
    fig = Image.fromarray(stand.scaled(fig.crop(box), k))
    to = [round(at[0] - fig.width / 2), round(at[1] - fig.height)]
    picture.alpha_composite(fig, tuple(to))
    return {"box": list(box), "at": to, "k": k}


def polygon(points: list, shape: tuple, lift: int = 0) -> np.ndarray:
    out = np.zeros(shape[:2], np.uint8)
    cv2.fillPoly(out, [np.array(points, np.int32) + np.array((0, lift), np.int32)], 1)
    return out > 0


def headed(a: np.ndarray, art: str, more: list = ()) -> np.ndarray:
    """His helmet and his collar with its ink: all of him above the collar's lower edge. `more`: places of
    the collar that its colours do not show."""
    lab, n = ndimage.label(plate.closed(plate.patches(a, art), 15))
    size = ndimage.sum(lab > 0, lab, range(1, n + 1))
    main = ndimage.find_objects(lab)[int(np.argmax(size))][0]
    middle = ndimage.center_of_mass(lab > 0, lab, range(1, n + 1))
    paint = np.isin(lab, [i + 1 for i in range(n) if size[i] > 20 and main.start - 2 <= middle[i][0] <= main.stop])
    hull = np.zeros(paint.shape, np.uint8)
    cv2.fillConvexPoly(hull, cv2.convexHull(np.array([*np.argwhere(paint)[:, ::-1], *more], np.int32)), 1)
    out = hull > 0
    band, wide = hull > 0, np.nonzero(out.any(axis=0))[0]
    for x in range(paint.shape[1]):
        rows = np.nonzero(band[:, int(np.clip(x, wide[0] + 2, wide[-1] - 2))])[0]
        beside = 7 if x < wide[0] - 3 or x > wide[-1] + 3 else 0  # there his shoulders come up beside it
        out[: rows.min() - beside, x] = True
    return ndimage.binary_dilation(out, iterations=2) & (a[..., 3] > 0)


def worn(a: np.ndarray, art: str) -> np.ndarray:
    """The collar of a painted figure with its ink, rim and bolts."""
    paint = plate.closed(plate.patches(a, art), 15)
    lab, n = ndimage.label(paint)
    if n:
        paint = lab == 1 + int(np.argmax(ndimage.sum(paint, lab, range(1, n + 1))))
    return ndimage.binary_dilation(paint, iterations=3)


def armless(art: str, folder: Path) -> list:
    """The painted bodies without arms, each laid over its bare cell by the helmet, and cut to texels."""
    sheet = stand.keyed(folder / "out/armless.png")
    labels, _ = ndimage.label(ndimage.binary_opening(sheet[..., 3] > 128))
    found = [s for i, s in enumerate(ndimage.find_objects(labels)) if (labels[s] == i + 1).sum() > 4000]
    middle = sheet.shape[0] / 2
    row = sorted((s for s in found if (s[0].start < middle * 0.95) == (art == "p70")), key=lambda s: s[1].start)
    if len(row) != 8:
        raise SystemExit(f"{len(row)} bodies at {art}, not 8")
    out = []
    for s, cell in zip(row, bare(art)):
        fig = sheet[max(0, s[0].start - 6) : s[0].stop + 6, max(0, s[1].start - 6) : s[1].stop + 6].astype(np.float32)
        fig[..., :3] *= fig[..., 3:] / 255
        ys = np.nonzero((cell[..., 3] > 128).any(axis=1))[0]
        k = (fig.shape[0] - 12) / float(ys.max() + 1 - ys.min())
        m = np.array([[k, 0, 0], [0, k, 6 - ys.min() * k]], np.float32)
        solid = fig[: fig.shape[0] // 3, :, 3] > 128
        m[0, 2] = np.nonzero(solid[round(6 + 20 * k)])[0].mean() - hips.dome(cell) * k
        look = np.where(headed(cell, art), 255, 0).astype(np.uint8)
        seen = np.round(np.dstack([fig[..., :3] / np.maximum(fig[..., 3:] / 255, 1 / 255), fig[..., 3]]).clip(0, 255)).astype(np.uint8)
        look = cv2.warpAffine(look, m, seen.shape[1::-1])
        score, m = cv2.findTransformECC(plate.grey(cell), plate.grey(seen), m, cv2.MOTION_AFFINE, (3, 200, 1e-5), look, 5)
        laid = cv2.warpAffine(cv2.GaussianBlur(fig, (0, 0), 0.4 * k), m, cell.shape[1::-1], flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
        rgb = laid[..., :3] / np.maximum(laid[..., 3:] / 255, 1 / 255)
        body = ~headed(cell, art) & (laid[..., 3] > 200) & (cell[..., 3] > 200)
        same = body & (np.abs(rgb - cell[..., :3]).max(axis=2) < 60)
        rgb *= np.median(cell[same][:, :3], axis=0) / np.median(rgb[same], axis=0)
        out.append(np.round(np.dstack([rgb, laid[..., 3]]).clip(0, 255)).astype(np.uint8))
        print(f"{art} armless: fits {score:.3f}, one texel is {k:.3f} px")
    return out


class Painting:
    """The arms of <dir>/out/<gun>_<pitch>.png: a figure back in the texels of the cell it was painted from."""

    def __init__(self, art: str, gun: str, folder: Path) -> None:
        self.art, self.sheet = art, stand.keyed(folder / "out" / f"{gun}_{art[1:]}.png").astype(np.float32)
        self.sheet[..., :3] *= self.sheet[..., 3:] / 255
        self.zoom = self.sheet.shape[1] / SIZE[0]  # the painter's sheet is not always as large as the one it had
        places = json.loads((folder / "refs" / f"{gun}_{art[1:]}.json").read_text(encoding="utf-8"))
        self.places = {int(p["name"].split("/")[1]): p for p in places}

    def figure(self, n: int, shape: tuple, by: tuple = (0.0, 0.0)) -> np.ndarray:
        """Figure `n`, `by` texels further left and up: each texel the mean of what it covers."""
        place = self.places[n]
        scale, box = place["k"] * self.zoom, place["box"]
        k, (x, y) = scale / MESH, [round(v * self.zoom) for v in place["at"]]
        half = (1 - MESH) / 2 * k  # the middle of the first of a texel's MESH points
        m = np.array([[k, 0, x + (by[0] - box[0]) * scale + half], [0, k, y + (by[1] - box[1]) * scale + half]], np.float32)
        own = np.zeros_like(self.sheet)
        room = (slice(max(0, y - 14), 4 + y + round((box[3] - box[1]) * scale)), slice(max(0, x - 14), x + 14 + round((box[2] - box[0]) * scale)))
        own[room] = self.sheet[room]
        fine = cv2.warpAffine(own, m, (shape[1] * MESH, shape[0] * MESH), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
        out = cv2.resize(fine, (shape[1], shape[0]), interpolation=cv2.INTER_AREA)
        out = np.clip(out + 0.5 * (out - cv2.GaussianBlur(out, (0, 0), 0.8)), 0, 255)  # as crisp as his other sheets
        out[..., :3] = np.minimum(out[..., :3] / np.maximum(out[..., 3:] / 255, 1 / 255), 255)
        return out


def over(low: np.ndarray, high: np.ndarray, mask: np.ndarray) -> np.ndarray:
    """`high` where `mask` over `low`, straight alpha."""
    a, b = low[..., 3:] / 255.0, high[..., 3:] / 255.0 * mask[..., None]
    alpha = b + a * (1 - b)
    rgb = (high[..., :3] * b + low[..., :3] * a * (1 - b)) / np.maximum(alpha, 1 / 255)
    return np.round(np.dstack([rgb, alpha * 255])).clip(0, 255).astype(np.uint8)


def inked(part: np.ndarray, mask: np.ndarray) -> np.ndarray:
    """A cut arm with an ink line where the cut ran through its metal, as every other edge of his has."""
    solid = mask & (part[..., 3] > 128)
    inner = ndimage.binary_erosion(solid, iterations=2)
    own = part[..., 3] > 128
    edge = solid & ~inner & ndimage.binary_dilation(own & ~mask, iterations=3)
    out = part.copy()
    out[edge, :3] = stand.INK
    return out


def moved(a: np.ndarray, by: tuple, shape: tuple) -> np.ndarray:
    """`a` set down at `by` (x, y) in a clear cell of `shape`."""
    out = np.zeros((*shape[:2], 4), np.uint8)
    x, y = by
    h, w = a.shape[:2]
    y0, y1, x0, x1 = max(0, y), min(shape[0], y + h), max(0, x), min(shape[1], x + w)
    out[y0:y1, x0:x1] = a[y0 - y : y1 - y, x0 - x : x1 - x]
    return out


def numbers(file: str, name: str, art: str, gun: str) -> list:
    """The row "<art>/<gun>" of a table of rivet_gun_diag.gd."""
    text = (CODE / file).read_text(encoding="utf-8").split(f"const {name}", 1)[1]
    found = re.search(rf'"{art}/{gun}": \[?([-\d., ]+)', text)
    return [float(v) for v in found.group(1).strip(" ,").split(",")]


def boots(art: str, gun: str, end: str, cell: int) -> float:
    """Texels under his boots in the shipped cell, as the game seats it."""
    if end == "_diag":
        return numbers("rivet_gun_diag.gd", "FOOT_PX", art, gun)[0]
    key = f'"{art}/rivet_eq_{gun}{end}.png:{cell}": '
    text = (CODE / "rivet_cell_feet.gd").read_text(encoding="utf-8")
    if key in text:
        return float(text.split(key, 1)[1].split(",", 1)[0])
    return 77.0 if (art, gun, end) == ("p70", "assault_rifle", "") else PAD


def found(a: np.ndarray, cell: np.ndarray, head: np.ndarray) -> list:
    """Where the bare `cell` lies when its head lies best on the head of `a`: x, y."""
    ys, xs = np.nonzero(head & (cell[..., 3] > 128))
    y0, x0 = ys.min(), xs.min()
    room = (slice(y0, ys.max() + 1), slice(x0, xs.max() + 1))
    wide = cv2.copyMakeBorder(plate.grey(a), 12, 12, 12, 12, cv2.BORDER_CONSTANT, value=0)
    mask = (head & (cell[..., 3] > 128))[room].astype(np.float32)
    score = cv2.matchTemplate(wide.astype(np.float32), plate.grey(cell)[room].astype(np.float32), cv2.TM_SQDIFF, mask=mask)
    x, y = cv2.minMaxLoc(score)[2]
    return [int(x - 12 - x0), int(y - 12 - y0)]


class Bench:
    """One pitch: the bare stand, the bodies without arms, and what the game multiplies each by."""

    def __init__(self, art: str, folder: Path) -> None:
        self.folder = folder
        self.art, self.bare, self.none = art, bare(art), armless(art, folder)
        self.spec = json.loads(SPEC.read_text(encoding="utf-8"))
        self.level = json.loads(LEVEL.read_text(encoding="utf-8"))["sheets"]
        self.gain = [np.array(g) for g in self.level[f"{art}/stand/rivet_frames"]["gain"][:8]]
        self.head = [headed(a, art, self.spec["hoop"].get(f"{art}/{c}", [])) for c, a in enumerate(self.bare)]
        self.metal = np.mean([armed.metal([a]) * g for a, g in zip(self.bare, self.gain)], axis=0)
        self.tone, self.lent = {}, {}
        self.new = {g: Painting(art, g, folder) for g in self.spec["guns"][art] if (folder / f"out/{g}_{art[1:]}.png").exists()}

    def laid(self, old: np.ndarray, gun: str, n: int, spot: np.ndarray) -> np.ndarray:
        """The painted figure with its gun over the gun of `old` (`spot`)."""
        new = self.new[gun].figure(n, old.shape)
        m, look = np.eye(2, 3, dtype=np.float32), ndimage.binary_dilation(spot, iterations=3).astype(np.uint8) * 255
        score, m = cv2.findTransformECC(plate.grey(old.astype(np.uint8)), plate.grey(new.astype(np.uint8)), m, cv2.MOTION_TRANSLATION, (3, 200, 1e-5), look, 5)
        print(f"{self.art} {gun} {n}: painted gun moved by {-m[0, 2]:.1f}, {-m[1, 2]:.1f}, fits {score:.2f}")
        return self.new[gun].figure(n, old.shape, (m[0, 2], m[1, 2]))

    def whole(self, gun: str, n: int, row: dict, old: np.ndarray, at: tuple) -> np.ndarray:
        """The painted figure with the bare stand's own helmet and collar on its neck; `at` is where the
        bare cell would lie, and it does if the painted neck is not more than NECK texels off."""
        gun_at = polygon(row["gun"], old.shape) if "gun" in row else old[..., 3] > 128
        new = self.laid(old.astype(np.float32), gun, n, gun_at)
        new[..., :3] *= self.toned(gun) / self.gain[row["face"]]
        new = np.round(new).clip(0, 255).astype(np.uint8)
        way = -1 if row.get("flip") else 1
        cell, head = self.bare[row["face"]][:, ::way], self.head[row["face"]][:, ::way]
        hoop, own, shift = worn(new, self.art), worn(cell, self.art), found(new, cell, head)
        mid = round(float(np.nonzero(head)[1].mean()))
        low = [np.nonzero(a[:, max(0, x - 15) : x + 15])[0].max() for a, x in ((hoop, mid + shift[0]), (own, mid))]
        shift[1] = int(low[0] - low[1])
        print(f"{self.art} {gun} {n}: painted collar {shift[0] - at[0]}, {shift[1] - at[1]} off the bare one's")
        at = shift if max(abs(shift[0] - at[0]), abs(shift[1] - at[1])) > NECK else at
        put, his = [moved(m[..., None].repeat(4, 2).astype(np.uint8), to, new.shape)[..., 0] > 0 for m, to in ((head, at), (head, shift))]
        kept = np.zeros(hoop.shape, bool)
        band, back = hoop.copy(), kept
        hoop &= ndimage.binary_dilation(his, iterations=10)
        rows, top, foot = np.arange(new.shape[0])[:, None], np.nonzero(hoop)[0].min(), np.nonzero(hoop)[0].max()
        crown = ndimage.binary_dilation(his, np.ones((33, 9))) & (rows < top - 14)
        if f"{self.art}/{row['face']}" in self.spec["own_collar"]:  # his shoulders hide too much of the bare one
            lid = np.full(own.shape[1], np.nonzero(own)[0].min())
            for x in np.nonzero(own.any(axis=0))[0]:
                lid[x] = np.nonzero(own[:, x])[0].min() + 3
            under = moved((head & (np.arange(head.shape[0])[:, None] >= lid))[..., None].repeat(4, 2).astype(np.uint8), at, new.shape)[..., 0] > 0
            put &= ~under
            his &= rows < top
            kept, hoop, back = band, kept, under
        gone = crown | (ndimage.binary_dilation(his, iterations=1) & (rows < top))
        gone &= ~kept
        soft = ndimage.binary_dilation(hoop, iterations=3) if not row.get("near") else hoop
        hole = (soft | his) & ~put & (rows >= top)
        out = np.where(gone[..., None], 0, new).astype(np.uint8)
        out[..., :3] = cv2.inpaint(out[..., :3], (hole | put).astype(np.uint8), 3, cv2.INPAINT_TELEA)
        solid = (out[..., 3] > 0) & ~put & ~kept
        firm = ndimage.binary_dilation(ndimage.binary_opening(solid, np.ones((6, 6))), iterations=2)
        sliver = solid & ~firm & ndimage.binary_dilation(his, iterations=18) & (rows < foot - 3)
        out[sliver] = 0
        for points in row.get("trim", []):
            out[polygon(points, out.shape, row["lift"])] = 0
        out = over(out, moved(cell, at, new.shape), put)
        out = over(over(out * 0, moved(cell, at, new.shape), back), out, back | True)
        for layer in row.get("patch", []):
            part, mask = self.piece(layer, out.shape)
            out = over(out, part, mask)
        lab, count = ndimage.label(out[..., 3] > 0)
        sizes = ndimage.sum(out[..., 3] > 0, lab, range(1, count + 1))
        out[np.isin(lab, 1 + np.nonzero(sizes < CRUMB)[0])] = 0
        return out

    def toned(self, gun: str) -> np.ndarray:
        """What brings the painting's metal to the bare stand's, as the game draws both."""
        if gun not in self.tone:
            painting = self.new[gun]
            figures = [np.round(painting.figure(n, (300, 420))).astype(np.uint8) for n in painting.places]
            self.tone[gun] = self.metal / armed.metal(figures)
            print(f"{self.art} {gun}: painted metal x {np.round(self.tone[gun], 3)}")
        return self.tone[gun]

    def piece(self, layer: dict, shape: tuple) -> tuple:
        """A gun out of the other pitch's painting (`cell`, `poly`), `size` times as large, its corner at `to`."""
        painting = Painting(layer["art"], layer["gun"], self.folder)
        part = painting.figure(layer["cell"], (240, 420))
        mask = polygon(layer["poly"], part.shape)
        part[..., :3] *= self.metal / armed.metal([np.round(part).astype(np.uint8)]) / self.gain[0]
        (x, y), k = np.min(layer["poly"], axis=0), layer["size"]
        m = np.array([[1 / k, 0, x - layer["to"][0] / k], [0, 1 / k, y - layer["to"][1] / k]], np.float32)
        how = cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP
        soft = cv2.warpAffine(mask.astype(np.float32), m, shape[1::-1], flags=how) > 0.5
        return cv2.warpAffine(part.clip(0, 255).astype(np.float32), m, shape[1::-1], flags=how), soft

    def other(self, gun: str, n: int, seat: list, shape: tuple) -> np.ndarray:
        """The finished cell `n` of another gun, whose arm stands as this one's, with its bare cell at `seat`."""
        if gun not in self.lent:
            self.lent[gun] = shipped(self.art, gun)[0]
        row = {k: v for k, v in self.spec["guns"][self.art][gun][str(n)].items() if k != "swap"}
        end = next(e for e, (count, first) in STRIPS.items() if first <= n < first + count)
        rise = self.spec["rise"].get(f"{self.art}/{gun}{end}", 0)
        done = self.cell(gun, n, row, self.lent[gun], rise)
        there = self.seat(gun, n, row["face"], done.shape)
        return moved(done, (seat[0] - there[0], seat[1] - there[1]), shape)

    def apart(self, other: str, n: int, at: tuple) -> tuple:
        """How far a place in the shipped cell of `other` lies from the same place on him in this gun's."""
        cell = self.lent.setdefault(other, shipped(self.art, other)[0])[n]
        there = self.seat(other, n, self.spec["guns"][self.art][other][str(n)]["face"], cell.shape)
        return at[0] - there[0], at[1] - there[1]

    def seat(self, gun: str, n: int, face: int, shape: tuple) -> tuple:
        """Where the bare cell goes: his middle over the cell's, his boots on its line."""
        end, k = next((e, n - first) for e, (count, first) in STRIPS.items() if first <= n < first + count)
        middle = numbers("rivet_gun_diag.gd", "HELMET_X", self.art, gun)[k] if end == "_diag" else shape[1] / 2
        him = self.bare[face]
        return round(middle - him.shape[1] / 2), round(shape[0] - boots(self.art, gun, end, k) - (him.shape[0] - PAD))

    def body(self, face: int, drop: list) -> np.ndarray:
        """The bare stand, the arms in `drop` taken off."""
        out = self.bare[face].copy()
        for side in drop:
            points = self.spec["bare"][self.art][str(face)][side] if isinstance(side, str) else side
            gone = polygon(points, out.shape) & ~self.head[face]
            left = inked(out, ~gone)
            left = np.where((ndimage.binary_dilation(gone & (self.none[face][..., 3] > 60), iterations=3))[..., None], out, left)
            out = np.where(gone[..., None], self.none[face], left)
        return out

    def cell(self, gun: str, n: int, row: dict, shipped: dict, rise: int, final: bool = True) -> np.ndarray:
        own, face, him = shipped[n], row["face"], self.bare[row["face"]]
        high, wide = own.shape[0] + rise, own.shape[1]
        at = self.seat(gun, n, face, (high, wide))
        if final and row.get("whole"):
            rough = self.cell(gun, n, row, shipped, rise, False) if "arm" in row else moved(own, (0, rise), (high, wide, 4))
            done = self.whole(gun, n, row | {"lift": rise}, rough, at)
            for part in row.get("swap", []):
                mask = polygon(part["poly"], done.shape, rise)
                seat = [a - b for a, b in zip(at, part.get("by", (0, 0)))]
                done = np.where(mask[..., None], self.other(part["of"], part.get("from", n), seat, done.shape), done)
            return done
        way = -1 if row.get("flip") else 1
        body = moved(self.body(face, row.get("drop", ["fore"]))[:, ::way], at, (high, wide))
        head = moved(self.head[face][:, ::way, None].repeat(4, 2).astype(np.uint8), at, (high, wide))[..., 0] > 0
        out = body.copy()
        for layer in row["arm"]:
            if "of" in layer:
                but = moved(polygon(layer["but"], out.shape)[..., None].repeat(4, 2).astype(np.uint8), self.apart(layer["of"], n, at), out.shape)
                body = body if layer.get("body") else body * 0
                out = np.where(but > 0, out if layer.get("body") else 0, self.other(layer["of"], n, at, out.shape)).astype(np.uint8)
                out = over(out, moved(him[:, ::way], at, out.shape), head)
                continue
            source = layer.get("from", n)
            name = next(e for e, (count, first) in STRIPS.items() if first <= source < first + count)
            tone = np.array(self.level[f"{self.art}/rivet_eq_{gun}{name}"]["gain"][0]) / self.gain[face]
            part = shipped[source].astype(np.float32)
            part[..., :3] = np.clip(part[..., :3] * tone, 0, 255)
            cut = polygon(layer["poly"], part.shape)
            if layer.get("new"):
                part = self.laid(part, gun, source, polygon(row.get("gun", layer["poly"]), part.shape))
                part[..., :3] = np.clip(part[..., :3] * self.toned(gun) / self.gain[face], 0, 255)
            if not layer.get("over"):
                cut &= ~worn(np.round(part).astype(np.uint8), self.art)
            x, y = layer.get("by", (0, 0))
            y += rise + (0 if source == n else own.shape[0] - shipped[source].shape[0])
            arm = moved(np.round(part if layer.get("new") else inked(part, cut)).astype(np.uint8), (x, y), out.shape)
            mask = moved(cut[..., None].repeat(4, 2).astype(np.uint8), (x, y), out.shape)[..., 0] > 0
            if layer.get("under"):
                mask &= body[..., 3] < 128
            elif not layer.get("over"):
                mask &= ~head
            out = over(out, arm, mask)
        return out


def shipped(art: str, gun: str) -> tuple:
    """His cells without the flash, and with it, by number."""
    calm, lit = {}, {}
    for end, (count, first) in STRIPS.items():
        path = hips.ART / art / f"rivet_eq_{gun}{end}.png"
        still = path.with_name(path.stem + "_noflash.png")
        for k in range(count):
            lit[first + k] = hips.cells(path, count, 1)[0][k]
            calm[first + k] = hips.cells(still if still.exists() else path, count, 1)[0][k]
    return calm, lit


def flashed(done: np.ndarray, calm: np.ndarray, lit: np.ndarray, rise: int, tone: np.ndarray) -> np.ndarray:
    """The shipped flash laid over the finished cell: what is bright in the lit cell only."""
    r, g = lit[..., 0].astype(int), lit[..., 1].astype(int)
    new = np.abs(lit.astype(int) - calm.astype(int)).max(axis=2) > 40
    core = new & (lit[..., 3] > 60) & (r > 190) & (g > 120)
    glow = ndimage.binary_dilation(core, iterations=2) & new & (r > 90) & (r >= g)
    part = lit.astype(np.float32)
    part[..., :3] = np.clip(part[..., :3] * tone, 0, 255)
    soft = moved(np.round(part).astype(np.uint8), (0, rise), done.shape)
    mask = moved(glow[..., None].repeat(4, 2).astype(np.uint8), (0, rise), done.shape)[..., 0] > 0
    return over(done, soft, mask)


def pack(folder: Path, only: str) -> None:
    table = json.loads(LEVEL.read_text(encoding="utf-8"))
    for art in UP:
        bench = Bench(art, folder)
        for gun, rows in bench.spec["guns"][art].items():
            if only not in f"{art}/{gun}":
                continue
            calm, lit = shipped(art, gun)
            for end, (count, first) in STRIPS.items():
                up = bench.spec["rise"].get(f"{art}/{gun}{end}", 0)
                numbers_ = range(first, first + count)
                done = [bench.cell(gun, n, rows[str(n)], calm, up) for n in numbers_]
                gains = [bench.gain[rows[str(n)]["face"]] for n in numbers_]
                level = bench.level[f"{art}/rivet_eq_{gun}{end}"]["gain"][0]
                fired = [flashed(d, calm[n], lit[n], up, np.array(level) / g) for d, n, g in zip(done, numbers_, gains)]
                stem = f"rivet_eq_{gun}{end}"
                sheets = {f"{stem}_body": fired}
                if (hips.ART / art / f"{stem}_noflash.png").exists():
                    sheets[f"{stem}_noflash_body"] = done
                for name, cells in sheets.items():
                    path = hips.ART / art / "stand" / f"{name}.png"
                    Image.fromarray(np.concatenate(cells, axis=1)).save(path, optimize=True)
                    print(path.relative_to(hips.ROOT).as_posix())
                table["sheets"][f"{art}/stand/{stem}_body"] = {"by": 1, "gain": [armed_plain(g) for g in gains]}
    LEVEL.write_text(json.dumps(hips.canonical(table), indent=2) + "\n", encoding="utf-8", newline="\n")


def armed_plain(gain: np.ndarray) -> list:
    return [int(v) if v == int(v) else float(v) for v in gain]


def look(folder: Path, gun: str, art: str) -> None:
    """Every cell, shipped above and new below, twice as large, on street grey."""
    bench = Bench(art, folder)
    calm, _ = shipped(art, gun)
    rows, zoom, out = bench.spec["guns"][art][gun], 2, []
    for n in sorted(int(k) for k in rows):
        end = next(e for e, (count, first) in STRIPS.items() if first <= n < first + count)
        up = bench.spec["rise"].get(f"{art}/{gun}{end}", 0)
        new, old = bench.cell(gun, n, rows[str(n)], calm, up), moved(calm[n], (0, up), (calm[n].shape[0] + up, calm[n].shape[1]))
        gain = np.array(bench.level[f"{art}/rivet_eq_{gun}{end}"]["gain"][0])
        tile = []
        for a, g in ((old, gain), (new, bench.gain[rows[str(n)]["face"]])):
            a = a.astype(np.float32)
            a[..., :3] = np.clip(a[..., :3] * g, 0, 255)
            ground = Image.new("RGBA", a.shape[1::-1], (105, 97, 105, 255))
            ground.alpha_composite(Image.fromarray(np.round(a).astype(np.uint8)))
            tile.append(np.asarray(ground.resize((ground.width * zoom, ground.height * zoom), Image.NEAREST)))
        out.append(np.concatenate(tile))
    high, wide = max(t.shape[0] for t in out), max(t.shape[1] for t in out)
    sheet = Image.new("RGB", (wide * 5, high * ((len(out) + 4) // 5)))
    for i, t in enumerate(out):
        sheet.paste(Image.fromarray(t).convert("RGB"), (i % 5 * wide, i // 5 * high))
    sheet.save(folder / f"look_{gun}_{art}.png")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act", choices=("refs", "pack", "look"))
    ap.add_argument("folder", type=Path)
    ap.add_argument("what", nargs="*", help="look: <gun> <pitch>")
    ap.add_argument("--only", default="")
    args = ap.parse_args()
    if args.act == "refs":
        refs(args.folder)
    elif args.act == "pack":
        pack(args.folder, args.only)
    else:
        look(args.folder, *args.what)


if __name__ == "__main__":
    main()
