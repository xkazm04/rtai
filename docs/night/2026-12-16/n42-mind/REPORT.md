# n42-mind · When the post stops working

> This report describes the pre-promotion tests. [Night 42 now ships by default](../N42_INTEGRATION.md). Use `--n42=off` to compare with the earlier profile.

Keep `--mind-n42=on` available for play review. It defaults off. The final candidate is
ddb1ff121 against promoted main 61cede7fc with no umbrella switch. Registry key
`mind_n42` is part of the recorded simulation flags. The historical 30 and three
controls have a base capture on 61cede7fc. For the 24 blind cases, both sides run on
df23406ea. The main rules have the switch off. The candidate has it on.

On 24 unseen seeds B cut rapid side changes from 114 to 29 and long pushes from seven
to three. A later correction released all three blocked officers. The same 24 pilots
then showed 30 rapid changes and one new push by a lobber. Large turns grew
more common, from one to five.

I would hold promotion for a human pressure check. The changes cost more health in the
scripted street tests and one original pilot now dies on wave 3.

## Watch first

In the main checkout open build/n42-masters/mind/review/index.html. The first 40 seconds
show four comparisons. Each pair starts with five seconds on the promoted rules, then
five on the new behavior. Original framing, 1280 × 720, 32 px/m and 60 frames per second,
including the game's hit holds. Silent. No added labels or slow motion.

| Time | What to follow | Evidence |
| --- | --- | --- |
| 0–10 s | Blue cap crossing above the cream van to its bonnet | Natural rain 11 with independent pilots |
| 10–20 s | A pale helmet rises on the left of the van and turns | Seed 1, same approach, switch at step 3660, camera at x119 |
| 20–30 s | Two officers fall. A radio cue stops the lower partner | Staged pair with real actions |
| 30–40 s | The shield moves clear as the partner steps across | Staged front angle above the drums |

The second 30 second reel at review/recheck.html compares three corrections on recorded
approaches. It starts each pair with df23406ea, the first blind candidate. The expandable
case table at review/pressure.html shows both pilots' health and outcomes. These are agent
observations. A human read at play speed remains open.

## What changed

- Officers recheck a post before returning, release a lost car, and retry a blocked exit once.
  A rebuild preserves the active block limit. Actors keep six recent reasons, ticks and goals.
  `project/features/combat/squad/squad_decision.gd` holds the decision history.
- The old contractor pushed at the corner for 317 ticks from step 3680 on play-1.
  Sight over a van concealed the blocked route. Following one clear bend, including
  time to brake, escaped all 144 mirrored corner probes. The simpler version escaped
  48 and main escaped none. In the live expert 6 fight contractor 52 also steps clear
  at 5456. The first action is still at 5520.
- A pair may regroup after a visible loss. A stunned caller, a lost partner or a blocked
  approach can break the call. In `project/dev/mind_street/understudy.tscn`, officer
  4's retreat toward the old car shrank from 0.678 to 0.041 m. Arrival moved from 463
  to 428. Only one of eight partners reached its place in the original street sample.
  The first 24 unseen pilots showed 17 two-member calls and nine arrivals, five already
  in range. The final pass showed 21 calls and 13 arrivals, six already in range.
  There were no lingering car claims in the call.
- A shield robot makes room before the partner crosses. Both staged angles retain
  1.070 m or more between centres. Main reached 0.038 m. In expert 2 wave 9 the live
  minimum rises from 0.264 to 0.989 m. See expert-2-shield-c frame 350 and the remaining
  third-body overlap at 216. Extra room costs time. Median passes of a moving partner
  rose from 40 to 73 ticks in the isolated sweep.

`project/features/gauntlet/gauntlet_combat.gd` checks the full announced roster and live
block. Bosses, their adds and any wave overlapping them stay excluded. Two ordinary
waves can still share the block. No change to health, damage, movement speed,
cooldowns or spawn rate.

## Tests on streets

A long hold is over 180 ticks within 15 cm of an anchor. A hit, action, tell or stun resets it.
The frozen rule flags a sustained moving motor above 0.6 m/s or an unreached cover or flank
goal over 1.2 m away. A rapid decision assigns a new cover or flank goal on the opposite side
within 30 ticks. It needs a new goal at least 75 cm away and half a metre of side projection.

