"""Compose measured reaction strips, optionally reusing existing cell PNGs after scoring."""
import json
import sys
from pathlib import Path
from time import perf_counter

from PIL import Image, ImageDraw, ImageFont


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def font(size):
    try:
        return ImageFont.truetype("segoeui.ttf", size)
    except OSError:
        return ImageFont.load_default(size=size)


def fmt(value):
    return "—" if value is None else f"{value:.4g}"


def still(row):
    h = row["hit"]
    return (h["knockback_m"] < 1e-6
            and h["stagger_ticks"] == 0 and not h["blocked"] and not h["metal_spray_observed"])


def table(doc, out):
    rows = sorted(doc["cells"], key=lambda r: (not still(r), r["weapon"], r["kind"]))
    lines = [
        "# Gauntlet reaction matrix", "",
        f'{doc["label"]} · {doc["ppm"]} px/m · tilt {doc["tilt"]}° · revision `{doc["rev"]}`', "",
        "The first rows have zero measured knockback and stagger, no sim block, and no observed metal spray. "
        "Flame panic travel is separate from knockback. An instant kill has no non-lethal sample. "
        "Settle measures physical rest in the sim.", "",
        "| Weapon | Enemy | Hit outcome | HP before → after | Damage | Knockback m | Along-hit cos | "
        "Stagger ticks | Block | Metal spray¹ | Death style | Settle ticks |",
        "|---|---|---|---:|---:|---:|---:|---:|---|---|---|---:|",
    ]
    for r in rows:
        h, d = r["hit"], r["death"]
        outcome = "nothing moved" if still(r) else h["status"].replace("_", " ")
        if still(r) and h["status"] == "instant_kill":
            outcome += " (instant kill)"
        lines.append(f'| {r["weapon"]} | {r["kind"]} | {outcome} | '
                     f'{fmt(h["hp_before"])} → {fmt(h["hp_after"])} | {fmt(h["damage"])} | '
                     f'{fmt(h["knockback_m"])} | {fmt(h["along_hit_cos"])} | {h["stagger_ticks"]} | '
                     f'{h["blocked"]} | {h["metal_spray_observed"]} | '
                     f'{d["death_style"]} {d["signature_id"]} | {fmt(d["settle_ticks"])} |')
    lines += ["", "¹ Metal spray is a separately observed rendering effect. See the field guide in the tool README.", ""]
    (out / "table.md").write_text("\n".join(lines), encoding="utf-8")


def tile_size(row, side):
    hit, death = (row[p].get("tile_px", (side, side)) for p in ("hit", "death"))
    return max(hit[0], death[0]), max(hit[1], death[1])


