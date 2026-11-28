"""Measure the support shoe on the encoded SE/NE film, in 32 px/m units.

python tools/art/cast_diag_bootslide.py TAKE.mp4 TAKE.cam.json SHEET.png OUT.json
Use --offset N for a clip trimmed N source frames in, --start/--end for the
inclusive range of source frames to score, and --strip FILE for a marked cycle.
Requires OpenCV, NumPy and Pillow. No runtime anchor table is used.
"""

import argparse
import hashlib
import itertools
import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw


# Identify a patch of the load-bearing boot in each source drawing. These seeds
# label the shoe through crossings and occlusion. Its measured screen position
# comes from matching the textured patch on the video, including between redraws.
B33 = "53d523e26964930bb6cca946c2c1f9f17a6929bd0984fab979761f9c2683331b"
OLD = "c95fd0dac5ae093f68fd262b22121005e3377fc8d16dd0d3dff88fc55e0fa052"
SHOES = {
    B33: {
        1: [
            (146, 224),
            (134, 209),
            (127, 197),
            (106, 183),
            (142, 232),
            (116, 226),
            (107, 208),
            (101, 189),
        ],
        3: [
            (124, 190),
            (111, 210),
            (88, 216),
            (82, 226),
            (122, 186),
            (114, 202),
            (88, 204),
            (82, 216),
        ],
    },
    OLD: {
        1: [
            (131, 224),
            (130, 224),
            (116, 224),
            (94, 177),
            (130, 223),
            (136, 224),
            (110, 213),
            (99, 190),
        ],
        3: [
            (122, 191),
            (107, 220),
            (125, 192),
            (86, 224),
            (131, 198),
            (106, 221),
            (98, 225),
            (80, 223),
        ],
    },
}


def labelled_boot(cell, seed):
    # Label the connected leather island, independent of the runtime sole table.
    # Include a narrow border to distinguish the dark sole edge from the ground.
    rgb = cell[:, :, :3].astype(float)
    peak, low = rgb.max(axis=2), rgb.min(axis=2)
    dark = (cell[:, :, 3] > 128) & (peak < 140) & ((peak - low) < 0.28 * peak)
    kernel = np.ones((3, 3), dtype=np.uint8)
    opened = cv2.morphologyEx(dark.astype(np.uint8), cv2.MORPH_OPEN, kernel)
    _, labels = cv2.connectedComponents(opened)
    ys, xs = np.nonzero(opened)
    nearest = np.argmin((xs - seed[0]) ** 2 + (ys - seed[1] + 3) ** 2)
    blob = (labels == labels[ys[nearest], xs[nearest]]).astype(np.uint8)
    ys, xs = np.nonzero(blob)
    toes = xs[ys >= ys.max() - 2]
    point = np.array([(toes.min() + toes.max() + 1) / 2, ys.max() + 0.5])
    return point, cv2.dilate(blob, kernel, iterations=3)


