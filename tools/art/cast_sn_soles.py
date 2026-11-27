"""Sole table for the patrol cop's S/N film (columns 0 and 4, tilt 70, the support boot per stance).
Usage (repo root): python tools/art/cast_sn_soles.py <out.json>   -> fed to cast_sn_film.mjs as <soles.json>."""
import sys, json
sys.path.insert(0, 'tools/art')
import numpy as np
from PIL import Image
import cast_patrol_soles as P

path = 'project/features/characters/art/view/p70/cop_patrol_planted8_armed_walk.png'
with Image.open(path) as im:
    mask = np.asarray(im)[:, :, 3] > 128
h, w = mask.shape[0] // 8, mask.shape[1] // 5
out = {}
for c in (0, 4):
    out[f'70c{c}'] = [[float(v) for v in P.marks(mask[r * h:(r + 1) * h, c * w:(c + 1) * w], 'walk', 70, c, r)[0]] for r in range(8)]
json.dump({'cop_patrol_planted8_armed_walk.png': out}, open(sys.argv[1], 'w'))
print(w, h, out['70c0'][:2])
