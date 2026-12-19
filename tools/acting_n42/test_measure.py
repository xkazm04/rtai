"""Projection of the trimmed attack cells must match every original opaque pixel."""
import unittest

import numpy as np

from measure import alpha, measure_pair, sample


class TestProjection(unittest.TestCase):
    def test_contractors_keep_full_silhouette_in_both_directions(self):
        for pitch in (55, 70):
            sheet = f"res://features/characters/art/view/p{pitch}/contractor_attack.png"
            height, width = alpha(sheet).shape
            cell = width // 5
            gutter = 20
            for column in range(2, 5):
                span = width - 5 * gutter
                left = (column + 1) * gutter
                for row in range(4):
                    for flip in (False, True):
                        with self.subTest(pitch=pitch, column=column, row=row, flip=flip):
                            original = {"sheet": sheet, "cell": [column, row, 5, 4],
                                        "xf": [.35, .02, -.03, .41, 640, 360],
                                        "ground": [640, 360], "flip": [flip, False],
                                        "offset": [-cell / 2, -.22 * height]}
                            before = sample(original)
                            self.assertGreater(before.sum(), 300)
                            moved = [-cell / 2 + (0 if flip else gutter), -.22 * height]
                            after = sample(dict(original, region=[left, span], offset=moved))
                            self.assertTrue(np.array_equal(before, after))

    def test_reach_stays_inside_projection_including_mirror(self):
        # Widest observed extension of the chassis, 55 degree profile.
        for sign in (-1, 1):
            actor = {"sheet": "res://features/characters/art/view/p55/robot_thug_attack.png",
                     "cell": [2, 1, 5, 4], "flip": [sign < 0, False],
                     "ground": [640, 360], "offset": [-250, -224],
                     "xf": [.485, .055 * sign, -.066 * sign, .361, 640, 360]}
            mask = sample(actor)
            self.assertFalse(mask[:, [0, -1]].any())
            extent = (np.where(mask)[1] - mask.shape[1] / 2) * sign
            self.assertGreater(extent.max(), 120)

    def test_alignment_does_not_wrap_the_far_edge(self):
        a = np.zeros((1, 10), dtype=bool)
        b = a.copy()
        a[0, [0, 8, 9]] = True
        b[0, [0, 9]] = True
        self.assertEqual(measure_pair(a, b), 1.0)
        self.assertEqual(measure_pair(b, a), 1.0)
        self.assertEqual(measure_pair(b, b), 0.0)
