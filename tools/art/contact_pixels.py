"""Reproject the shipped alpha through the actual card transforms, independent of the solver.

The windows in tools/art/cast_*_soles are the same bottom 5% boot ruler as
tools/film/foot_slide.py. Re-read the pixels so an accidental anchor change
cannot also move the test point. Rows without a registered support are explicit.
"""
from functools import lru_cache
from pathlib import Path
import sys

import numpy as np
from PIL import Image

import cast_door_soles as door
import cast_foe_soles as foes
import cast_patrol_soles as patrol
import cast_thug_soles as thug
import cast_warden_soles as warden
from cast_soles import ROOT, band, bounds

sys.path.insert(0, str(ROOT / "tools" / "film"))
from foot_slide import sole_x

NEW = ('pouncer', 'winch', 'lobber', 'snapper')
SENTRY = 'sentry_turret'
MOBILE = ('patrol_cop', 'contractor', 'robot_thug', 'robot_gunner', 'riot_cop',
          'swat', 'rocket_trooper', 'shield_robot', 'appliance_warden')
SHEETS = {row[2]: key for key, row in foes.SHEETS.items()}


def walking_shoe(mask, name, pitch, col, row):
    """Overrides after overlay inspection. Windows are percentages of opaque width."""
    if name == 'lancer' and pitch == 70:
        # A low prop competes with the boot in front. In the next column, separate
        # the small trailing boot from the hand above and to its left.
        if col == 0 and row in (2, 6):
            return band(mask, (35, 57))
        if col == 1 and row in (3, 7):
            return band(mask, (35, 46))
    # Looking up-right the backwards toe is lower than the planted lead heel.
    # The unmodified lowest-point search would jump two legs in a single stance.
    if col == 3:
        if name == 'thug' and (row in (0, 4) or (pitch == 70 and row in (1, 3))):
            return band(mask, (43, 74))
        if name == 'gunner' and row == 0:
            return band(mask, (58, 83))
        if name == 'contractor' and (row in (0, 4) or (pitch == 70 and row == 1)):
            return band(mask, (52, 86))
    return thug.sole(mask, name, pitch, col, row)


# Windows [left, right) in the 512-texel cell. The bowl hangs below the sole.
# Col 3 row 1 hides the support behind it. Keep the visible raised toe for turn
# comparisons, but never count that pose as grounded.
LOBBER_WINDOWS = (
    # On a stop the hanging rim reaches x=269. Its lower edge sits in the
    # same bottom band as the boot in each of the three middle facings.
    ((285, 351), (272, 308), (273, 312), (274, 319), (113, 207)),
    ((284, 355), (271, 341), (277, 335), (305, 362), (149, 227)),
    ((282, 346), (279, 344), (266, 328), (272, 289), (146, 225)),
)


def new_foot(mask, kind, col, row):
    left, right = LOBBER_WINDOWS[row][col] if kind == 'lobber' else (0, mask.shape[1])
    # Col 3 row 2 shows the lead toe just above the bowl, with the other leg
    # turned sole-first towards the viewer. There is a gap above the rim at y=218.
    end = 219 if (kind, col, row) == ('lobber', 3, 2) else mask.shape[0]
    window = mask[:end, left:right]
    x = left + sole_x(window) + .5
    y = np.flatnonzero(window.any(axis=1))[-1] + .5
    return np.array([x, y])


@lru_cache(None)
def strip(path):
    art = ROOT / 'project' / path.removeprefix('res://')
    if art.name in SHEETS:
        return foes.cells(art)
    if art.name in door.ROWS:
        return door.cells(art)
    with Image.open(art) as src:
        alpha = np.asarray(src.convert('RGBA'))[:, :, 3] > 128
    return [np.vsplit(col, 8) for col in np.hsplit(alpha, 5)]


