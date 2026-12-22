"""n44 slide: his collar from behind, brought to the run's. The image model painted it there as a wide
flaring cape with a pointed corner, which reads as cloth. squeezed() draws the picture together round
the band (SHARE of its width and height, held under the helmet, fading out over REACH px, so the torso
and the arms follow), and cuts its trailing end square. Used by rivet_slide.py."""

import cv2
import numpy as np
from scipy import ndimage

SHARE, REACH, ABOVE = (0.80, 0.66), 16.0, 5.0
THICK, MOST = 0.72, 11  # an end thinner than THICK of the band, at most MOST px long, is the corner
INK = (18, 14, 16)


def band(a: np.ndarray) -> np.ndarray:
    """The collar's texels: the largest patch of its orange with the dark stripes it encloses."""
    r, g, b, alpha = (a[..., i].astype(int) for i in range(4))
    orange = (r > 105) & (r - b > 75) & (g < r * 0.66) & (g > r * 0.25) & (alpha > 200)
    orange = ndimage.binary_opening(orange)
    whole = ndimage.binary_closing(np.pad(orange, 12), iterations=6)[12:-12, 12:-12]
    labels, n = ndimage.label(whole)
    if n == 0:
        raise SystemExit("no collar in a figure")
    sizes = ndimage.sum(whole, labels, range(1, n + 1))
    return ndimage.binary_dilation(labels == int(np.argmax(sizes)) + 1, iterations=2)


def axes(m: np.ndarray) -> tuple:
    """The band's middle, its long axis (to the screen's right) and its short one (down), its texels."""
    ys, xs = np.nonzero(m)
    p = np.stack([xs, ys], 1).astype(float)
    mid = p.mean(0)
    along = np.linalg.eigh(np.cov((p - mid).T))[1][:, 1]
    along = along if along[0] > 0 else -along
    return mid, along, np.array([-along[1], along[0]]), p - mid


def squeezed(a: np.ndarray) -> np.ndarray:
    m = band(a)
    mid, along, down, p = axes(m)
    u, t = p @ along, p @ down
    at = mid + along * (np.percentile(u, 2) + np.percentile(u, 98)) / 2 + down * np.percentile(t, 4)
    y, x = np.mgrid[0 : m.shape[0], 0 : m.shape[1]].astype(float)
    d = np.stack([x - at[0], y - at[1]], -1)
    u, t = d @ along, d @ down
    su, st = u / SHARE[0], np.where(t > 0, t / SHARE[1], t)
    sx, sy = at[0] + su * along[0] + st * down[0], at[1] + su * along[1] + st * down[1]
    new = ndimage.map_coordinates(m.astype(float), [sy, sx], order=1) > 0.5
    k = np.exp(-((ndimage.distance_transform_edt(~new) / REACH) ** 2))
    k = np.where(t < 0, k * np.exp(-((t / ABOVE) ** 2)), k)
    f = a.astype(np.float32)
    f[..., :3] *= f[..., 3:4] / 255
    f = cv2.remap(f, (x + (sx - x) * k).astype(np.float32), (y + (sy - y) * k).astype(np.float32), cv2.INTER_CUBIC)
    alpha = np.clip(f[..., 3:4], 0, 255)
    rgb = np.clip(f[..., :3] * 255 / np.maximum(alpha, 1), 0, 255)
    return squared(np.dstack([rgb, alpha]).astype(np.uint8))


def squared(a: np.ndarray) -> np.ndarray:
    """The band's right end cut where it thins to a point against the clear ground."""
    m = band(a)
    mid, along, _, _ = axes(m)
    y, x = np.mgrid[0 : m.shape[0], 0 : m.shape[1]]
    u = np.rint((x - mid[0]) * along[0] + (y - mid[1]) * along[1]).astype(int)
    thick = np.bincount(u[m] - u[m].min()).astype(float)
    last = np.nonzero(thick >= np.median(thick) * THICK)[0].max()
    if len(thick) - 1 - last > MOST:
        return a
    clear = ndimage.binary_dilation(a[..., 3] < 60, iterations=4)
    metal = (a[..., :3].max(-1) > 75) & ~m
    cut = (u - u[m].min() > last) & ndimage.binary_dilation(m, iterations=2) & ~metal
    if (cut & m & clear).sum() < 0.3 * max((cut & m).sum(), 1):
        return a
    out = a.copy()
    out[cut, 3] = 0
    out[m & ~cut & ndimage.binary_dilation(cut, iterations=2), :3] = INK
    solid = out[..., 3] > 40
    crumbs = solid & ~ndimage.binary_opening(solid, np.ones((3, 3)), iterations=2)
    out[(crumbs | ~solid) & ndimage.binary_dilation(cut, iterations=7), 3] = 0
    return out
