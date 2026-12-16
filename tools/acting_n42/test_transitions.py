"""Exercise the projected motion and death checks without starting an engine."""
import unittest

from handoff import failures, match_body, match_parts
from steps import project


def sample(name, x, path):
    return {"name": name, "sheet": path, "cell": 2, "mirror": False,
            "offset": [-52, -64], "xf": [1, 0, 0, 1, x, 20]}


class MatchTest(unittest.TestCase):
    def test_two_identical_parts_cannot_match_the_same_target(self):
        before = [sample("halo", 10, "arm"), sample("halo", 20, "arm")]
        after = [sample("@Sprite2D@2", 21, "arm"), sample("halo", 11, "arm")]
        same, pairs = match_parts(before, after)
        self.assertTrue(same)
        self.assertEqual([(a[4], b[4]) for a, b in pairs], [(10, 11), (20, 21)])
        self.assertFalse(match_parts(before, after[:1])[0])
        after[1]["sheet"] = "wrong"
        self.assertFalse(match_parts(before, after)[0])

    def test_region_and_mirror_are_part_of_the_handoff(self):
        old = dict(sample("head", 0, "res://hat.png"), cell=[2, 1, 5, 4], flip=[False, False],
                   region=[60, 1500])
        death = dict(old, finale={"sheet": "hat.png", "cell": 7, "mirror": False, "visible": 1})
        self.assertTrue(match_body(old, {}, death)[1])
        self.assertFalse(match_body(old, {}, dict(death, region=[]))[1])
        death["finale"]["mirror"] = True
        self.assertFalse(match_body(old, {}, death)[1])

    def test_immediate_flat_motion_and_retained_sprite_are_separate(self):
        row = dict(parts_ok=True, owners_ok=True, events_ok=True, copy_ok=True, mode="flat parts",
                   origin_px=2.7, basis=.034)
        self.assertEqual(failures(row), "ok")
        self.assertEqual(failures(dict(row, mode="card")), "retention")
        self.assertEqual(failures(dict(row, owners_ok=False)), "ownership")
        self.assertEqual(failures(dict(row, parts_ok=False)), "limb")

    def test_actor_movement_does_not_change_the_upper_mass_residual(self):
        source = "res://features/characters/art/view/p55/contractor_attack.png"
        base = dict(sample("head", 40, source), cell=[2, 1, 5, 4], flip=[False, False],
                    ground=[40, 20], offset=[-160, -224])
        target = dict(base, xf=[1, 0, 0, 1, 80, 30], ground=[80, 30],
                      offset=[-140, -224], region=[60, 1500])
        self.assertEqual(project(base), project(target))
        base["flip"][0] = True
        target["offset"] = base["offset"]
        self.assertEqual(project(base), project(target))
