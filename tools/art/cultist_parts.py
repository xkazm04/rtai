"""n45 cult-walk: pack the painted parts of Kronk's cultist (chroma green, Codex image_gen) as one sheet.

usage: python tools/art/cultist_parts.py <round folder>/out/parts.png

Writes project/features/bosses/kronk/art/cultist_parts.png and kronk_cult_marks.gd: where every
piece lies on it and its pivot (a robe's hem, a boot's sole, an arm's shoulder, a chain's first end).
The paint is only keyed, given a bolder contour (`inked`: at the camera of play he is some 50 px tall and
the painted line would be thinner than a pixel) and scaled.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rivet_stand import keyed, scaled  # noqa: E402

HOME = Path(__file__).resolve().parents[2] / "project/features/bosses/kronk"
K = 0.49  # sheet texels per texel of the painting: two a px of KronkCultFigure.TALL
INK, LINE = (20, 15, 16), 6  # the contour, texels of the painting
WIDE, GAP = 768, 4
# The painting's pieces in reading order: name, pivot (in its pixels, by eye). A robe's pivot is under
# the middle of its hood.
PIECES = [
    ("body_0", (201, 398)), ("body_1", (528, 398)), ("body_2", (846, 398)), ("body_3", (1161, 398)), ("body_4", (1497, 398)),
    ("hook", (112, 541)), ("fist", (502, 541)), ("boot_front", (912, 592)), ("boot_side", (1192, 588)), ("boot_back", (1503, 592)),
    ("heap", (320, 880)), ("kneel", (857, 880)), ("chain", (1121, 787)),
]  # fmt: skip
CHAIN = 123  # one link lying and one standing, of the four pairs painted
RIBS = (136, 514, 190, 578)  # the hook arm's ribbed steel: his shins are the same


def figures(rgba: np.ndarray) -> list:
    """Every piece in reading order: (its box's corner, its pixels)."""
    labels, _ = ndimage.label(ndimage.binary_opening(rgba[..., 3] > 128))
    boxes = [(s, i + 1) for i, s in enumerate(ndimage.find_objects(labels)) if (labels[s] == i + 1).sum() > 1500]
    boxes.sort(key=lambda b: (sum(b[0][0].start > y for y in (300, 640)), b[0][1].start))
    out = []
    for (y, x), i in boxes:
        y, x = slice(max(y.start - 2, 0), y.stop + 2), slice(max(x.start - 2, 0), x.stop + 2)
        part = rgba[y, x].copy()
        part[~ndimage.binary_dilation(labels[y, x] == i, iterations=2)] = 0
        out.append(((x.start, y.start), part))
    return out


def inked(part: np.ndarray) -> np.ndarray:
    """The piece with LINE texels of ink round it."""
    wide = np.pad(part, ((LINE, LINE), (LINE, LINE), (0, 0)))
    solid = wide[..., 3] > 128
    grown = np.clip(LINE + 0.5 - ndimage.distance_transform_edt(~solid), 0, 1)
    a = wide[..., 3:4] / 255.0
    rgb = np.where(grown[..., None] > 0, wide[..., :3] * a + np.array(INK) * (1 - a), wide[..., :3])
    return np.dstack([rgb, np.maximum(grown * 255, wide[..., 3])]).round().astype(np.uint8)


def main() -> None:
    painting = keyed(Path(sys.argv[1]))
    figs = figures(painting)
    if len(figs) != len(PIECES):
        raise SystemExit(f"{len(figs)} pieces")
    x0, y0, x1, y1 = RIBS
    figs.append(((x0, y0), painting[y0:y1, x0:x1]))
    sheet, x, y, tall, rows = Image.new("RGBA", (WIDE, WIDE)), GAP, GAP, 0, []
    for (name, pivot), ((x0, y0), part) in zip([*PIECES, ("leg", (x0, (y0 + y1) / 2))], figs):
        part = part[:, :CHAIN] if name == "chain" else part
        part, x0, y0 = inked(part), x0 - LINE, y0 - LINE
        small = Image.fromarray(scaled(Image.fromarray(part), K))
        if x + small.width + GAP > WIDE:
            x, y, tall = GAP, y + tall + GAP, 0
        sheet.alpha_composite(small, (x, y))
        at = [round((pivot[0] - x0) * K, 1), round((pivot[1] - y0) * K, 1)]
        rows.append((name, (x, y, small.width, small.height), at))
        x, tall = x + small.width + GAP, max(tall, small.height)
    sheet.crop((0, 0, WIDE, y + tall + GAP)).save(HOME / "art/cultist_parts.png", optimize=True)
    text = "class_name KronkCultMarks\nextends RefCounted\n"
    text += "## DO NOT EDIT. Written by tools/art/cultist_parts.py with art/cultist_parts.png: where each piece\n"
    text += "## lies on the sheet (BOX, texels) and its own pivot in it (PIVOT): a robe's hem, a boot's sole, an\n"
    text += "## arm's shoulder, the first end of a chain. TALL: robe and boots of a standing man.\n"
    text += f"const TALL: float = {round(430 * K, 1)}\nconst BOX: Dictionary[StringName, Rect2] = {{\n"
    text += "".join(f'\t&"{n}": Rect2({", ".join(map(str, b))}),\n' for n, b, _ in rows) + "}\n"
    text += "const PIVOT: Dictionary[StringName, Vector2] = {\n"
    text += "".join(f'\t&"{n}": Vector2({p[0]}, {p[1]}),\n' for n, _, p in rows) + "}\n"
    (HOME / "kronk_cult_marks.gd").write_text(text, encoding="utf-8", newline="\n")
    print(sheet.size, y + tall + GAP, [r[1] for r in rows])


if __name__ == "__main__":
    main()
