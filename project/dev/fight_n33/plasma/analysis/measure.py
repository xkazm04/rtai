"""Measure plasma_probe.gd's transparent fan pass and assemble native-scale colour strips."""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


def measure_frame(path, row, centre):
    with Image.open(path) as image:
        pixels = np.asarray(image.convert("RGBA"), dtype=np.float32)
    r, g, b, a = pixels.transpose(2, 0, 1)
    visible = a >= 12  # 12/255 alpha also includes the proposed 0.065-alpha amber tail.
    amber = visible & (r > 0.8 * a) & (g > 0.5 * r) & (b < 0.5 * g)
    ink = visible & (r < 0.28 * a) & (b >= r)
    y, x = np.nonzero(visible)
    result = {"amber": int(amber.sum()), "ink": int(ink.sum()), "width": 0.0}
    if not len(x):
        return result, []
    # Use pixel centres. Undo the screen's ground tilt for angles against the sim's aim.
    xy = np.array([x + 0.5, y + 0.5])
    pivot = np.array(pixels.shape[:2][::-1]) / 2
    basis = np.array(row["basis"]).reshape(2, 2).T
    ground = np.linalg.inv(basis) @ (xy - pivot[:, None])
    angle = (np.degrees(np.arctan2(ground[1], ground[0])) - row["face_deg"] + 180) % 360 - 180
    # Maximum occupied radial depth in a one-degree ray bin, measured from the fan's
    # own root in screen pixels. Include both rim and fill; count both boundary pixels.
    origin = pivot if centre == "pivot" else row.get("grip_px", row.get("fan_root"))
    delta = xy - np.asarray(origin)[:, None]
    ray = np.floor(np.degrees(np.arctan2(delta[1], delta[0]))).astype(int) + 180
    radius = np.hypot(delta[0], delta[1])
    lo, hi = np.full(361, np.inf), np.full(361, -np.inf)
    np.minimum.at(lo, ray, radius)
    np.maximum.at(hi, ray, radius)
    result["width"] = float((hi - lo).max() + 1)
    return result, angle


def read_swing(directory, facing, rows, centre):
    counts, angles, widths, shares, inks = [], [], [], [], []
    for row in rows:
        stem = f"f{facing}_t{row['tick']:02}_fan.png"
        frame, angle = measure_frame(directory / stem, row, centre)
        counts.append(frame["amber"])
        inks.append(frame["ink"])
        if len(angle):
            angles.extend(angle)
            widths.append(frame["width"])
            shares.append(frame["width"] / row["blade_px"])
    visible = [k for k, n in enumerate(counts) if n]
    bins = np.histogram(angles, bins=np.arange(-102.5, 103, 5))[0]
    return {
        "arc_deg": [round(min(angles), 1), round(max(angles), 1)],
        "occupied_hit_bins": int(np.count_nonzero(bins)),
        "max_width_px": round(max(widths), 2),
        "max_blade_fraction": round(max(shares), 3),
        "visible_ticks": visible,
        "peak_ink_px": max(inks),
        "amber_by_tick": counts,
    }


def strip(directory, facing, out):
    ticks = [4, 6, 8, 11, 13, 16]
    size = 440
    sheet = Image.new("RGB", (size * len(ticks), size + 24), "#17131b")
    draw = ImageDraw.Draw(sheet)
    for i, tick in enumerate(ticks):
        frame = Image.open(directory / f"f{facing}_t{tick:02}.png").convert("RGB")
        sheet.paste(frame.crop((6, 6, 6 + size, 6 + size)), (size * i, 24))
        draw.text((size * i + 8, 6), f"Facing {facing}   |   Tick {tick}", fill="#f2e8d5")
    sheet.save(out / f"facing_{facing}_64.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path, help="directory containing 32/ and 64/ probe output")
    parser.add_argument("result", type=Path)
    parser.add_argument("--strips", type=Path)
    parser.add_argument("--centre", choices=("grip", "pivot"), default="pivot",
                        help="fan construction centre for thickness only (baseline uses grip)")
    args = parser.parse_args()
    result = {}
    for ppm in (32, 64):
        folder = args.capture / str(ppm)
        ticks = json.loads((folder / "ticks.json").read_text())
        result[str(ppm)] = {}
        for octant in range(8):
            rows = [r for r in ticks if r["octant"] == octant]
            if [r["tick"] for r in rows] != list(range(49)):
                raise ValueError(f"Incomplete swing for {ppm} px/m, octant {octant}")
            swing = read_swing(folder, octant, rows, args.centre)
            result[str(ppm)][str(octant)] = swing
            print(ppm, octant, swing["arc_deg"], swing["max_width_px"],
                  swing["max_blade_fraction"], len(swing["visible_ticks"]), swing["peak_ink_px"])
            if args.strips and ppm == 64 and octant in (0, 2, 5):
                args.strips.mkdir(exist_ok=True, parents=True)
                strip(folder, octant, args.strips)
    args.result.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
