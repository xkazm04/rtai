"""n35 coverage V2: the war machine's cannon wind-up, drawn into its attack sheet.

Rows 0 (charging, first half of the tell) and 1 (locked, second half; FoeWarCardView._attack_row)
of `war_machine_attack.png` get a brace (the chassis sinks on bent knees: the cell is squashed
toward its soles) and a vermilion (danger) glow at the cannon's muzzle, small while charging and
large with a hot core once locked. Rows 2-3 (shot, recovery) are untouched.

  python -I tools/fight_n33/war_cannon_tell.py [--check] [--proof=<png>]

Idempotent: the source is the shipped sheet at git ref BASE (`git show` + `git lfs smudge`), so a re-run
rewrites the same pixels. --check exits 1 when the sheets on disk differ from what it would write.
"""

import io
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BASE = "d724762d4"
SHEET = "project/features/characters/art/view/{pitch}/war_machine_attack.png"
COLS, ROWS = 5, 4
VERMILION = np.array([232, 80, 42], float)
CORE = np.array([255, 236, 200], float)
# Muzzle centre per row and facing column in the 288 px cell, read off the sheets (None: hidden).
MUZZLE = {
    "p55": {
        0: [(200, 178), (226, 172), (229, 132), (221, 104), None],
        1: [(203, 205), (227, 192), (229, 148), (224, 128), None],
    },
    "p70": {
        0: [(208, 178), (217, 182), (214, 148), (211, 104), (186, 74)],
        1: [(208, 180), (217, 185), (214, 170), (214, 145), (188, 76)],
    },
}
# Per row: (squash toward the soles, halo radius px, core radius px).
ROW_LOOK = {0: (0.95, 15.0, 5.5), 1: (0.91, 26.0, 10.0)}


def shipped(pitch):
    rel = SHEET.format(pitch=pitch)
    pointer = subprocess.run(["git", "show", f"{BASE}:{rel}"], cwd=ROOT, capture_output=True, check=True)
    blob = subprocess.run(
        ["git", "lfs", "smudge", rel], cwd=ROOT, input=pointer.stdout, capture_output=True, check=True
    )
    return Image.open(io.BytesIO(blob.stdout)).convert("RGBA")


def sole_line(cell):
    rows = np.nonzero(cell[..., 3].max(axis=1) > 16)[0]
    return int(rows.max()) if len(rows) else cell.shape[0] - 1


def squash(cell, k):
    """Scale the drawing vertically by k about its lowest opaque row (a brace: knees bend)."""
    h, w = cell.shape[:2]
    base = sole_line(cell)
    img = Image.fromarray(cell.astype(np.uint8))
    new_h = max(1, round(h * k))
    small = np.array(img.resize((w, new_h), Image.LANCZOS)).astype(float)
    out = np.zeros_like(cell, dtype=float)
    shift = base - round(base * k)
    top = max(0, shift)
    rows = min(h - top, new_h)
    out[top : top + rows] = small[:rows]
    return out, (lambda y: shift + y * k)


def glow(cell, at, radius, core):
    """An opaque vermilion disc (cream-hot centre) inside a soft vermilion halo."""
    h, w = cell.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.hypot(xx - at[0], yy - at[1])
    disc = core * 1.7
    halo = np.clip(1.0 - (d - disc) / (radius - disc), 0.0, 1.0) ** 1.3 * 0.8
    a = np.where(d <= disc, 1.0, halo)
    hot = np.clip(1.0 - d / core, 0.0, 1.0) ** 0.7
    colour = VERMILION[None, None, :] * (1.0 - hot[..., None]) + CORE[None, None, :] * hot[..., None]
    out = cell.copy()
    src_a = out[..., 3:4] / 255.0
    a3 = a[..., None]
    out[..., :3] = out[..., :3] * (1.0 - a3) + colour * a3
    out[..., 3:4] = 255.0 * (src_a + a3 * (1.0 - src_a))
    return out


def build(pitch):
    sheet = np.array(shipped(pitch)).astype(float)
    ch, cw = sheet.shape[0] // ROWS, sheet.shape[1] // COLS
    for row, (k, radius, core) in ROW_LOOK.items():
        for col in range(COLS):
            cell = sheet[row * ch : (row + 1) * ch, col * cw : (col + 1) * cw]
            braced, y_of = squash(cell, k)
            muzzle = MUZZLE[pitch][row][col]
            if muzzle is not None:
                braced = glow(braced, (muzzle[0], y_of(muzzle[1])), radius, core)
            sheet[row * ch : (row + 1) * ch, col * cw : (col + 1) * cw] = braced
    return Image.fromarray(np.clip(np.rint(sheet), 0, 255).astype(np.uint8), "RGBA")


def proof(path, sheets):
    """Rows 0-2 of both pitches over a light ground, for a look by eye."""
    tiles = []
    for pitch, img in sheets.items():
        ch = img.height // ROWS
        part = img.crop((0, 0, img.width, 3 * ch))
        ground = Image.new("RGBA", part.size, (214, 208, 196, 255))
        ground.alpha_composite(part)
        tiles.append(ground)
    out = Image.new("RGBA", (tiles[0].width, sum(t.height for t in tiles)))
    y = 0
    for t in tiles:
        out.paste(t, (0, y))
        y += t.height
    out.save(path)


def main(argv):
    check = "--check" in argv
    sheets = {pitch: build(pitch) for pitch in MUZZLE}
    stale = []
    for pitch, img in sheets.items():
        dest = ROOT / SHEET.format(pitch=pitch)
        if check:
            if not np.array_equal(np.array(Image.open(dest).convert("RGBA")), np.array(img)):
                stale.append(str(dest))
        else:
            img.save(dest)
    for a in argv:
        if a.startswith("--proof="):
            proof(a.split("=", 1)[1], sheets)
    if stale:
        print("war_cannon_tell: stale " + ", ".join(stale))
        return 1
    print("war_cannon_tell: " + ("sheets match" if check else "wrote " + ", ".join(sheets)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
