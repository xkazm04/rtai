"""n39 foes: the paint job of a packed new-kind card, so the three read apart at street scale.

  python -I tools/art/new_foe_grade.py <packed card.png> <pouncer|winch|lobber|snapper> <out.png>

The generated sheets came back as three warm, dull bodies (bone, chocolate, mustard: hue 15-60,
saturation about 0.35) that the scene's print look pulls into one olive-grey. This re-paints the
warm body plates only (the ink lines, the steel and the bright hazard marks stay as drawn):
pouncer = bone white with lifted steel limbs, winch = machine yellow, lobber = green, snapper =
its black plates lifted to a dark iron (its teeth stay the brightest thing on it). Run it on a
FRESH pack (tools/art/new_foe_pack.py), never on a card that is already painted. A grade of the
generated art, not a drawing: no shape changes.
"""
import sys

import numpy as np
from PIL import Image

# kind: (target hue in degrees or None to keep, saturation gain, saturation floor,
#        value offset, value gain, grey lift for the low-saturation steel,
#        the saturation a plate must have: ramp from, ramp to)
PAINT = {
    'pouncer': (None, 0.45, 0.0, 0.16, 0.95, 1.45, 0.14, 0.24),
    'winch': (50.0, 1.0, 0.82, 0.24, 1.55, 1.15, 0.14, 0.24),
    'lobber': (100.0, 1.05, 0.0, 0.02, 1.0, 1.15, 0.25, 0.33),
    'snapper': (None, 1.0, 0.0, 0.0, 1.0, 1.45, 0.14, 0.24),
}
# The value a grey must have to count as steel (ramp from, to): the snapper's plates are near
# black, lifted from lower down so its body is a shape and not a hole in the street.
STEEL_FROM = {'snapper': (0.05, 0.12)}


def ramp(x, lo, hi):
    return np.clip((x - lo) / (hi - lo), 0.0, 1.0)


def to_hsv(rgb):
    hsv = np.asarray(Image.fromarray(rgb, 'RGB').convert('HSV')).astype(np.float32)
    return hsv[..., 0] * 360.0 / 255.0, hsv[..., 1] / 255.0, hsv[..., 2] / 255.0


def to_rgb(h, s, v):
    hsv = np.stack([h * 255.0 / 360.0, s * 255.0, v * 255.0], axis=-1)
    hsv = np.clip(np.round(hsv), 0, 255).astype(np.uint8)
    return np.asarray(Image.fromarray(hsv, 'HSV').convert('RGB')).astype(np.float32)


def grade(rgba, kind):
    """The painted copy of RGBA array `rgba` (alpha untouched)."""
    hue, s_gain, s_floor, v_off, v_gain, lift, s_lo, s_hi = PAINT[kind]
    rgb = rgba[..., :3]
    h, s, v = to_hsv(rgb)
    # The warm body plates: hue 8..68, some colour, not the ink, not the bright hazard marks.
    warm = ramp(h, 4.0, 12.0) * (1.0 - ramp(h, 62.0, 72.0))
    plate = warm * ramp(s, s_lo, s_hi) * ramp(v, 0.07, 0.2) * (1.0 - ramp(s, 0.68, 0.8))
    h2 = h if hue is None else np.full_like(h, hue)
    s2 = np.clip(np.maximum(s * s_gain, s_floor), 0.0, 1.0)
    v2 = np.clip(v_off + v * v_gain, 0.0, 1.0)
    painted = to_rgb(h2, s2, v2)
    # The steel: grey, mid value. Lifted so the body is not a dark blob on a charcoal street.
    lo, hi = STEEL_FROM.get(kind, (0.12, 0.22))
    steel = (1.0 - ramp(s, 0.14, 0.24)) * ramp(v, lo, hi)
    lifted = np.clip(rgb.astype(np.float32) * lift, 0.0, 255.0)
    out = rgb.astype(np.float32)
    out = out + (lifted - out) * steel[..., None]
    out = out + (painted - out) * plate[..., None]
    result = rgba.copy()
    result[..., :3] = np.clip(np.round(out), 0, 255).astype(np.uint8)
    return result


def main(argv):
    if len(argv) != 3 or argv[1] not in PAINT:
        print(__doc__)
        return 2
    rgba = np.asarray(Image.open(argv[0]).convert('RGBA'))
    Image.fromarray(grade(rgba, argv[1]), 'RGBA').save(argv[2], optimize=True)
    print(f'new_foe_grade: {argv[1]} -> {argv[2]}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
