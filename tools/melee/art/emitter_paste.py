"""wk 05 GA-05: paste a Codex hilt edit (the pronged emitter) back into Rivet's plasma sheets through
a hilt mask. For each blade run (the re-shaded blade colours on the shipped sheet) the base end is the
axis end with more opaque non-blade pixels around it (his hands); the mask is a disk there of radius
K * the blade's width, minus blade pixels more than DEPTH px up the axis (the glow stays). Inside the
mask the edited pixel wins; every pixel outside it stays byte-exact.

  python -I tools/melee/art/emitter_paste.py <shipped.png> <edited.png> <out.png> [--kit]
  (--kit: an item drawing: the column window holding most of the edit, kit_mask)
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import plasma_core_halo as pch  # noqa: E402

K, R_MIN, R_MAX, DEPTH, NEAR, HANDS_MIN = 1.3, 6.0, 13.0, 4.0, 6.0, 10
KIT_SHARE = 0.12  # an item drawing's emitter window: an eighth of its length


def blade_mask(im):
    """The re-shaded blade (core / light / amber / edge): bright warm runs whose ring reaches air
    (his visor is the same yellow, ringed by helmet)."""
    from scipy import ndimage
    r, g, b, a = (im[..., i].astype(int) for i in range(4))
    m = (a > 200) & (r > 215) & (g > 140) & (r >= g) & (g >= b)
    labels, n = ndimage.label(m, structure=np.ones((3, 3)))
    keep = np.zeros_like(m)
    for i in range(1, n + 1):
        run = labels == i
        if run.sum() < pch.MIN_PX:
            continue
        ring = ndimage.binary_dilation(run, iterations=pch.RING_PX) & ~run
        if (a < 50)[ring].mean() >= pch.OPEN_SHARE:
            keep |= run
    return keep


def hilt_mask(im):
    from scipy import ndimage
    blade = blade_mask(im)
    labels, n = ndimage.label(ndimage.binary_dilation(blade, iterations=2), structure=np.ones((3, 3)))
    labels[~blade] = 0  # one object per blade, even where its rim splits the glow
    luma = im[..., :3].astype(int).sum(-1)
    solid = (im[..., 3] > 200) & ~blade & (luma < 450)  # his dark hands, not the cream swing arc
    yy, xx = np.mgrid[0:im.shape[0], 0:im.shape[1]]
    mask = np.zeros(blade.shape, bool)
    for i in range(1, n + 1):
        ys, xs = np.nonzero(labels == i)
        pts = np.stack([xs, ys], 1).astype(float)
        mid = pts.mean(0)
        u = np.linalg.svd(pts - mid, full_matrices=False)[2][0]
        t = (pts - mid) @ u
        w = 2.0 * np.abs((pts - mid) @ np.array([-u[1], u[0]])).mean() * 2.0
        ends = [mid + u * t.min(), mid + u * t.max()]
        hands = [(solid & ((xx - e[0]) ** 2 + (yy - e[1]) ** 2 < NEAR ** 2)).sum() for e in ends]
        k = int(np.argmax(hands))
        if len(ys) < 2 * pch.MIN_PX or hands[k] < HANDS_MIN:
            continue  # a glint or a tip run with no grip near it
        base, up = ends[k], (u if k == 0 else -u)
        r = float(np.clip(K * w, R_MIN, R_MAX))
        disk = (xx - base[0]) ** 2 + (yy - base[1]) ** 2 < r * r
        along = (xx - base[0]) * up[0] + (yy - base[1]) * up[1]
        mask |= disk & ~(blade & (along > DEPTH))
    return mask


def kit_mask(a, b):
    """An item drawing (no hands, a cream grip the blade test cannot tell from the glow): the
    KIT_SHARE-wide column window holding the most edit, over the drawing's opaque rows."""
    diff = (np.abs(a.astype(int) - b.astype(int)).max(-1) > 24) & (a[..., 3] > 16)
    col = diff.sum(0).astype(float)
    w = max(4, int(a.shape[1] * KIT_SHARE))
    win = np.convolve(col, np.ones(w), 'valid')
    x0 = int(np.argmax(win))
    m = np.zeros(diff.shape, bool)
    m[:, x0:x0 + w] = True
    return m & ((a[..., 3] > 0) | (b[..., 3] > 0))


def paste(shipped, edited, out, kit=False):
    a = np.asarray(Image.open(shipped).convert('RGBA')).copy()
    b = np.asarray(Image.open(edited).convert('RGBA'))
    m = kit_mask(a, b) if kit else hilt_mask(a)
    changed = m & (np.abs(a.astype(int) - b.astype(int)).max(-1) > 0)
    a[m] = b[m]
    Image.fromarray(a).save(out)
    return int(m.sum()), int(changed.sum())


if __name__ == '__main__':
    args = [a for a in sys.argv[1:] if a != '--kit']
    if len(args) != 3:
        print(__doc__)
        sys.exit(2)
    got = paste(*args, kit='--kit' in sys.argv)
    print('%s: mask %d px, changed %d px' % ((Path(args[2]).name,) + got))
