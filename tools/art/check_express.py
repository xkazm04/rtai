"""Check Servo's Express Blue captures. See docs/bosses/express_blue.md for calibration.

Use --review after `node tools/dev/boss3d.mjs review` for the event-based pilot.
The numbered full take and --reel modes use the approved captures from 49ba465dd.
"""

import argparse
import json
from pathlib import Path
from typing import Callable, Iterator, NamedTuple, Optional

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[2] / "build" / "servo3d"
REVIEW = ROOT.parent / "boss3d" / "review" / "servo" / "express"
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
    # Include the shaded cardboard on the left courier while excluding the runway.
    "box": lambda r, g, b: r >= 96 and 1.35 * g < r and g < 143 and 0.39 * g < b < 0.9 * g,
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


# The pilot chooses its next move at runtime. Review exports an image per encounter
# event, so changing the length of the fight does not change the required filenames.
ARCHIVE = {
    "opener.png": (
        Check("2D racks", (260, 72, 379, 116), area("ink"), 16, 36, "overhead sprites"),
        Check("2D box", (352, 186, 394, 230), area("gold"), 18, 38, "incoming token"),
        Check("catch rings", (255, 239, 383, 353), area("ink"), 3, 10, "counter timing rings"),
    ),
    "orbit.png": SHARED[235],
    "reveal.png": SHARED[310],
    "tell.png": SHARED[365],
    "drop.png": (
        Check("guard", (151, 193, 275, 341), area("cyan"), 10, 27, "powered player and arc"),
        Check("late ring", (0, 280, 409, 341), area("yellow"), 2, 7, "closing ring and contrast"),
    ),
    "counter.png": (
        Check("return", (274, 77, 334, 126), area("cyan"), 4, 17, "lit parcel by the visor"),
        Check("parry", (133, 213, 330, 340), area("cyan"), 8, 24, "Rivet and the return arc"),
    ),
    "sort_tell.png": (
        Check("box left", (109, 91, 170, 146), area("box"), 7, 22, "left courier load"),
        Check("box middle", (260, 82, 312, 130), area("box"), 14, 33, "central courier load"),
        Check("box right", (467, 127, 539, 192), area("box"), 10, 27, "right courier load"),
        Check("left mark", (136, 195, 244, 292), area("orange"), 6, 18, "left delivery ring"),
        Check("middle mark", (239, 265, 341, 326), area("orange"), 5, 15, "centre ring"),
        Check("right mark", (355, 245, 499, 336), area("orange"), 7, 20, "right delivery ring"),
    ),
    "sort.png": (
        Check("falling box", (271, 202, 324, 257), area("box"), 15, 36, "second delivery"),
        Check("active ring", (196, 239, 372, 326), area("yellow"), 4, 12, "second warning"),
        Check("spent mark", (378, 279, 474, 334), area("orange"), 0, 3, "first ring clearing"),
    ),
    "sweep_tell.png": (
        Check("arc start", (385, 232, 458, 299), area("orange"), 1.8, 6, "leading arc edge"),
        Check("arc end", (180, 198, 246, 319), area("orange"), 5, 14, "trailing arc edge"),
        Check("coiled", (395, 129, 500, 219), area("ink"), 13, 33, "raised leading rotor"),
        Check("bracing", (158, 101, 224, 184), area("ink"), 11, 32, "high counterweight"),
    ),
    "sweep.png": (
        Check("sweep front", (182, 214, 386, 340), area("yellow"), 5, 14, "live arc boundary"),
        Check("blade", (270, 237, 381, 319), area("ink"), 11, 28, "lowered rotor and axle"),
        Check("jump", (263, 162, 326, 222), area("scarlet"), 0.6, 3, "airborne collar"),
        Check("raised disc", (161, 80, 224, 159), area("ink"), 12, 32, "opposite rotor"),
    ),
    "phase.png": (
        Check("cargo", (357, 49, 467, 90), area("rust"), 8, 25, "airborne parcels"),
        Check("rack left", (222, 88, 324, 166), area("ink"), 23, 48, "left rack hinge"),
        Check("rack right", (348, 86, 457, 181), area("ink"), 19, 43, "right rack hinge"),
    ),
    "slam.png": (
        Check("open centre", (295, 70, 366, 125), area("ink"), 0, 8, "gap between raised racks"),
        Check("slam", (246, 210, 359, 307), area("cyan"), 4, 14, "discharge and player pose"),
    ),
    "finish.png": (
        Check("drone left", (107, 152, 162, 214), area("gold"), 8, 24, "left drone falling"),
        Check("drone right", (513, 186, 572, 263), area("gold"), 6, 19, "right drone falling"),
        Check("exposed blades", (369, 178, 518, 300), area("ink"), 17, 40, "rotor settling"),
        Check("loose parcel", (419, 116, 481, 170), area("rust"), 7, 23, "rack ejecting cargo"),
        Check("separation", (303, 69, 374, 130), area("ink"), 0, 6, "gap above the wreck"),
    ),
}


