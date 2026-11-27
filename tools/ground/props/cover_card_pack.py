"""Pack a keyed gauntlet cover card (n32 ground g01) into the two files the game reads.

  py -3 -I tools/ground/props/cover_card_pack.py <job.png> <id> <box_w_m>

Keys the #00B140 field (tools/art keyed_image), keeps the largest figure, despills its rim and
trims it, then writes into project/features/city/art/props/:
  <id>_card.png  the angled-view strip (city_facades `props` row, PropCards.FACINGS = 5 equal
                 cells, the card bottom-aligned and centred in each; the gauntlet draws cell 0)
  <id>.png       the flat art (GauntletPropArt.FLAT, flat views): the card at <box_w_m> * 48 px/m
Prints the cell size, the cell_w_m that makes the trimmed card <box_w_m> wide, and the width of
the lowest 15 cm of opaque art as a fraction of the card (GauntletPropArt._base_band: >= 0.98
means the base-fit path spans the box with the card's real footing).
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "ghost"))
from drop_pack import despill, keyed_image, largest  # noqa: E402

PROPS = Path(__file__).resolve().parents[3] / "project/features/city/art/props"
FACINGS, CELL_H, PAD, FLAT_PX_PER_M, BAND_M = 5, 256, 8, 48, 0.15


def base_fraction(card, width_m):
    """Opaque span of the lowest BAND_M of the card over its width (card drawn width_m wide)."""
    alpha = np.asarray(card)[:, :, 3] > 0
    rows = max(1, round(card.height * BAND_M / (width_m * card.height / card.width)))
    cols = np.flatnonzero(alpha[-rows:].any(axis=0))
    return (cols[-1] - cols[0] + 1) / card.width if cols.size else 0.0


def main(job, art_id, box_w):
    card = despill(largest(keyed_image(job)))
    card = card.crop(card.getbbox())
    k = CELL_H / card.height
    card = card.resize((round(card.width * k), CELL_H), Image.LANCZOS)
    cell_w = card.width + 2 * PAD
    strip = Image.new("RGBA", (cell_w * FACINGS, CELL_H), (0, 0, 0, 0))
    for col in range(FACINGS):
        strip.paste(card, (col * cell_w + PAD, 0), card)
    strip.save(PROPS / f"{art_id}_card.png")
    flat_w = round(box_w * FLAT_PX_PER_M)
    flat = card.resize((flat_w, round(card.height * flat_w / card.width)), Image.LANCZOS)
    flat.save(PROPS / f"{art_id}.png")
    cell_w_m = box_w * cell_w / card.width
    print(
        f"{art_id}: card {card.width}x{card.height}, strip {strip.width}x{CELL_H}, "
        f"cell_w_m {cell_w_m:.3f}, flat {flat.width}x{flat.height}, "
        f"base band {base_fraction(card, box_w):.3f} of the width"
    )


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], float(sys.argv[3]))
