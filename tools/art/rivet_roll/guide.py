"""Pose guides for the image model: python guide.py <refs dir>: the eight poses of one direction, 4 x 2 on the
chroma ground, 1536 x 1024, one png a direction and pitch (Ref 2 of prompts.py), and the ten cells of the second
round, 5 x 2 at REDRAW_SCALE."""
import os
import sys
import numpy as np
from math import pi
from PIL import Image
from collar import ring
from dummy import ART, PX, body, render
from poses import REDRAWN, of

W, H = 1536, 1024
REDRAW_SCALE = .84  # a dive is wider than a fifth of the picture


def figure(build, p, o, scale=1.0):
    size, at, px = (900, 900), (450, 500), PX[build] * scale
    spheres = [s for s in body(p, build)[0] if s[2] != 'collar']
    a = np.asarray(render(spheres, o * pi / 4, ART[build], px, size, at)).copy()
    band, seen = ring(p, o, build, px, size, at)
    a[seen, :3], a[seen, 3] = band[seen], 255
    img = Image.fromarray(a, 'RGBA')
    return img.crop(img.getbbox())


def guide(build, cells, out, cols=4, scale=1.0):
    im = Image.new('RGB', (W, H), (0, 177, 64))
    w, h = W / cols, H // 2
    for i, (p, o) in enumerate(cells):
        c = figure(build, p, o, scale)
        assert c.width < w - 2 and c.height < h - 20, (o, p['name'], c.size)
        im.paste(c, (int(i % cols * w + (w - c.width) / 2), i // cols * h + (h - c.height) // 2), c)
    im.save(out)


if __name__ == '__main__':
    for b in ('p70', 'p55'):
        path = lambda n: os.path.join(sys.argv[1], 'pose_%s_%s.png' % (n, b[1:]))
        for o, n in ((0, 'right'), (1, 'fright'), (2, 'front'), (7, 'bright'), (6, 'back'), (4, 'left')):
            guide(b, [(p, o) for p in of(o)], path(n))
        guide(b, [(of(o)[i], o) for i, o in REDRAWN], path('redraw'), 5, REDRAW_SCALE)
