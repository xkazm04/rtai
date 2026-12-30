"""d9 rivet: measure the muzzle point of each drawn Rivet strip cell (RivetMuzzle reads it).

usage: python -I tools/art/rivet_muzzle.py [--check] [--sheet=<contact.png>]

Reads the strips rivet_frames.py cut (tools/art/rivet_frames.json) and writes
project/data/tables/rivet_muzzle.json (gtai.rivet-muzzle/1): per art key and strip, the cells
whose muzzle could be measured -> [x, y] px from the cell's top-left (unmirrored).

- An equipped strip's fire cells (5 = fire toward camera-right, 6 = toward the camera) carry a
  drawn flash: the muzzle is the flash's root, the pixel of the biggest flash-core blob (pale hot
  yellow) nearest the figure's body centre; blobs count off the visor (a flat hot blob centred in
  the helmet's span above VISOR_BAND of the figure) and, in the side cell, right of the body centre
  (a launcher's back-blast is drawn hot too). A cell with fewer than MIN_FLASH core px (a
  whirl or a beam drawn in another hue) takes its shape: the arm band's rightmost px (cell 5),
  the arm band's centre at CAM_Y of the figure (cell 6).
- The cone weapon's facing cells (FACE_WEAPONS, cells 0-4): the flamer fires from its facing
  cells off the side and camera octants (RivetFrames), so its game jet must leave the drawn wand.
  The wand points right in all five drawn facings: the rightmost px in FACE_BAND (the nozzle ring).
- n10: a gun's facing cells where it fires off its fire cell's tolerance (RivetStrips.GUN_TOL) and
  the drawn gun points right (GUN_FACE_CELLS: cell 3 at 7 and 5 mirrored, cell 4 straight up, cell 1
  for GUN_FACE_TOWARD only): the rightmost px of the arm band, so the flash leaves the gun instead
  of the helmet. The one-handers' cell 1 draws the gun at image left: no point, the fallback spot.
- A swing with no drawn arc (STRIKE_TIP): its side strike cell's (5) tip, the smear's reach.
- A one-handed hold's drawn left strip (cells 0-2): the gun points left, so the muzzle is the
  leftmost opaque pixel in the arm band (ARM_BAND of the figure height, below the helmet).
- n9: a stream's diagonal fire strip (rivet_eq_<weapon>_diag, 4 cells): the drawn flame's root.

--check exits 1 when the table on disk differs from a fresh measure. --sheet writes a contact
sheet with every measured point marked (a red cross) to judge by eye. Deterministic.
"""

import glob
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

