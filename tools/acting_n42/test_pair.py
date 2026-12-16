"""Run with python -I -m unittest discover -s tools/acting_n42."""
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import unittest

from pair import compare


def street_row(frame, tick, kind="contractor", cell=1, wave=6, x=200):
    actor = {"kind": kind, "hp": 1.0, "shot_tick": 80, "id": 13, "pos": [x, 0],
             "card": {"cell": [2, cell], "path": "res://art/" + kind + "_attack.png",
                      "xf": [1, 0, 0, 1, x, 200]}}
    return {"frame": frame, "tick": tick + 1, "arena": tick, "wave": wave, "actors": [actor]}


def save(folder, name, rows):
    path = folder / name
    path.write_text("".join(json.dumps(a) + "\n" for a in rows), encoding="utf-8")
    return path


class PairChecks(unittest.TestCase):
    def setUp(self):
        scratch = TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)

    def test_release_uses_arena_tick_not_session_or_movie_frame(self):
        before = [street_row(7, 79), street_row(8, 79), street_row(9, 80, cell=2)]
        after = [street_row(7, 79, cell=0), street_row(8, 79, cell=0), street_row(9, 80)]
        pair = compare(save(self.root, "a", before), save(self.root, "b", after))
        old = pair["before"]["counts"]["contractor"]
        new = pair["after"]["counts"]["contractor"]
        self.assertEqual((old["aligned"], old["off_tick"]), (0, 1))
        self.assertEqual((new["aligned"], new["off_tick"]), (1, 0))
        self.assertEqual(new["living_frames"], 3)
        self.assertEqual(new["onscreen_ticks"], 2)

    def test_spawn_without_first_intent_is_explicitly_unscored(self):
        before = [street_row(1, 79), street_row(2, 80)]
        del before[0]["actors"][0]["shot_tick"]
        trace = save(self.root, "a", before)
        counts = compare(trace, trace)["after"]["counts"]["contractor"]
        self.assertEqual(counts["without_intent"], 1)
        self.assertEqual(counts["unscored_release"], 1)
        self.assertEqual(counts["aligned"], 1)
        self.assertEqual(counts["off_tick"], 0)

    def test_incomplete_intent_still_rejects_pair(self):
        before = street_row(1, 79)
        actor = before["actors"][0]
        actor["state"] = 0
        del actor["shot_tick"]
        trace = save(self.root, "a", [before])
        with self.assertRaisesRegex(KeyError, "shot_tick"):
            compare(trace, trace)

    def test_missing_frame_or_changed_actor_rejects_pair(self):
        before = save(self.root, "a", [street_row(1, 70), street_row(2, 71)])
        after = save(self.root, "b", [street_row(1, 70)])
        with self.assertRaisesRegex(ValueError, "source mismatch"):
            compare(before, after)
        changed = save(self.root, "c", [street_row(1, 70), street_row(2, 71, x=201)])
        with self.assertRaisesRegex(ValueError, "simulation differs"):
            compare(before, changed)

    def test_boss_visual_is_a_control_even_with_same_simulation(self):
        before = save(self.root, "a", [street_row(1, 70, wave=5)])
        after = save(self.root, "b", [street_row(1, 70, wave=5, cell=2)])
        with self.assertRaisesRegex(ValueError, "boss"):
            compare(before, after)

    def test_trace_drain_is_excluded_but_a_short_take_fails(self):
        before = save(self.root, "a", [street_row(1, 70), street_row(2, 71)])
        self.assertEqual(compare(before, before, frames=1)["count"], 1)
        with self.assertRaisesRegex(ValueError, "length"):
            compare(before, before, frames=3)

    def test_missed_pivot_or_other_art_is_never_an_aligned_release(self):
        rows = [street_row(1, 80, x=-30), street_row(2, 81)]
        rows[1]["actors"][0]["card"]["path"] = "res://art/contractor_walk.png"
        before = save(self.root, "a", rows)
        counts = compare(before, before)["before"]["counts"]["contractor"]
        self.assertEqual(counts["onscreen_ticks"], 1)
        self.assertEqual(counts["aligned"], 0)
        self.assertEqual(counts["off_tick"], 0)


if __name__ == "__main__":
    unittest.main()
