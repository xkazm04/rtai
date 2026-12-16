"""Check the Express Blue pilot PNGs. See docs/bosses/express_blue.md for calibration."""

import argparse
import json
from pathlib import Path
from typing import Callable, Iterator, NamedTuple

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[2] / "build" / "servo3d"
SIZE = (640, 400)
Box = tuple[int, int, int, int]
Measure = Callable[[Image.Image, Box], float]

# Generous bands in the displayed sRGB image. The areas distinguish similar colours,
# e.g. the gear on the gantry from the amber plates on Servo.
MASKS = {
    "blue": lambda r, g, b: b >= 149 and b > r + 93 and b > g + 50,
    "cloud": lambda r, g, b: min(r, b) >= 214 and g >= 206,
    "ink": lambda r, g, b: max(r, g) < 90 and b < 118,
    "gold": lambda r, g, b: r >= 160 and g >= 97 and 1.13 * g < r and b < 0.78 * g,
    "scarlet": lambda r, g, b: r > 115 and g < 95 and r > 2.3 * g and b < 0.48 * r,
    "visor": lambda r, g, b: r >= 228 and g >= 200 and b >= 108,
    "cyan": lambda r, g, b: g > 170 and b > 163 and g > r + 46 and b > r + 44,
    "orange": lambda r, g, b: r > 212 and 77 <= g < 200 and b < 0.75 * g,
    "yellow": lambda r, g, b: r > 225 and g > 197 and b < 160,
    "rust": lambda r, g, b: r > 155 and g < 160 and r > 1.36 * g and b < 1.08 * g,
}


def normalise(path: Path) -> Image.Image:
    # KEEP_HEIGHT extends the horizontal view. Compare the central 16:10 portion.
    with Image.open(path, formats=["PNG"]) as source:
        w, h = source.size
        left = (w * 5 - h * 8) / 10
        if h < SIZE[1] or left < 0:
            raise ValueError(f"{w}x{h} needs at least 400 rows and aspect ratio >= 1.6")
        if source.mode not in ("RGB", "RGBA"):
            raise ValueError(f"expected a Godot RGB or RGBA PNG, received {source.mode}")
        if source.mode == "RGBA" and source.getextrema()[3][0] != 255:
            raise ValueError("the viewport image must be opaque")
        return source.convert("RGB").resize(SIZE, Image.Resampling.BOX, (left, 0, w - left, h))


def pixels(image: Image.Image) -> Iterator[tuple[int, int, int]]:
    """Walk consecutive RGB triples across Pillow versions."""
    data = iter(image.tobytes())
    return zip(data, data, data)


def area(colour: str) -> Measure:
    """Percentage of the sample rectangle occupied by the colour."""
    matches = MASKS[colour]

    def measure(image: Image.Image, box: Box) -> float:
        region = image.crop(box)
        count = sum(matches(*pixel) for pixel in pixels(region))
        return 100 * count / (region.width * region.height)

    return measure


def center(colour: str, axis: int) -> Measure:
    """Colour centroid as a percentage of the whole normalised width or height."""
    matches = MASKS[colour]

    def measure(image: Image.Image, box: Box) -> float:
        region = image.crop(box)
        total = count = 0
        for index, pixel in enumerate(pixels(region)):
            if matches(*pixel):
                total += index % region.width if axis == 0 else index // region.width
                count += 1
        if not count:
            return 0.0
        return 100 * (box[axis] + total / count + 0.5) / SIZE[axis]

    return measure


def luma(image: Image.Image, box: Box) -> float:
    return ImageStat.Stat(image.crop(box).convert("L")).median[0] * 100 / 255


def detail(image: Image.Image, box: Box) -> float:
    """Horizontal neighbour pairs with a strong light/dark transition after downsampling."""
    x0, y0, x1, y1 = box
    grey = image.convert("L")
    a = grey.crop((x0, y0, x1 - 1, y1))
    b = grey.crop((x0 + 1, y0, x1, y1))
    count = sum(ImageChops.difference(a, b).histogram()[42:])
    return 100 * count / (a.width * a.height)


class Check(NamedTuple):
    name: str
    box: Box
    measure: Measure
    low: float
    high: float
    inspect: str