MANIFEST = "tools/art/rivet_frames.json"
OUT = "project/data/tables/rivet_muzzle.json"
SCHEMA = "gtai.rivet-muzzle/1"
FIRE_CELLS = (5, 6)
FACE_CELLS = (0, 1, 2, 3, 4)
FACE_WEAPONS = ("flamethrower",)
GUN_FACE_CELLS = (3, 4)
GUN_FACE_ONE_HAND = ("pistol", "machine_pistol", "hand_cannon", "ray_gun", "homing_shard")
GUN_FACE_TOWARD = (
    "assault_rifle",
    "electro_gun",
    "gloria",
    "plasma_rifle",
    "gatling",
    "rocket_launcher",
    "mini_nuke",
)
## The gatling's back view hides the gun behind him: the arm band's right tip is a hose.
GUN_FACE_HIDDEN = {("gatling", 4)}
## n10: the barrels spin up on a facing cell before the first round (WeaponFxSpin rings the muzzle):
## the side-aim facing (cell 2) carries the point too, or the whirl sits on the fallback spot.
GUN_FACE_SPIN = ("gatling",)
## The p70 wand is held low (the nozzle at ~0.8 of the figure in the three-quarter facings).
FACE_BAND = (0.38, 0.86)
EQ_CELLS = 8
LEFT_CELLS = 3
DIAG_CELLS = 4
MIN_FLASH = 6
ARM_BAND = (0.38, 0.72)
VISOR_BAND = 0.58
CAM_Y = 0.7
VISOR_FLAT = 2.0
## Blades, the baton and the bottle: no muzzle flash (the swing's smear, the lit rag instead).
NO_FLASH = ("katana", "chainsaw", "plasma_sword", "electro_baton", "molotov")
## Swings whose strike cell draws no arc (RivetStrips.NO_ARC): the side strike cell's (5) weapon
## tip, the arm band's rightmost px, so the game's smear reaches the drawn tip (RivetMuzzle).
STRIKE_TIP = ("electro_baton",)
## Left cells whose gun is held low at the hip (the asset lane's hand fix: the gun in the far
## claw), so the near cable spike is the leftmost px of the arm band: the bell mouth, read by eye
## on a x5 zoom of the cut cell (d9 it16). Re-read it when the strip is re-cut from another sheet.
# Pale outlined stars can fall outside flash_core's blue threshold. Measured against the
# exact noflash twin with rivet_gun_diag_measure.cell_stats, in strip pixels (converted to 110-space with the other measured cells).
FIRE_PINNED = {("p70", "rivet_eq_assault_rifle", 5): [290, 102],
               ("p70", "rivet_eq_assault_rifle", 6): [171, 185],
               ("p55", "rivet_eq_assault_rifle", 5): [202, 79],
               ("p55", "rivet_eq_assault_rifle", 6): [103, 125],
               # n45: measured on the drawn barrel; the search took texels, or the empty claw
               ("p70", "rivet_eq_gloria", 1): [93, 100],
               ("p70", "rivet_eq_gloria", 3): [165, 59],
               ("p70", "rivet_eq_gloria", 4): [171, 59],
               ("p70", "rivet_eq_gloria", 5): [175, 78],
               ("p70", "rivet_eq_gloria", 6): [85, 85]}
