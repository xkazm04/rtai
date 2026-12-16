"""Unit cases for the painted contact ruler. Run python tools/art/test_contact_measure.py."""
import unittest

import numpy as np

from contact_measure import intervals, jumps, moving, support
from contact_pixels import body_and_sole, camera, new_foot, point, source_map, strip


def sample(frame, col, row, x=0, y=0):
    return dict(frame=frame, tick=frame, take='test', kind='contractor', id=3, cut=False,
                card='walk', col=col, row=row, phase=row % 4, leg=row // 4, half=4,
                flip=False, foot=np.array([x, y]), root=np.zeros(2), body=np.array([0, -30]),
                section='heading_0', local=frame + 24, flight=False)


class ContactMeasureTest(unittest.TestCase):
    def test_scenery_push_is_not_a_completed_moving_support(self):
        points = [sample(i, 2, row) for i, row in enumerate([7, 0, 1, 2, 3, 4])]
        for p in points:
            p.update(section='live', visible=True, vel=[4, 0], pos=np.array([5., 8.]))
        for i, p in enumerate(points):
            p['motion'] = moving(points[:i], p)
        self.assertEqual(list(intervals(points)), [])
        for i, p in enumerate(points):
            p['pos'][0] += .02 * i
            p['motion'] = moving(points[:i], p)
        self.assertEqual(len(list(intervals(points))), 1)
        points[2]['pos'] = points[1]['pos']
        points[2]['motion'] = moving(points[:2], points[2])
        self.assertEqual(list(intervals(points)), [])

    def test_return_to_origin_cannot_hide_a_slide(self):
        points = [sample(0, 0, 7), sample(1, 0, 0), sample(2, 0, 1, 3, 4),
                  sample(3, 0, 2), sample(4, 0, 3), sample(5, 0, 4)]
        rows = [support(s) for s in intervals(points)]
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]['drift'], 0)
        self.assertEqual(rows[0]['path'], 10)
        self.assertEqual(rows[0]['excursion'], 5)
        self.assertEqual(rows[0]['worst'], 2)

    def test_a_cut_or_a_missing_row_breaks_the_support(self):
        points = [sample(i, 2, row) for i, row in enumerate([7, 0, 1, 2, 3, 4])]
        points[3]['cut'] = True
        self.assertEqual(list(intervals(points)), [])
        del points[3]
        self.assertEqual(list(intervals(points)), [])

    def test_turn_is_counted_even_if_the_drawn_lead_changes(self):
        a = sample(0, 2, 6)
        b = sample(1, 3, 0, 8)
        row, = jumps([a, b])
        self.assertTrue(row['turn'])
        self.assertFalse(row['held'])
        self.assertEqual(row['foot'], 8)
        self.assertEqual(row['body'], 0)

    def test_equivalent_course_and_mirrored_street_observers(self):
        course = dict(xf=[24, 8, -2, 0, 0, 1])
        live = dict(xf=[2, 0, 0, 1, 4, 12], cell=[0, 0],
                    rect=[-10, -4, 20, 12], flip=[True, False])
        for a, b in zip(source_map(course), source_map(live)):
            np.testing.assert_array_equal(a, b)

    def test_a_camera_pan_does_not_count_as_travel(self):
        def read(x):
            frame = dict(tick=6, camera=[1, 0, 0, .8, x, 12])
            actor = dict(kind='patrol_cop', id=4, pos=[2, 1], flip=False,
                         card=dict(path='res://features/characters/art/view/p55/'
                                        'cop_patrol_planted8_armed_walk.png',
                                   col=2, row=0, xf=[x, 0, 1, 0, 0, .8]))
            self.assertEqual(camera(frame)[0][0], x)
            return point(frame, actor)
        a, b = read(0), read(40)
        np.testing.assert_allclose(a['foot'], b['foot'])
        self.assertEqual(b['screen'][0] - a['screen'][0], 40)

    def test_lobber_support_does_not_follow_the_bowl(self):
        mask = strip('res://features/combat/foes/art/lobber.png')[2][1]
        x, y = new_foot(mask, 'lobber', 2, 1)
        self.assertGreater(x, 280)
        self.assertLess(y, 250)

    def test_still_lobber_uses_the_shoe_past_the_rim(self):
        path = 'res://features/combat/foes/art/lobber.png'
        for col, height in ((1, 241.5), (2, 242.5), (3, 236.5)):
            with self.subTest(col=col):
                x, y = body_and_sole(path, col, 0)[0]
                self.assertTrue(281 <= x <= 293)
                self.assertEqual(y, height)

    def test_up_right_lobber_tracks_the_toe_above_the_bowl(self):
        x, y = body_and_sole('res://features/combat/foes/art/lobber.png', 3, 2)[0]
        self.assertTrue(272 <= x < 289)
        self.assertTrue(210 < y < 219)

    def test_a_low_hand_or_prop_cannot_win_the_trailing_shoe_search(self):
        path = 'res://features/characters/art/view/p70/rocket_trooper_planted8_armed_walk.png'
        x, y = body_and_sole(path, 1, 3)[0]
        self.assertTrue(143 < x < 160)
        self.assertTrue(183 < y < 196)
        x, y = body_and_sole(path, 0, 2)[0]
        self.assertTrue(156 < x < 175)
        self.assertTrue(209 < y < 218)

    def test_occluded_trailing_shoes_are_not_complete_supports(self):
        frame = dict(tick=6, camera=[1, 0, 0, .8, 0, 0])
        for pitch, hidden in ((55, 3), (70, 7)):
            path = ('res://features/characters/art/view/'
                    f'p{pitch}/contractor_planted8_armed_walk.png')
            actor = dict(kind='contractor', id=2, pos=[2, 1], flip=True,
                         card=dict(path=path, col=1, row=hidden, xf=[0, 0, -1, 0, 0, .8]))
            self.assertTrue(point(frame, actor)['hidden'])
            actor['card']['row'] -= 1
            self.assertFalse(point(frame, actor)['hidden'])


if __name__ == '__main__':
    unittest.main()
