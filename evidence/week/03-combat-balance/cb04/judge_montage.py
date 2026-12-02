# Per robot kind: one montage, rows = weapons, each row the hit strip (top half of the cell) of arm A
# then arm B; A/B is a seeded shuffle per (judge, kind, weapon). Writes <out>/judge<j>/<kind>.png and key.json.
import json, os, random, sys
from PIL import Image, ImageDraw
on_dir, off_dir, out = sys.argv[1], sys.argv[2], sys.argv[3]
kinds = ["robot_thug", "robot_gunner", "sentry_turret", "shield_robot", "war_machine"]
cells = sorted(f[:-4] for f in os.listdir(os.path.join(on_dir, "cells")) if f.endswith(".png"))
key = {}
for j in range(1, 4):
    rng = random.Random(1000 + j)
    d = os.path.join(out, f"judge{j}"); os.makedirs(d, exist_ok=True)
    for kind in kinds:
        rows = [c for c in cells if c.endswith("_" + kind)]
        rng.shuffle(rows)
        strips = []
        for c in rows:
            w = c[: -len(kind) - 1]
            a_on = rng.random() < 0.5
            key[f"{j}/{kind}/{w}"] = "on" if a_on else "off"
            ims = []
            for arm in (("on", "off") if a_on else ("off", "on")):
                im = Image.open(os.path.join(on_dir if arm == "on" else off_dir, "cells", c + ".png"))
                ims.append(im.crop((0, 0, 960, im.height // 2)))
            strips.append((w, ims))
        W, H = 960 * 2 + 200, sum(s[1][0].height for s in strips)
        sheet = Image.new("RGB", (W, H), "white"); dr = ImageDraw.Draw(sheet); y = 0
        for w, ims in strips:
            dr.text((5, y + 5), w, fill="black"); dr.text((205, y + 5), "A", fill="red"); dr.text((205 + 960, y + 5), "B", fill="red")
            sheet.paste(ims[0], (200, y)); sheet.paste(ims[1], (200 + 960, y)); y += ims[0].height
        sheet = sheet.resize((W // 2, H // 2))
        sheet.save(os.path.join(d, kind + ".png"))
json.dump(key, open(os.path.join(out, "key.json"), "w"), indent=1, sort_keys=True)
print("ok", len(key))
