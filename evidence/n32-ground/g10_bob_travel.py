"""g10: helmet-top travel per run row, screen px at 32 px/m: drawn (undamped) and after RivetBob
(only sheets in rivet_bob.json are damped; the rest show the drawn travel). Planted cols only too."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
from g10_measure import bob_fit, SCREEN_PER_110, RES, PLANTED
repo = Path(sys.argv[1])
d = json.loads((repo / "project/data/tables/rivet_bob.json").read_text())
out = {}
for p in sorted((repo / "project/features/characters/art/view/p70").glob("rivet_run8*.png")):
    a = np.asarray(Image.open(p).convert("RGBA"))[:, :, 3] > 40
    cw, ch = a.shape[1] // 8, a.shape[0] // 8
    key = "p70/" + p.name
    tops = [[int(np.nonzero(a[r*ch:(r+1)*ch, c*cw:(c+1)*cw].any(1))[0].min()) / RES for c in range(8)] for r in range(8)]
    cell_h = ch / RES
    rows = []
    for r in range(8):
        drawn = [cell_h - t for t in tops[r]]  # figure height 110-space (feet at the floor)
        if key in d["grids"]:
            shown = []
            for c in range(8):
                k, lift = bob_fit(d["grids"][key][r], c, cell_h, d)
                shown.append(drawn[c] * k + lift)
        else:
            shown = drawn
        rows.append({"drawn_px": round((max(drawn) - min(drawn)) * SCREEN_PER_110, 2),
                     "shown_px": round((max(shown) - min(shown)) * SCREEN_PER_110, 2),
                     "shown_planted_px": round((max(shown[c] for c in PLANTED) - min(shown[c] for c in PLANTED)) * SCREEN_PER_110, 2)})
    out[p.name] = {"in_bob_table": key in d["grids"], "rows": rows,
                   "shown_worst_px": max(x["shown_px"] for x in rows),
                   "shown_mean_px": round(float(np.mean([x["shown_px"] for x in rows])), 2)}
    print(f"{p.name:40s} table={str(key in d['grids']):5s} drawn worst {max(x['drawn_px'] for x in rows):5.2f}  shown worst {out[p.name]['shown_worst_px']:5.2f} mean {out[p.name]['shown_mean_px']:5.2f}  rows S/side(2)/side-left(6): {rows[0]['shown_px']} {rows[2]['shown_px']} {rows[6]['shown_px']}")
Path(sys.argv[2]).write_text(json.dumps(out, indent=1))
