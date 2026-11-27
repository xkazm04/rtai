"""n33 fight 03i: before | after strips of the flash probe (ticks -1, +0, +1, +2, +4) into one sheet.

python tools/fight_n33/flash_look.py <out.png> <before_dir_32> <after_dir_32> <before_dir_64> <after_dir_64>
Each dir holds <kind>.png strips and flash.json (flash_probe.mjs). Rows: kind x ppm, 64 px/m crops
shown at native size and 32 px/m ones doubled (nearest) so both read; near-black share under each cell.
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

KINDS = ["patrol_cop", "riot_cop", "robot_thug"]
OFFS = ["-1", "+0", "+1", "+2", "+4"]
CELL = 192
GAP = 24


def strip(d: Path, kind: str) -> tuple[Image.Image, list]:
    im = Image.open(d / f"{kind}.png").convert("RGB")
    k = CELL * 5 / im.width
    im = im.resize((CELL * 5, round(im.height * k)), Image.NEAREST)
    rows = json.loads((d / "flash.json").read_text())["rows"]
    frames = next(r["frames"] for r in rows if r["kind"] == kind)
    return im, frames


def main() -> None:
    out, b32, a32, b64, a64 = (Path(p) for p in sys.argv[1:6])
    pairs = [("32 px/m", b32, a32), ("64 px/m", b64, a64)]
    row_h = CELL + 34
    sheet = Image.new("RGB", (CELL * 10 + GAP + 120, 30 + row_h * len(KINDS) * 2), (40, 40, 44))
    dr = ImageDraw.Draw(sheet)
    dr.text((120, 8), "BEFORE  " + "   ".join(OFFS), fill=(230, 230, 230))
    dr.text((120 + CELL * 5 + GAP, 8), "AFTER  " + "   ".join(OFFS), fill=(230, 230, 230))
    y = 30
    for label, bd, ad in pairs:
        for kind in KINDS:
            dr.text((6, y + CELL // 2), f"{kind}\n{label}", fill=(230, 230, 230))
            for i, d in enumerate((bd, ad)):
                im, frames = strip(d, kind)
                x0 = 120 + i * (CELL * 5 + GAP)
                sheet.paste(im, (x0, y))
                for j, f in enumerate(frames):
                    dr.text((x0 + j * CELL + 4, y + CELL + 4),
                            f"blk {f['black']:.2f} L {f['luma']:.2f}", fill=(255, 235, 150))
            y += row_h
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(out)


if __name__ == "__main__":
    main()
