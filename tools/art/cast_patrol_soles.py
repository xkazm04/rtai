"""Measured patrol registration. Windows identify a shoe in the shipped artwork.

Columns are down, down-right, right, up-right and up. Four and eight show the trailing
toe in the walk. The run is airborne at those two drawings and has no planted point.
"""
import hashlib
from statistics import mean

import cv2
import numpy as np
from PIL import Image

from cast_soles import ROOT, VIEW, band, body_point

# Percent of opaque width. Use the bottom shoe unless both projections overlap.
FULL = (0, 100)
WINDOWS = {
    ('walk', 70): [
        # n32-g09: S and N redrawn with a planted forward step (g07): the window is the
        # support boot of each stance (S right then left, N left then right), not the lowest.
        [(52,100),(50,100),(51,100),(51,100),(0,48),(0,48),(0,48),(0,46)],
        [FULL, FULL, FULL, (5,29), FULL, FULL, FULL, (8,33)],
        [(32,73),(16,56),(15,56),(2,27),(36,75),(16,59),(10,41),(1,25)],
        [(40,80),(24,60),(35,75),(0,27),(45,82),(21,55),(2,38),(0,30)],
        [(14,46),(12,44),(13,45),(12,44),(58,89),(56,87),(56,87),(59,89)],
    ],
    ('walk', 55): [
        [FULL,FULL,FULL,(15,45),FULL,FULL,FULL,(43,70)],
        [FULL,FULL,FULL,(12,39),FULL,FULL,FULL,(6,31)],
        [(52,88),(33,71),(3,39),(0,24),(56,89),(39,74),(3,40),(0,27)],
        [(38,74),(28,63),(33,72),(0,32),(43,80),(28,62),(30,60),(0,32)],
        [FULL,FULL,FULL,(18,50),FULL,FULL,FULL,(45,76)],
    ],
    ('run', 70): [
        [FULL]*8,[FULL,FULL,(3,36),FULL,FULL,FULL,(2,35),FULL],
        [(37,72),(17,54),(0,22),FULL,(42,75),(17,60),(0,31),FULL],
        [FULL]*8,[FULL]*8,
    ],
    ('run', 55): [
        [FULL]*8,[(60,99),FULL,(0,23),FULL,(57,99),FULL,(0,26),FULL],
        [(64,96),(20,60),(0,22),FULL,(67,99),(8,47),(0,23),FULL],
        [FULL]*8,[FULL]*8,
    ],
}


# n32-g09: the redrawn S and N walk columns step, so the lowest boot (and with it 30 % of the
# alpha height) moves 30 cell px a stance. Their body point stands 30 % from the cap top to the foot line.
CAP_TO_FOOT = {('walk', 70): (0, 4)}
FOOT_Y = 224


def cap_body_point(mask):
    top = int(np.flatnonzero(mask.any(axis=1))[0])
    height = top + round((FOOT_Y-top-1)*.30)
    xs = np.flatnonzero(mask[height])
    return np.array([(xs[0]+xs[-1]+1)/2, height+.5])


def cap_point(mask):
    top = np.flatnonzero(mask.any(axis=1))[0]
    xs = np.flatnonzero(mask[top])
    return np.array([(xs[0]+xs[-1]+1)/2, top+.5])


# Search windows follow the supporting shoe through the crossing. Alpha alone cannot
# distinguish the boot from the trouser leg or from the other boot behind it.
DIAGONAL_WINDOWS = {
    1: [(146,224),(134,209),(127,197),(106,183),(142,232),(116,226),(107,208),(101,189)],
    3: [(124,190),(111,210),(88,216),(82,226),(122,186),(114,202),(88,204),(82,216)],
}


def diagonal_sole(cell, col, row):
    x, y = DIAGONAL_WINDOWS[col][row]
    # The toe may touch a trouser or the other shoe. Select its leather blob
    # from the intact drawing before reading the centre of its lowest band.
    rgb = cell[:, :, :3].astype(float)
    peak = rgb.max(axis=2)
    leather = ((cell[:, :, 3] > 128) & (peak < 140.25)
               & (peak - rgb.min(axis=2) < .28 * peak))
    opened = cv2.morphologyEx(leather.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    _, labels = cv2.connectedComponents(opened)
    ys, xs = np.nonzero(opened)
    nearest = np.argmin((xs-x)**2 + (ys-(y-3))**2)
    by, bx = np.where(labels == labels[ys[nearest], xs[nearest]])
    band_x = bx[by >= by.max()-2]
    return np.array([(band_x.min()+band_x.max()+1)/2, by.max()+.5])


def marks(cell, gait, pitch, col, row):
    mask = cell[:, :, 3] > 128
    if (gait, pitch) == ('walk', 70) and col in DIAGONAL_WINDOWS:
        return diagonal_sole(cell, col, row), cap_point(mask)
    sole = band(mask, WINDOWS[gait, pitch][col][row])
    steps = col in CAP_TO_FOOT.get((gait, pitch), ())
    return sole, cap_body_point(mask) if steps else body_point(mask)


def measure(path, gait, pitch):
    with Image.open(path) as im:
        rgba = np.asarray(im.convert('RGBA'))
    h, w = rgba.shape[0]//8, rgba.shape[1]//5
    return [[marks(rgba[r*h:(r+1)*h, c*w:(c+1)*w], gait, pitch, c, r)
             for r in range(8)] for c in range(5)]


def measure_step(tables):
    # Profile has no pitch foreshortening along travel. Fit one metre interval to
    # the four contact-to-passing displacements, after the rig's body-height scale.
    steps = []
    for pitch, grid in tables.items():
        metres_per_texel = {70: 1.7*1.12/192, 55: 2.0*1.08/192}[pitch]
        for row in (0,4):
            starts, ends = grid[2][row], grid[2][row+2]
            delta = (ends[1]-ends[0]) - (starts[1]-starts[0])
            steps.append(float(delta[0]) * metres_per_texel / 2)
    return mean(steps)


def generate():
    lines = ['class_name StreetPatrolAnchors', 'extends RefCounted',
             '## DO NOT EDIT. Measured from shipped art by tools/art/cast_patrol_soles.py.']
    for gait in ('walk','run'):
        tables = {}
        for pitch in (70,55):
            path = VIEW/f'p{pitch}/cop_patrol_planted8_armed_{gait}.png'
            grid = measure(path, gait, pitch)
            tables[pitch] = grid
            lines += [f'## {path.name} p{pitch} SHA-256', '## '+hashlib.sha256(path.read_bytes()).hexdigest(),
                      f'const {gait.upper()}{pitch}: Array[Vector4] = [']
            for col in grid:
                for sole, body in col:
                    # Coordinates relative to the card pivot at half width and 7/8 height.
                    sole = sole - [120, 224]
                    body = body - [120, 224]
                    lines.append(f'\tVector4({sole[0]:g}, {sole[1]:g}, {body[0]:g}, {body[1]:g}),')
            lines.append(']')
        step = measure_step(tables)
        print(gait, 'mean contact-to-passing profile advance per drawing, metres:', step)
        lines.append(f'const {gait.upper()}_M: float = {step:.4f}')
    (ROOT/'project/features/characters/street_patrol_anchors.gd').write_text(
        '\n'.join(lines)+'\n', encoding='utf-8', newline='\n')


if __name__ == '__main__':
    generate()
