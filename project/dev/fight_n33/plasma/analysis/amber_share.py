"""python amber_share.py <capdir> -> amber share of the blade component per arm, 32 px/m colour frames.
Blade pixels: changed vs the tick-0 frame, bright (v>=0.85) or saturated amber; the component with the
most amber pixels. Amber: hue 30-50 deg, s>=0.5."""
import sys, json, colorsys
import numpy as np
from PIL import Image
from scipy import ndimage

def hsv(a):
    a = a.astype(np.float32) / 255
    mx, mn = a.max(2), a.min(2)
    d = mx - mn
    s = np.where(mx > 0, d / np.maximum(mx, 1e-6), 0)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    h = np.where(mx == r, ((g - b) / np.maximum(d, 1e-6)) % 6, np.where(mx == g, (b - r) / np.maximum(d, 1e-6) + 2, (r - g) / np.maximum(d, 1e-6) + 4)) * 60
    return h, s, mx

def share(cap, arm, f, k):
    base = np.asarray(Image.open(f'{cap}/{arm}/32/f{f}_t00.png').convert('RGB')).astype(int)
    a = np.asarray(Image.open(f'{cap}/{arm}/32/f{f}_t{k:02d}.png').convert('RGB')).astype(int)
    h, s, v = hsv(a)
    amber = (h >= 30) & (h <= 50) & (s >= 0.5) & (v >= 0.6)
    ch = np.abs(a - base).sum(2) > 60
    m = ch & (amber | (v >= 0.85))
    lab, n = ndimage.label(ndimage.binary_dilation(m, iterations=2) & m | m)
    if n == 0: return None
    best = max(range(1, n + 1), key=lambda i: (amber & (lab == i)).sum())
    c = lab == best
    return int((amber & c).sum()), int(c.sum())

out = {}
for arm in ('on', 'off'):
    A = T = 0; rows = []
    for f in (0, 2, 5):
        for k in range(3, 20):
            r = share(sys.argv[1], arm, f, k)
            if r and r[1] >= 30:
                rows.append((f, k) + r); A += r[0]; T += r[1]
    out[arm] = {'amber': A, 'blade': T, 'share': A / max(T, 1), 'frames': len(rows)}
print(json.dumps(out, indent=1))
print('on/off ratio', out['on']['share'] / out['off']['share'])
