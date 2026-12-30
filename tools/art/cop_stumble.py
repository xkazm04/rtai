"""n45 stumble: pack the patrol cop's four stumble drawings (chroma green, Codex image_gen) as one card grid.

usage: python tools/art/cop_stumble.py <round folder>/out [--look=<png>]

Writes view/p70/cop_patrol_stumble.png (5 facings across as every cop sheet, 4 drawings down: jolt, step,
catch, rise; cells and foot line of the walk sheet) and street_stumble_marks.gd: both boots and the crown of
every drawing, in texels from the man's own spot. One scale and one tone a facing: his cap as
wide, his navy and skin as in the walk.
--look: the packed sheet with the marks on it, to check by eye.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rivet_stand import keyed, scaled  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "project/features/characters"
SHEET = ART / "art/view/p70/cop_patrol_stumble.png"
MARKS = ART / "street_stumble_marks.gd"
WALK = ART / "art/view/p70/cop_patrol_planted8_armed_walk.png"
CELL, FOOT = (272, 288), (136, 240)
# facing (column of the sheet) -> the image and the row of it. Read off the images by eye, in their pixels:
# for each drawing the sole that carries him, the other sole, and the top of his cap.
ROWS = {
    0: ("front_front34", 0, [(198, 408, 290, 335, 213, 18), (727, 410, 597, 345, 627, 20), (1007, 400, 1213, 398, 1103, 100), (1455, 398, 1655, 395, 1548, 68)]),
    1: ("front_front34", 1, [(210, 850, 352, 750, 187, 461), (772, 848, 597, 770, 615, 464), (1002, 838, 1190, 805, 1120, 540), (1450, 850, 1640, 803, 1556, 502)]),
    2: ("side_back34", 0, [(235, 380, 365, 250, 135, 52), (787, 378, 578, 368, 562, 70), (978, 380, 1180, 345, 1108, 113), (1422, 382, 1620, 352, 1517, 73)]),
    3: ("side_back34", 1, [(231, 825, 335, 690, 156, 508), (790, 815, 567, 830, 582, 515), (1085, 838, 980, 805, 1105, 558), (1575, 838, 1430, 812, 1525, 513)]),
    4: ("back", 0, [(262, 615, 400, 460, 262, 155), (707, 516, 866, 645, 807, 155), (1207, 602, 1467, 602, 1351, 203), (1753, 602, 2020, 602, 1891, 178)]),
}
# His cap's width: in the walk sheet (texels) and in the image. One scale a facing, so nothing pops.
CAPS = {0: (61.5, 121), 1: (57, 124), 2: (65, 130), 3: (54, 126), 4: (51.5, 162)}


def paints(px: np.ndarray) -> list:
    """Where the uniform's navy and where the skin is."""
    r, g, b = (px[..., i].astype(int) for i in range(3))
    ink = px[..., 3] > 200
    return [ink & (b > r + 15) & (b > 60), ink & (r > 180) & (r > b + 60)]


def toned(px: np.ndarray, col: int) -> np.ndarray:
    """The facing's navy and skin at the walk sheet's median of the same facing, so he keeps his colour."""
    walk = np.asarray(Image.open(WALK).convert("RGBA"))[:, col * 240 : col * 240 + 240]
    out = px.copy()
    for own, ref in zip(paints(px), paints(walk)):
        k = np.median(walk[ref][:, :3], axis=0) / np.median(px[own][:, :3], axis=0)
        out[own, :3] = np.clip(px[own, :3] * k, 0, 255).round().astype(np.uint8)
    return out


def figures(rgba: np.ndarray) -> list:
    """Every figure in reading order: (its box's corner, its pixels)."""
    labels, _ = ndimage.label(ndimage.binary_opening(rgba[..., 3] > 128))
    boxes = [(s, i + 1) for i, s in enumerate(ndimage.find_objects(labels)) if (labels[s] == i + 1).sum() > 5000]
    if len(boxes) % 4:
        raise SystemExit(f"{len(boxes)} figures")
    boxes.sort(key=lambda b: b[0][0].start + b[0][0].stop)
    out = []
    for r in range(0, len(boxes), 4):
        for (y, x), i in sorted(boxes[r : r + 4], key=lambda b: b[0][1].start):
            part = rgba[y, x].copy()
            part[~ndimage.binary_dilation(labels[y, x] == i, iterations=2)] = 0
            out.append(((x.start, y.start), part))
    return out


def main() -> None:
    folder = Path(sys.argv[1])
    look = next((a[7:] for a in sys.argv[2:] if a.startswith("--look=")), "")
    sheet = Image.new("RGBA", (CELL[0] * 5, CELL[1] * 4))
    table = [None] * 20
    for col, (name, r, marks) in ROWS.items():
        figs = figures(keyed(folder / f"{name}.png"))[r * 4 : r * 4 + 4]
        k = CAPS[col][0] / CAPS[col][1]
        for beat, ((x0, y0), fig) in enumerate(figs):
            m = np.array(marks[beat], float).reshape(3, 2)
            own = m[0] if beat == 0 else m[:2].mean(axis=0)  # his spot: under the heel, then between his boots
            small = Image.fromarray(scaled(Image.fromarray(fig), k))
            x, y = round(FOOT[0] - (own[0] - x0) * k), round(FOOT[1] - (own[1] - y0) * k)
            if x < 1 or y < 1 or x + small.width >= CELL[0] or y + small.height >= CELL[1]:
                raise SystemExit(f"facing {col} drawing {beat}: {small.size} at {x}, {y} leaves the cell")
            sheet.alpha_composite(small, (CELL[0] * col + x, CELL[1] * beat + y))
            table[beat * 5 + col] = [round(float(v), 1) for v in ((m - own) * k).ravel()]
    whole = np.asarray(sheet).copy()
    for col in ROWS:
        box = (slice(None), slice(CELL[0] * col, CELL[0] * col + CELL[0]))
        whole[box] = toned(whole[box], col)
    sheet = Image.fromarray(whole)
    sheet.save(SHEET, optimize=True)
    write(table)
    if look:
        d = ImageDraw.Draw(sheet)
        for i, t in enumerate(table):
            for p, ink in zip(range(3), ("red", "yellow", "cyan")):
                x, y = CELL[0] * (i % 5) + FOOT[0] + t[2 * p], CELL[1] * (i // 5) + FOOT[1] + t[2 * p + 1]
                d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=ink)
        back = Image.new("RGBA", sheet.size, (110, 105, 110, 255))
        back.alpha_composite(sheet)
        back.save(look)


def write(table: list) -> None:
    boots_, crowns = [", ".join(map(str, t[:4])) for t in table], [", ".join(map(str, t[4:])) for t in table]
    text = "class_name StreetStumbleMarks\nextends RefCounted\n"
    text += "## DO NOT EDIT. Written by tools/art/cop_stumble.py with the sheet it registers.\n"
    text += "## Per drawing (jolt, step, catch, rise) and facing, in texels from the man's own spot:\n"
    text += "## the boot that carries him and the other one (BOOTS), the top of his cap (CROWN). ROOT: that\n"
    text += "## spot in a cell.\n"
    text += f"const ROOT: Vector2 = Vector2({FOOT[0]}, {FOOT[1]})\nconst BOOTS: Array[Vector4] = [\n"
    text += "".join(f"\tVector4({b}),\n" for b in boots_) + "]\nconst CROWN: Array[Vector2] = [\n"
    text += "".join(f"\tVector2({c}),\n" for c in crowns) + "]\n"
    MARKS.write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
