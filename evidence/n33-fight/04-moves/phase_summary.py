"""Summarize post-pose telemetry. Pass the film directory to assemble the three native-scale strips."""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
# Metal at the bore, in unmirrored native side-fire cell pixels. For sheets with a painted
# flash these are read on the aligned flashless twin. The launcher uses the emptied tube lip.
BORES = {
    "pistol": (242, 116), "machine_pistol": (210, 102), "gloria": (262, 118),
    "gatling": (250, 152), "hand_cannon": (238, 105), "plasma_rifle": (276, 162),
    "flamethrower": (345, 241), "rocket_launcher": (189, 118), "assault-rifle": (288, 112),
}
IDLE_BORES = {
    "pistol": (224, 119), "machine_pistol": (183, 132), "gloria": (241, 120),
    "gatling": (235, 113), "hand_cannon": (199, 142), "plasma_rifle": (262, 138),
    "flamethrower": (329, 202), "rocket_launcher": (192, 110), "assault-rifle": (261, 94),
}
CROPS = {"katana": (41, 22, 395, 213), "claw": (49, 18, 272, 231), "pistol": (45, 20, 408, 245)}
MELEE = {"claw", "katana", "chainsaw", "plasma_sword", "electro_baton"}
# Distal metal/energy tip of the baked side-strike cell. The separate sparks are emissive FX.
STRIKE_TIPS = {"chainsaw": (257, 171), "plasma_sword": (239, 132), "electro_baton": (198, 118)}


def rest_pose(row, idle):
    return (all(row[k] == idle[k] for k in ("texture", "frame", "rotation", "origin32"))
            and not any(row.get(k) for k in ("swipe", "smear", "held", "spin_whirl_m")))


def on_screen(row, bore, angle):
    x, y = [(p + o) * s for p, o, s in zip(bore, row["cell_origin"], row["scale32"])]
    return ((row["origin32"][0] + math.cos(angle)*x - math.sin(angle)*y) * row["zoom"][0],
            (row["origin32"][1] + math.sin(angle)*x + math.cos(angle)*y) * row["zoom"][1])


def displacement(at, before):
    dx, dy = at[0] - before[0], at[1] - before[1]
    return {"dx_px": round(dx, 2), "dy_px": round(dy, 2), "length_px": round(math.hypot(dx, dy), 2)}


def summarize(name, rows):
    idle = rows[0]
    active = rows[1:]
    assert idle["t"] == -1 and all(r["t"] == i for i, r in enumerate(active))
    transitions = []
    for r in rows:
        cell = [r["texture"], r["frame"]]
        if not transitions or transitions[-1][1:] != cell:
            transitions.append([r["t"], *cell])
    rest = 1 + max(r["t"] for r in active if not rest_pose(r, idle))
    result = {"cells": transitions, "rest": rest}
    if name in MELEE:
        nominal = [r["t"] for r in active if r["nominal_contact"]]
        test = [r["t"] for r in active if r["sweep_test"]]
        # Katana thrust is extended on frame zero. Actual forward travel continues with
        # the lunge. Claw continues around the arc while the leading angle changes.
        contact = 0 if name == "katana" else transitions[2][0]
        stop = contact
        if name == "katana":
            stop = max(r["t"] for r, prev in zip(active, rows) if r["ground_m"] != prev["ground_m"])
        if name == "claw":
            arcs = [r for r in active if "swipe" in r]
            stop = max(b["t"] for a, b in zip(arcs, arcs[1:]) if abs(a["swipe"][3] - b["swipe"][3]) > .001)
        if name in STRIKE_TIPS:
            tip = STRIKE_TIPS[name]
            # Both the card's lean and Rivet's ground translation move the printed weapon.
            reach = [(r["t"], on_screen(r, tip, r["rotation"])[0] + r["ground_m"][0] * 32)
                     for r in active if r["frame"] == 5]
            stop, farthest = max(reach, key=lambda pair: pair[1])
            result.update(tip_cell_px=tip, forward_px=round(farthest - reach[0][1], 3))
        result.update(contact=contact, nominal=nominal, sweep=[min(test), max(test)], forward_end=stop)
    else:
        fired = next(r for r in active if r["rounds"] or r["rifle_ammo"] < idle["rifle_ammo"])
        shot = fired["t"]
        flash = [r["t"] for r in active if r["flash_fx"] or (r["frame"] == 5 and "_noflash" not in r["texture"])]
        returned = next(r["t"] for r in active[shot + 1:] if rest_pose({**r, "spin_whirl_m": 0}, idle))
        bore = on_screen(fired, BORES[name], fired["rotation"])
        # Kick of the fire cell about its planted feet, and total movement including the pose swap.
        result.update(contact=shot, forward_end=shot, flash=flash,
                      kick=displacement(bore, on_screen(fired, BORES[name], 0)),
                      net=displacement(bore, on_screen(idle, IDLE_BORES[name], idle["rotation"])),
                      recoil_return=returned - shot, bore_cell_px=BORES[name], idle_bore_px=IDLE_BORES[name])
    return result


def strip(name, film, data):
    crop = CROPS[name]
    width, height = crop[2] - crop[0], crop[3] - crop[1]
    last = data["rest"]
    cols = min(last + 1, 5 if name != "katana" else 4)
    canvas = Image.new("RGB", (cols * (width + 3) - 3, math.ceil((last + 1) / cols) * (height + 24)), "#201e1c")
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.load_default(size=15)
    for t in range(last + 1):
        x, y = (t % cols) * (width + 3), (t // cols) * (height + 24)
        with Image.open(film / f"{name}_{t+1:03}.png") as im:
            canvas.paste(im.crop(crop), (x, y + 22))
        label = "press" if t == 0 else ("rest" if t == last else "")
        draw.text((x + 6, y + 1), f"{t:02}  {label}", font=font, fill="#f6efdd")
    canvas.save(HERE / f"strip_{name}.png", optimize=True)


def main():
    raw = json.loads((HERE / "phase_ticks.json").read_text())
    data = {name: summarize(name, rows) for name, rows in raw["moves"].items()}
    out = {"measured_commit": raw["measured_commit"], "moves": data}
    (HERE / "phases.json").write_text(json.dumps(out, indent=2) + "\n")
    if len(sys.argv) > 1:
        film = Path(sys.argv[1])
        other = json.loads((film / "phase_ticks.json").read_text())
        assert other["measured_commit"] == raw["measured_commit"] and other["ppm"] == 64
        for name in CROPS:
            assert summarize(name, other["moves"][name])["cells"] == data[name]["cells"]
            strip(name, film, data[name])


if __name__ == "__main__":
    main()