# New defaults read the load, wrist angle and weight transfer. Test the absence of
# forecast shapes in tight regions that avoid the permanent yellow lane paint.
WORKSHOP = {
    **ARCHIVE,
    "opener.png": ARCHIVE["opener.png"][:2] + (
        Check("clear floor", (255, 239, 383, 353), area("ink"), 0, 1.8, "timing aid leaked"),
    ),
    "tell.png": (
        Check("loaded courier", (104, 67, 171, 126), area("box"), 15, 36, "airborne drop load"),
        Check("wings", (90, 57, 195, 91), area("gold"), 4, 14, "courier tilt"),
        Check("bare runway", (28, 287, 389, 341), area("orange"), 0, 4.7, "drop ring leaked"),
    ),
    "drop_tell.png": (
        Check("no countdown", (12, 286, 404, 362), area("yellow"), 0, 1.2, "late ring leaked"),
    ),
    "drop.png": (
        ARCHIVE["drop.png"][0],
        Check("clean impact", (0, 280, 409, 341), area("yellow"), 0, 1, "late ring leaked"),
    ),
    "counter.png": (
        Check("return", (278, 116, 339, 181), area("cyan"), 2, 12, "return cable and parcel"),
        ARCHIVE["counter.png"][1],
    ),
    "sort_tell.png": (
        Check("box left", (169, 158, 218, 213), area("box"), 7, 24, "left courier load"),
        Check("box middle", (269, 151, 318, 212), area("box"), 9, 28, "central courier load"),
        Check("box right", (389, 207, 459, 270), area("box"), 6, 20, "right courier load"),
        Check("bare lane", (355, 265, 500, 336), area("orange"), 0, 2, "sort rings leaked"),
    ),
    "sort.png": (
        Check("helmet clear", (280, 232, 323, 269), area("box"), 0, 4, "parcel masking Rivet"),
        Check("dodge", (280, 232, 323, 269), area("cyan"), 8, 24, "Rivet through the package"),
        Check("spent drone", (515, 200, 634, 270), area("gold"), 4, 16, "first courier leaving"),
        Check("clear lane", (196, 239, 372, 326), area("yellow"), 0, 1.6, "active ring leaked"),
    ),
    "sweep_tell.png": (
        Check("no forecast", (385, 232, 458, 299), area("orange"), 0, 1.5, "sweep arc leaked"),
        Check("lean", (111, 78, 180, 167), area("ink"), 8, 24, "high counterweight"),
        Check("wrist", (403, 168, 470, 235), area("gold"), 5, 16, "low wrist"),
    ),
    "sweep.png": (
        Check("clean deck", (182, 214, 386, 340), area("yellow"), 0, 3, "sweep arc leaked"),
        Check("blade", (270, 237, 381, 319), area("ink"), 21, 39, "low disc"),
        *ARCHIVE["sweep.png"][2:],
    ),
}

TRAINING = {
    "opener.png": (ARCHIVE["opener.png"][2],),
    "tell.png": (Check("aim", (28, 287, 389, 341), area("orange"), 6, 15, "restored ring"),),
    "drop_tell.png": (Check("lock", (12, 286, 404, 362), area("yellow"), 2, 8, "countdown"),),
    "sort_tell.png": (Check("lane", (355, 265, 500, 336), area("orange"), 6, 17, "right ring"),),
    "sort.png": (ARCHIVE["sort.png"][1],),
    "sweep_tell.png": (ARCHIVE["sweep_tell.png"][0],),
    "sweep.png": (ARCHIVE["sweep.png"][0],),
}


