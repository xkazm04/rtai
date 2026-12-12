# Torque • Read him with the floor bare

12 December 2026 · n38-x-tells · base 4b54d4c75

**I would play the duel with zones off.** Watch the arm outside Rivet's silhouette.
When it reaches back, guard or step away. When it tucks in, get ready to parry.
I can make that choice in the open. I still can't reliably judge the edge of a
landing, and I lose his feet against the north wall. This is a judgement from
the game films. No human playtest or recognition study ran here.

## Design note

The original jab and cross asked for different answers with the same drawing.
At frames 847 and 905 of the baseline, the tool sticks out over Rivet both times.
I wanted a cue that survives contact and works in silhouette. More sparks alone
would compete with Rivet's blade. Moving the arm as a cutout would uncover a hole
in the chest. Instead I used his existing four attack drawings, shifted his weight
about the sole, then put a brief catch of light on the metal at the actual lock.
The straight-down camera uses the existing arm joints. No new art.

## How it plays

**Gap 1. Read the attack.** His nine wind-ups have different outlines at 150 ms. The
cross stretches back, the jab stays high and close, the heavy sinks onto both
heels. A hook opens to the side. The spin winds against its eventual direction.
The lunge leans forward, the burst levels the barrel and the wall-kick rises.
The feint drops the hand on tick five. A held beat lifts his guard, then he
settles before picking. His shoulders dip at lock. One cream glint means a parry
can turn the blow. The forked vermilion spark means it cannot. Wait for the
hand to start forward to parry. Raising the guard at the glint is too early.

**Gap 2. Answer Rivet.** Previously led attacks could fix their target on the first
tick. He tracks until the plant and commits to that target. The hands leave 17
ticks of fixed aim. A blind or unreachable hand strike or burst is pulled at
the plant and still costs the cooldown. Cover stops contact. In the final seed 1 film the wall still hides both fighters' feet.
Against a turtle he can start and pull several attacks in a row there. Three
attempts at withholding the picks led to worse play.

The seed 1 probe has 50 wind-ups. Forty reach the active state, including
three feints. Eight go straight to idle at the plant and two end in a stance
break. In those 40 completions, 27 more from the first 3,000 frames of
human seed 2 and 33 from kite seed 3, no facing changed from the plant to the end of
wind-up. Over that initial tracking period, 37 of the 40 seed 1 wind-ups
turned more than one degree from their starting heading. Only 3 of 53 did
so at base when compared over the same interval for each attack. The
comparison uses the new authored wind-up minus lock in sim ticks, so hit stop
does not move the sample.

**Gap 4. Reward defence.** The parried phrase still leaves him rebuffed. He sags and
rocks on impact, leaving the low hand visible during the punish. In seed 1
Rivet dealt about 44 damage during the reels, up from 40 across more reels
at base. Some openings still occur out of reach. The middle can still drag,
especially with guns. No change to HP, damage, tell durations, guard cost or
the length of the reward.

## Evidence for the read

`project/tests/unit/test_torque_silhouette.gd` samples the production card at a
fixed sole and 32 px/m. At tick 9 of each wind-up, count the pixels that belong
to just one of two silhouettes and divide by their union. Alpha threshold 0.5,
eight equal headings, 36 pairs each. No colour, sparks, camera motion or travel.
I used 0.25 as a regression threshold. Different outlines alone cannot say how
fast a person learns the answer.

| Measure | Base | Final |
|---|---:|---:|
| Average difference, 288 pairs | 0.0000 | 0.6836 |
| Closest pair | 0.0000 | 0.3323 (burst and wall-kick, facing right) |
| Pairs clearing 0.25 | 0/288 | 288/288 |
| Hit drawing during wind-up | 124/1,744 | 0/1,460 |
| Hit drawing during held beat | 50/113 | 0/112 |
| Hit drawing during recovery | 573/1,258 | 7/972 (all feints) |
| Hit drawing during parry reel | 348/678 | 0/576 |
| Spins reversing at least 135° in one tick at recovery | 8/8 | 0/8 |

The films also confirm that the early read survives in play. At tick 9 the
baseline put all 54 wind-ups on attack row 0, including 19 jabs and 13 crosses.
Of the 49 final wind-ups that reached that sample, all 15 jabs used the tuck
and all seven crosses used the rear arm. Several moves share a cell. Their
height, tilt and turn are part of the silhouette.

