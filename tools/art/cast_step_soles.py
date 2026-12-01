"""Three-quarter walk registration. A window follows the same painted shoe for four
drawings, including the partly occluded toe where the legs cross. Coordinates are
in the shipped 240 x 256 cells. Only the shoe's visible lower ink edge is measured.
"""
import numpy as np


# Near a point on the lower outline of the support shoe, in drawing order.
GUIDES = {
    ('patrol', 70): {
        1: [(146,223),(131,223),(121,209),(83,192),(111,223),(96,223),(81,223),(68,212)],
        3: [(137,209),(126,223),(113,223),(96,223),(131,189),(85,207),(67,223),(58,223)],
    },
    ('patrol', 55): {
        1: [(153,223),(140,223),(130,211),(135,181),(119,223),(108,223),(96,223),(83,214)],
        3: [(139,209),(132,223),(122,223),(112,223),(103,190),(93,206),(78,223),(68,223)],
    },
    ('swat', 70): {
        1: [(164,223),(148,223),(125,205),(102,192),(128,223),(104,223),(85,223),(67,206)],
        3: [(152,199),(136,223),(114,223),(92,223),(124,190),(95,206),(72,223),(57,223)],
    },
    ('swat', 55): {
        1: [(154,223),(138,223),(122,211),(91,192),(115,223),(96,223),(79,223),(64,206)],
        3: [(150,204),(134,223),(114,223),(96,223),(131,189),(91,207),(70,223),(57,223)],
    },
    ('riot', 70): {
        1: [(143,223),(133,223),(119,211),(92,192),(110,223),(96,223),(79,223),(70,206)],
        3: [(165,209),(151,223),(138,223),(121,223),(155,188),(114,212),(97,223),(88,223)],
    },
    ('riot', 55): {
        1: [(149,223),(132,223),(119,213),(125,187),(108,223),(96,223),(84,223),(70,215)],
        3: [(150,210),(139,223),(126,223),(115,223),(99,188),(98,207),(86,223),(72,223)],
    },
}


def sole(mask, kind, pitch, col, row):
    x, y = GUIDES[kind, pitch][col][row]
    edge = mask & ~np.roll(mask, -1, axis=0)
    # Start on the identified toe, then centre the exposed lower band. Another
    # boot may be lower (or in front of this one) within the same drawing.
    ys, xs = np.nonzero(edge[y-8:y+9, x-10:x+11])
    if not len(xs):
        raise ValueError(f'no visible shoe at {kind} p{pitch} col {col} row {row}: {x}, {y}')
    nearest = np.argmin((ys-8)**2 + (xs-10)**2)
    same_toe = (np.abs(ys-ys[nearest]) <= 2) & (np.abs(xs-xs[nearest]) <= 7)
    bottom = ys[same_toe].max()
    tip = xs[same_toe & (ys >= bottom-2)]
    return np.array([x-10+(tip.min()+tip.max()+1)/2, y-8+bottom+.5])
