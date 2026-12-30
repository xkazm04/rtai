"""n45 armed-walk: Gloria and the machine pistol in Rivet's hand while he walks and runs at the boss pitch.

usage: python tools/art/rivet_armed_gun.py look <dir> <run|walk> <gloria|machine_pistol>   a picture of the grid
       python tools/art/rivet_armed_gun.py pack                                            the sheets and their metal

No grid of these two was ever painted at that pitch: a loose gun was hung on the bare stride. The pistol's twin
there (rivet_armed_walk.py, run its `pack` first) has the arm they need, so its pistol and fist are taken out and
the gun and fist painted for the same facing in the stand's twin are laid in their place, behind the rest of him.
Spec: tools/art/rivet_armed_gun.json. `clear`/<row>: the pistol and fist, texels from the pistol's muzzle in
rivet_grid_muzzle.json. <gun>/<row>: `poly` around gun and fist in cell `cell` of the strip `sheet` at the size
the game draws it (FIT), `by`: where its origin lies from the pistol's muzzle, `flip`: mirrored first, `tip`: its
barrel's end there. The barrel's end from the pistol's muzzle is what RivetArmedBody.LENT holds; `pack` prints it.
"""

import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rivet_armed_walk as walk  # noqa: E402
import rivet_hips as hips  # noqa: E402

SPEC = json.loads((hips.ROOT / "tools/art/rivet_armed_gun.json").read_text(encoding="utf-8"))
MUZZLES = hips.ROOT / "project/data/tables/rivet_grid_muzzle.json"
STAND = hips.ART / "p55/stand"
FIT = 1.15  # RivetFit: the strips' density at this pitch, the grids' is 1
CELLS = {"": 8, "_noflash": 8, "_left": 3, "_diag_noflash": 4}
GUNS = ("gloria", "machine_pistol")
WIDER = {"run": 0, "walk": 18}  # RivetArmedBody.WIDER: texels added at both sides, the walk's cells end at the pistol


def inside(shape: tuple, polygon: list, by: tuple = (0, 0)) -> np.ndarray:
    out = np.zeros(shape[:2], np.uint8)
    cv2.fillPoly(out, [np.array(polygon, np.int32) + np.array(by, np.int32)], 1)
    return out > 0


def piece(gun: str, row: int, gain: list, level: dict) -> tuple:
    """The gun and fist for the row in the grid's size and metal, where its origin and its tip lie."""
    told = SPEC[gun][str(row)]
    name = f"rivet_eq_{gun}{told['sheet']}"
    sheet = Image.open(STAND / f"{name}_body.png").convert("RGBA")
    wide = sheet.width // CELLS[told["sheet"]]
    cell = sheet.crop((told["cell"] * wide, 0, (told["cell"] + 1) * wide, sheet.height)).convert("RGBa")
    big = cell.resize((round(wide * FIT), round(sheet.height * FIT)), Image.LANCZOS).convert("RGBA")
    own = level[f"p55/stand/{name}_body".replace("_noflash", "")]["gain"][told["cell"]]  # one metal, flash or not
    out = walk.scaled(np.array(big), np.array(own) / np.array(gain))
    out[~inside(out.shape, told["poly"])] = 0
    (x, y), tip = told["by"], told["tip"]
    if "flip" in told:
        out, x, tip = out[:, ::-1], x - out.shape[1] + 1, [out.shape[1] - 1 - tip[0], tip[1]]
    return out, (x, y), (x + tip[0], y + tip[1])


def seamed(out: np.ndarray, whole: np.ndarray) -> np.ndarray:
    """The hairline between his cuff and the laid fist keeps the paint it had."""
    metal = np.pad(out[..., 3] > 128, 8)
    gap = ndimage.binary_closing(metal, np.ones((3, 3)), iterations=3)[8:-8, 8:-8] & (out[..., 3] < 200)
    return np.where((gap & (whole[..., 3] > out[..., 3]))[..., None], whole, out)


def grid(kind: str, gun: str) -> tuple:
    stem, cols = walk.KINDS[kind]
    level = json.loads(walk.LEVEL.read_text(encoding="utf-8"))["sheets"]
    twin = f"p55/stand/{stem}_eq_pistol_body"
    muzzles = json.loads(MUZZLES.read_text(encoding="utf-8"))["grids"]["p55"][f"{stem}_eq_pistol"]["frames"]
    cells, gains = hips.cells(hips.ART / f"{twin}.png", cols, 8), level[twin]["gain"]
    tips, wider = [], WIDER[kind]
    for row in range(8):
        laid, by, tip = piece(gun, row, gains[row], level)
        tips.append(tip)
        for col in range(cols):
            whole = np.pad(cells[row][col], ((0, 0), (wider, wider), (0, 0)))
            at = [muzzles[str(row * cols + col)][0] + wider, muzzles[str(row * cols + col)][1]]
            him = whole.copy()
            him[inside(him.shape, SPEC["clear"][str(row)], at)] = 0
            m = np.float32([[1, 0, at[0] + by[0]], [0, 1, at[1] + by[1]]])
            under = cv2.warpAffine(laid, m, him.shape[1::-1], flags=cv2.INTER_NEAREST)
            out = Image.fromarray(under)
            out.alpha_composite(Image.fromarray(him))
            cells[row][col] = seamed(np.array(out), whole)
    return np.concatenate([np.concatenate(list(r), axis=1) for r in cells]), gains, tips


def main() -> None:
    if sys.argv[1] == "look":
        folder, kind, gun = sys.argv[2:5]
        sheet, _, tips = grid(kind, gun)
        ground = Image.new("RGBA", sheet.shape[1::-1], walk.GROUND)
        ground.alpha_composite(Image.fromarray(sheet))
        ground.convert("RGB").save(Path(folder) / f"gun_{kind}_{gun}.png")
        print(ground.size, tips)
        return
    table = json.loads(walk.LEVEL.read_text(encoding="utf-8"))
    for gun in GUNS:
        for kind, (stem, cols) in walk.KINDS.items():
            sheet, gains, tips = grid(kind, gun)
            Image.fromarray(sheet).save(STAND / f"{stem}_eq_{gun}_body.png", optimize=True)
            table["sheets"][f"p55/stand/{stem}_eq_{gun}_body"] = {"by": cols, "gain": gains}
            print(gun, kind, sheet.shape[1::-1], tips)
    walk.LEVEL.write_text(json.dumps(hips.canonical(table), indent=2) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