def cells(doc, out, strips):
    target = out / "cells"
    target.mkdir(exist_ok=True)
    side = 3 * doc["ppm"]
    columns = max(len(doc["hit_offsets"]), len(doc["death_offsets"]))
    for row in doc["cells"]:
        name = row["weapon"] + "_" + row["kind"]
        w, h = tile_size(row, side)
        with Image.new("RGB", (w * columns, h * 2), "#e3e8df") as cell:
            for n, phase in enumerate(("hit", "death")):
                count = len(doc[f"{phase}_offsets"])
                with Image.open(strips / f"{name}_{phase}.png") as im:
                    tw, th = row[phase].get("tile_px", (side, side))
                    if im.size != (tw * count, th):
                        raise ValueError(f"Incorrectly sized strip: {name} {phase}")
                    for i in range(count):
                        tile = im.crop((i * tw, 0, (i + 1) * tw, th))
                        low, high = tile.convert("L").getextrema()
                        if low == high:
                            raise ValueError(f"Empty frame: {name} {phase} {i}")
                        cell.paste(tile, (i * w + (w - tw) // 2, n * h + (h - th) // 2))
            cell.save(target / (name + ".png"))


def sheet(doc, out, scores, group, index):
    start = perf_counter()
    side = doc["ppm"] * 3
    left, top, pad, bar = 152, 96, 8, 28
    rows = [r for r in doc["cells"] if r["kind"] in group]
    columns = max(len(doc["hit_offsets"]), len(doc["death_offsets"]))
    widths = {k: columns * max(tile_size(r, side)[0] for r in rows if r["kind"] == k) + pad for k in group}
    heights = {w: 2 * max(tile_size(r, side)[1] for r in rows if r["weapon"] == w) + bar + pad
               for w in doc["weapons"]}
    narrow = left + sum(widths.values()) < 1000
    if narrow:
        top += 18
    ink, muted, paper, accent = "#202725", "#53615e", "#f3f2e9", "#005e56"
    design = Image.new("RGB", (left + sum(widths.values()), top + sum(heights.values())), paper)
    draw = ImageDraw.Draw(design)
    title, heading, small = font(24), font(17), font(14)
    draw.text((12, 6), f'RTAI   /   Gauntlet reactions   ·   {doc["label"]}   ·   {doc["ppm"]} px/m   ·   tilt 70°',
              font=title, fill=ink)
    clocks = [", ".join(f"+{tick}" for tick in doc[f"{phase}_offsets"]) for phase in ("hit", "death")]
    offsets = f"TOP   Hit {clocks[0]} ticks     /     BOTTOM   Death {clocks[1]} ticks"
    legend = "H  hit     R  reaction     D  death"
    draw.text((12, 40), offsets if narrow else offsets + "     /     " + legend, font=small, fill=muted)
    if narrow:
        draw.text((12, 58), legend, font=small, fill=muted)
    lookup = {(r["weapon"], r["kind"]): r for r in doc["cells"]}
    x0 = left
    for k in group:
        draw.text((x0, top - 27), k.replace("_", " "), font=heading, fill=accent)
        x0 += widths[k]
    y0 = top
    for w in doc["weapons"]:
        draw.text((12, y0 + bar), w.replace("_", " "), font=heading, fill=ink)
        x0 = left
        for k in group:
            col, r = widths[k], lookup[w, k]
            with Image.open(out / "cells" / f"{w}_{k}.png") as im:
                design.paste(im, (x0, y0 + bar))
            draw.rectangle((x0, y0, x0 + col - pad - 1, y0 + bar - 1), fill="#e3e8df")
            note = "Hit / death"
            if r["hit"]["status"] == "instant_kill":
                note = "First contact kills / death"
            elif r["hit"]["blocked"]:
                note = "Shield block / death"
            if r["death"]["angle"] == "rear":
                note += " from rear"
            if r["death"]["primed_by_prior_contact"]:
                note += " on primed target"
            draw.text((x0 + 7, y0 + 3), note, font=small, fill=ink)
            sc = scores.get(w + "/" + k, {})
            marks = "    ".join(short + " " + ("?" if sc.get(key) is None else str(sc[key]))
                                for key, short in (("hit", "H"), ("reaction", "R"), ("death", "D")))
            right = x0 + col - pad
            box = int(draw.textlength(marks, font=small)) + 16
            draw.rectangle((right - box, y0, right - 1, y0 + bar - 1), fill=accent)
            draw.text((right - box + 8, y0 + 3), marks, font=small, fill="white")
            x0 += col
        y0 += heights[w]
    path = out / ("sheet.png" if len(doc["sheets"]) == 1 else f"sheet_{index + 1}.png")
    design.save(path)
    design.close()
    print(f"{path.name}: {perf_counter() - start:.2f} s to compose", flush=True)


def main():
    out, scores_file = map(Path, sys.argv[1:3])
    doc, scores = load(out / "cells.json"), load(scores_file)
    if len(sys.argv) > 3:
        cells(doc, out, Path(sys.argv[3]))
    table(doc, out)
    for i, group in enumerate(doc["sheets"]):
        sheet(doc, out, scores, group, i)


if __name__ == "__main__":
    main()