def numbered(reel: bool) -> dict[str, tuple[Check, ...]]:
    prefix = "express" if reel else "frame"
    frames = SHARED if reel else {**SHARED, **FULL_ONLY}
    return {f"{prefix}_{frame:04d}.png": checks for frame, checks in frames.items()}


# Animated rigs now export the *unclipped* screen bounds at capture time.
# Older reels have no anchors and continue to use their fixed calibration.
# Relative coordinates select a part within the named bounds. Both the
# landing marker and the flying packages extend outside the parent volume.
MOVING = {
    ("tell.png", "wings"): ("drone_0", (-.12, -.12, 1.12, 1.12)),
    ("counter.png", "return"): ("parcel", (0., 0., 1., 1.)),
    ("sweep.png", "blade"): ("active_tool", (0., 0., 1., 1.)),
    ("phase.png", "cargo"): ("vent_1", (.1, -.39, 1.11, .015)),
    ("finish.png", "drone left"): ("drone_0", (-.25, -.25, 1.25, 1.25)),
    ("drop_tell.png", "lock"): ("target", (.67, -.1, 1.1, .4)),
}


def moving_check(name: str, check: Check, anchors: Optional[dict]) -> Check:
    """Track visible parts across poses without changing the historical reel checks."""
    key = name, check.name
    if anchors is None or key not in MOVING:
        return check
    frame = anchors["frames"][Path(name).stem]
    subject, (u, v, r, s) = MOVING[key]
    if subject == "active_tool":
        subject = "tool_1" if frame["side"] > 0 else "tool_0"
    x, y, a, b = frame["boxes"][subject]
    if not (a > x and b > y and a > 0 and b > 0 and x < 1 and y < 1):
        raise ValueError(f"{subject} missing or outside frame")
    w, h = a - x, b - y
    box = (round(640 * max(0, x + u * w)), round(400 * max(0, y + v * h)),
           round(640 * min(1, x + r * w)), round(400 * min(1, y + s * h)))
    if box[2] - box[0] < 6 or box[3] - box[1] < 6:
        raise ValueError(f"unreadable {subject} bounds")
    if subject == "target":
        # The timed ring is amber. The right edge avoids the player and
        # permanent runway stripe. The old yellow mask mostly counted paint.
        return Check("lock", box, area("orange"), 4.5, 11., "restored landing ring")
    return check._replace(box=box)


def review(directory: Path, reel: bool, workshop: bool = False, training: bool = False) -> dict:
    frames = TRAINING if training else WORKSHOP if workshop else numbered(reel)
    results = {}
    errors = []
    anchors = None
    data = directory / "anchors.json"
    if (workshop or training) and data.exists():
        try:
            anchors = json.loads(data.read_text(encoding="utf-8"))
            if not isinstance(anchors, dict) or not isinstance(anchors.get("frames"), dict):
                raise ValueError("missing frame anchors")
        except (OSError, ValueError) as error:
            errors.append(f"{data.name} - {error}")
    failed = 0
    for name, checks in frames.items():
        path = directory / name
        try:
            image = normalise(path)
        except (OSError, ValueError, Image.DecompressionBombError) as error:
            errors.append(f"{path.name} - {error}")
            continue
        rows = []
        for check in checks:
            try:
                check = moving_check(name, check, anchors)
            except (KeyError, TypeError, ValueError, OverflowError) as error:
                errors.append(f"{name} {check.name} - invalid anchors: {error}")
                continue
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
    parser.add_argument("directory", nargs="?", type=Path, help="folder containing the PNGs")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--reel", action="store_true", help="check the five comparison shots")
    modes.add_argument("--review", action="store_true",
                       help="check event PNGs in build/boss3d/review/servo/express")
    modes.add_argument("--training", action="store_true", help="check the optional training overlay")
    parser.add_argument("--json", action="store_true", help="show measurements and bounds")
    args = parser.parse_args()
    default = REVIEW if args.review else (ROOT / "reel" if args.reel else ROOT)
    if args.training:
        default = REVIEW.parents[2] / 'training/servo/express'
    directory = args.directory or default
    result = review(directory, args.reel, args.review, args.training)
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
