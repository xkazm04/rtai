# n43 claw: report

A finisher is now a hold: Rivet takes the broken enemy by the neck, lifts him over the dome and
throws him, in all eight facings and in a crowd, where on main the claw passes in front of a man who
drops on the spot. In a boss duel jab, backhand and slam are three different figures on the same
ticks; in the street the one rake alternates jab and backhand. After a parry the answer is the slam or
the hold, so parry, arms up, seize and throw read as one phrase.

**Prediction** (journal, 00:45): the hold would do more than the distinct hits, those would read only
against bosses, and a hoist longer than a third of a second would feel like losing the stick. The
first held in my takes and bot play. The second was half wrong: the alternation also reads in the
street. The third is untested by a person: the hold is 16 ticks (0.27 s) and lets go as soon as he
swings, rolls, fires or is hit.

See it: `node tools/dev/run.mjs claw_yard --windowed -- --pick-view --yard=finish --kinds=patrol_cop,robot_thug --claw-n43=on --halves-n43=on`
(`--yard=play --bot=average --bot-style=duel --seed=11` = real waves; `--yard=chain --pitch=55
--duel-kit=on` = the boss chain).

## What landed

- `8cec75854` the held finisher, the backhand and slam drawings, `claw_yard`
- `c43340b20` the backhand's own contact drawing; blows on running legs
- `05844ee51` the hold in real fights: hung from where the body was drawn; thrown, not dropped
- `be7f72db0` his helmet keeps its colour in the new sheets
- `5799e7b84` the grab's ring, stars and sparks lie under the bodies
- `aed3b98b3` he keeps his size through the hold, the backhand and the slam
- `678f90e72` the backhand touches on the frame the hit-stop freezes

**Rival that lost:** the body slid onto the old strike drawing, no new art. The contact was as close
(0.06 m), but nobody seemed to hold anything. Its code is gone; the take is `finish_rival_b.mp4`.
**Reverted:** the 14 % impact pop during the grab (he grew while he gripped).

## Measured

Claw to body in metres, mean of eight finishers (`--yard=finish`, seed fixed by the yard):

| tick after the blow | main, mean (max) | now, mean (max) |
|---|---|---|
| -1, before the blow | 0.47 (0.77) | 0.47 (0.77) |
| 0, the blow, seize | 0.47 (0.86) | 0.00 (0.00) |
| 5, hoist | 0.91 (1.66) | 0.00 (0.00) |
| 9, going up | 0.96 (1.67) | 0.02 (0.02) |
| 13, overhead | 0.98 (1.67) | 0.11 (0.14) |
| 15, the whip | 1.00 (1.68) | 1.35 (1.56) |
| 17, the claw opens | 1.29 (1.36) | 0.11 (0.13) |
| 20, in the air | 1.32 (1.39) | 0.95 (1.50) |
| 26, coming down | 1.36 (1.43) | 2.25 (4.08) |

Limit of that table: the code places the neck on the drawn claw's mouth, so while he holds, a small
number shows the two are drawn together, not that it looks held. The films are the test of that.

- Real waves with the duelling bot, seeds 7, 11 and 23: 25 finishers, 24 gripped, largest gap in the
  grip 0.14 m, one dropped at once because Rivet was hit. Measured at `05844ee51` and
  again on the final code with halves on: the same totals.
- A man at the very end of the reach (1.84 m of 1.85), on the frame the hit-stop freezes, main above
  mine, both blows in eight facings: `reach.png`, street camera, a robot thug. *Touches, seen:* right,
  left, toward the camera and the two front diagonals, jab and backhand. *Not judged:* straight away
  from the camera and the two back diagonals, both blows (his body or the rake lines hide the claw, as
  they mostly do on main), and the whole boss camera at that distance (not filmed; in the boss chain
  the step closes in first). No lunge and no longer arc was added. The sheet's second row was shot
  just before halves' last size fix; he is slightly larger there now.
- The hit-stop holds the backhand's contact drawing now; until `678f90e72` it held the follow-through.

## Gates

On `d120340a2`, with `--changed=int-n43`: lint 23 of 23, unit 2054 passed, scenarios 24 passed, no
digest moved. Then halves' `ea8a7a207` came in (two leg cells of the run, a dev course). The same unit
and scenario gates on the final head `1d530b8e3`: running as this is written, see the next commit.

No damage, reach, cooldown or contact tick changed. The three-hit chain is still off in the street.

## Shared edits

`characters/rivet_strike.gd`, `rivet_beats_draw.gd`; `player/rivet_swipe_view.gd`;
`combat/duel/stance_finish.gd` (`victim()`); `combat/duel/stance_marks.gd`, `fx/impact/impact_fx.gd`,
`combat/react/claw_marks.gd` (one changed line each: marks born in a hold go under or away);
`combat/kills/{finale_cue,finale_motion,finale_marks,street_finales}.gd`; halves' hip table and spec
(three sheets) and `tests/unit/test_rivet_halves.gd`; `docs/decisions.md`; `tools/debt/accepted.jsonl`.
Halves' branch is merged up to `ea8a7a207`.

Drawings: 5 of 6, every one kept. Slip: the last two were generated without sourcing `gov/env.sh`, so
they did not take the shared image lock; no other lane reported a clash.

## Calls for the owner

1. *The three-hit chain in the street.* It is a balance change (4 damage in 39 ticks against 1 in 26).
   Recommendation: keep it off; try it one evening with `--duel-kit=on`.
2. *A thrown man knocks others over.* He lands at the next enemy's feet and does nothing to him.
   Recommendation: yes, as a stagger without damage, in its own night.

## Still weak

- Facing away and on the two back diagonals his body hides the claw at contact: nobody can see it touch.
- When finishers follow each other quickly the hold is cut short by the next swing (seed 23: nine in
  140 ticks).
- When the answer comes straight off a parry, the parry's own teal ring and star still overlap the
  first frames of the grab: they were born before it, so they stay in front.
- Bosses are never held, by choice: they are too big.
- The body crosses from overhead to the throwing claw in one tick (1.4 m): a whip, not a carry.
- Nobody has played it by hand; feel is judged from films and bots.