@lru_cache(None)
def body_and_sole(path, col, row):
    """Body = centroid of the upper silhouette (15..50% of visible height)."""
    mask = strip(path)[col][row]
    _, y0, _, y1 = bounds(mask)
    top = round(y0 + .15 * (y1 - y0))
    bot = round(y0 + .50 * (y1 - y0))
    ys, xs = np.nonzero(mask[top:bot])
    body = np.array([xs.mean() + .5, ys.mean() + top + .5])
    file = Path(path).name
    pitch = 55 if '/p55/' in path else 70
    if file in SHEETS:
        foot = walking_shoe(mask, SHEETS[file], pitch, col, row)
    elif file in door.ROWS:
        foot = door.sole(mask, pitch, col, row, file)
    elif file == warden.STRIP:
        foot = warden.sole(mask, pitch, col, row)
    elif file.startswith('cop_patrol_'):
        gait = 'run' if 'run' in file else 'walk'
        rgba = np.repeat((mask * np.uint8(255))[:, :, None], 4, axis=2)
        foot, _ = patrol.marks(rgba, gait, pitch, col, row)
    elif Path(file).stem in NEW:
        # The two walk cells of the new set have no authored contact metadata.
        # Each held drawing is one support candidate. Report separately.
        foot = new_foot(mask, Path(file).stem, col, row)
    else:
        raise ValueError(f'No support ruler for {path}')
    return foot, body


def source_map(card):
    """Return card-cell origin and basis in viewport pixels for either observer."""
    if 'cell' not in card:  # contact_course, CastFeetFrame has already included the mirror.
        x, y, a, b, c, d = card['xf']
        return np.array([x, y]), np.array([[a, c], [b, d]])
    a, b, c, d, x, y = card['xf']
    off_x, off_y, width, height = card['rect']
    fx, fy = card['flip']
    mat = np.array([[a, c], [b, d]])
    origin = np.array([x, y]) + mat @ [off_x + width * fx, off_y + height * fy]
    return origin, mat * [(-1 if fx else 1), (-1 if fy else 1)]


def camera(frame):
    values = np.asarray(frame['camera']).reshape(3, 2)
    return values[2], values[:2].T


def registered(path):
    file = Path(path).name
    return (file in SHEETS or file in door.ROWS or file == warden.STRIP or
            file.startswith('cop_patrol_planted8_') or Path(file).stem in NEW)


def point(frame, actor):
    """Trace without camera translation. The 2D pitch projection is retained."""
    kind = actor['kind']
    card = actor.get('card')
    if not card or kind not in (*MOBILE, *NEW, SENTRY):
        return None
    path = card['path']
    if kind != SENTRY and not registered(path):
        return None
    if 'cell' in card:
        col, row = card['cell']
        flip = card['flip'][0]
    else:
        col, row = card['col'], card['row']
        flip = actor['flip']
    if kind in NEW and row > 2:
        return None
    offset, projection = camera(frame)
    root = projection @ (np.array(actor['pos']) * frame.get('ppm', 32))
    origin, axes = source_map(card)
    if kind == SENTRY:
        # The centre of the front lip, using the separate non-mirrored apron if available.
        if 'apron' in actor:
            start, apron = source_map(actor['apron'])
            base = start + apron @ [128, 5]
        else:
            base = origin + axes @ [128, 219]
        foot = base - offset
        body = origin + axes @ [128, 141] - offset
        phase, half, leg = 0, 1, 0
    else:
        sole, centre = body_and_sole(path, col, row)
        foot = origin + axes @ sole - offset
        body = origin + axes @ centre - offset
        half = 1 if kind in NEW else (door.ROWS.get(Path(path).name, 8) // 2)
        phase, leg = row % half, row // half
    # These three cells hide the grounded leg. The clipped edge stays in the turn
    # series as an explicit worst case. It cannot certify a complete stance.
    hidden = ((kind, col, row) == ('lobber', 3, 1) or
              (kind == 'contractor' and '_run' not in path and col == 1
               and row == (3 if '/p55/' in path else 7)))
    flight = ('_run' in path and phase == half - 1) or hidden
    return dict(kind=kind, id=actor['id'], tick=frame['tick'], section=frame.get('shot', 'live'),
                frame=frame.get('frame', frame['tick']), local=frame.get('local'), root=root,
                card=path, col=col, row=row, flip=flip, leg=leg, phase=phase, half=half,
                flight=flight, hidden=hidden, foot=foot, body=body, screen=foot + offset,
                body_screen=body + offset, pos=np.array(actor['pos']), cut=frame.get('cut', False))
