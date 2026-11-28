"""n33 04c: the kick-only gun and boot movement per gun and facing from move_measure runs.

python 04c_kick.py <label>=<run dir> ...   (each run dir holds a phase_ticks.json)
Prints one markdown table row per gun per run and writes 04c_kick.json beside this script.
python 04c_kick.py --strip <film dir> <out png> <gun> [ticks=12]: the gun's crops at ticks -1.. side by side.
"""
import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
MELEE = {"claw", "katana", "chainsaw", "plasma_sword", "electro_baton"}


def summarize(rows):
    idle = rows[0]
    active = rows[1:]
    fired = next(r for r in active if r["rounds"] or r["rifle_ammo"] < idle["rifle_ammo"])
    shot = fired["t"]
    window = [r for r in active if shot <= r["t"] <= shot + 12]
    lens = [(r["t"], math.hypot(*r["kick"]["gun_px"])) for r in window]
    peak_t, peak = max(lens, key=lambda p: p[1])
    at = next(r for r in window if r["t"] == peak_t)["kick"]
    rest = next((t for t, v in lens if t > peak_t and all(w < 0.5 for u, w in lens if u >= t)), None)
    return {
        "shot": shot,
        "peak_px": round(peak, 2),
        "peak_xy": at["gun_px"],
        "peak_tick": peak_t - shot,
        "muzzle_point": at["gun_muzzle"],
        "feet_px": round(max(r["kick"]["feet_px"] for r in window), 2),
        "rest_tick": None if rest is None else rest - shot,
        "cell": [fired["texture"], fired["frame"], fired["flip"]],
    }


def strip(film, out, gun, ticks=12):
    from PIL import Image, ImageDraw
    ims = [Image.open(Path(film) / f"{gun}_{t + 1:03}.png") for t in range(-1, ticks)]
    w, h = ims[0].size
    canvas = Image.new("RGB", (w * 4 + 9, (h + 20) * math.ceil(len(ims) / 4)), "#201e1c")
    draw = ImageDraw.Draw(canvas)
    for i, im in enumerate(ims):
        x, y = (i % 4) * (w + 3), (i // 4) * (h + 20)
        canvas.paste(im, (x, y + 20))
        draw.text((x + 6, y + 4), f"{gun} t{i - 1:+d}" + ("  rest" if i == 0 else ""), fill="#f6efdd")
    canvas.save(out, optimize=True)


def main():
    if sys.argv[1] == "--strip":
        strip(sys.argv[2], sys.argv[3], sys.argv[4], *(int(a) for a in sys.argv[5:]))
        return
    out = {}
    print("| run | gun | facing | kick px (x, y) | peak tick | feet px | rest tick | gun point |")
    print("|---|---|---:|---:|---:|---:|---:|---|")
    for arg in sys.argv[1:]:
        label, run = arg.split("=", 1)
        raw = json.loads((Path(run) / "phase_ticks.json").read_text())
        facing = raw.get("facing_deg", 0)
        for name, rows in raw["moves"].items():
            if name in MELEE:
                continue
            s = summarize(rows)
            out.setdefault(label, {}).setdefault(str(facing), {})[name] = s
            xy = ", ".join(f"{v:+.2f}" for v in s["peak_xy"])
            point = "muzzle" if s["muzzle_point"] else "axis"
            print(f"| {label} | {name} | {facing:g} | **{s['peak_px']:.2f}** ({xy}) | {s['peak_tick']} "
                  f"| {s['feet_px']:.2f} | {s['rest_tick']} | {point} |")
    (HERE / "04c_kick.json").write_text(json.dumps(out, indent=2) + "\n")


if __name__ == "__main__":
    main()