def match_boot(frame, cell, descriptor, xf, previous, redraw):
    # Render only the reference patch at the frame's sampling scale and shear.
    # The scene transform predicts a search area. Registration against the movie
    # supplies the displacement; the last match carries the blob across frames.
    seed, blob = descriptor
    basis = np.asarray(xf[2:]).reshape(2, 2).T
    expected = np.asarray(xf[:2]) + basis @ seed
    radius = 14
    matrix = np.column_stack((basis, [radius, radius] - basis @ seed))
    ref = cv2.warpAffine(cell, matrix, (29, 29), flags=cv2.INTER_LINEAR)
    # Keep the shoe and the adjacent ankle, excluding background/shadow and
    # neighbouring footwear. Substantial texture is needed for an occluded shoe.
    mask = np.zeros(ref.shape[:2], np.uint8)
    mask[: radius + 3, 4:-4] = ref[: radius + 3, 4:-4, 3] > 200
    mask &= cv2.warpAffine(blob, matrix, (29, 29), flags=cv2.INTER_NEAREST)
    # At touchdown acquire the labelled shoe. While it bears weight, search
    # from its previous observed ground position, even if the ankle crosses
    # the centre line. A redraw can move a formerly gliding toe much farther.
    guess = np.rint(expected if previous is None else previous).astype(int)
    size = radius + (42 if redraw and previous is not None else 7)
    x, y = guess - size
    patch = frame[y : y + 2 * size + 1, x : x + 2 * size + 1]
    score = cv2.matchTemplate(patch, ref[:, :, :3], cv2.TM_CCOEFF_NORMED, mask=mask)
    score[~np.isfinite(score)] = -1
    # Limit to the visible labelled blob if similar leather/holster texture
    # repeats elsewhere in the search. Its transform is a coarse identity
    # guard; the peak within the guard comes solely from encoded pixels.
    py, px = np.indices(score.shape)
    allowed = (px + x + radius - expected[0]) ** 2 + (py + y + radius - expected[1]) ** 2 < 8**2
    score[~allowed] = -1
    _, confidence, _, pos = cv2.minMaxLoc(score)
    # Subpixel peak from the two neighbouring correlations on each axis.
    peak = np.asarray(pos, dtype=float)
    for i, line in enumerate([score[pos[1]], score[:, pos[0]]]):
        k = pos[i]
        if 0 < k < len(line) - 1:
            a, b, c = map(float, line[k - 1 : k + 2])
            if 2 * b > a + c:
                peak[i] += np.clip((c - a) / (2 * (2 * b - a - c)), -0.5, 0.5)
    found = [x + radius, y + radius] + peak
    return found, confidence, found - expected


def cap_top(frame, cell, xf):
    ys, xs = np.where(cell[:, :, 3] > 128)
    y = ys.min()
    src = [(xs[ys == y].min() + xs[ys == y].max()) / 2, y]
    p = np.asarray(xf[:2]) + np.asarray(xf[2:]).reshape(2, 2).T @ src
    x, y = np.rint(p).astype(int)
    patch = frame[y - 6 : y + 8, x - 12 : x + 13].astype(int)
    navy = patch[:, :, 0] - patch[:, :, 2] > 12  # BGR
    rows = np.flatnonzero(navy.sum(axis=1) >= 3)
    if not len(rows):
        raise ValueError(f"no cap at {x},{y}")
    return int(y - 6 + rows[0])


def mark_drawing(frame, boot, disc, n, row):
    x, y = np.rint(disc).astype(int)
    crop = Image.fromarray(frame[y - 115 : y + 32, x - 72 : x + 72, ::-1])
    crop = crop.resize((288, 294), Image.Resampling.NEAREST)
    draw = ImageDraw.Draw(crop)
    bx, by = (boot - [x - 72, y - 115]) * 2
    draw.ellipse((bx - 5, by - 5, bx + 5, by + 5), outline="yellow", width=1)
    draw.text((4, 3), f"{n} / drawing {row + 1}", fill="white")
    return crop