LEFT_PINNED = {
    ("p70", "rivet_eq_mini_nuke_left_fire", 0): [34, 110],
    ("p55", "rivet_eq_mini_nuke_left_fire", 0): [43, 58],
    ("p70", "rivet_eq_rocket_launcher_left_fire", 0): [43, 72],
    ("p55", "rivet_eq_rocket_launcher_left_fire", 0): [23, 64],
    ("p70", "rivet_eq_gloria_left_fire", 0): [31, 97],
    ("p70", "rivet_eq_gloria_left", 2): [58, 74],
    ("p70", "rivet_eq_gloria_left", 1): [58, 83],
    ("p70", "rivet_eq_gloria_left", 0): [58, 93],
    ("p55", "rivet_eq_gloria_left_fire", 0): [29, 49],
    ("p55", "rivet_eq_gloria_left", 2): [44, 49],
    ("p55", "rivet_eq_gloria_left", 1): [43, 48],
    ("p55", "rivet_eq_gloria_left", 0): [40, 53],
    ("p70", "rivet_eq_flamethrower_left_fire", 0): [95, 161],
    ("p70", "rivet_eq_flamethrower_left", 2): [107, 124],
    ("p70", "rivet_eq_flamethrower_left", 1): [105, 134],
    ("p70", "rivet_eq_flamethrower_left", 0): [100, 159],
    ("p55", "rivet_eq_flamethrower_left_fire", 0): [66, 105],
    ("p55", "rivet_eq_flamethrower_left", 2): [76, 77],
    ("p55", "rivet_eq_flamethrower_left", 1): [71, 82],
    ("p55", "rivet_eq_flamethrower_left", 0): [72, 102],
    ("p70", "rivet_eq_gatling_left_fire", 0): [30, 102],
    ("p70", "rivet_eq_gatling_left", 2): [47, 65],
    ("p70", "rivet_eq_gatling_left", 1): [40, 76],
    ("p70", "rivet_eq_gatling_left", 0): [61, 90],
    ("p55", "rivet_eq_gatling_left_fire", 0): [35, 73],
    ("p55", "rivet_eq_gatling_left", 2): [40, 51],
    ("p55", "rivet_eq_gatling_left", 1): [40, 54],
    ("p55", "rivet_eq_gatling_left", 0): [41, 80],
    ("p55", "rivet_eq_plasma_rifle_left_fire", 0): [21, 57],
    ("p70", "rivet_eq_plasma_rifle_left_fire", 0): [43, 100],
    # Native mirrored cards, 110-space: width/res - right anchor. The side
    # view has no table anchor; measure its muzzle at the tip of the arm band.
    ("p55", "rivet_eq_plasma_rifle_left", 0): [46, 53],
    ("p55", "rivet_eq_plasma_rifle_left", 1): [55, 46],
    ("p55", "rivet_eq_plasma_rifle_left", 2): [51, 51],
    ("p70", "rivet_eq_plasma_rifle_left", 0): [62, 95],
    ("p70", "rivet_eq_plasma_rifle_left", 1): [53, 92],
    ("p70", "rivet_eq_plasma_rifle_left", 2): [59, 84],
    ("p70", "rivet_eq_rocket_launcher_left", 0): [33, 71],
    ("p70", "rivet_eq_rocket_launcher_left", 1): [31, 69],
    ("p70", "rivet_eq_rocket_launcher_left", 2): [30, 48],
    ("p55", "rivet_eq_rocket_launcher_left", 0): [29, 62],
    ("p55", "rivet_eq_rocket_launcher_left", 1): [16, 47],
    ("p55", "rivet_eq_rocket_launcher_left", 2): [15, 44],
    ("p70", "rivet_eq_mini_nuke_left", 2): [46, 78],
    ("p70", "rivet_eq_mini_nuke_left", 1): [37, 95],
    ("p70", "rivet_eq_mini_nuke_left", 0): [41, 102],
    ("p55", "rivet_eq_mini_nuke_left", 2): [44, 54],
    ("p55", "rivet_eq_mini_nuke_left", 1): [46, 55],
    ("p55", "rivet_eq_mini_nuke_left", 0): [54, 68],
    ("p55", "rivet_eq_homing_shard_left", 2): [43, 78],
}
# n17 rivet-strike: a gun's drawn diagonal fire strip (RivetGunDiag, x1.5 cells): its gun's light
# tan reads as flash core, so the flash root is pinned in 110 space (strip px / 1.5), read as the
# biggest hot blob that differs from the flashless twin, its pixel nearest the body centre.
DIAG_PINNED = {
    ("p70", "rivet_eq_mini_nuke_diag"): {"0": [104, 89], "1": [118, 48], "2": [34, 89], "3": [26, 39]},
    ("p55", "rivet_eq_mini_nuke_diag"): {"0": [94, 72], "1": [110, 41], "2": [34, 67], "3": [26, 35]},
    ("p70", "rivet_eq_ray_gun_diag"): {"0": [142, 105], "1": [105, 17], "2": [63, 95], "3": [47, 17]},
    ("p55", "rivet_eq_ray_gun_diag"): {"0": [97, 95], "1": [122, 25], "2": [31, 78], "3": [14, 25]},
    ("p70", "rivet_eq_homing_shard_diag"): {"0": [105, 98], "1": [146, 21], "2": [12, 92], "3": [25, 20]},
    ("p55", "rivet_eq_homing_shard_diag"): {"0": [95, 87], "1": [128, 21], "2": [18, 80], "3": [33, 29]},
    ("p70", "rivet_eq_assault_rifle_diag"): {
        "0": [173, 95], "1": [119, 11], "2": [39, 95], "3": [111, 11]
    },
    ("p55", "rivet_eq_assault_rifle_diag"): {
        "0": [131, 79], "1": [153, 13], "2": [29, 81], "3": [11, 12]
    },
    ("p70", "rivet_eq_pistol_diag"): {"0": [160, 101], "1": [127, 35], "2": [27, 100], "3": [59, 37]},
    ("p70", "rivet_eq_machine_pistol_diag"): {
        "0": [121, 98], "1": [117, 15], "2": [26, 98], "3": [51, 15]
    },
    ("p70", "rivet_eq_plasma_rifle_diag"): {
        "0": [171, 133], "1": [149, 57], "2": [55, 133], "3": [78, 57]
    },
    ("p70", "rivet_eq_gatling_diag"): {
        "0": [149, 112], "1": [131, 39], "2": [51, 112], "3": [66, 39]
    },
    ("p70", "rivet_eq_hand_cannon_diag"): {
        "0": [107, 109], "1": [123, 48], "2": [47, 109], "3": [68, 46]
    },
    ("p70", "rivet_eq_gloria_diag"): {
        "0": [171, 101], "1": [143, 41], "2": [20, 103], "3": [47, 40]
    },
    ("p70", "rivet_eq_electro_gun_diag"): {
        "0": [119, 102], "1": [103, 37], "2": [29, 105], "3": [45, 36]
    },
    ("p70", "rivet_eq_rocket_launcher_diag"): {
        "0": [125, 95], "1": [102, 31], "2": [45, 94], "3": [69, 31]
    },
    ("p55", "rivet_eq_pistol_diag"): {
        "0": [105, 79], "1": [93, 25], "2": [19, 79], "3": [37, 24]
    },
    ("p55", "rivet_eq_machine_pistol_diag"): {
        "0": [109, 77], "1": [98, 14], "2": [21, 77], "3": [37, 15]
    },
    ("p55", "rivet_eq_plasma_rifle_diag"): {
        "0": [133, 89], "1": [116, 20], "2": [44, 90], "3": [63, 21]
    },
    ("p55", "rivet_eq_gatling_diag"): {
        "0": [130, 87], "1": [113, 33], "2": [47, 84], "3": [63, 33]
    },
    ("p55", "rivet_eq_hand_cannon_diag"): {
        "0": [117, 86], "1": [105, 34], "2": [28, 90], "3": [48, 34]
    },
    ("p55", "rivet_eq_gloria_diag"): {
        "0": [113, 87], "1": [96, 33], "2": [39, 89], "3": [55, 33]
    },
    ("p55", "rivet_eq_electro_gun_diag"): {
        "0": [106, 86], "1": [88, 26], "2": [27, 79], "3": [37, 33]
    },
    ("p55", "rivet_eq_rocket_launcher_diag"): {
        "0": [84, 78], "1": [99, 34], "2": [29, 79], "3": [35, 33]
    },
}


