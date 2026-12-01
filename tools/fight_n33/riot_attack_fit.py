"""n35 coverage V1: fit the Codex riot-cop baton masters into `cop_riot_attack.png`.

The masters are 3x2 atlases (five facings, sixth slot empty) made from the planted eight-drawing
walk's row 1 at 2x on middle grey (gtai-masters/n35/coverage/riot_art). Each figure is keyed, scaled
back to the walk's size and set on the walk cell's sole line and stance centre, so the swap from the
walk card does not jump. Rows follow the cast attack sheets (RiotAttackCard): 0 and 1 the wind-up
(the baton cocked high), 2 the blow, 3 the recovery (the walk's own standing cell).

  python -I tools/fight_n33/riot_attack_fit.py <masters dir> [--proof=<png>] [--dest=<dir>]
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
VIEW = ROOT / "project/features/characters/art/view"
WALK = "cop_riot_planted8_armed_walk.png"
OUT = "cop_riot_attack.png"
CELL = (240, 256)
SLOT = 512
# The masters were drawn from the walk cell at 2x, set 16 px into each 512 px slot.
SCALE, SLOT_X = 0.5, 16
# The unanchored card's feet sit at StreetWalkerCards.FOOT_Y of the cell.
FOOT_Y = 0.985
GREY = np.array([110, 110, 110], float)


def keyed(slot):
    """The largest figure in a slot: the flat grey ground reached from the slot's edge is keyed out
    (grey inside the figure, a sole or a glove, stays), with a one-pixel soft rim."""
    rgb = np.asarray(slot.convert("RGB"), float)
    near = np.abs(rgb - GREY).sum(axis=2) < 42.0
    labels, _ = ndimage.label(near)
    edge = np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))
    ground = np.isin(labels, edge[edge > 0])
    figure = ~ground
    parts, count = ndimage.label(figure)
    if count == 0:
        raise SystemExit("riot_attack_fit: an empty slot")
    sizes = np.bincount(parts.ravel())
    sizes[0] = 0
    body = ndimage.binary_fill_holes(parts == sizes.argmax())
    rim = body & ~ndimage.binary_erosion(body)
    alpha = np.where(body, 255.0, 0.0)
    alpha[rim] = 160.0
    out = np.dstack([rgb, alpha]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def sole(cell):
    """(x, y): the stance centre of the lowest drawn rows and the lowest opaque row."""
    a = np.asarray(cell)[..., 3] > 128
    rows = np.nonzero(a.any(axis=1))[0]
    low = rows.max()
    band = a[max(0, low - 12) : low + 1]
    xs = np.nonzero(band.any(axis=0))[0]
    return (xs.min() + xs.max()) / 2.0, float(low)


def seat(figure, target):
    """A CELL-sized drawing of `figure` with its sole point on `target`."""
    fx, fy = sole(figure)
    cell = Image.new("RGBA", CELL, (0, 0, 0, 0))
    cell.alpha_composite(figure, (int(round(target[0] - fx)), int(round(target[1] - fy))))
    return cell


def master_cell(atlas, col):
    x, y = (col % 3) * SLOT, (col // 3) * SLOT
    fig = keyed(atlas.crop((x, y, x + SLOT, y + SLOT)))
    w, h = fig.size
    return fig.resize((round(w * SCALE), round(h * SCALE)), Image.LANCZOS)


def build(pitch, masters):
    walk = Image.open(VIEW / pitch / WALK).convert("RGBA")
    wind = Image.open(masters / f"riot_windup_{pitch}.png").convert("RGBA")
    blow = Image.open(masters / f"riot_strike_{pitch}.png").convert("RGBA")
    sheet = Image.new("RGBA", (CELL[0] * 5, CELL[1] * 4), (0, 0, 0, 0))
    foot = CELL[1] * FOOT_Y - 1.0
    for col in range(5):
        stand = walk.crop((col * CELL[0], CELL[1], (col + 1) * CELL[0], 2 * CELL[1]))
        target = (sole(stand)[0], foot)
        rows = [master_cell(wind, col), master_cell(wind, col), master_cell(blow, col), stand]
        for row, fig in enumerate(rows):
            sheet.alpha_composite(seat(fig, target), (col * CELL[0], row * CELL[1]))
    return sheet


def proof(path, sheets):
    tiles = []
    for img in sheets.values():
        ground = Image.new("RGBA", img.size, (214, 208, 196, 255))
        ground.alpha_composite(img)
        tiles.append(ground)
    out = Image.new("RGBA", (tiles[0].width, sum(t.height for t in tiles)))
    for i, t in enumerate(tiles):
        out.paste(t, (0, i * t.height))
    out.save(path)


def main(argv):
    masters = Path(argv[0])
    pitches = [p for p in ("p70", "p55") if (masters / f"riot_windup_{p}.png").exists()]
    sheets = {p: build(p, masters) for p in pitches}
    dest = next((Path(a.split("=", 1)[1]) for a in argv[1:] if a.startswith("--dest=")), VIEW)
    for pitch, img in sheets.items():
        (dest / pitch).mkdir(parents=True, exist_ok=True)
        img.save(dest / pitch / OUT)
    for a in argv[1:]:
        if a.startswith("--proof="):
            proof(a.split("=", 1)[1], sheets)
    print("riot_attack_fit: wrote " + ", ".join(pitches))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
