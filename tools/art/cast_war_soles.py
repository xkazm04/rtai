"""Register the load-bearing pad in every drawing of the pile-driver walks (FOUR: 4 rows, EIGHT: 8 rows).

The legacy four-drawing sheet uses its lowest band. On the n36 eight-drawing walk each
pad supports four drawings. The guides locate its visible lower rim when the swing pad
crosses in front. Mark the ink in the shipped cell before projecting the game transform.

usage: python tools/art/cast_war_soles.py [--walk FOUR|EIGHT] [--review]
"""
import argparse
import hashlib
from statistics import mean

import numpy as np
from PIL import Image, ImageDraw

from cast_soles import ROOT, VIEW, band, body_point

NAME = 'war_machine_armed_walk.png'
EIGHT = 'war_machine_planted8_armed_walk.png'
ROWS = {NAME: 4, EIGHT: 8}
# The eight ships since n30 (owner's n29 pick: held-foot jump 9.93-10.74 px against the four's 11.78-16.82).
WALK = 'EIGHT'
# Sheet px to metres: FoeWarCardView draws BODY_PX 200 as HEIGHT_M 2.6 x body_scale 0.84.
M_PER_PX = 2.6 * 0.84 / 200
OUT = ROOT / 'project/features/characters/cast_war_anchors.gd'


# Lower-rim search centres in the 288 px cells. Each row follows one physical pad.
PAD_GUIDES = {
    70: [
        [(112, 277), (112, 259), (112, 241), (112, 223), (175, 277), (175, 259), (175, 241), (175, 223)],
        [(143, 273), (129, 260), (116, 248), (102, 235), (207, 265), (193, 252), (180, 240), (166, 227)],
        [(189, 259), (170, 259), (151, 259), (131, 259), (120, 247), (100, 247), (81, 247), (62, 247)],
        [(204, 236), (190, 249), (177, 261), (163, 274), (125, 228), (112, 241), (98, 253), (85, 266)],
        [(175, 223), (175, 241), (175, 259), (175, 277), (109, 223), (109, 241), (109, 259), (109, 277)],
    ],
    55: [
        [(107, 274), (107, 258), (107, 242), (107, 226), (183, 274), (183, 258), (183, 242), (183, 226)],
        [(139, 271), (125, 260), (112, 248), (98, 237), (210, 263), (197, 252), (183, 240), (169, 229)],
        [(194, 259), (175, 259), (156, 259), (137, 259), (120, 247), (101, 247), (82, 247), (62, 247)],
        [(204, 238), (190, 249), (176, 261), (163, 272), (131, 230), (118, 241), (104, 253), (90, 264)],
        [(179, 226), (179, 242), (179, 258), (179, 274), (108, 226), (108, 242), (108, 258), (108, 274)],
    ],
}


def cells(path):
    alpha = np.asarray(Image.open(path))[:, :, 3] > 128
    return [np.vsplit(strip, ROWS[path.name]) for strip in np.hsplit(alpha, 5)]


def sole(mask, pitch, col, row, name=NAME):
    if name != EIGHT:
        return band(mask)
    x, y = PAD_GUIDES[pitch][col][row]
    edge = mask & ~np.roll(mask, -1, axis=0)
    ys, xs = np.nonzero(edge[y-5:y+6, x-18:x+19])
    if not len(xs):
        raise ValueError(f'no visible pad at p{pitch}, column {col}, row {row}')
    nearest = np.argmin((ys-5)**2 + (xs-18)**2)
    rim = np.abs(ys-ys[nearest]) <= 2
    low = ys[rim].max()
    arc = xs[rim & (ys >= low-1)]
    return np.array([x-18+(arc.min()+arc.max()+1)/2, y-5+low+.5])


