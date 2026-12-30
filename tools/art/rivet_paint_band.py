"""n45 neck-arms: where the old band lies on a cell of Rivet's older armed drawing (for rivet_paint_old.py).

The band's colour is on more than the band: rust on the helmet and the blade, the paint of the gatling's box, a
rocket, a flame, the rifle's stock. So it is looked for only in a ring round the middle of his helmet, as far off as
on his bare stand; what is found is cut out as for his bare poses (rivet_paint_neck.py).
"""

import json
from functools import cache
from pathlib import Path

import cv2
import numpy as np
from scipy import ndimage

import rivet_armed_bare as bare
import rivet_hips as hips
import rivet_paint as paint
import rivet_paint_neck as neck

SPEC = json.loads(Path(__file__).with_name("rivet_paint_old.json").read_text(encoding="utf-8"))
BALL = {"p70": 14, "p55": 10}  # texels: half of what is too thin to be his helmet
DEEP = {"p70": (14, 24), "p55": (10, 18)}  # rows under his crown that tell his helmet's width
NEAR, HIGH = 0.42, 0.06  # of his helmet's width: the band is so far from the helmet's middle, and so much lower
FAR = (0.2, -0.2)  # and no farther than on the bare stand and this; the second where the first finds none
PALE = {"p70": (6, 4), "p55": (4, 3)}  # texels: gaps closed in a pale plate, and what is too thin to be one
BOXES = ("gatling", "rocket_launcher", "chainsaw")  # what carries paint, rust or fire on a pale plate
SEEN, BOXED = {"p70": 60, "p55": 30}, 0.4  # texels of a band worth a neck; its share when a box is taken off
SIDE = 0.8  # of his helmet's width: no band so far to the side (a gun; the gatling's box is nearer); by facing in the spec
CRUMB = 14  # texels


@cache
def stand(art: str, face: int) -> tuple:
    """His painted bare stand of a facing without its helmet, its old band, and its level in the game."""
    was = bare.cells(art, "stand")[face]
    now = hips.cells(hips.ART / art / "stand/rivet_frames_paint.png", 14, 1)[0][face].astype(np.float32)
    band = paint.band(was)
    ball = helmet(was, art)
    now[paint.helmet(was, band)] = 0
    now[..., :3] *= now[..., 3:] / 255
    return now, band, ball


def helmet(a: np.ndarray, art: str, crown: list = None) -> tuple:
    """The middle of his helmet, its width and its top row. What is thinner than a helmet (a blade, a barrel, an
    arm, the vent box) is taken off first. crown: a point (x, y) at its top where that is not enough."""
    size = BALL[art]
    ball = np.pad(a[..., 3] > 110, size + 1).astype(np.uint8)
    ball = cv2.morphologyEx(ball, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * size + 1,) * 2))
    ball = ball[size + 1 : -size - 1, size + 1 : -size - 1] > 0
    if not ball.any():
        return a.shape[1] / 2, 0.0, 0
    top = crown[1] if crown else int(np.nonzero(ball.any(axis=1))[0][0])
    x = crown[0] if crown else int(np.median(np.nonzero(ball[top + 3])[0]))
    found = []
    for deep in range(*DEEP[art]):
        line = np.pad(ball[min(top + deep, len(a) - 1)], 1)
        gaps = np.nonzero(~line)[0] - 1
        if line[x + 1]:
            left, right = gaps[gaps < x].max(), gaps[gaps > x].min()
            found.append(((left + right) / 2, (((right - left - 1) / 2) ** 2 + deep**2) / deep))
    return (*[float(v) for v in np.median(found, axis=0)], top) if found else (float(x), 0.0, top)


def pale(a: np.ndarray, art: str) -> np.ndarray:
    """The pale plates of a box, a blade or a barrel, with the paint and the rust on them."""
    r, g, b = cv2.split(cv2.blur(a[..., :3].astype(np.float32), (3, 3)))
    lit = (a[..., 3] > 200) & (r > 150) & (g > 0.6 * r) & (g < 0.88 * r) & (b < 0.72 * r)
    lit = np.pad(lit, 12).astype(np.uint8)
    for how, size in zip((cv2.MORPH_CLOSE, cv2.MORPH_OPEN), PALE[art]):
        lit = cv2.morphologyEx(lit, how, paint.disc(size).astype(np.uint8))
    return ndimage.binary_dilation(lit[12:-12, 12:-12] > 0)


