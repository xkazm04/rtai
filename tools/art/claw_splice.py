"""n33 foes b2: splice redrawn robot thug strike cells (Codex image_gen, chroma #00B140) into the
5 x 4 attack sheet's strike row, registered to the shipped cell: the beige box head's centre x and
the soles' bottom row stay where the shipped drawing has them, scale = head top to soles.

usage: python tools/art/claw_splice.py <base sheet> <out sheet> <col>=<generated png> [...]
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

KEY = np.array([0, 177, 64], dtype=np.float32)
ROW = 2


def key_out(img):
    a = np.asarray(img.convert("RGB"), dtype=np.float32)
    dist = np.sqrt(((a - KEY) ** 2).sum(axis=2))
    lead = a[:, :, 1] - np.maximum(a[:, :, 0], a[:, :, 2])
    alpha = np.clip((dist - 70.0) / 30.0, 0.0, 1.0)
    alpha[lead > 60] = 0.0
    a[:, :, 1] = np.minimum(a[:, :, 1], np.maximum(a[:, :, 0], a[:, :, 2]) + 8)
    arr = np.dstack([a, alpha * 255.0]).astype(np.uint8)
    labels, _ = ndimage.label(arr[:, :, 3] > 60)
    sizes = np.bincount(labels.ravel())
    sizes[0] = 0
    keep = ndimage.binary_dilation(labels == sizes.argmax(), iterations=2)
    arr[~keep] = 0
    return arr


def marks(arr):
    """(head centre x, head top y, soles bottom y) of an RGBA drawing."""
    rgb = arr[:, :, :3].astype(np.int32)
    solid = arr[:, :, 3] > 128
    beige = solid & (rgb[:, :, 2] > 90) & (rgb[:, :, 0] - rgb[:, :, 2] > 25) & (rgb[:, :, 0] > 150)
    labels, _ = ndimage.label(beige)
    sizes = np.bincount(labels.ravel())
    sizes[0] = 0
    ys, xs = np.nonzero(labels == sizes.argmax())
    return (xs.min() + xs.max()) / 2.0, float(ys.min()), float(np.nonzero(solid)[0].max())


def splice(sheet, col, gen_path):
    cw, ch = sheet.width // 5, sheet.height // 4
    box = (col * cw, ROW * ch, (col + 1) * cw, (ROW + 1) * ch)
    hx, ht, sb = marks(np.asarray(sheet.crop(box)))
    gen = key_out(Image.open(gen_path))
    gx, gt, gb = marks(gen)
    s = (sb - ht) / (gb - gt)
    img = Image.fromarray(gen)
    img = img.resize((round(img.width * s), round(img.height * s)), Image.LANCZOS)
    cell = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    dx, dy = round(hx - gx * s), round(sb - gb * s)
    cell.paste(img, (dx, dy), img)
    sheet.paste(cell, box[:2])
    print(f"col {col}: scale {s:.4f} offset {dx},{dy} head x {hx:.1f} soles {sb:.0f}")


def main(argv):
    sheet = Image.open(argv[0]).convert("RGBA")
    for spec in argv[2:]:
        col, path = spec.split("=", 1)
        splice(sheet, int(col), path)
    sheet.save(argv[1])


if __name__ == "__main__":
    main(sys.argv[1:])
