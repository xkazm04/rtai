"""His hazard collar, repainted: the image model drew it as a thin round tube; his run wears a flat, rigid, wide
band with hard diagonal stripes. The band here is a real ring round the dummy's neck, seen by the same camera,
hidden by the same parts of him; what is left of the painted tube takes the band's nearest colour."""
import numpy as np
from math import cos, pi, radians, sin
from scipy import ndimage
from dummy import ART, BUILD, PX, V, body, paint

BAND = {'p70': dict(top=.176, foot=.205, up=.045, down=-.058, n=9), 'p55': dict(top=.150, foot=.172, up=.035, down=-.052, n=8)}
ORANGE = {'p70': (238, 108, 26), 'p55': (190, 86, 20)}  # rivet_run8's collar, as the game draws it
DARK = (38, 28, 30)
INK = (18, 14, 16)
SKEW = 1.15  # how far a stripe leans over the band's height, in stripe widths


def ring(p, o, build, px, size, at):
    """(rgb, seen): the band alone, drawn into `size` with ground point `at`, where the dummy does not hide it."""
    parts = [s for s in body(p, build)[0] if s[2] != 'collar']
    depth = paint(parts, o * pi / 4, ART[build], px, size, at)[1]
    nk, R = body(p, build, neck=True)
    b = BAND[build]
    P, c, s = radians(ART[build]), cos(o * pi / 4), sin(o * pi / 4)
    angles = np.linspace(0, 2 * pi, int(px * 3.2), endpoint=False)
    ups = np.linspace(0, 1, int(px * .28))
    A, U = np.meshgrid(angles, ups)
    r = b['foot'] + (b['top'] - b['foot']) * U
    q = np.stack([r * np.cos(A), r * np.sin(A), b['down'] + (b['up'] - b['down']) * U], -1) @ R.T + nk
    n = np.stack([np.cos(A), np.sin(A), 0 * A + .2], -1) @ R.T
    turn = lambda v: np.stack([v[..., 0] * c - v[..., 1] * s, v[..., 0] * s + v[..., 1] * c, v[..., 2]], -1)
    q, n = turn(q), turn(n)
    sx = np.rint(at[0] + q[..., 0] * px).astype(int)
    sy = np.rint(at[1] + (q[..., 1] * sin(P) - q[..., 2] * cos(P)) * px).astype(int)
    d = (q[..., 1] * cos(P) + q[..., 2] * sin(P)) * px
    face = n[..., 1] * cos(P) + n[..., 2] * sin(P)
    high = -(n[..., 1] * sin(P) - n[..., 2] * cos(P))
    stripe = np.mod(A / (2 * pi) * b['n'] + U * SKEW * .5, 1) < .46
    col = np.where(stripe[..., None], np.array(DARK, float), np.array(ORANGE[build], float))
    k = np.clip(.80 + .22 * face + .12 * high, .6, 1.12)
    k = np.where(U > .86, k * 1.12, np.where(U < .12, k * .8, k))
    col = np.clip(col * k[..., None], 0, 255)
    rgb, z = np.zeros((*size, 3)), np.full(size, -9e9)
    order = np.argsort(d, axis=None)
    ok = (face.ravel()[order] > 0) & (sx.ravel()[order] >= 0) & (sx.ravel()[order] < size[1]) & (sy.ravel()[order] >= 0) & (sy.ravel()[order] < size[0])
    order = order[ok]
    y, x = sy.ravel()[order], sx.ravel()[order]
    rgb[y, x], z[y, x] = col.reshape(-1, 3)[order], d.ravel()[order]
    hit = z > -9e8
    whole = ndimage.binary_closing(hit, iterations=2)
    near = ndimage.distance_transform_edt(~hit, return_distances=False, return_indices=True)
    rgb, z = rgb[near[0], near[1]], z[near[0], near[1]]
    seen = whole & (z > depth - px * .012)
    return rgb, ndimage.binary_opening(seen, iterations=max(int(px * .018), 1))  # no thin corner past the helmet: it reads as cloth


def smooth(mask, sigma):
    return ndimage.gaussian_filter(mask.astype(np.float32), sigma) > .5


def tube(rgb, alpha, zone):
    """The painted collar: its orange inside `zone` (not the thin rust seams), with the dark stripes it encloses."""
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    orange = (r > 120) & (g > r * .3) & (g < r * .64) & (b < r * .36) & (alpha > 128) & zone
    orange = ndimage.binary_dilation(ndimage.binary_opening(orange, iterations=4), iterations=2)
    return smooth(ndimage.binary_opening(ndimage.binary_closing(orange, iterations=8), iterations=4), 2) & (alpha > 128)


def slip(old, guide, most):
    """How far (dx, dy) the painter's collar lies from the dummy's, at most `most` px."""
    if old.sum() < 200 or guide.sum() < 200:
        return 0, 0
    best, at = -1, (0, 0)
    for dy in range(-most, most + 1, 2):
        for dx in range(-most, most + 1, 2):
            n = (np.roll(guide, (dy, dx), (0, 1)) & old).sum() - .02 * np.hypot(dx, dy) * guide.sum() / most
            if n > best:
                best, at = n, (dx, dy)
    return at


def harden(fig, build):
    """A collar the second round painted flat (its guide wore the band): only its stripes to near black."""
    rgb, alpha = fig[..., :3], fig[..., 3]
    band = tube(rgb, alpha, np.ones(alpha.shape, bool))
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    orange = (r > 120) & (g > r * .3) & (g < r * .64) & (b < r * .36)
    k = ndimage.gaussian_filter((band & ~orange & (r < 130)).astype(np.float32), .8)[..., None]
    return np.dstack([rgb * (1 - k) + np.minimum(rgb, np.array(DARK)) * k, alpha])


def repaint(fig, at, p, o, build, scale):
    """`fig` (float rgba) with the flat band; `at` its ground point, `scale` its size over the dummy's."""
    size, px = fig.shape[:2], PX[build] * scale
    parts = body(p, build)[0]
    shown = np.asarray(paint(parts, o * pi / 4, ART[build], px, size, at)[0]).astype(int)
    collar = (shown[..., 0] > 140) & (shown[..., 1] < shown[..., 0] * .56) & (shown[..., 2] < 30)
    old = tube(fig[..., :3], fig[..., 3], ndimage.binary_dilation(collar, iterations=int(px * .09)))
    dx, dy = slip(old, collar, int(px * .07))
    rgb, seen = ring(p, o, build, px, size, (at[0] + dx, at[1] + dy))
    body_ = ndimage.binary_dilation(fig[..., 3] > 128, iterations=3)
    near_old = ndimage.binary_dilation(old, iterations=int(px * .085))
    new = smooth((seen & body_ & near_old) | old, 3)
    label, n = ndimage.label(new)
    for i in range(1, n + 1):
        if (label == i).sum() < px * px * .0016:
            new &= label != i
    if not new.any() or not seen.any():
        return fig
    near = ndimage.distance_transform_edt(~seen, return_distances=False, return_indices=True)
    out = fig.copy()
    line = smooth(ndimage.binary_dilation(new, iterations=4), 1.5) & ~ndimage.binary_erosion(new, iterations=1)
    out[new, :3], out[new, 3] = rgb[near[0], near[1]][new], 255
    out[line, :3], out[line, 3] = INK, 255
    return out