The last five rows of the table count the seed 1 film probes while Torque is alive. The
two fights diverge as the new tracking changes what lands. The held guard's
closest pair against an attack improved from 0.2342 in C4 to 0.2853 in C5.
In a separate stress test at tick 7 (117 ms), hiding a central strip 38 pixels
wide leaves a minimum difference of 0.3573 and a mean of 0.7576, up from zero
on the legacy control. This approximates a central overlap with Rivet. It also
shrinks the denominator, so compare only within that test. The spin still reads as
a turn with a long forearm. It needs a visible shin.

## Two minutes with the floor bare

`M/` means `C:/Users/kazda/kiro/gtai-masters/n38/x-tells/`. The best-first index is `M/frames.json`.

1. **`M/bare_floor.mp4`** (17.5 s). Normal speed. Original on the left,
   new on the right, camera crops following the two bodies. Compare the
   cross and jab at 13–14 s. `M/hands.png` freezes both before lock.
2. **`M/after_off.mp4`** (90 s). The whole human-style duel, seed 1 at
   48 px/m. Look at the opening at 4 s, the wall jump at 41 s and the
   held guard at 74 s. `M/plant.png`, `M/reel.png` and `M/hold.png` show those beats.
3. **`M/burst.png`**. Kite 3 at 32 px/m shows the rare ranged attack
   missing from this final human run. The middle row of `M/scale.png`
   shows two cross and jab pairs at the same scale. In `M/timing.png`,
   human 2 shows the jab, cross, punch and hook in four rows from load to contact.

For a controlled comparison, `M/before_off.mp4` and `M/before_on.mp4` are the
same baseline fight (6,000 frames), and `M/after_on.mp4` matches the final
zones-off fight (5,400 frames). The on/off probes match byte for byte within
each pair (SHA-256 prefixes 4e1e329b at base and 57462a03 after). Each take uses the Torque take scene and the boss camera. The two
versions share a seed, so the opening is comparable. They diverge in play.

Godot exited 0 on the keeper takes and logged cleanup errors at exit in both
versions. One CanvasItem RID, live objects, resources and allocator pages were
reported. The after-off log counted 1,086 instances and 196 resources vs
1,084 and 195 at base. I did not isolate the cause.

## Fight numbers

The same seeds 1–3, 14,400 frames each, brain on, duel kit and stance on, zones automatically
hidden. Values are base → final. Downed counts fights where Torque fell, deaths count Rivet
deaths across the three runs. Time and damage taken are means. Reaction is in ticks, with
sample count in parentheses. Dead periods are counts under 0.5 s, 0.5–1, 1–2 and at least 2 s.

| Bot | Downed | Time (s) | Taken | Deaths | Picks/min | Entropy (bits) | Reaction | Dead periods |
|---|---|---|---|---|---|---|---|---|
| duel | 3/3 → 3/3 | 61.6 → 65.6 | 26.8 → 26 | 0 → 0 | 34.7 → 36.3 | 2.261 → 2.417 | 9.5 (103) → 8.8 (114) | 67/28/27/8 → 72/23/30/9 |
| humanduel | 3/3 → 3/3 | 81.1 → 80.5 | 213.1 → 220.7 | 5 → 4 | 37.5 → 40.9 | 2.42 → 2.575 | 11 (127) → 12 (147) | 89/29/34/9 → 105/29/36/7 |
| orbit | 3/3 → 3/3 | 187.4 → 195.8 | 96.7 → 108.7 | 0 → 1 | 37.8 → 43.8 | 2.655 → 2.721 | 56.6 (271) → 56.8 (309) | 239/102/40/8 → 313/90/48/3 |
| hug | 3/3 → 3/3 | 176.6 → 172.3 | 26.7 → 16.7 | 0 → 0 | 35.4 → 36.7 | 2.353 → 2.368 | 48 (217) → 48.9 (239) | 253/49/52/14 → 250/70/48/10 |
| kite | 3/3 → 3/3 | 206.3 → 187.9 | 89.3 → 131.7 | 1 → 2 | 34.7 → 40.7 | 2.7 → 2.766 | 59.8 (247) → 59.3 (257) | 213/114/57/12 → 254/99/41/11 |

See `evidence/bosses/n38-base-torque.json` and `evidence/bosses/n38-final-torque.json`.
All 30 runs had zero script errors. The last combat change was C3. Later changes are to
what the player sees. The bots read fight state, so these numbers check the cost of tracking
and pulling blows. They cannot establish that a human saw the jab.

