"""Drawn boot slide of the patrol cop's S/N walk film (n33 foes, b20a3).

python tools/art/cast_sn_bootslide.py <take.avi> <take.cam.json> <ppm 32|64> [--sign=1|-1] [--json=<out.json>]
        [--crop=<out.png>:<frame>:<L|R>]   (4x crop of a mid-stance boot, for reading by eye)
  take.avi / .cam.json: from tools/art/cast_sn_film.mjs ... none (no dots). Needs ffmpeg on PATH, numpy, scipy, PIL.
Per frame it takes the cop's dark outline pixels (Sobel edge > 90 on luminance: outlines, not the soft shadow), keeps the rows
of the cop's lower leg, splits left/right of the cop's centre column and records each boot's lowest point
(centroid of the edge pixels in its lowest 8*ppm/64 rows). Ground y = screen y - cam shift (cam.json col 2, cumulative, indexed by
video frame). A stance = a run of frames in which that boot's ground speed stays below half the body speed (3.2 m/s);
slide = ground travel of a line fitted through the run, start to end, along the walk axis (y).
"""
import json
import subprocess
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

BODY_MS = 3.2
X0, X1, Y0, Y1 = 880, 1040, 380, 640


def frames(avi):
    w, h = X1 - X0, Y1 - Y0
    p = subprocess.Popen(['ffmpeg', '-loglevel', 'error', '-i', avi, '-vf', f'crop={w}:{h}:{X0}:{Y0}',
                          '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], stdout=subprocess.PIPE)
    n = 0
    while True:
        b = p.stdout.read(w * h * 3)
        if len(b) < w * h * 3:
            return
        yield n, np.frombuffer(b, np.uint8).reshape(h, w, 3)
        n += 1


def boots(img, ppm):
    """-> (left, right) each (x, y) screen-crop px or None; plus the cop box (top, bottom, cx)."""
    g = img.astype(int).sum(2) // 3
    gf = g.astype(float)
    m = np.hypot(ndi.sobel(gf, 0), ndi.sobel(gf, 1)) > (90 if ppm >= 64 else 60)  # strong edges: outlines, not the soft shadow
    w = m.shape[1]
    # the ground grid is static, neutral and long: drop edge rows/columns that carry edges at both far ends of the crop
    rows = m[:, :12].any(1) & m[:, w - 12:].any(1)
    cols = m[:12, :].any(0) & m[:12, :].sum(0) >= 8
    m &= ~(ndi.binary_dilation(rows, np.ones(3))[:, None]) & ~(ndi.binary_dilation(cols, np.ones(3))[None, :])
    cw = 96 * ppm / 64
    cx = (960 - X0)
    navy = (img[:, :, 2].astype(int) - img[:, :, 0] > 25)
    nys, _ = np.nonzero(navy[:, int(cx - cw / 2):int(cx + cw / 2)])
    if len(nys) < 30 * ppm // 64:
        return None
    top = nys.min()
    height = 108 * ppm / 64
    bottom_lim = top + height
    sel = m.copy()
    sel[int(bottom_lim):, :] = False
    sel[:, :int(cx - cw / 2 - 6)] = False
    sel[:, int(cx + cw / 2 + 6):] = False
    ys, xs = np.nonzero(sel)
    # keep only the lower leg rows
    low = ys > top + 0.62 * height
    ys, xs = ys[low], xs[low]
    if len(ys) < 6:
        return None
    mid = cx  # the cop is centred on screen by the film camera: boots lie left/right of its centre column
    out = []
    for side in (xs < mid, xs >= mid):
        sy, sx = ys[side], xs[side]
        if len(sy) < 3:
            out.append(None)
            continue
        b = sy.max()
        r = sy >= b - int(8 * ppm / 64)
        out.append((float(sx[r].mean()), float(sy[r].mean())))
    return out, (top, bottom_lim, mid)


def stances(t, ys, ppm):
    """ys = [left, right] ground-y series (None gaps). Support boot per frame = the one with the smaller smoothed ground
    speed over +-3 frames; a stance = a run of >= 6 frames with the same support boot; slide = fitted line travel."""
    n = len(t)
    v = np.full((2, n), np.nan)
    for s in (0, 1):
        for i in range(3, n - 3):
            a, b = ys[s][i - 3], ys[s][i + 3]
            if a is not None and b is not None:
                v[s, i] = abs(b - a) / 6.0
    sup = np.where(np.isnan(v[0]) | np.isnan(v[1]), -1, np.where(v[0] <= v[1], 0, 1))
    runs, i = [], 0
    while i < n:
        if sup[i] >= 0:
            j = i
            while j + 1 < n and sup[j + 1] == sup[i]:
                j += 1
            if j - i + 1 >= 6 and all(ys[sup[i]][q] is not None for q in range(i, j + 1)):
                tt = np.arange(i, j + 1)
                k = np.polyfit(tt, [ys[sup[i]][q] for q in tt], 1)
                runs.append(('LR'[sup[i]], t[i], t[j], j - i + 1, k[0] * (j - i), float(v[sup[i], i:j + 1].mean())))
            i = j + 1
        else:
            i += 1
    return runs


def main():
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    o = dict(x[2:].split('=', 1) for x in sys.argv[1:] if x.startswith('--') and '=' in x)
    avi, cam, ppm = a[0], json.load(open(a[1])), int(a[2])
    shift = {int(c[0]): c[2] for c in cam}
    sign = float(o.get('sign', -1))  # ground y = screen y - sign * shift; the cam log needs -1 (verified on the grid lines)
    rec = {0: [], 1: []}
    crops = {}
    for n, img in frames(avi):
        if n not in shift:
            continue
        r = boots(img, ppm)
        if r is None:
            for s in (0, 1):
                rec[s].append((n, None))
            continue
        for s in (0, 1):
            p = r[0][s]
            rec[s].append((n, None if p is None else p[1] + Y0 - sign * shift[n]))
            if p is not None:
                crops[(n, s)] = (img, p)
    t = [n for n, _ in rec[0]]
    ys = [[v for _, v in rec[0]], [v for _, v in rec[1]]]
    runs = stances(t, ys, ppm)
    res = {'runs': runs}
    if 'json' in o:
        json.dump(res, open(o['json'], 'w'), default=float)
    if 'crop' in o:
        path, fr, side = o['crop'].rsplit(':', 2)
        img, p = crops[(int(fr), 0 if side == 'L' else 1)]
        x, yy = int(p[0]), int(p[1])
        box = img[max(0, yy - 30):yy + 10, max(0, x - 28):x + 28]
        Image.fromarray(box).resize((box.shape[1] * 4, box.shape[0] * 4), Image.NEAREST).save(path)
    for r in runs:
        print(f'{r[0]} frames {r[1]}-{r[2]} ({r[3]}) slide {r[4]:+.1f} px  mean ground speed {r[5]:.2f} px/frame')


if __name__ == '__main__':
    main()
