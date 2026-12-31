# n45 war-stomp: report

`--war-stomp-n45`, off by default, drawing only.

## How it is now against before
- **Before**, the war machine stood still for the first half of its stomp's tell. A red ring grew on the floor, a violet star lay over its legs, and then a rocket
  burst went off under it. **Now** the knees give, one foot goes up at once, the machine leans out over the other, holds, and drops it in the last 5 ticks.
- The body moves **46 ticks before the blow instead of 24**; the whole tell is 48 ticks, as before.
- Dust and stones run about as far as it hits (3.5 m). They lie under the bodies, so nobody it hits is hidden.

**One loss:** when Tonnage's ghost stands on the machine, it hides the leg for part of the tell. The ring and the star were drawn over the ghost.

## Who drew the marks, and where they stand
- **Ring:** `FoeWalkerView.danger_ring`, from n33, made bolder on purpose that night. It is squad code, so "zones off" (n38, bosses only) never reached it.
- **Star:** a sign somebody wanted. `StanceMarks` puts it on every street blow that no parry takes (decision of 5 December; the owner allowed the colour).
- **Burst:** every blast of that size is drawn as a rocket's.
- **Where:** survival's fifth wave (filmed). The gauntlet's boss wave fields the same machine unless `--gauntlet-boss=on` (read in the code, not played). I found
  no war machine in the arena's boss fights.

## Expected, and whether it held
- That the ring was left over from before the zones were taken off: **yes.** That the star was a hit effect: **no**, it is a rule sign.
- That the body told too little: **it told too late.** The raised-leg drawing existed, but was shown only for the second half.

## Earlier work found and used
n45 shell-shadow (dust in the first, frozen picture; reach without an edge), n34 `BlastRing` (white spikes hid the victims), n43 weight (its body pass goes
on working on the leaning card), n45 survival-look (the finding).

## Landed, and taken back
- **Landed:** `war_stomp.gd` (the pose), `war_stomp_dust.gd` (the ground), small hooks where the old marks were drawn, the counter `project/dev/war_stomp/`.
- **Taken back:** stones that all landed at the edge and a wreath of dust (a ring again); thick cracks (a spider under the machine); stones that lay until the next stomp.
- There was no contest of two ways: one way in three forms.

## See it
`node tools/dev/run.mjs survival --windowed --bot=novice --seed=2 --survival-look-n45=on --war-stomp-n45=on` (the stomp from tick 5700)

Films and stills: `C:/Users/kazda/kiro/gtai-masters/n45/war-stomp/`.

## Measured
Seed 1, survival's yard, the machine's own brain, Rivet standing 2.3 m beside it, the wave's other men held out of sight.

| | Off | On | `--n45=on` |
|---|---|---|---|
| Stomps | 12 | 12 | 6 |
| Ticks from the first sign of the body to the blow | 24, every time | 46, every time | 46, every time |
| Ticks from the foot being up to the blow | 24 | 44 | 44 |
| Stomps that hurt Rivet | 12 | 12 | 6 |
| State hash at tick 1443 | `cdd11eb43aaf` | the same | another fight |
| Blind reader, 12 stills (8 tells, 4 not) | 12 right | 12 right | |
| Reach he guesses, in hero heights | 0.7 to 1.5 | 1.4 every time | |

- The reader **does not** see an improvement in whether a blow comes: he read the ring before and reads the leg now. The gain is that the marks are not needed.
- The stills are of a clear yard. Nobody was asked about a crowd.
- "First sign" counts a lean over 0.03 rad, a height changed by 3 %, or the raised-leg drawing. The older weight pass may stir the body a little sooner on both sides.
- Rivet stood on twelve sides, but the machine hardly turns between stomps, so most of the twelve show it from the same side.
- Other lanes were running. I measured no frame times.

## Checks
All with the final code:
- **Lint:** all 24 checks pass (commit hook, full). Once, under load, the tool test `kill_reel_scout.break` failed; alone it passes 11 of 11.
- **Unit:** 60 passed, none failed, over 8 files: the new `test_war_stomp` (6 tests), `test_crowd_readback`, the flag registry, the walker, its card, weight,
  parry, areas. Before the last change to the dust, 99 passed over 15 files.
- **Scenarios:** `enemy_waves` and `street_wave` pass. No quest scenario: I did not check whether a quest fields a war machine; off, nothing changes for one.
- The full suites were not run, as told.

## Written outside my own folders
The flag row (it did not exist), one decision line, debt lines, and one view-only list, `stomps`, in `fight_areas.gd`.

## What a player will not notice
The strain in the held leg, and that the soot and the flash are gone.

## Found, not mine
- **The cannon has the same ring:** the war machine's shell draws it where it will land, in the tell and in flight. The brief was the stomp; I left it.
- The violet star also stands on the street's other blow no parry takes, `shove` (`stance.json`).
- In the gauntlet's street a war machine placed 2.3 m to Rivet's left at the start stands behind a wall, sees nobody and does nothing (seed 1).

## For the owner
1. Turn `--war-stomp-n45` on? **I recommend yes.**
2. The star told the rule "this cannot be parried". Now only the raised leg does. If you want the rule said, it needs a sign on the foot, not on the floor.
3. Take the cannon's ring off too? I recommend yes, as its own piece: its shell needs something else to say where it lands.

## Still weak
- The leg behind Tonnage's ghost, as said above.
- The shaken stones reach as far as the blow while the foot is up. They are scattered, without an edge, but they do lie on the floor.
