"""n45 kronk-seen: the numbers of kronk_meter.gd's frames. python measure.py <dir> [<dir>...]
Lightness is CIE L* (0..100), colour distance is CIE76 dE. `riv_gap` = Rivet's fills against the ring
of 12 px round him where Kronk or his scrap lies in it; `kro_gap` = Kronk's rim, 8 px inside against
8 px outside (how well his outline, and so a wind-up, stands off the floor)."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ARMS = ("off", "scrap", "on")


def load(path, box):
    return Image.open(path).convert("RGB").crop(box)


def lab(im):
    c = np.asarray(im, dtype=np.float64) / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    x = c @ m.T / np.array([0.9505, 1.0, 1.089])
    f = np.where(x > 0.008856, np.cbrt(x), 7.787 * x + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def moved(a, b):
    return np.abs(np.asarray(a, int) - np.asarray(b, int)).max(-1) >= 14


def grow(mask, r):
    return np.asarray(Image.fromarray(mask.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(2 * r + 1))) > 0


def one(d, row):
    stem, (x, y) = d / f"t{row['tick']:05d}_", (int(row["x"]), int(row["y"]))
    box = (max(x - 330, 0), max(y - 330, 0), min(x + 330, 1280), min(y + 250, 720))
    pic = {a: load(f"{stem}{a}.png", box) for a in ARMS}
    riv = moved(load(f"{stem}riv_a.png", box), load(f"{stem}riv_b.png", box))
    kro = moved(pic["off"], load(f"{stem}kro.png", box)) & ~grow(riv, 2)
    near = grow(riv, 12) & ~grow(riv, 2) & kro
    rim_in = kro & ~(~grow(~kro, 8))
    rim_out = grow(kro, 10) & ~grow(kro, 2) & ~grow(riv, 4)
    out = {"tick": row["tick"], "attack": row["attack"], "state": row["state"], "cover": near.sum() / max((grow(riv, 12) & ~grow(riv, 2)).sum(), 1)}
    for a in ARMS:
        c = lab(pic[a])
        fill = riv & (c[..., 0] > 18)
        if near.sum() > 150:
            behind = c[near & (c[..., 0] > 6)]
            me = np.median(c[fill], 0)
            back = np.median(behind, 0)
            out[f"riv_dL_{a}"] = me[0] - back[0]
            out[f"riv_dE_{a}"] = float(np.linalg.norm(me - back))
        out[f"kro_dL_{a}"] = abs(np.median(c[rim_in][:, 0]) - np.median(c[rim_out][:, 0]))
    return out


def main(dirs):
    rows = [one(Path(d), r) for d in dirs for r in json.loads((Path(d) / "rows.json").read_text())]
    for r in rows:
        print(" ".join(f"{k}={v:.1f}" if isinstance(v, float) else f"{k}={v}" for k, v in r.items()))
    print(f"\n{len(rows)} frames; medians [worst tenth]")
    for m in ("riv_dL", "riv_dE", "kro_dL"):
        for tell in (False, True) if m == "kro_dL" else (False,):
            part = [r for r in rows if f"{m}_off" in r and (not tell or r["state"] == 1)]
            for a in ARMS:
                v = [r[f"{m}_{a}"] for r in part]
                if v:
                    print(f"{m}{' in tells' if tell else ''} {a}: {np.median(v):.1f} [{np.percentile(v, 10):.1f}] n={len(v)}")


main(sys.argv[1:])