# Rendered frame numbers, never duel ticks. Keep these tied to the fixed-input pilot.
COLLAR = (58, 177, 200, 248)
VISOR = (340, 102, 405, 132)
SHARED = {
    235: (
        Check("overhead rig", (242, 22, 510, 184), area("ink"), 16, 33, "dive and cast shadow"),
        Check("runway bars", (143, 279, 421, 381), area("gold"), 11, 25, "deck and arena scale"),
    ),
    310: (
        Check("blue sky", (0, 0, 640, 150), area("blue"), 49, 74, "summer sky and framing"),
        Check("sky luma", (316, 11, 483, 43), luma, 19, 37, "sky colour space and exposure"),
        Check("cloud", (114, 0, 311, 114), area("cloud"), 11, 33, "sky texture and rotation"),
        Check("gantry", (0, 103, 127, 231), area("gold"), 14, 38, "airport placement and paint"),
        Check("collar", COLLAR, area("scarlet"), 1.5, 5.2, "red bands on the player"),
        Check("collar X", COLLAR, center("scarlet", 0), 19, 26, "camera shoulder offset"),
        Check("collar Y", COLLAR, center("scarlet", 1), 51, 60, "camera pitch and player pose"),
        Check("gauntlet", (149, 236, 231, 304), area("cyan"), 1.1, 5.4, "glove emission"),
        Check("boots", (63, 295, 205, 365), area("ink"), 19, 42, "player scale and foot plant"),
        Check("visor", VISOR, area("visor"), 2.5, 10, "lamp vertex colours and exposure"),
        Check("visor X", VISOR, center("visor", 0), 55, 61, "boss and camera alignment"),
        Check("visor Y", VISOR, center("visor", 1), 27, 31, "camera pitch and hub height"),
        Check("rack left", (264, 61, 385, 146), area("ink"), 23, 45, "left rack pose and shade"),
        Check("rack right", (393, 43, 521, 151), area("ink"), 21, 44, "right rack pose and shade"),
        Check("rack edges", (273, 56, 511, 148), detail, 8, 18, "focus, seams and outlines"),
        Check("armour", (240, 37, 516, 276), area("gold"), 5, 13, "gold paint and key light"),
        Check("left rotor", (184, 171, 297, 246), area("ink"), 10, 30, "left disc and arm"),
        Check("right rotor", (450, 166, 574, 252), area("ink"), 13, 35, "right disc and arm"),
        Check("deck luma", (310, 286, 544, 329), luma, 74, 91, "deck exposure"),
        Check("shadow luma", (228, 343, 294, 358), luma, 21, 48, "key direction and shadows"),
    ),
    365: (
        Check("aim beam", (256, 184, 309, 246), area("rust"), 4, 17, "visor to player beam"),
        Check("drop ring", (8, 283, 390, 362), area("orange"), 7, 19, "mark against runway paint"),
    ),
    415: (
        Check("guard", (151, 193, 275, 341), area("cyan"), 10, 27, "powered player and arc"),
        Check("late ring", (0, 280, 409, 358), area("yellow"), 2.2, 7, "late cue and contrast"),
        Check("parcel", (211, 138, 313, 232), area("rust"), 5, 17, "box beside Rivet"),
    ),
    500: (
        Check("rush lane", (163, 218, 429, 344), area("rust"), 11, 25, "rush fill and border"),
        Check("close racks", (236, 64, 465, 170), area("ink"), 21, 43, "close framing"),
    ),
}
FULL_ONLY = {
    1740: (
        Check("spread left", (221, 55, 297, 153), area("ink"), 24, 50, "phase two left hinge"),
        Check("spread right", (360, 58, 478, 170), area("ink"), 24, 50, "phase two right hinge"),
        Check("open centre", (304, 73, 356, 106), area("ink"), 0, 8, "gap between raised racks"),
        Check("slam", (246, 210, 359, 307), area("cyan"), 4, 14, "discharge and player pose"),
    ),
    2480: (
        Check("loose left", (206, 86, 308, 161), area("gold"), 12, 36, "released left bay"),
        Check("loose right", (371, 79, 526, 168), area("gold"), 10, 34, "released right bay"),
        Check("exposed blades", (369, 178, 518, 300), area("ink"), 28, 57, "rotor settling"),
    ),
}


def review(directory: Path, reel: bool) -> dict:
    prefix = "express" if reel else "frame"
    frames = SHARED if reel else {**SHARED, **FULL_ONLY}
    results = {}
    errors = []
    failed = 0
    for frame, checks in frames.items():
        path = directory / f"{prefix}_{frame:04d}.png"
        try:
            image = normalise(path)
        except (OSError, ValueError, Image.DecompressionBombError) as error:
            errors.append(f"{path.name} - {error}")
            continue
        rows = []
        for check in checks:
            value = check.measure(image, check.box)
            passed = check.low <= value <= check.high
            failed += int(not passed)
            rows.append(dict(name=check.name, box=check.box, percent=round(value, 3),
                             low=check.low, high=check.high, passed=passed, inspect=check.inspect))
        results[path.name] = rows
    return dict(directory=str(directory), frames=results, errors=errors, failed=failed,
                passed=not errors and not failed)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path, help="override the capture directory")
    parser.add_argument("--reel", action="store_true", help="check the five comparison shots")
    parser.add_argument("--json", action="store_true", help="show measurements and bounds")
    args = parser.parse_args()
    directory = args.directory or (ROOT / "reel" if args.reel else ROOT)
    result = review(directory, args.reel)
    if args.json:
        print(json.dumps(result, indent=2))
    else:
        print(f"Express Blue  {directory}")
        for name, rows in result["frames"].items():
            failures = [row for row in rows if not row["passed"]]
            print(f"{name}  {len(rows) - len(failures)}/{len(rows)} checks passed")
            for row in failures:
                print(f"  {row['name']} {row['percent']:.2f}% outside "
                      f"[{row['low']}, {row['high']}]%. Inspect {row['inspect']}.")
        for error in result["errors"]:
            print(f"  INPUT {error}")
        print("PASS" if result["passed"] else "FAIL")
    if result["errors"]:
        return 2
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