def wood(a: np.ndarray) -> np.ndarray:
    """The rifle's stock: as warm as the band's edges, but with more blue and never as bright."""
    r, g, b = cv2.split(cv2.blur(a[..., :3].astype(np.float32), (3, 3)))
    warm = (a[..., 3] > 200) & (r > 95) & (r < 205) & (g > 0.43 * r) & (g < 0.58 * r) & (b > 0.13 * r) & (b < 0.31 * r)
    warm = ndimage.binary_opening(warm, np.ones((3, 3)))
    warm = neck.lumps(ndimage.binary_closing(warm, paint.disc(2)), warm, 90)
    return ndimage.binary_dilation(warm, paint.disc(4))


def away(a: np.ndarray, art: str, at: tuple, face: int, size: float) -> tuple:
    """How far each texel lies from the middle of his helmet, in its widths; how far the stand's band goes; what is no
    band for sure; and what lies as far off as the stand's."""
    own, (x, wide, y) = stand(art, face)[1:]
    rows, cols = np.nonzero(own)
    ring = np.hypot(rows - y - wide / 2, cols - x) / wide
    rows, cols = np.indices(a.shape[:2])
    down = (rows - at[1]) / (size * wide) - 0.5
    far = np.hypot(down, (cols - at[0]) / (size * wide))
    return far, ring.max(), (far < NEAR) | (down < HIGH), far > ring.min() - 0.08


def cut(a: np.ndarray, art: str, name: str, at: tuple, face: int, size: float) -> tuple:
    """The band and the hole it leaves; None where his neck is not to be seen. at: his helmet's middle and top row,
    size: his helmet against the stand's. Rust, fire and paint elsewhere on him are no band."""
    far, most, other, there = away(a, art, at, face, size)
    most = SPEC["fars"].get(key_of(art, name, face), most)
    if "assault_rifle" in name:
        other |= wood(a)
    side = SPEC["sides"].get(key_of(art, name, face), 0.6 if "gatling" in name else SIDE)
    other |= far < SPEC["nears"].get(key_of(art, name, face), 0)
    other |= np.abs(np.indices(a.shape[:2])[1] - at[0]) > side * size * stand(art, face)[2][1]
    found = [cut_in(a, art, name, other | (far > most + more)) for more in FAR]
    best = next((f for f in found if f[0].sum() > SEEN[art]), None)
    steps = "gatling" in name and name.startswith(("rivet_run8", "rivet_walk"))  # SIDE is enough, and even
    if not steps and any(box in name for box in BOXES):  # without the box, unless that takes the band too
        less = cut_in(a, art, name, other | (far > most + FAR[0]) | pale(a, art))
        if best is None or less[0].sum() > max(SEEN[art], BOXED * best[0].sum()):
            best = less
            other = other | pale(a, art)
    if best is None or best[0].sum() <= SEEN[art]:
        return None, None
    band, hole = best
    again = 0 if key_of(art, name, face) in SPEC["once"] else 2
    for _ in range(again):  # an end of it that an arm or a stripe parts from the rest
        more = cut_in(a, art, name, other | (far > most + FAR[0]) | ~there | ndimage.binary_dilation(hole))
        if more[0].sum() < SEEN[art] / 3:
            break
        band, hole = band | more[0], hole | more[1]
    return band, hole


def cut_in(a: np.ndarray, art: str, name: str, off: np.ndarray) -> tuple:
    b = a.copy()
    b[off, :3] = 100
    mid = neck.centre(b, art, name)
    if mid is None:
        return np.zeros_like(off), None
    band, hole = neck.hole(b, art, name, mid)
    hole &= ~off
    return band & ~off, hole | crumbs(a, hole)


def crumbs(a: np.ndarray, hole: np.ndarray) -> np.ndarray:
    """Lit specks at the cut that lost their ink: too small to be a piece of him or of what he holds."""
    lit = (a[..., :3].max(axis=2) > 90) & (a[..., 3] > 100) & ~hole
    marks, count = ndimage.label(lit)
    small = np.bincount(marks.ravel(), minlength=count + 1) < CRUMB
    small[0] = False
    beside = np.unique(marks[ndimage.binary_dilation(hole, paint.disc(2))])
    return np.isin(marks, beside) & small[marks]


def key_of(art: str, name: str, cell: int) -> str:
    return f"{art}/{name.replace('_noflash', '')}:{cell}"
