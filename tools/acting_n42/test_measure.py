"""Projection of the trimmed attack cells must match every original opaque pixel."""
import unittest

import numpy as np

from measure import alpha, sample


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