def table(pitch, lines, name, const):
    path = VIEW / f'p{pitch}' / name
    lines += [f'## p{pitch} SHA-256 ' + hashlib.sha256(path.read_bytes()).hexdigest(),
              f'const {const}{pitch}: Array[Vector4] = [']
    offsets = []
    for col, strip in enumerate(cells(path)):
        row_offsets = []
        for row, mask in enumerate(strip):
            foot, body = sole(mask, pitch, col, row, name), body_point(mask)
            row_offsets.append(foot[0])
            pivot = np.array([mask.shape[1] / 2, 264.0])
            x, y = foot - pivot
            u, v = body - pivot
            lines.append(f'\tVector4({x:g}, {y:g}, {u:g}, {v:g}),')
        if col == 2:
            offsets = row_offsets
    lines.append(']')
    return offsets


def review(pitch):
    """Every drawing of the eight with its registered pad (red ring), for the window check."""
    path = VIEW / f'p{pitch}' / EIGHT
    image = Image.open(path).convert('RGBA')
    cw, ch = image.width // 5, image.height // 8
    out = Image.new('RGB', (8 * (cw + 4), 5 * (ch + 4)), '#808080')
    draw = ImageDraw.Draw(out)
    for col, strip in enumerate(cells(path)):
        for row, mask in enumerate(strip):
            left, top = row * (cw + 4), col * (ch + 4)
            tile = image.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch))
            out.paste(tile, (left, top), tile)
            fx, fy = sole(mask, pitch, col, row, EIGHT)
            draw.ellipse((left + fx - 4, top + fy - 4, left + fx + 4, top + fy + 4), outline='#ff2020', width=2)
            draw.text((left + 3, top + 2), str(row + 1), fill='#ffffff')
    dest = ROOT / 'build/look/n29-war8' / f'soles_{pitch}.png'
    dest.parent.mkdir(parents=True, exist_ok=True)
    out.save(dest)


def main(walk):
    lines = ['class_name CastWarAnchors', 'extends RefCounted',
             '## DO NOT EDIT. Generated from shipped alpha by tools/art/cast_war_soles.py.',
             '## Vector4(sole x, sole y, body x, body y) per facing x drawing, px from the cell\'s',
             '## centre on the foot line (FoeWarCardView.BASE_PX), before the view\'s mirror.',
             f'const EIGHT: String = "{EIGHT}"', f'const FOUR: String = "{NAME}"',
             '## The shipped walk (n30: the eight); FOUR = the n28 four (regenerate with --walk).',
             f'const WALK: String = {walk}', 'const SHEET: String = WALK']
    for name, const in ((NAME, 'FOUR'), (EIGHT, 'EIGHT')):
        steps = []
        for pitch in (70, 55):
            offsets = table(pitch, lines, name, const)
            span = ROWS[name] // 2 - 1
            for start in range(0, ROWS[name], ROWS[name] // 2):
                steps.append(abs(offsets[start + span] - offsets[start]) * M_PER_PX / span)
        print(const, 'metres per drawing', [round(x, 4) for x in steps], 'mean', round(mean(steps), 4))
        if name == NAME:
            lines.append('const FOUR_STEP_M: float = StreetQuestCards.STRIDE_M / 4.0')
        else:
            lines.append(f'const EIGHT_STEP_M: float = {mean(steps):.4f}')
    lines += ['const FOUR_ROWS: int = 4', 'const EIGHT_ROWS: int = 8',
              '## Derived from WALK alone: switching the walk is the one WALK value (n29-11).',
              'const WALK70: Array[Vector4] = EIGHT70 if WALK == EIGHT else FOUR70',
              'const WALK55: Array[Vector4] = EIGHT55 if WALK == EIGHT else FOUR55',
              'const WALK_STEP_M: float = EIGHT_STEP_M if WALK == EIGHT else FOUR_STEP_M',
              'const WALK_ROWS: int = EIGHT_ROWS if WALK == EIGHT else FOUR_ROWS']
    OUT.write_text('\n'.join(lines) + '\n', encoding='utf-8', newline='\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--walk', choices=('FOUR', 'EIGHT'), default=WALK)
    parser.add_argument('--review', action='store_true')
    args = parser.parse_args()
    if args.review:
        for tilt in (70, 55):
            review(tilt)
    else:
        main(args.walk)