def measure(video, cam, sheet, offset, start, end, strip):
    digest = hashlib.sha256(sheet.read_bytes()).hexdigest()
    seeds = SHOES[digest]
    atlas = cv2.imread(str(sheet), cv2.IMREAD_UNCHANGED)
    log = {r[0]: r[1:] for r in json.loads(cam.read_text())}
    first, last = min(log), max(log)
    # Horizontal camera travel is unforeshortened on these 3.2 m/s diagonal takes.
    ppm = abs(log[last][0] - log[first][0]) * 60 * np.sqrt(2) / ((last - first) * 3.2)
    if abs(ppm - 64) > 1:
        raise ValueError(f"expected the 64 px/m diagonal take, measured {ppm:.1f}")
    v = cv2.VideoCapture(str(video))
    records, pictures = [], {}
    previous = None
    descriptors = {}
    for fi in range(int(v.get(cv2.CAP_PROP_FRAME_COUNT))):
        ok, frame = v.read()
        if not ok:
            raise ValueError(f"failed to decode movie frame {fi}")
        n = fi + offset
        if n > end:
            break
        if n < start or n not in log:
            continue
        dx, dy, sample, disc = log[n]
        card = sample["card"]
        c, r = card["col"], card["row"]
        cell = atlas[r * 256 : (r + 1) * 256, c * 240 : (c + 1) * 240]
        redraw = not records or r != records[-1]["row"]
        if records and r // 4 == records[-1]["row"] // 4:
            previous = np.asarray(records[-1]["ground"]) - [dx, dy]
        else:
            previous = None
        if (c, r) not in descriptors:
            descriptors[c, r] = labelled_boot(cell, seeds[c][r])
        boot, confidence, residual = match_boot(
            frame, cell, descriptors[c, r], card["xf"], previous, redraw
        )
        if confidence < 0.55 or np.linalg.norm(residual) > 6:
            raise ValueError(f"boot match failed at source frame {n}: {confidence:.3f}, {residual}")
        head = cap_top(frame, cell, card["xf"]) - disc[1]
        ground = boot + [dx, dy]
        records.append(
            dict(
                n=n,
                row=r,
                col=c,
                ground=ground.tolist(),
                shift=[dx, dy],
                boot=boot.tolist(),
                head=head,
                disc=np.linalg.norm(boot - disc),
                confidence=confidence,
            )
        )
        if strip and r not in pictures:
            pictures[r] = mark_drawing(frame, boot, disc, n, r)
    v.release()
    if strip:
        img = Image.new("RGB", (4 * 288, 2 * 294))
        for r, pic in pictures.items():
            img.paste(pic, ((r % 4) * 288, (r // 4) * 294))
        img.save(strip)
    return stance_summary(records, log)


def stance_summary(records, log):
    if not records:
        raise ValueError("no matching video and camera frames")
    shift = np.asarray(records[-1]["shift"]) - records[0]["shift"]
    axis = shift / np.linalg.norm(shift)
    stances = []
    for _, group in itertools.groupby(records, key=lambda p: p["row"] // 4):
        group = list(group)
        # Score only complete stances, including every held frame of draws 1..4.
        first, last = group[0]["n"], group[-1]["n"]
        if (
            first - 1 not in log
            or last + 1 not in log
            or log[first - 1][2]["card"]["row"] // 4 == group[0]["row"] // 4
            or log[last + 1][2]["card"]["row"] // 4 == group[-1]["row"] // 4
        ):
            continue
        if len(set(p["row"] for p in group)) != 4 or len(group) != last - first + 1:
            raise ValueError(f"incomplete stance at frames {first}..{last}")
        t = np.arange(len(group))
        travel = np.array([p["ground"] for p in group]) @ axis / 2
        stances.append(
            dict(
                frames=[group[0]["n"], group[-1]["n"]],
                drawing=group[0]["row"] + 1,
                slide=abs(np.polyfit(t, travel, 1)[0]) * t[-1],
                spread=np.ptp(travel),
                head=np.ptp([p["head"] for p in group]) / 2,
                disc=max(p["disc"] for p in group) / 2,
            )
        )
    return dict(
        stances=stances,
        head=np.ptp([p["head"] for p in records]) / 2,
        disc=max(p["disc"] for p in records) / 2,
        confidence=min(p["confidence"] for p in records),
        axis=axis.tolist(),
        frames=[records[0]["n"], records[-1]["n"]],
    )


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    for key in ("video", "cam", "sheet", "out"):
        p.add_argument(key, type=Path)
    p.add_argument("--offset", type=int, default=0)
    p.add_argument("--start", type=int, default=51)
    p.add_argument("--end", type=int, default=10**9)
    p.add_argument("--strip", type=Path)
    a = p.parse_args()
    out = measure(a.video, a.cam, a.sheet, a.offset, a.start, a.end, a.strip)
    a.out.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    print(
        "stances",
        len(out["stances"]),
        "max slide/spread/head/disc",
        *[
            round(x, 2)
            for x in (
                max(s["slide"] for s in out["stances"]),
                max(s["spread"] for s in out["stances"]),
                out["head"],
                out["disc"],
            )
        ],
        "min match",
        round(out["confidence"], 3),
    )