At n37's shorter 160 s cutoff the three huggers still fail. At 240 s they all get through
(170.8–173.9 s in the final batch) with no deaths and take less damage than before. Guns
are slow, still safe up close for a bot with perfect dodges. No shove. Additional seeds
6 and 7 at 160 s in `evidence/bosses/n38-c9-torque.json` give two human-bot wins, one death,
and zero wins in each of hug, orbit and kite. Sample sizes are small.

## Cycles

| Commit | What landed and what I dropped |
|---|---|
| 48d07f448 | Different weight and hand position for all nine wind-ups. Kept the whole drawings intact. |
| b58b229b9 | Track, plant, release and recover. A 12-tick hand lock cost the human bot six deaths and a timeout in two runs. Kept 17. |
| 40d544aae | Pull unreachable blows, respect cover and keep the near-side body visible. Forcing a kick around a wall sent him behind it. |
| 2ada0db2d | Catch the light on the metal and hide Torque's own ground shapes. Parallel sparks looked like a symbol. |
| 452d906cd | Show the held beat with a high guard. The low brace looked like a lunge. |
| 1f5105ee9 | Reverted all three blind-pick experiments. One produced a 146.6 s idle stretch, another 45 spins in 73 starts. Kept evidence. |
| d4396b991 | Preserve the opening under hits. Keep the shove, skid, hit flash and six-tick recoil. |
| cd56a049e | Top-down hands follow the fight clock. The previous clip could continue through a pull. |
| 2c08ac814 | Brake to one turn over the live spin. The optional arc follows the hand. |
| 9584978b7 | Test the outer contour at 117 ms behind a 38-pixel obstruction. No further effect needed. |
| aad5bbb06 | Check the lock against the recorded fights. Add the jab and heavy timing exercise. |

See `docs/bosses/torque.md` for the moves and `docs/night/2026-12-11/n38-x-tells/JOURNAL.md`
for the observations, rejected runs and reruns.

## Shared edits

* `project/features/bosses/boss_fight.gd` delegates the existing unlocked tracking call to the move set.
* `project/features/bosses/boss_moves.gd` supplies the five-line hook. Its default calls the same BossTurn.track.
* `project/data/tables/bosses.json` changes only Torque's row. TorqueAim applies the individual locks and leads
  only in a brain duel. The legacy fight keeps the global lock.
* `docs/decisions.md` contains the dated decisions.

No new flags, schemas, assets, digest edits or shared bot changes. Use `--boss=torque`
with `--boss-brain=on --duel-kit=on --stance=on`. The default `--tell-zones=auto`
hides the floor here. Use `--tell-zones=on` to compare.

## Closing checks

Ran serially with the governor from 09:15 until 09:42 local time on 12 December.

| Command | Result |
|---|---|
| `node tools/lint/lint.mjs` | All 22 checks passed over 3,238 GDScript files. |
| `node tools/tests/run_unit.mjs --no-rerun` | Full suite once, exit 1. 6,550 passed, 3 failed, 2 skipped. All 99 tests in Torque suites passed. |
| `node tools/tests/run_scenarios.mjs` | 71/71 passed. No digest changed. |

The failed tests were the native/reference round comparison in
`project/tests/unit/test_city_cop_fire.gd` and both recording checks in
`project/tests/unit/test_city_police_run.gd`. All three logged an out-of-bounds
read at index 6 of a PackedInt32Array. These are the three failures identified
in the brief for the older native DLLs. I left native code and binaries alone.
Two ghost-card tests were pending. Before close, all 2,285 affected tests
passed. The last combat changes also passed all 44 affected scenarios.

Verified the five MP4 files and seven PNG stills with ffprobe. The takes
use the existing game assets. Watching the comparison followed by the
full fight takes 107.5 seconds.

## Calls for the owner

* **Keep zones off for Torque?** Yes for a hands-on trial. Ask a player to call
  jab or cross before the spark and to step out of a wall-kick. Keep the opt-in
  zones for judging reach while the landing still lacks a distinct heel.
* **Shove a gun hugger?** Keep the current guard for now. It preserves the
  160 s result. Try a short, clearly telegraphed shove only if a human can
  comfortably shoot through the long middle at point blank.

## Next

Repeat turtle 4 and human 1 after the respawn work merges. Check whether the
repeated pulled starts and lost reels persist away from the north wall. Then
test the kick poses in `docs/night/2026-12-11/n38-x-tells/ART-BRIEF.md`
before considering any extra effects.