| Group | Steps | Ordinary actor ticks | Rapid / short intervals | Choices | Avoidable / all holds | Stranded | Timeouts |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Original 30, main | 72,868 | 398,651 | 62 / 848 | 2,114 | 1 / 2 | 5 | 0 |
| Original 30, B | 76,414 | 427,246 | 22 / 856 | 2,211 | 0 / 0 | 0 | 0 |
| Three controls, main | 11,337 | 57,559 | 8 / 100 | 288 | 2 / 3 | 2 | 0 |
| Three controls, B | 11,361 | 55,758 | 1 / 117 | 297 | 0 / 0 | 0 | 0 |
| Unseen 24, main | 170,147 | 776,794 | 114 / 1,412 | 3,248 | 7 / 36 | 11 | 0 |
| Unseen 24, first B | 186,202 | 842,304 | 29 / 1,004 | 2,809 | 3 / 39 | 0 | 0 |
| Same 24 revisited, final B | 189,160 | 843,884 | 30 / 1,012 | 2,804 | 1 / 31 | 0 | 0 |

The blind group used 12 ordinary and 12 Dent starts, rain, average pilot, six waves.
Main cleared 9, died in 14 and froze in the boss wave on Dent 42021 at step 8920.
The first B cleared 11, died in 13 and had no freeze. Established and newer roles
appeared together in 83 waves on main and 92 with B. No B duplicate, abandoned or
stale claim, stranded approach, exit clash or wave leak. A stranded claim requires
an unreached post after three seconds and a further second without 15 cm of gain.

The revised 24 mix established and newer roles in 91 waves. Of the 843,884 ordinary
actor ticks, 735,045 belong to the established nine and 108,839 to the newer four.
The later crowds exercise all 13. With the new four off, the three legacy comparisons
show 108,427 established ticks and zero newer ticks on the candidate. The coverage
table keeps the two groups separate.

Main had one braced wait and one long push in the original 30. Its three controls
had two pushes and a quiet stop. The 24 new stock cases had 18 stationary sentry
holds, two braced officers, nine quiet stops and seven long pushes.

The 39 holds on the first B run include 26 stationary sentry holds, one braced officer, nine quiet
stops and three long pushes. I checked the quiet ones too. Actor 41 on plain 42007
had a 1,017 tick hold without sight, mostly outside the player camera. On the same
approach an inward step after one empty search leg restored sight 893 ticks earlier,
before the gap fix. It also helped 184 of 288 mirrored tracks. None regained sight later.

### After the first blind run

On 42003, officers 21 and 17 spent 229 and 213 ticks pushing toward a fallback beyond
a divider. Releasing after 45 stationary ticks still left one at the corner. At 90 ticks
they moved 15 cm by steps 2320 and 2325. On 42007, riot officer 34 spent 215 ticks
at the ambulance. A 120 tick release clears the gap at 4356 (previously 4818).
The final pilot clears the fight, but the rapid decision count goes from two to four.

On the revised 24 known cases, 17 packed runs match the first B. Four of the seven changes
begin with a search after losing sight, two with a blocked regroup order and one with
the gap by the ambulance. The pilots clear 12 and die in 12. Ordinary 42007 and Dent
42022 now clear. Dent 42023 now ends in a wave 6 death at step 5642. The pilot on
42011 now dies a wave earlier. These are aggregate outcomes after the pilots respond.

The final 31 holds include 24 stationary sentries, one braced patrol officer, five
quiet stops and one new push. On Dent 42022 wave 4, the green lobber 49 starts
at (150.017, −3.05) on step 4653 and stays within 15 cm through step 4891. The
motor pushes into the lower edge of the upper wall on 199 of those 238 ticks.
A new windup ends the count. It stays at y −3.05 from 4548 to 5269, including
actions and sideways motion. See the 15 second clip at review/recheck.html#remaining.
The push count still falls from seven to one. Rapid decisions drop from 8.07% to
2.96%, slightly above the first B at 2.89%. Both movement targets still pass.

The revisions also bring a cost. With `--seed=42011 --bot=average --waves=6 --sky-n39=rain`
and a standard loadout, officer 1 leaves a blocked order at step 1014, releasing 7.
All reach the first live boss frame of wave 5 at 110 HP. B is inactive in that wave.

| 42011 build | First live step in wave 5 | Died |
| --- | ---: | --- |
| Main | 6924 | Wave 6, step 9492 |
| First B df23406ea | 5042 | Wave 6, step 7608 |
| Revised B ddb1ff121 | 5160 | Wave 5, step 5822 |

### Limits and regressions

- A turn in assigned goals may never become visible. Projecting 15 cm of actual motion
  each way gives 16 to 14 in the original 30, 34 to 12 in the first 24, 14 on
  recheck and zero to one in the controls. The largest unexplained surviving turn in the
  original cases is officer 7 on chance-14, steps 366–420, 0.465 m out and 0.868 m back.
