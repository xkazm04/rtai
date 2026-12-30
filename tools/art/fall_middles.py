"""Where the ink of each fallen person's drawing lies in its cell: project/data/tables/fall_middles.json.

Reads every fall, hit and lying sheet a person on foot can show once he is down (the grids of
StreetWalkerFall, StreetFallBetween and StreetDead70) and writes, per sheet and cell, the middle of
the ink's box in px from the cell's middle. BodyPath (features/bodies) carries a falling body from
one drawing to the next by it. Run again when one of those sheets is redrawn:
    python tools/art/fall_middles.py
"""
import json
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
VIEW = ROOT / "project/features/characters/art/view"
OUT = ROOT / "project/data/tables/fall_middles.json"
COLS = 5
MACHINES = ("robot_", "sentry_", "shield_robot", "war_machine", "appliance_", "rocket_trooper")
DOC = (
    "The middle of the ink in every cell of the sheets a fallen person shows "
    "(tools/art/fall_middles.py): per view art and sheet, the rows of the grid, each cell's x and y "
    "in px from the cell's middle. BodyPath carries a body from one drawing to the next by it."
)


def rows_of(name: str) -> int:
    if name.startswith("dead"):
        return 2 if name.startswith("dead70_") else 1
    if name.endswith("_between_fall"):
        return 5
    return 3 if name.endswith("_fall") else 1


def middles(path: pathlib.Path, rows: int) -> list:
    alpha = Image.open(path).convert("RGBA").getchannel("A")
    w, h = alpha.width // COLS, alpha.height // rows
    out = []
    for r in range(rows):
        row = []
        for c in range(COLS):
            box = alpha.crop((c * w, r * h, (c + 1) * w, (r + 1) * h)).getbbox()
            x, y = ((box[0] + box[2] - w) / 2, (box[1] + box[3] - h) / 2) if box else (0, 0)
            row += [int(v) if v == int(v) else v for v in (x, y)]
        out.append(row)
    return out


def main() -> None:
    sheets: dict = {}
    for art in ("p55", "p70", "plan"):
        for path in sorted((VIEW / art).glob("*.png")):
            name = path.stem
            falls = name.endswith(("_fall", "_hit")) or name.startswith("dead")
            if falls and not name.startswith(MACHINES):
                sheets.setdefault(art, {})[name] = middles(path, rows_of(name))
    table = {"doc": DOC, "schema": "gtai.fall_middles/1", "sheets": sheets}
    text = json.dumps(table, indent=2, sort_keys=True)
    OUT.write_text(text + "\n", encoding="utf-8", newline="\n")
    print(f"{sum(len(s) for s in sheets.values())} sheets in {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
