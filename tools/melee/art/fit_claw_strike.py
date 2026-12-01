"""Fit the two n35 Codex claw masters to the shipped p70 strike grid.

Usage: python fit_claw_strike.py <original sheet> <claw-five.png> <strike225.png> <output>
The masters and original prompts are in gtai-masters/n35/claw/source/.
"""
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.spatial import cKDTree

WIDTH, HEIGHT = 244, 231
# Sheet row/column, wrist, forearm direction, distal length multiplier,
# helmet contour limit, and the region containing the original raised claw.
RAISED = [
    (5, 0, (171, 83), (.75, -.66), .68, 168,
     [(166, 0), (243, 0), (243, 117), (176, 117), (161, 96), (164, 80), (168, 70)]),
    (6, 0, (165, 89), (.79, -.61), .65, 156,
     [(160, 0), (243, 0), (243, 116), (166, 116), (149, 101), (155, 78)]),
    (7, 0, (158, 94), (.62, -.78), .64, 149,
     [(151, 0), (243, 0), (243, 126), (159, 113), (145, 98), (150, 77)]),
    (4, 1, (161, 83), (.50, -.866), .65, 159,
     [(154, 0), (243, 0), (243, 111), (160, 111), (151, 96), (155, 75)]),
]


def keyed_image(path):
    rgb = np.asarray(Image.open(path).convert("RGB"), dtype=np.int16)
    brightness = rgb.mean(axis=2)
    gray = (np.ptp(rgb, axis=2) < 19) & (brightness > 78) & (brightness < 147)
    labels, _ = ndimage.label(~gray, structure=np.ones((3, 3)))
    active = (labels != 0) & (np.bincount(labels.ravel())[labels] > 1000)
    rgba = np.dstack((rgb, active * 255)).astype(np.uint8)
    rgba[~active] = 0
    return Image.fromarray(rgba)


def resample(image, coordinates):
    # Premultiplication keeps gray from bleeding into antialiased ink.
    channels = np.array(image.convert("RGBa")).transpose(2, 0, 1)
    result = np.stack([ndimage.map_coordinates(c, coordinates, order=1) for c in channels], axis=-1)
    return Image.fromarray(result, "RGBa").convert("RGBA")


def polygon_mask(points):
    mask = Image.new("L", (WIDTH, HEIGHT))
    ImageDraw.Draw(mask).polygon(points, fill=255)
    return mask


def pack(cell, donor, region):
    palette = np.unique(cell.reshape(-1, 4), axis=0)
    pixels = np.asarray(donor)
    visible = region & (pixels[:, :, 3] > 2)
    nearest = cKDTree(palette.astype(float)).query(pixels[visible].astype(float))[1]
    cell[region] = 0
    cell[visible] = palette[nearest]

    # Keep the contour fringe, remove disconnected ink and matte specks.
    labels, _ = ndimage.label(cell[:, :, 3] >= 64, structure=np.ones((3, 3)))
    figure = 1 + np.argmax(np.bincount(labels.ravel())[1:])
    outside = ndimage.distance_transform_edt(labels != figure) > 2.0
    cell[outside & ndimage.binary_dilation(region, iterations=2)] = 0


def fit_raised(cell, donor, spec):
    _, _, wrist, direction, scale, helmet_edge, polygon = spec
    y, x = np.indices((HEIGHT, WIDTH), dtype=float)
    dx, dy = direction
    distal = np.maximum((x - wrist[0]) * dx + (y - wrist[1]) * dy, 0)
    shift = distal * (1 / scale - 1)
    shortened = resample(donor, (y + dy * shift, x + dx * shift))
    region = np.array(polygon_mask(polygon)) > 0
    for row in range(72):
        # The raised jaw passes behind the helmet. Keep the original ink to
        # the first transparent pixel along the forehead, up to its outer edge.
        gaps = np.flatnonzero(cell[row, 120:, 3] < 12)
        if cell[row, 120, 3] > 12 and gaps.size:
            region[row, :min(121 + gaps[0], helmet_edge)] = False
    pack(cell, shortened, region)


def active_strike(path):
    master = keyed_image(path)
    punch = master.crop(master.getbbox()).resize((169, 146), Image.Resampling.LANCZOS)
    pose = Image.new("RGBA", (WIDTH, HEIGHT))
    pose.paste(punch, (26, 36))  # seats the planted left boot at its original sole line

    # Move the jaws rigidly up-left, extending the wrist between them and the cuff.
    mask = polygon_mask([(0, 96), (60, 100), (64, 112), (68, 114), (71, 117), (79, 124),
                         (88, 128), (89, 139), (81, 140), (74, 143), (0, 154)])
    arm = Image.new("RGBA", pose.size)
    arm.paste(pose, (0, 0), mask)
    pose.paste(0, (0, 0, WIDTH, HEIGHT), mask)
    y, x = np.indices((HEIGHT, WIDTH), dtype=float)
    weight = np.clip((86 - x) / (86 - 37), 0, 1)
    pose.alpha_composite(resample(arm, (y + 14 * weight, x + 19 * weight)))
    return pose


def fit(source, group_path, strike_path, output):
    sheet = np.array(Image.open(source).convert("RGBA"))
    if sheet.shape != (8 * HEIGHT, 3 * WIDTH, 4):
        raise ValueError("expected the p70 three-column, eight-facing claw sheet")
    group = keyed_image(group_path).resize((3 * WIDTH, 2 * HEIGHT), Image.Resampling.LANCZOS)
    for index, spec in enumerate(RAISED):
        row, column = spec[:2]
        x, y = index % 3 * WIDTH, index // 3 * HEIGHT
        cell = sheet[row * HEIGHT:(row + 1) * HEIGHT, column * WIDTH:(column + 1) * WIDTH]
        fit_raised(cell, group.crop((x, y, x + WIDTH, y + HEIGHT)), spec)
    pack(sheet[7 * HEIGHT:, WIDTH:2 * WIDTH], active_strike(strike_path), np.ones((HEIGHT, WIDTH), bool))
    Image.fromarray(sheet).save(output, optimize=True)


if __name__ == "__main__":
    fit(*sys.argv[1:])
