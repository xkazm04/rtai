"""Distance to the visible weapon in world pixels, at the gauntlet's gun-height plane."""
import json
import math
from functools import lru_cache
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from shapely.geometry import LineString, Point, Polygon

HERE = Path(__file__).resolve().parent
ART = HERE.parents[2] / "project/features/characters/art/view/p70"
MASKS = json.loads((HERE / "cell_masks.json").read_text())


@lru_cache(None)
def cell_pixels(name, frame, cols, rows):
    if name in ("rivet_walk8.png", "rivet_run8.png", "rivet_frames.png"):
        return None  # Regular gait, roll or facing. No drawn strike in these observed frames.
    polygons = MASKS[name][str(frame)]  # Refuse unseen weapon cells until they are annotated.
    with Image.open(ART / name) as sheet:
        width, height = sheet.width // cols, sheet.height // rows
        x, y = (frame % cols) * width, (frame // cols) * height
        cell = sheet.crop((x, y, x + width, y + height)).convert("RGBA")
    region = Image.new("1", cell.size)
    for polygon in polygons:
        ImageDraw.Draw(region).polygon([tuple(p) for p in polygon], fill=1)
    ys, xs = np.nonzero(np.asarray(region) & (np.asarray(cell)[:, :, 3] >= 64))
    return np.column_stack((xs + 0.5, ys + 0.5))


def arc(placement):
    (cx, cy), radius, a0, a1, thickness = placement
    outer, inner = [], []
    for i in range(17):  # RivetSwipeView.STEPS and its _draw taper.
        u = i / 16
        angle = a0 + (a1 - a0) * u
        taper = math.sin(math.pi * u)
        for ring, scale in ((outer, 1 + .04 * taper), (inner, 1 - thickness * taper)):
            ring.append((cx + radius * scale * math.cos(angle), cy + radius * scale * math.sin(angle)))
    return Polygon(outer + inner[::-1]).union(LineString(outer).buffer(1))  # 2 px ink rim.


class DrawnWeapon:
    def __init__(self, layers):
        self.parts = []
        self.pixels = None
        if "cell" in layers:
            self.pixels = cell_pixels(*layers["cell"])
        if self.pixels is not None:
            self.origin = np.array(layers["origin"])
            basis = np.array([layers["x"], layers["y"]]).T
            self.scale = np.linalg.norm(basis[:, 0])
            assert abs(np.linalg.norm(basis[:, 1]) - self.scale) < .001
            self.inverse = np.linalg.inv(basis)
        if "swipe" in layers:
            self.parts.append(arc(layers["swipe"]))
        for band in layers.get("smear", []):
            self.parts.append(Polygon(band))
        if "held" in layers:
            self.parts.append(LineString(layers["held"]))

    def gap(self, pos, radius, lift):
        centre = (np.array(pos) + lift) * 32
        distances = [p.distance(Point(*centre)) for p in self.parts]
        if self.pixels is not None:
            cell_point = self.inverse @ (centre - self.origin)
            delta = self.pixels - cell_point
            distance = math.sqrt(float(np.min(np.einsum("ij,ij->i", delta, delta))))
            distances.append(distance * self.scale)
        return float(min(distances)) / 32 - radius if distances else None
