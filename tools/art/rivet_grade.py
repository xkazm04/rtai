"""n44 stand: his run up and to the right at the boss pitch, in the metal of his other facings.

That row of the shipped run grid was painted salmon, with glossy pale edges: one factor a row
(rivet_level.py) cools the plates and greens the edges. Here the row's brightness and its two hues
(red to green, green to blue) are each mapped onto the spread they have in the mirrored facing (up
and to the left), a smooth curve per value; no pixel moves and no other row changes. Writes
view/p55/stand/rivet_run8.png, which RivetStand.sheet shows for the shipped grid.

    python -W ignore tools/art/rivet_grade.py
"""

import numpy as np
from PIL import Image

import rivet_hips as hips

SHEET = hips.ART / "p55" / "rivet_run8.png"
OUT = hips.ART / "p55" / "stand" / "rivet_run8.png"
ROWS = 8
WRONG, MODEL = 3, 7
INK = 60  # r + g + b under this is outline: left alone
STEPS = np.linspace(0, 100, 41)


def values(rgb: np.ndarray) -> np.ndarray:
    """Per pixel: log brightness, log red / green, log green / blue."""
    logs = np.log(np.maximum(rgb, 1.0))
    return np.stack([logs.mean(1), logs[:, 0] - logs[:, 1], logs[:, 1] - logs[:, 2]], 1)


def lit(row: np.ndarray) -> np.ndarray:
    return (row[..., 3] > 0) & (row[..., :3].sum(2) > INK)


def main() -> None:
    sheet = np.asarray(Image.open(SHEET).convert("RGBA")).astype(float)
    high = sheet.shape[0] // ROWS
    row = sheet[WRONG * high : (WRONG + 1) * high]
    model = sheet[MODEL * high : (MODEL + 1) * high]
    mask = lit(row)
    now, want = values(row[mask][:, :3]), values(model[lit(model)][:, :3])
    for k in range(3):
        a, b = np.percentile(now[:, k], STEPS), np.percentile(want[:, k], STEPS)
        a = np.maximum.accumulate(a + np.arange(len(a)) * 1e-6)
        now[:, k] = np.interp(now[:, k], a, b)
    green = now[:, 0] + (now[:, 2] - now[:, 1]) / 3.0
    out = np.exp(np.stack([green + now[:, 1], green, green - now[:, 2]], 1))
    row[mask, :3] = np.clip(np.round(out), 0, 255)  # `row` is a view of the sheet
    Image.fromarray(sheet.astype("uint8")).save(OUT, optimize=True)
    print(OUT)


if __name__ == "__main__":
    main()
