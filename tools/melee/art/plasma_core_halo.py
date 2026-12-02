"""wk 05 GA-05 (owner call C1, concept A): re-shade Rivet's plasma blade pixels as a white-hot core
in an amber halo, inside the blade's existing ink outline. Deterministic, blade pixels only: every
other pixel (and every alpha) stays byte-exact, so his anchors, feet and reach tables hold.

Blade = each connected run of saturated yellow (r > 220, g > 140, b < 100, r - b > 140) of at least
MIN_PX pixels whose 7 px ring reaches empty air (his yellow visor is ringed by helmet). Along each
run's main axis (PCA, cell_axis.py), a pixel's distance off the axis over the run's local half-width q
sets its colour: core under CORE_Q, a blend to the light halo, the amber halo at the edge. Colour law: amber is plasma; the darkest halo tone
keeps r - max(g, b) under the vermilion gate.

  python -I tools/melee/art/plasma_core_halo.py <src.png> <out.png> [--pale]   (--pale: the n7 cream top-down part)
  python -I tools/melee/art/plasma_core_halo.py --selftest
"""

import sys

import numpy as np
from PIL import Image
from scipy import ndimage

MIN_PX = 40
OPEN_SHARE = 0.10  # measured: blades 0.18-0.31 of a 7 px ring is air, the visor 0.00-0.04
RING_PX = 7
CORE_Q, HALO_Q = 0.38, 0.72
CORE = np.array([255, 248, 230], float)
LIGHT = np.array([250, 214, 120], float)
AMBER = np.array([237, 171, 66], float)
EDGE = np.array([226, 160, 48], float)
BIN = 3.0


def blade_mask(im):
    r, g, b, a = (im[..., i].astype(int) for i in range(4))
    m = (a > 200) & (r > 220) & (g > 140) & (b < 100) & (r - b > 140)
    labels, n = ndimage.label(m, structure=np.ones((3, 3)))
    sizes = np.bincount(labels.ravel())
    keep = np.zeros_like(m)
    empty = a < 50
    for i in range(1, n + 1):
        if sizes[i] < MIN_PX:
            continue
        run = labels == i
        ring = ndimage.binary_dilation(run, iterations=RING_PX) & ~run
        if empty[ring].mean() >= OPEN_SHARE:
            keep |= run
    return keep, labels


def shade_run(out, ys, xs):
    pts = np.stack([xs, ys], 1).astype(float)
    mu = pts.mean(0)
    _, _, vt = np.linalg.svd(pts - mu, full_matrices=False)
    t = (pts - mu) @ vt[0]
    d = np.abs((pts - mu) @ vt[1])
    bins = np.floor((t - t.min()) / BIN).astype(int)
    half = np.zeros(bins.max() + 1)
    np.maximum.at(half, bins, d)
    q = d / np.maximum(half[bins], 1.0)
    col = np.empty((len(q), 3))
    core = q < CORE_Q
    mid = (q >= CORE_Q) & (q < HALO_Q)
    edge = q >= HALO_Q
    col[core] = CORE
    k = ((q[mid] - CORE_Q) / (HALO_Q - CORE_Q))[:, None]
    col[mid] = CORE * (1 - k) + LIGHT * k
    k = np.clip((q[edge] - HALO_Q) / (1 - HALO_Q), 0, 1)[:, None]
    col[edge] = AMBER * (1 - k) + EDGE * k
    out[ys, xs, :3] = np.round(col).astype(np.uint8)


def pale_mask(im):
    """The n7 top-down part's cream blade (held, pickup): pale pixels in the largest closed run."""
    r, g, b, a = (im[..., i].astype(int) for i in range(4))
    m = (a > 200) & (r > 215) & (g > 195) & (b > 140)
    region = ndimage.binary_closing(m, iterations=3) | m
    labels, n = ndimage.label(region)
    if n == 0:
        return m & False, region
    sizes = np.bincount(labels.ravel())
    sizes[0] = 0
    region = labels == sizes.argmax()
    return m & region, region


def reshade_pale(im):
    """Concept A on a cream top-down blade: the halo set by the distance off the closed blade's
    axis; the dark crackle lines inside stay (they read as the plasma's energy)."""
    out = im.copy()
    keep, region = pale_mask(im)
    if not keep.any():
        return out, 0
    ys, xs = np.nonzero(region)
    tmp = np.zeros_like(out)
    shade_run(tmp, ys, xs)
    out[keep, :3] = tmp[keep, :3]
    return out, int(keep.sum())


def reshade(im):
    out = im.copy()
    keep, labels = blade_mask(im)
    for i in np.unique(labels[keep]):
        ys, xs = np.nonzero(labels == i)
        if len(ys) >= MIN_PX:
            shade_run(out, ys, xs)
    return out, int(keep.sum())


def selftest():
    im = np.zeros((20, 60, 4), np.uint8)
    im[8:13, 5:55] = (240, 190, 10, 255)
    im[2:4, 2:4] = (240, 200, 10, 255)  # an eye: too small
    im[0:8, 26:60] = (90, 60, 40, 255)
    im[1:4, 32:50] = (240, 200, 10, 255)  # a 54 px visor slit ringed by helmet
    im[15:18, 10:20] = (200, 140, 90, 255)  # rust body
    out, n = reshade(im)
    assert n == 250, n
    assert (out[..., 3] == im[..., 3]).all(), "alpha untouched"
    assert (out[1:4, 32:50] == im[1:4, 32:50]).all(), "the visor keeps its glow"
    assert (out[2:4, 2:4] == im[2:4, 2:4]).all() and (out[15:18, 10:20] == im[15:18, 10:20]).all()
    assert tuple(out[10, 30, :3]) == tuple(CORE.astype(int)), out[10, 30]
    assert out[8, 30, 2] < 100, "the edge stays amber"
    r, g, b = (int(v) for v in out[8, 30, :3])
    assert (r - max(g, b)) / 255 < 0.31, "under the vermilion gate"
    pale = np.zeros((20, 60, 4), np.uint8)
    pale[6:15, 10:58] = (245, 235, 205, 255)
    pale[10, 20:30] = (20, 20, 20, 255)  # a crackle line stays ink
    po, pn = reshade_pale(pale)
    assert pn == 48 * 9 - 10, pn
    assert tuple(po[10, 25, :3]) == (20, 20, 20) and tuple(po[10, 40, :3]) == tuple(CORE.astype(int))
    assert po[6, 40, 2] < 120, "the pale edge turns amber"
    print("plasma_core_halo selftest ok")
    return 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    im = np.array(Image.open(argv[0]).convert("RGBA"))
    out, n = reshade_pale(im) if "--pale" in argv else reshade(im)
    Image.fromarray(out, "RGBA").save(argv[1], optimize=True)
    print("plasma_core_halo: %s blade px %d" % (argv[1], n))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
