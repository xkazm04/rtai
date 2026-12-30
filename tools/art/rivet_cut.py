"""n45 blade-swing: pack Rivet's painted katana cut into RivetCut's sheets and table.

usage: python tools/art/rivet_cut.py <painted dir>

Reads cut_70_a.png, cut_70_b.png, cut_55_a.png, cut_55_b.png (chroma green, painted over
rivet_cut_guide.py's guides) and writes art/view/<art>/rivet_cut_katana.png (five facings front to
back by six stations: coiled, unwinding, contact, through, wide, guard) and data/tables/rivet_cut.json
(the foot line and each blade's tip).

A figure is cut out by its place on the guide, never by what the painting holds there, so all six stand
on one spot; each is brought to the standing sheet's size and, a painted row at a time, his helmet to the
game's one metal (rivet_level.json). The paintings have a steel hoop round his neck; the bare stand's painted
neck goes over it (rivet_cut_neck.py). Prints how far a blade lies off its guide line, and each cell's reach.
"""

import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

import rivet_cut_guide as guide
import rivet_cut_neck as painted
import rivet_hips as hips

TABLE = guide.ROOT / "project/data/tables/rivet_cut.json"
LEVEL = guide.ROOT / "project/data/tables/rivet_level.json"
FILE = "rivet_cut_katana.png"
COLS, ROWS = len(guide.STATIONS) + 1, len(guide.FACINGS)
PAD = 4
# How far each facing is lifted (sheet px, front to back) so its guard's boots stand on the line of the
# armed standing sheet, which the boss pitch draws above his ground point.
LIFT = {"p70": (2, 2, 2, 2, 2), "p55": (10, 10, 18, 12, 10)}
DOC = (
    "Rivet's drawn katana cut (tools/art/rivet_cut.py). Per pitch: foot = his ground point over a "
    "cell's lower edge, sheet px, a facing each, front to back; tips = the blade's tip off his ground point (x, y, sheet px), a "
    "row per facing front to back, a column per station: coiled, unwinding, contact, through, wide, "
    "guard; turns = the first five blades' angle off his facing about the arc's centre, degrees, + to "
    "his right. The left facings are these mirrored."
)


def keyed(path: Path) -> np.ndarray:
    im = Image.open(path).convert("RGB")
    if im.size != guide.SIZE:
        im = im.resize(guide.SIZE, Image.LANCZOS)
    a = np.asarray(im).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    clear = np.clip((g - np.maximum(r, b) - 20.0) / 50.0, 0.0, 1.0)
    g = np.where(clear > 0, np.minimum(g, np.maximum(r, b) + 6.0), g)
    return np.dstack([r, g, b, (1.0 - clear) * 255.0])


def whole(sheet: np.ndarray, x: float, foot: float) -> tuple:
    """The painted figure standing at (x, foot): its own texels only, and where its box begins."""
    lab, _ = ndimage.label(ndimage.binary_opening(sheet[..., 3] > 128))
    chest = lab[round(foot - 0.55 * guide.TALL) : round(foot - 0.3 * guide.TALL), round(x - 15) : round(x + 15)]
    own = ndimage.binary_dilation(lab == np.bincount(chest[chest > 0]).argmax(), iterations=2)
    ys, xs = np.nonzero(own & (sheet[..., 3] > 0))
    box = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    fig = sheet[box].copy()
    fig[..., 3] *= own[box]
    return fig, xs.min(), ys.min()


def tip_of(fig: np.ndarray, x: float, y: float, look: float) -> tuple:
    """The blade's far end about his chest at (x, y): the figure's furthest texel that way."""
    ys, xs = np.nonzero(fig[..., 3] > 128)
    far = (xs - x) * math.cos(look) + (ys - y) * math.sin(look)
    near = far > far.max() - 3
    return float(xs[near].mean()), float(ys[near].mean())


def metal(fig: np.ndarray, x: float, top: float, tall: float) -> np.ndarray:
    """His helmet's median colour (as rivet_level.py), read where the guide has the helmet."""
    y0, y1 = round(top + 0.05 * tall), round(top + 0.31 * tall)
    b = fig[max(y0, 0) : y1, max(round(x - 0.2 * tall), 0) : round(x + 0.2 * tall)]
    warm = b[..., 0] - b[..., 1]
    ok = (b[..., 3] > 200) & (b[..., :3].max(axis=2) > 60) & (warm > 12) & (warm < 105)
    return np.median(b[ok & (b[..., 2] > 40)], axis=0)[:3]


