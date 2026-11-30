"""n35: cool the SWAT kit's neutral blacks (helmet, ear cups, rifle, carrier) a few levels toward navy.

  kit_cool_black.py <in.png> <out.png>

A neutral dark grey (channel spread <= 14, max channel 18..130, alpha > 0) gets red -3 and blue +9
(clamped). The cast lineup's silhouette cut treats any neutral grey touching the paper as shadow
(`silhouette_pack.py` figure_mask), so a matte black helmet edge vanished from the flat cutout; a cool
black is out of that band and reads the same in play (the n35 DECISION line). Pure ink (max < 18)
and every coloured pixel are untouched. Deterministic; apply it once per sheet (from the fitted Codex sheet).
"""
import sys

import numpy as np
from PIL import Image


def cool(rgba):
    out = rgba.astype(int).copy()
    r, g, b, a = out[..., 0], out[..., 1], out[..., 2], out[..., 3]
    hi, lo = out[..., :3].max(2), out[..., :3].min(2)
    pick = (a > 0) & (hi - lo <= 14) & (hi >= 18) & (hi <= 130) & (b - g < 6)
    out[..., 0] = np.where(pick, np.clip(r - 3, 0, 255), r)
    out[..., 2] = np.where(pick, np.clip(b + 9, 0, 255), b)
    return out.astype(np.uint8), int(pick.sum())


if __name__ == '__main__':
    im = np.asarray(Image.open(sys.argv[1]).convert('RGBA'))
    out, n = cool(im)
    Image.fromarray(out).save(sys.argv[2])
    print('cooled %d pixels -> %s' % (n, sys.argv[2]))
