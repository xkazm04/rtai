"""n45 neck-stand: where Rivet's neck is in a cell, by the stripes of his old band (rivet_paint_poses.py).

centre: the middle of the band. hole: what of the cell is painted anew. What lies over the band (an arm, the
hose, a claw, a blade), his eyes and the rust of his helmet are left out of it.
"""

import cv2
import numpy as np
from scipy import ndimage

import rivet_armed_bare as bare
import rivet_paint as paint

WIDE = {"p70": (110, 80), "p55": (92, 66)}  # texels of a cell a slot shows at least
LOOK = {"p70": (56, 46, 13), "p55": (46, 38, 11)}  # round the neck's centre, and the width of a black stripe
LYING = ("rivet_roll", "rivet_knock")  # his chest is not under his neck there
STRIDES = ("rivet_run8", "rivet_walk8")  # some of his eyes are orange there
ONLY = {("p70", "rivet_blows", 99, 122): (76, 118, 95, 157)}  # one ear as rusty as the band: where it is
STEP = {"p70": 20, "p55": 12}  # texels from the band to its end behind his ear; his eye is farther
MORE = {  # ends of the band behind a fist or an arm: cell's neck, and the box they lie in
    ("p70", "rivet_walk8", 86, 120): (34, 88, 60, 114), ("p55", "rivet_strike", 122, 95): (100, 79, 128, 97),
    ("p70", "rivet_blows", 116, 152): (64, 132, 82, 153), ("p70", "rivet_beat", 82, 104): (102, 90, 115, 107),
}

LESS = {  # rust as thick as a stripe, on an ear, a knee or an elbow: the same
    ("p70", "rivet_beat", 100, 77): (134, 62, 149, 89), ("p70", "rivet_guard", 103, 103): (60, 58, 76, 80),
    ("p70", "rivet_guard", 90, 78): (63, 64, 73, 78), ("p70", "rivet_guard", 105, 117): (151, 69, 164, 92),
    ("p55", "rivet_guard", 86, 122): (97, 104, 150, 160), ("p70", "rivet_strike", 121, 101): (163, 53, 179, 81),
    ("p70", "rivet_blows", 130, 144): (178, 95, 191, 122), ("p70", "rivet_strike", 126, 124): (148, 86, 172, 108),
}


def centre(a: np.ndarray, art: str, name: str) -> tuple:
    """Where most of the band's stripes are; None where his neck is not to be seen."""
    warm = bare.orange(a) & ~eyes(a, name)
    core = ndimage.binary_opening(warm, np.ones((4, 4))).astype(np.float32)
    if core.sum() < 60:
        core = ndimage.binary_opening(warm, np.ones((3, 3))).astype(np.float32)
        if name in LYING or core.sum() < 40:
            return None
    seen = cv2.blur(core, (WIDE[art][0] - 14, WIDE[art][1] - 14), borderType=cv2.BORDER_CONSTANT)
    y, x = np.nonzero(seen > seen.max() * 0.985)
    return round(float(x.mean())), round(float(y.mean()))


def lumps(mask: np.ndarray, touch: np.ndarray, least: float) -> np.ndarray:
    """The islands of `mask` of at least `least` texels that touch `touch`."""
    lab, n = ndimage.label(mask)
    size = ndimage.sum(mask, lab, range(1, n + 1)) if n else []
    seen = ndimage.maximum(touch, lab, range(1, n + 1)) if n else []
    return np.isin(lab, [i + 1 for i in range(n) if size[i] >= least and seen[i]])


def eyes(a: np.ndarray, name: str) -> np.ndarray:
    """The slits of his visor; the glint on the band's far end is smaller."""
    r, g, b = [a[..., k].astype(int) for k in range(3)]
    slit = (g > 150) & (g * 100 > r * 76) & (b < 110) & (a[..., 3] > 110)
    slit = ndimage.binary_dilation(slit)
    sure = lumps(slit, slit, 30)
    sure |= lumps(slit, ndimage.binary_dilation(sure, paint.disc(16)), 8)  # the darker one beside it
    lab, _ = ndimage.label(ndimage.binary_opening(bare.orange(a), np.ones((3, 3))))
    for i, box in enumerate(ndimage.find_objects(lab), 1):  # and an orange one: yellower than any stripe
        own = lab[box] == i
        if name in STRIDES and own.sum() >= 25 and np.median(g[box][own] / r[box][own]) > 0.52 and np.median(r[box][own]) > 220:
            sure |= ndimage.binary_dilation(lab == i, iterations=2)
    return lumps(bare.eyes(a), sure, 1) | sure


