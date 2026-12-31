"""n45 kronk-scrap: the numbers of scrap_meter.gd's frames. python measure.py <dir> [<dir>...]
CIE L* (0..100). Behind Rivet = the pixels 2 to 12 px outside his outline, split into what lies there:
Kronk (body, crane, claw, magnet), his scrap, the street. `step` = his fills against the median there;
`lost` = the share of those pixels within 10 L* of his fills (there his outline melts)."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ARMS = ("off", "on")
KINDS = ("kronk", "scrap", "street")


def light(im):
    c = np.asarray(im, dtype=np.float64) / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    y = c @ np.array([0.2126, 0.7152, 0.0722])
    return 116 * np.where(y > 0.008856, np.cbrt(y), 7.787 * y + 16 / 116) - 16


def moved(a, b):
    return np.abs(np.asarray(a, int) - np.asarray(b, int)).max(-1) >= 14


def grow(mask, r):
    return np.asarray(Image.fromarray(mask.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(2 * r + 1))) > 0


def one(d, row):
    x, y = int(row["x"]), int(row["y"])
    box = (max(x - 200, 0), max(y - 220, 0), min(x + 200, 1280), min(y + 120, 720))
    pic = {k: Image.open(d / f"t{row['tick']:05d}_{k}.png").convert("RGB").crop(box) for k in ("off", "on", "air", "kro", "scr", "riv_a", "riv_b")}
    riv = moved(pic["riv_a"], pic["riv_b"])
    ring = grow(riv, 12) & ~grow(riv, 2)
    scr = moved(pic["off"], pic["scr"])
    kro = moved(pic["air"], pic["kro"]) & ~scr
    lit = {a: light(pic[a]) for a in ARMS}
    part = {"kronk": ring & kro, "scrap": ring & scr, "street": ring & ~kro & ~scr}
    out = {"dir": d.name, "tick": row["tick"], "why": row["why"], "attack": row["attack"], "state": row["state"], "ring": int(ring.sum())}
    for a in ARMS:
        me = np.median(lit[a][riv & (lit[a] > 18)])
        out[f"me_{a}"] = me
        for k in KINDS:
            if part[k].sum() > 150:
                there = lit[a][part[k]]
                out[f"{k}_step_{a}"] = me - np.median(there[there > 6]) if (there > 6).any() else me
                out[f"{k}_lost_{a}"] = 100 * (np.abs(there - me) < 10).mean()
        out[f"all_lost_{a}"] = 100 * (np.abs(lit[a][ring] - me) < 10).mean()
    return out


def tell(d, row):
    """Kronk in a wind-up: how far his rim (8 px inside) stands off what is 2 to 10 px outside it."""
    pic = {k: Image.open(d / f"t{row['tick']:05d}_{k}.png").convert("RGB") for k in ("off", "on", "air", "kro")}
    kro = moved(pic["air"], pic["kro"])
    inside, outside = kro & grow(~kro, 8), grow(kro, 10) & ~grow(kro, 2)
    return {a: abs(np.median(light(pic[a])[inside]) - np.median(light(pic[a])[outside])) for a in ARMS}


def main(dirs):
    rows = [one(Path(d), r) for d in dirs for r in json.loads((Path(d) / "rows.json").read_text())]
    for r in rows:
        print(" ".join(f"{k}={v:.0f}" if isinstance(v, float) else f"{k}={v}" for k, v in r.items()))
    for why in ("plain", "bad", "scrap", "drop"):
        some = [r for r in rows if r["why"] == why]
        print(f"\n{why}: {len(some)} frames; medians [worst tenth]")
        for k in (*KINDS, "all"):
            for what, bad in (("step", 10), ("lost", 90)):
                v = {a: [r[f"{k}_{what}_{a}"] for r in some if f"{k}_{what}_{a}" in r] for a in ARMS}
                if v["off"]:
                    print(f"{k} {what}: " + " -> ".join(f"{np.median(v[a]):.1f} [{np.percentile(v[a], bad):.1f}]" for a in ARMS) + f" n={len(v['off'])}")
    print("\nwind-ups, Kronk's rim against what is round him:")
    for d in dirs:
        for r in json.loads((Path(d) / "rows.json").read_text()):
            if r["state"] == 1:
                t = tell(Path(d), r)
                print(f"{Path(d).name} {r['tick']} {r['attack']} t={r['t']}: {t['off']:.1f} -> {t['on']:.1f}")
    total = {}
    for d in dirs:
        for k, v in json.loads((Path(d) / "cover.json").read_text()).items():
            total[k] = total.get(k, 0) + v
    print("cover, ticks:", json.dumps(total, sort_keys=True))


main(sys.argv[1:])
