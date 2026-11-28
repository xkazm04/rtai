"""02e: band pixel area per look tile (k - k_nw > 30 = held view + swoosh) and its reach past the figure.
Usage: python area.py <raw label> [facings] ; tiles k7 (mid) and k8 (late) like look_02d."""
import json, sys
import numpy as np
from pathlib import Path
label = sys.argv[1]
facings = (sys.argv[2] if len(sys.argv) > 2 else '0,45,90,135,315').split(',')
raw = Path('C:/Users/kazda/kiro/gtai-wt/n33f-02c/build/n31/01d/raw') / label / 'katana'
fr = json.loads((raw / 'frames.json').read_text())
out = {}
for f in facings:
    m = fr['facings'][f]; _, _, w, h = m['crop']; cuts = m['cut_ks']
    cx, cy = w / 2, 300.67
    yy, xx = np.mgrid[0:h, 0:w]; r = np.hypot((xx - cx) / 64.0, (yy - cy) / 60.14)
    rd = lambda n: np.frombuffer((raw / f'{n}.rgb').read_bytes(), np.uint8).reshape(h, w, 3).astype(int)
    bg = rd(f'{f}_bg')
    for k in (cuts[len(cuts) // 2], cuts[-3]):
        a = rd(f'{f}_k{k}'); b = rd(f'{f}_k{k}_nw')
        sw = np.abs(a - b).sum(2) > 30; body = np.abs(b - bg).sum(2) > 30
        smax = float(r[sw].max()) if sw.any() else 0.0
        bmax = float(r[body].max()) if body.any() else 0.0
        out[f'{f}_k{k}'] = {'area_px': int(sw.sum()), 'swoosh_max_m': round(smax, 2), 'figure_max_m': round(bmax, 2),
                           'past_figure_m': round(smax - bmax, 2)}
        print(f, k, out[f'{f}_k{k}'])
Path(f'C:/Users/kazda/kiro/gtai-wt/n33f-02c/build/n33/02e/area_{label}.json').write_text(json.dumps(out, indent=1))