- Larger turns became more common. Requiring 50 cm of actual motion each way on
  the same 24 gives one on main, four on the first B and five on the revised B.
  Three are contractors. The two patrol officers change sight between orders.
  See review/turns.html for the reconstructed paths.
- Counting every mobile hold, including braced and quiet waits, gives 18, 13 and
  seven on those 24. The first B misses the half target under this broader rule.
  Both checks are additional diagnostics after the first blind pass.
- Early pressure increased. Over the first 600 common steps of wave 1, cut to the
  shorter wave, the original pilots lost 508.8 HP combined on main and 596.4 on B.
  The scripted chance encounters account for 75.6 of the difference. Chance-13 loses
  49.2 by step 788, up from 22.8. The 24 blind pilots lost 177.6 and 188.4 HP.
  The revised B opening totals match the first B.
- Walk-9 clears on main. B dies in wave 3 at 4730 with winch 38 nearby. With
  `--new-foes=off` both clear. In a separate expert 2 legacy control the last officer
  on main stays blind at the car for 3,602 ticks. B lets a lone member leave on a lost
  sighting. On the recorded approach the member sees again at 2747.
- The artificial `--wave-timeout=8` stress test goes from three forced overlaps to four
  on expert 6 as B lives longer. Expert 2 goes from five to four. Regular live pilots
  retain the shipped timeout. Pushing old inputs after the fight branches causes six
  timeouts and four unfinished tapes on the first 24, seven and four on the final pass.
  The additional old-tape timeout was on Dent 42023.
- A 36 tick fixed commitment retained obsolete goals. On eight known cases and three
  controls it gave 22 reversals in 209 short intervals. The broad progress rule gave
  15/162 and selective tracking 7/381. The corner fix gave 9/389. I kept it because
  of the mirrored escapes.
- On the combined street the radio and partner cues at frames 2042–2075 are readable.
  Drums obscure the staged partner's feet at 150–247. Damage numbers obscure the
  fall of 22 at 2661. SWAT 33 continues its final pose through frame 3792.

## Verification

The original 30 reproduce all 72,868 archived 41b steps and packed inputs on main.
The corrected 30 and three controls preserve all 87,775 packed steps from df23406ea.
Of 484,642 paired actor samples, 1,901 changed only the recorded reason, its tick or
the reported goal when resuming a group call. Each accepted pilot replayed twice.
The exact checks cover packed commands, checkpoints, event timeline, final state
and raw observer trace within the same revision. The first changed tick also matches
on the forced old input for all original and new cases. The benchmark normally loads
a fresh scene per repeat. Separate processes also match in the rain 11 check and all
11,661 steps of the final 42007.

The pilot used to spend a shared route budget. Commit bc1fc3f8e isolates that work.
The three listener and stage lifetime fixes also apply outside B. The diagnostic
windowed run went from 944 outstanding objects with 200 resource warnings to
258 zero-reference entries. The old allocator and resource errors cleared. Residual
object messages remain. Reduced motion and reduced gore matched all 51,528
actor samples on the same recorded approach.

The wrap-up checks passed 351 GUT tests in 49 selected scripts and all five
observer tests. See `project/tests/unit/test_gauntlet_regular.gd`,
`project/tests/unit/test_squad_decision.gd`, `project/tests/unit/test_squad_posts.gd`,
`project/tests/unit/test_squad_car_gate.gd`, `project/tests/unit/test_squad_regroup.gd`,
`project/tests/unit/test_squad_regroup_stops.gd`, `project/tests/unit/test_squad_kerb.gd`
and `project/tests/unit/test_shoulder_crossing.gd` for focused reproductions.

The larger run left 16 orphan nodes in three existing tests. The same three show
identical counts in the pre-night main log. A separate run of all 14 changed test scripts
passed 89 tests with no shutdown warning.

The larger selection retains the existing allowlisted InputMap warning in
`project/tests/unit/test_gauntlet_street.gd`. Other checks include
`project/tests/unit/test_contractor_pressure.gd`,
`project/tests/unit/test_squad_shoulder.gd`,
`project/tests/unit/test_bot_street_path.gd`,
`project/tests/unit/test_stance_sound_lifetime.gd`,
`project/tests/unit/test_tonnage_lifetime.gd` and
`project/tests/unit/test_arena_effect_lifetime.gd`.

In the main checkout see build/n42-masters/mind/proof/DETAILS.md and REPRODUCE.md
for the test setup, decisions and rejected variants. The csv folder lists first changes,
holds, coverage and digests. The data folder retains raw traces and input logs. The
additional bench source lives under proof/final. The tracked film fixture has a dev
ledger review on 2027-01-31. The director owns the combined timing and release gates.