def flash_core(rgba):
    r, g, b, a = (rgba[:, :, i].astype(int) for i in range(4))
    return (a > 128) & (r > 225) & (g > 195) & (b < 190)


def fire_point(cell, c):
    core = flash_core(cell)
    rows = np.nonzero((cell[:, :, 3] > 128).any(axis=1))[0]
    top, bot = rows.min(), rows.max()
    _drop_visor(core, cell[:, :, 3] > 128, top, bot)
    body = (cell[:, :, 3] > 128) & ~flash_core(cell)
    by, bx = np.nonzero(body)
    cy, cx = by.mean(), bx.mean()
    if c == 5:
        core[:, : int(cx)] = False  # a launcher's back-blast is drawn hot too
    lab, n = ndimage.label(core)
    if n == 0:
        return None
    sizes = ndimage.sum(core, lab, range(1, n + 1))
    if sizes.max() < MIN_FLASH:
        return None
    fy, fx = np.nonzero(lab == int(np.argmax(sizes)) + 1)  # the flash: the biggest hot blob
    i = int(np.argmin((fx - cx) ** 2 + (fy - cy) ** 2))
    return [int(fx[i]), int(fy[i])]


def _drop_visor(core, alpha, top, bot):
    """Clears the visor's core blobs: flat (VISOR_FLAT wide per tall), centred in the helmet's
    span, above VISOR_BAND (a flash drawn in front of the chest is round or spiky)."""
    head = np.nonzero(alpha[top : int(top + (bot - top) * 0.25)].any(axis=0))[0]
    lab, n = ndimage.label(core)
    boxes = ndimage.find_objects(lab)
    for k, (y, x) in enumerate(ndimage.center_of_mass(core, lab, range(1, n + 1))):
        h = boxes[k][0].stop - boxes[k][0].start
        w = boxes[k][1].stop - boxes[k][1].start
        flat = w >= VISOR_FLAT * h
        if flat and y < top + (bot - top) * VISOR_BAND and head.min() - 2 <= x <= head.max() + 2:
            core[lab == k + 1] = False


