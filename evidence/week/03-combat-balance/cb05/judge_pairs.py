import json, os, random, sys
from PIL import Image, ImageDraw
on_dir, off_dir, out = sys.argv[1:4]
cells = ["katana_"+k for k in ["patrol_cop","contractor","swat","rocket_trooper","appliance_warden"]] + \
        ["plasma_sword_"+k for k in ["patrol_cop","contractor","swat","rocket_trooper","appliance_warden","riot_cop"]] + \
        ["electro_baton_"+k for k in ["robot_thug","robot_gunner","rocket_trooper"]]
key = {}
for j in range(1, 4):
    rng = random.Random(500 + j); d = os.path.join(out, f"judge{j}"); os.makedirs(d, exist_ok=True)
    order = cells[:]; rng.shuffle(order)
    for n, c in enumerate(order, 1):
        a_on = rng.random() < 0.5; key[f"{j}/{n:02d}"] = {"cell": c, "A": "on" if a_on else "off"}
        ims = [Image.open(os.path.join(on_dir if arm == "on" else off_dir, "cells", c + ".png")).convert("RGB") for arm in (("on", "off") if a_on else ("off", "on"))]
        W = max(i.width for i in ims); H = sum(i.height for i in ims) + 60
        sheet = Image.new("RGB", (W, H), "white"); dr = ImageDraw.Draw(sheet)
        dr.text((5, 5), "A", fill="red"); sheet.paste(ims[0], (0, 30))
        dr.text((5, 35 + ims[0].height), "B", fill="red"); sheet.paste(ims[1], (0, 60 + ims[0].height))
        sheet = sheet.resize((W * 2 // 3, H * 2 // 3)); sheet.save(os.path.join(d, f"pair_{n:02d}.png"))
json.dump(key, open(os.path.join(out, "key5.json"), "w"), indent=1, sort_keys=True); print("ok")
