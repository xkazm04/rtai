"""Generate the optional contact tables for the sheets whose boot marks changed.

python tools/art/contact_register.py [--check]
Existing cast registration remains authoritative when --contact-n42 is off.
Coordinates are local to the drawn cell, i.e. after Sprite2D.offset, before mirroring.
"""
import argparse
import hashlib

import numpy as np

from cast_soles import ROOT, VIEW
from contact_pixels import NEW, body_and_sole, foes, strip

TARGET = ROOT / 'project/features/characters'


def emit(cls, sheets):
    lines = [f'class_name {cls}', 'extends RefCounted',
             '## DO NOT EDIT. Regenerate from shipped alpha with tools/art/contact_register.py.',
             '## Per drawing and facing, (sole x, sole y, upper silhouette x, upper silhouette y).']
    for label, src, count in sheets:
        path = 'res://' + src.relative_to(ROOT / 'project').as_posix()
        h, w = strip(path)[0][0].shape
        pivot = np.array([w / 2, h - (24 if count == 3 else 32)])
        lines.extend([f'## SHA-256 {hashlib.sha256(src.read_bytes()).hexdigest()}',
                      f'const {label}: Array[Vector4] = ['])
        for col in range(5):
            for row in range(count):
                foot, upper = body_and_sole(path, col, row)
                marks = np.r_[foot - pivot, upper - pivot]
                line = ', '.join(f'{v:g}' for v in np.round(marks, 2))
                lines.append(f'\tVector4({line}),')
        lines.append(']')
    return '\n'.join(lines) + '\n'


def shoulders():
    """Pose alignment uses one upper-band centroid per facing on the stable walks."""
    lines = ['class_name FoeCardShoulders', 'extends RefCounted',
             '## DO NOT EDIT. Regenerate from shipped alpha with tools/art/contact_register.py.',
             '## Median upper silhouette by facing. The old full-height pivot varies with yaw.']
    for label, file, count in (('PATROL', 'cop_patrol_planted8_armed_walk.png', 8),
                               ('RUN', 'cop_patrol_planted8_armed_run.png', 8),
                               ('RIOT', foes.SHEETS['riot'][2], 8),
                               ('SWAT', foes.SHEETS['swat'][2], 8),
                               ('SWAT_RUN', foes.SHEETS['swat_run'][2], 8),
                               ('CARRIER', 'shield_robot_armed_walk.png', 4)):
        for pitch in (55, 70):
            src = VIEW / f'p{pitch}' / file
            path = 'res://' + src.relative_to(ROOT / 'project').as_posix()
            h, w = strip(path)[0][0].shape
            lines.extend([f'## SHA-256 {hashlib.sha256(src.read_bytes()).hexdigest()}',
                          f'const {label}{pitch}: Array[Vector2] = ['])
            for col in range(5):
                points = [body_and_sole(path, col, row)[1] for row in range(count)]
                u, v = np.median(points, axis=0) - [w / 2, h * 0.875]
                lines.append(f'\tVector2({round(u, 2):g}, {round(v, 2):g}),')
            lines.append(']')
    return '\n'.join(lines) + '\n'


def tables():
    yield TARGET / 'foe_card_shoulders.gd', shoulders()
    for walker in ('contractor', 'gunner'):
        sheets = []
        for suffix, gait in (('', 'WALK'), ('_run', 'RUN')):
            file = foes.SHEETS[walker + suffix][2]
            for pitch in (55, 70):
                sheets.append((f'{gait}{pitch}', VIEW / f'p{pitch}' / file, 8))
        yield TARGET / f'{walker}_soles.gd', emit(f'{walker.title()}Soles', sheets)
    sheets = [(f'{kind.upper()}{pitch}', VIEW / f'p{pitch}' / foes.SHEETS[kind][2], 8)
              for kind in ('thug', 'lancer') for pitch in (55, 70)]
    yield TARGET / 'foe_walk_soles.gd', emit('FoeWalkSoles', sheets)
    sheets = [(kind.upper(), ROOT / f'project/features/combat/foes/art/{kind}.png', 3)
              for kind in NEW]
    yield TARGET / 'new_foe_soles.gd', emit('NewFoeSoles', sheets)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    check = parser.parse_args().check
    for target, body in tables():
        if check:
            if not target.is_file() or target.read_text('utf8') != body:
                raise SystemExit(f'Stale support map: {target.name}')
        else:
            target.write_text(body, encoding='utf8', newline='\n')


if __name__ == '__main__':
    main()