def across(a: np.ndarray, plate: np.ndarray) -> np.ndarray:
    """What lies over the band: the lit metal of an arm, the hose or a claw, with its ink. It comes from
    outside; a highlight on a black stripe does not."""
    lit = (a[..., 3] > 128) & (a[..., :3].max(axis=2) > 110) & ~ndimage.binary_dilation(paint.orange(a, paint.DIM))
    lit = ndimage.binary_opening(lit, np.ones((3, 3)))
    upon = lumps(lit, lumps(lit & ~ndimage.binary_dilation(plate, paint.disc(3)), lit, 20), 30) & plate
    upon = lumps(upon, upon, 25)
    dark = (a[..., :3].max(axis=2) < 80) & (a[..., 3] > 0)
    return upon | (ndimage.binary_dilation(upon, paint.disc(2)) & dark)


def tidy(a: np.ndarray, plate: np.ndarray, out: np.ndarray) -> np.ndarray:
    """What is cut out in one piece: no pinholes in the helmet, no crumbs left standing in the gap."""
    out = lumps(ndimage.binary_closing(np.pad(out, 4), paint.disc(2))[4:-4, 4:-4], plate, 30)
    body = (a[..., 3] > 0) & ~out
    crumb = body & ~lumps(ndimage.binary_opening(body, np.ones((3, 3))), body, 130)
    crumb = lumps(crumb, ndimage.binary_dilation(out), 1) & ndimage.binary_dilation(plate, paint.disc(14))
    main = ndimage.binary_dilation(body & ~crumb, paint.disc(2))
    return out | (crumb & ~main)


def patches(a: np.ndarray, name: str, zone: tuple) -> np.ndarray:
    """The thick patches of orange inside `zone` (x, y, x, y): stripes, and rust."""
    seen = np.zeros(a.shape[:2], bool)
    seen[max(0, zone[1]) : zone[3], max(0, zone[0]) : zone[2]] = True
    warm = bare.orange(a) & ~eyes(a, name) & seen
    core = ndimage.binary_dilation(ndimage.binary_opening(warm, np.ones((3, 3))), np.ones((3, 3))) & warm
    return lumps(core, core, 14)


def band(a: np.ndarray, art: str, name: str, mid: tuple) -> np.ndarray:
    """The band without its ink, and with what lies over it."""
    wide, high, stripe = LOOK[art]
    zone = ONLY.get((art, name, *mid), (mid[0] - wide, mid[1] - high, mid[0] + wide, mid[1] + high))
    found = patches(a, name, zone)
    x0, y0, x1, y1 = LESS.get((art, name, *mid), (0, 0, 0, 0))
    found[y0:y1, x0:x1] = False
    plate = bare.closed(found, stripe)
    core = ndimage.binary_opening(plate, paint.disc(2))  # the rust seams of his helmet are thinner
    if not core.any():
        return plate
    main = lumps(core, core, 0.12 * core.sum())
    if name not in LYING:
        main = upright_band(a, (art, name, *mid), found, core, main)
    return ndimage.binary_dilation(main, paint.disc(2)) & plate


def upright_band(a: np.ndarray, key: tuple, found: np.ndarray, core: np.ndarray, main: np.ndarray) -> np.ndarray:
    """The band with its ends behind an arm and behind his ear, without the rust above it."""
    lab, _ = ndimage.label(main)
    most = lab == 1 + int(np.argmax(np.bincount(lab.ravel())[1:]))
    at = np.indices(core.shape)[0]
    top, foot = [int(f(np.nonzero(most.any(axis=1))[0])) for f in (np.min, np.max)]
    air = a[..., 3] < 30
    rim = ndimage.binary_dilation(lumps(air, air, 400), paint.disc(8))
    low = (at >= top - 4) & (at <= foot + 5)
    sure = lumps(main, at >= top - 4, 1)
    ends = main | found
    ends &= ~lumps(ends, at < top - 24, 1)
    sure |= lumps(core, ndimage.binary_dilation(sure, paint.disc(10)) & low, 12)
    for _ in range(3):  # its far ends lie in short steps from each other; his eye and his helmet's rust do not
        near = ndimage.binary_dilation(sure, paint.disc(STEP[key[0]])) & rim & (at <= foot)
        sure |= lumps(ends, near, 14)
    x0, y0, x1, y1 = MORE.get(key, (0, 0, 0, 0))
    more = np.zeros(core.shape, bool)
    more[y0:y1, x0:x1] = True
    return sure | (found & more)


def over(a: np.ndarray, art: str, name: str, mid: tuple) -> np.ndarray:
    return across(a, band(a, art, name, mid))


def hole(a: np.ndarray, art: str, name: str, mid: tuple) -> tuple:
    """The band without its ink, and what is painted anew."""
    plate = band(a, art, name, mid)
    upon = across(a, plate)
    plate &= ~upon
    if name in LYING:
        near = ndimage.binary_dilation(plate, paint.disc(9))
        out = ndimage.binary_dilation(plate, paint.disc(paint.INK + 1))
        out |= ndimage.binary_dilation(paint.orange(a, paint.DIM) & near & ~eyes(a, name), paint.disc(paint.INK))
    else:
        out = paint.gap(a, art, plate)
    return plate, tidy(a, plate, out & ~upon & ~eyes(a, name)) & ~eyes(a, name)