def figures(src: Path, art: str, want: np.ndarray) -> dict:
    """(row, column): (image, his ground point in it, the blade's tip off that point)."""
    out, tone, cuts = {}, {}, []
    for name in guide.SHEETS:
        sheet = keyed(src / f"cut_{art[1:]}_{name}.png")
        for face, turn, x, foot, _, _ in guide.places(art, name):
            fig, x0, y0 = whole(sheet, x, foot)
            cuts.append((face, turn, x, foot, fig, x0, y0))
            read = metal(fig, x - x0, foot - y0 - guide.TALL, guide.TALL)
            tone.setdefault((face, turn == guide.GUARD), []).append(read)
    for face, turn, x, foot, fig, x0, y0 in cuts:
        gain = want / np.median(tone[(face, turn == guide.GUARD)], axis=0)
        fig[..., :3] = np.clip(fig[..., :3] * gain, 0, 255)
        _, tall, off = guide.stand(art, face)
        k = tall / guide.TALL
        look = math.radians(guide.LOOK[face] + turn)
        chest = foot - guide.CHEST * guide.TALL
        tx, ty = tip_of(fig, x - x0, chest - y0, look)
        tx, ty = tx + x0 - x, ty + y0 - foot
        lies = math.atan2(ty + guide.CHEST * guide.TALL, tx)
        miss = (math.degrees(lies - look) + 180) % 360 - 180
        reach = math.hypot(tx, ty + guide.CHEST * guide.TALL) / guide.TALL
        print(f"{art} {face:8} {turn:4} off {miss:5.1f} reach {reach:.2f} gain {np.round(gain, 2)}")
        im = Image.fromarray(fig.astype(np.uint8), "RGBA")
        im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
        col = COLS - 1 if turn == guide.GUARD else guide.STATIONS.index(turn)
        at = ((x - x0) * k - off, (foot - y0) * k)
        row = guide.FACINGS.index(face)
        im = Image.fromarray(painted.neck(np.asarray(im), art, row, col, at))
        out[(row, col)] = (im, at, (tx * k + off, ty * k))
    return out


# The arc's centre over his ground point (sheet px): his body at gun height, where RivetSwipeView draws
# the arc about. Fitted to the tips dev/rivet_motion/cut_probe.gd reads in the game (0.7 deg mean error).
CENTRE = {"p70": 24, "p55": 40}


def turns(art: str, r: int, tips: list) -> list:
    """How far off his facing each swinging blade of row `r` is seen, degrees, + to his right."""
    seen = [math.degrees(math.atan2(tips[2 * c + 1] + CENTRE[art], tips[2 * c])) for c in range(COLS - 1)]
    return [round((a - 90 + 45 * r + 180) % 360 - 180) for a in seen]


def pack(art: str, figs: dict) -> dict:
    half = max(max(at[0], im.width - at[0]) for im, at, _ in figs.values())
    up = max(at[1] for _, at, _ in figs.values())
    down = max(im.height - at[1] for im, at, _ in figs.values())
    w = (int(half * 2) + 2 * PAD + 3) // 4 * 4
    foot = int(down) + PAD
    h = (int(up) + foot + PAD + 3) // 4 * 4
    sheet = Image.new("RGBA", (w * COLS, h * ROWS))
    for (row, col), (im, at, _) in figs.items():
        sheet.alpha_composite(im, (round((col + 0.5) * w - at[0]), round((row + 1) * h - foot - at[1])))
    sheet.save(guide.VIEW / art / FILE, optimize=True)
    print(art, "cell", w, h, "foot", foot, "sheet", sheet.size)
    lift = LIFT[art]
    tips = [[round(v) for c in range(COLS) for v in (figs[(r, c)][2][0], figs[(r, c)][2][1] - lift[r])] for r in range(ROWS)]
    seen = [turns(art, r, row) for r, row in enumerate(tips)]
    return {"foot": [foot - up for up in lift], "tips": tips, "turns": seen}


def main() -> None:
    level = json.loads(LEVEL.read_text(encoding="utf-8"))["metal"]
    out = {"doc": DOC, "schema": "gtai.rivet-cut/1", "sheets": {}}
    for art in ("p70", "p55"):
        figs = figures(Path(sys.argv[1]), art, np.array(level[art]))
        out["sheets"][art] = pack(art, figs)
    TABLE.write_text(json.dumps(hips.canonical(out), indent=2) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
