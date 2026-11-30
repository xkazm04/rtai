"""n35: put a Codex-edited sheet's uniform back on the shipped sheet's blue.

  kit_tone.py <edited.png> <shipped.png> <out.png>

The plate edits can drift the navy toward teal (riot heavy/shock hits: mean hue 199-201 deg against
the shipped 209; teal is the souls' colour). Uniform pixels (hue 150-260 deg, saturation > .2,
value .08-.6, alpha > .5, not the pale blue riot slab) of <edited> are moved so their mean hue,
saturation and value equal the same mask's on <shipped>: hue shifted, saturation and value scaled
(shading kept). Then every uniform pixel still under 205 deg (teal shading the edit left) is pulled
80 % of the way to the shipped mask's median hue. Everything else is untouched. Deterministic.
"""
import sys

import numpy as np
from PIL import Image


def uniform(img):
    rgba = np.asarray(img.convert('RGBA')).astype(int)
    hsv = np.asarray(img.convert('RGB').convert('HSV')).astype(float) / 255.0
    h, s, v = hsv[..., 0] * 360.0, hsv[..., 1], hsv[..., 2]
    slab = (rgba[..., 2] > 140) & (rgba[..., 2] - rgba[..., 0] > 40)
    mask = (h > 150) & (h < 260) & (s > .2) & (v > .08) & (v < .6) & (rgba[..., 3] > 128) & ~slab
    return rgba, h, s, v, mask


def tone(edited, shipped):
    rgba, h, s, v, mask = uniform(edited)
    _, h0, s0, v0, m0 = uniform(shipped)
    dh = h0[m0].mean() - h[mask].mean()
    target = float(np.median(h0[m0]))
    ks, kv = s0[m0].mean() / s[mask].mean(), v0[m0].mean() / v[mask].mean()
    hue = (h + dh) % 360
    hue = np.where(hue < 205, hue + (target - hue) * 0.8, hue)
    hsv = np.stack([np.where(mask, hue / 360 * 255, h / 360 * 255),
                    np.where(mask, np.clip(s * ks, 0, 1) * 255, s * 255),
                    np.where(mask, np.clip(v * kv, 0, 1) * 255, v * 255)], -1)
    rgb = np.asarray(Image.fromarray(np.rint(hsv).astype(np.uint8), 'HSV').convert('RGB')).astype(int)
    out = rgba.copy()
    out[..., :3] = np.where(mask[..., None], rgb, rgba[..., :3])
    return Image.fromarray(out.astype(np.uint8)), (round(dh, 1), round(ks, 3), round(kv, 3))


if __name__ == '__main__':
    img, info = tone(Image.open(sys.argv[1]), Image.open(sys.argv[2]))
    img.save(sys.argv[3])
    print('toned %s: hue %+g deg, sat x%g, value x%g' % ((sys.argv[3],) + info))