def shape_point(cell, c, arm=ARM_BAND):
    """A fire cell without a drawn flash: the arm band's right tip (5), its centre (6)."""
    a = cell[:, :, 3] > 128
    ys = np.nonzero(a.any(axis=1))[0]
    top, bot = ys.min(), ys.max()
    y0 = int(top + (bot - top) * arm[0])
    y1 = int(top + (bot - top) * arm[1])
    if c == 6:
        bx = np.nonzero(a[y0:y1].any(axis=0))[0]
        return [int((bx.min() + bx.max()) // 2), int(top + (bot - top) * CAM_Y)]
    band = a[y0:y1]
    x = int(np.nonzero(band.any(axis=0))[0].max())
    return [x, int(y0 + np.nonzero(band[:, x])[0].mean())]


def left_point(cell):
    a = cell[:, :, 3] > 128
    ys = np.nonzero(a.any(axis=1))[0]
    top, bot = ys.min(), ys.max()
    y0 = int(top + (bot - top) * ARM_BAND[0])
    y1 = int(top + (bot - top) * ARM_BAND[1])
    band = a[y0:y1]
    xs = np.nonzero(band.any(axis=0))[0]
    x = int(xs.min())
    col = np.nonzero(band[:, x])[0]
    return [x, int(y0 + col.mean())]


def gun_face_cells(weapon):
    cells = GUN_FACE_CELLS if weapon in GUN_FACE_ONE_HAND + GUN_FACE_TOWARD else ()
    cells = (1,) + cells if weapon in GUN_FACE_TOWARD else cells
    cells = (2,) + cells if weapon in GUN_FACE_SPIN else cells
    return tuple(c for c in cells if (weapon, c) not in GUN_FACE_HIDDEN)


def im_w(out_dir, art, name):
    return Image.open(f"{out_dir}/{art}/{name}.png").size[0]


def cell_of(out_dir, art, name, c, w):
    im = np.asarray(Image.open(f"{out_dir}/{art}/{name}.png").convert("RGBA"))
    return im[:, c * w : (c + 1) * w]


def measure(out_dir, strips):
    table = {}
    for art in sorted(strips):
        rows = {}
        for name in sorted(strips[art]):
            if name.endswith("_left_fire_noflash"):
                continue
            if name.endswith("_left_fire"):
                rows[name] = {"cells": {"0": LEFT_PINNED[(art, name, 0)]}}
                continue
            if name.endswith("_diag"):
                continue  # measured against its flashless twin below
            if name[9:] in STRIKE_TIP:
                w = im_w(out_dir, art, name) // EQ_CELLS
                rows[name] = {"cells": {"5": shape_point(cell_of(out_dir, art, name, 5, w), 5)}}
                continue
            if not name.startswith("rivet_eq_") or name[9:].split("_left")[0] in NO_FLASH:
                continue
            im = np.asarray(Image.open(f"{out_dir}/{art}/{name}.png").convert("RGBA"))
            left = name.endswith("_left")
            n = LEFT_CELLS if left else EQ_CELLS
            w = im.shape[1] // n
            cells = {}
            flamer = name[9:] in FACE_WEAPONS
            face = FACE_CELLS if flamer else gun_face_cells(name[9:])
            for c in range(LEFT_CELLS) if left else face + FIRE_CELLS:
                cell = im[:, c * w : (c + 1) * w]
                if left:
                    p = LEFT_PINNED.get((art, name, c)) or left_point(cell)
                elif (art, name, c) in FIRE_PINNED:
                    p = FIRE_PINNED[(art, name, c)]
                elif c in face:
                    p = shape_point(cell, 5, FACE_BAND if flamer else ARM_BAND)  # the nozzle
                else:
                    p = fire_point(cell, c) or shape_point(cell, c)
                if p is not None:
                    if name.startswith("rivet_eq_assault_rifle"):
                        p = [round(v / 1.5) for v in p]
                    cells[str(c)] = p
            if cells:
                rows[name] = {"cells": cells}
        rows.update(measure_diag(out_dir, art))
        table[art] = rows
    return table


def measure_diag(out_dir, art):
    """n9: a stream's diagonal fire strip (tools/art/rivet_flame_diag.py, DIAG_CELLS cells): each
    cell's flame root, as a fire cell toward the camera measures it (no back-blast side)."""
    rows = {}
    for path in sorted(glob.glob(f"{out_dir}/{art}/rivet_eq_*_diag.png")):
        name = os.path.basename(path)[:-4]
        if (art, name) in DIAG_PINNED:
            rows[name] = {"cells": DIAG_PINNED[(art, name)]}
            continue
        im = np.asarray(Image.open(path).convert("RGBA"))
        w = im.shape[1] // DIAG_CELLS
        cells = {}
        for c in range(DIAG_CELLS):
            p = fire_point(im[:, c * w : (c + 1) * w], 6)
            if p is not None:
                cells[str(c)] = p
        rows[name] = {"cells": cells}
    return rows


def n_cells(name):
    if name.endswith("_left_fire"):
        return 1
    if name.endswith("_diag"):
        return DIAG_CELLS
    return LEFT_CELLS if name.endswith("_left") else EQ_CELLS


def contact(out_dir, table, path):
    tiles = []
    for art in table:
        for name, row in table[art].items():
            im = Image.open(f"{out_dir}/{art}/{name}.png").convert("RGBA")
            w = im.width // n_cells(name)
            for c, (x, y) in row["cells"].items():
                t = Image.new("RGBA", (w, im.height), (120, 120, 120, 255))
                t.alpha_composite(im.crop((int(c) * w, 0, (int(c) + 1) * w, im.height)))
                d = ImageDraw.Draw(t)
                d.line((x - 6, y, x + 6, y), fill=(255, 0, 0, 255), width=1)
                d.line((x, y - 6, x, y + 6), fill=(255, 0, 0, 255), width=1)
                d.text((2, 2), f"{art} {name[9:]} {c}", fill=(255, 255, 0, 255))
                tiles.append(t)
    cols = 10
    tw = max(t.width for t in tiles)
    th = max(t.height for t in tiles)
    g = Image.new("RGB", (cols * tw, ((len(tiles) + cols - 1) // cols) * th), (60, 60, 60))
    for i, t in enumerate(tiles):
        g.paste(t.convert("RGB"), ((i % cols) * tw, (i // cols) * th))
    g.save(path)


def main(argv):
    man = json.load(open(MANIFEST, encoding="utf-8"))
    table = measure(man["out"], man["strips"])
    only = next((arg[7:] for arg in argv if arg.startswith("--only=")), "")
    existing = json.load(open(OUT, encoding="utf-8"))["strips"]
    for art, rows in table.items():  # n45: points told by eye outlive a new measurement
        for name, row in rows.items():
            if "mended" in existing.get(art, {}).get(name, {}):
                row["mended"] = existing[art][name]["mended"]
    if only:
        for art, rows in table.items():
            existing[art].update({name: row for name, row in rows.items() if name.startswith(only)})
        table = existing
    doc = (
        "d9 rivet: the muzzle point of Rivet's drawn strip cells, measured by "
        "tools/art/rivet_muzzle.py (px from the cell's top-left, unmirrored). The flamer's facing "
        "cells 0-4: the wand's nozzle; a gun's facing cells 1/3/4: its right tip; fire cells 5/6: the drawn flash's root; a one-handed left strip's cells 0-2: the gun's left tip. RivetMuzzle "
        "publishes it as HeldMuzzle while the drawn figure carries the weapon; a cell without a "
        "point keeps the caller's fallback spot. n45: 'mended' holds the points of a strip that were "
        "wrong, read by eye off tools/art/rivet_gun_sheet.py; they stand in for 'cells' with --guns-all-n45."
    )
    data = {"doc": doc, "schema": SCHEMA, "strips": table}
    text = json.dumps(data, indent=2, sort_keys=True) + "\n"
    for a in argv:
        if a.startswith("--sheet="):
            contact(man["out"], table, a.split("=", 1)[1])
    if "--check" in argv:
        same = open(OUT, encoding="utf-8").read() == text
        print("rivet_muzzle: " + ("up to date" if same else "STALE"))
        return 0 if same else 1
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    count = sum(len(r["cells"]) for t in table.values() for r in t.values())
    print(f"rivet_muzzle: {count} points in {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
