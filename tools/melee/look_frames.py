"""n33 fight 02a: LOOK stills from a blade_volume run's raw crops (64 px/m), one row per weapon,
the deepest cut tick of each facing side by side.
Usage: python tools/melee/look_frames.py <raw label> <out.png> [facings=0,45,90] [weapons=...]
Raw crops: build/n31/01d/raw/<label>/<weapon>/<facing>_k<k>.rgb, frames.json for the crop and cut_ks."""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
ALL = ["katana", "plasma_sword", "chainsaw", "electro_baton", "hands"]


def still(raw: Path, facing: str, meta: dict) -> Image.Image:
    _, _, w, h = meta["crop"]
    cuts = meta.get("cut_ks") or [0]
    k = cuts[len(cuts) // 2]
    f = raw / f"{facing}_k{k}.rgb"
    img = Image.frombytes("RGB", (w, h), f.read_bytes())
    ImageDraw.Draw(img).text((6, 6), f"{facing} deg k{k}", fill=(255, 0, 255))
    return img


def main() -> None:
    label, out = sys.argv[1], Path(sys.argv[2])
    facings = (sys.argv[3] if len(sys.argv) > 3 else "0,45,90").split(",")
    weapons = (sys.argv[4] if len(sys.argv) > 4 else ",".join(ALL)).split(",")
    rows = []
    for wpn in weapons:
        raw = ROOT / "build/n31/01d/raw" / label / wpn
        if not (raw / "frames.json").exists():
            continue
        frames = json.loads((raw / "frames.json").read_text(encoding="utf8"))
        rows.append([still(raw, f, frames["facings"][f]) for f in facings if f in frames["facings"]])
    cw = max(i.width for r in rows for i in r)
    ch = max(i.height for r in rows for i in r)
    sheet = Image.new("RGB", (cw * len(facings), ch * len(rows)), (0, 0, 0))
    for y, r in enumerate(rows):
        for x, i in enumerate(r):
            sheet.paste(i, (x * cw, y * ch))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(out, sheet.size)


if __name__ == "__main__":
    main()
