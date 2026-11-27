# REPORT lane foes, run n33 (draft 2, 2026-11-27 ~16:40)

Branch `n33-foes`, worktree `gtai-wt/n23-prologue`, base `int-n32` = `e4927ff3c`. Owner's themes for this lane:
enemy design and animations, AI of different enemies. Running draft: written at hour 4, replaced every ~6 hours.
Gate: none yet (first lane gate in the 17:00 slot).

## What works

- **Item 1, the measure of the complaint (done).** Every kind's behaviour is read from the sim's own state per living
  foe tick, 20 seeds, average bot, gauntlet waves 1-10 (`evidence/n33/foes/item1/base/kinds.md`). What it says, in
  play terms: every gauntlet kind spends most of its life walking toward or away from Rivet (close+back: patrol 46+,
  swat 48+, contractor 51+31, gunner 57+32, thug 76+9, riot 82+6 %), **nobody flanks (0 % for every kind)**, nobody
  uses cover (<= 4 %), and the gunner never telegraphs (tell 0 %). The cause (`evidence/n33/foes/item1/b5_cause_and_plan.md`):
  the n32 share 0.9 hands a fire token to every ranged foe in a wave under 10, and cover, flank and the peek cycle
  all run only for token-less foes, so every shooter strafes the same ring.
- **Item 1, the blind test (base).** From 4 s dot clips (sprite replaced by a dot), a fresh judge named **4 of 18 clips,
  0 of 9 kinds on both clips** (`evidence/n33/foes/blind/base/score.md`). This is the bar the signatures move (8 of 10).
- **Item 1, the guard rail.** Average bot's damage taken in waves 1-4, 20 seeds: mean 61.9, sd 22.9; rail <= 71.2
  (`evidence/n33/foes/item1/base/rail.md`).
- **Item 1, the signature frame.** `--foe-sig=none|all|<kind+kind>` with a per-row `signature` in `enemies.json`
  (`20043a408`); default `none` is byte-identical to the base (seed 1, tick 3301). First signature: the robot thug
  charges straight at a Rivet it can see and waits at claw range for its token (`d62be8ac7`).
- **Item 1, robot thug charge + pressure** (`d62be8ac7`, `bda2b6bcf`, `0c6238745`;
  `evidence/n33/foes/item1/sig_charge/sig_charge.md`, 10 paired seeds, `--foe-sig=robot_thug`): the thug charges
  straight at a Rivet it sees, and a thug waiting for its attack slot now circles him at claw range instead of
  standing (round 1 stood: hold 9 %). Round 2: hold 2 %, close+side 86 %, it fights at 4.3 m instead of 6.3 m, its
  damage/min is unchanged (15.65 vs 15.76), the bot's damage paired -11.7 HP (sd 50: noise). What a player feels:
  a pack of thugs stays on top of him and circles, ready to swing the tick its turn comes; standing still next to a
  thug is never safe. The `back` bar (<= 3 %) misses at 9 %: the probe classes an orbit step with a small outward
  part as backing off.
- **Item 1, SWAT pairs** (`89cbb58f9`; `evidence/n33/foes/item1/sig_pair/sig_pair.md`, 10 paired seeds,
  `--foe-sig=swat`): SWAT pair up; one holds and fires while the other runs to a flank 90 degrees off, then they swap.
  Flank 0.5 -> 17 % of their life (bar 20), hold+fire+cover 16 -> 26 %, walking toward/away 83 -> 55 % (bar 50), damage
  per minute +4 %, the bot's waves 1-4 damage +1.3 HP (sd 12). What a player feels: SWAT no longer walk at him in a
  line; one keeps him pinned while the other comes round his side. Take owed.
- **Item 1, robot gunner plant** (`e4c7c2d88`, `90e119705`, `6748dedc3`; `evidence/n33/foes/item1/sig_plant/sig_plant.md`,
  6 paired seeds): with `--foe-sig=robot_gunner` the gunner stops, aims for 0.9 s (tell 0.3 -> 17 % of its life), fires
  a five-round stream that turns at 50 deg/s, then sidesteps out of its own line. Take:
  `gtai-masters/n33/foes/sig_plant_gunner_side.mp4`. What a player feels: the gunner now warns before it fires and
  its stream can be outrun sideways. Misses: it still walks 56 % of its life (bar 50) and its damage/min fell 32 %
  (noisy at 18-20 gunners an arm; to be re-set at 10 seeds).
- **Item 2, the claw.** The thug's claw strike was redrawn as a forward thrust on both attack sheets (`c03ac0335`,
  p70 + p55), drawn half-width at p70 front 0.57 -> 0.25 m, and the hit now matches the drawing
  (`claw.hit_half_width_m` 0.57 -> 0.25, `5657701dd`). Lab on the shipped data (`evidence/n33/foes/item2/claw_shipped.md`):
  sidestep hits 16/51 -> 11/51, unfair 0, straight-on still 34/34. What a player feels: a walk-speed sidestep started
  0.2 s or more before the strike now clears the claw (before, only up to 0.35 s before).

## What does not

- **Patrol peek does not engage** (`2d1fa455b`, `b8274d3bd`, `evidence/n33/foes/item1/sig_peek/sig_peek.md`): with
  `--foe-sig=patrol_cop` the cops' cover share is 3 % (bar 35, base 1.3), so the hide-peek-burst cycle almost never
  runs in the gauntlet street; damage +17 % (noise band). Cause call running (`evidence/n33/foes/item1/sig_peek/cause.md`).
- The thug take (`gtai-masters/n33/foes/sig_charge_thug_side.mp4`) is a wave-8 crowd: the thugs' circling is not
  readable in it. Re-take owed.
- Signatures are behind `--foe-sig` (default `none`) until every accepted kind has its numbers and take; the default
  flips once for all of them (one digest re-pin). The blind test after is not run. Gauntlet takes so far: gunner plant
  (diverged sides, a behaviour take, not same-tick).
- The 5/51 claw bar is not reachable by width: a zero-width line still hits 7/51 (sidesteps started in the last 0.2 s,
  where Rivet's own 0.6 m body still covers the aim line). Restated bar: the same rule the riot baton meets.
- Item 3: the cop diagonal walk columns were redrawn 10 times (`11b4c9160`) and every drawing missed (slide 19-25 px
  against the bar 4): the image model keeps the same boot in front in every frame. Building the legs offline from
  drawn parts also missed, by measure and by look (`83ed4828f`, `evidence/n33/foes/item3/b13_contact.png`: the hands
  and pistol hang over the thighs, so every moved leg carries cut arm pixels). Item 3 diagonals are parked behind
  items 1, 2 and 4.

## What blocked or slowed you (minutes)

- Pre-commit hook on a loaded machine: ~145 (b1 commit killed at 20 min + stale index lock; a2's 70-minute call
  landed nothing: `tools/merge/morning_run.break.test.mjs:134` fails under load; a4's hooks ~35).
- `git worktree add` of a side tree: ~12; Astra cannot run in a side worktree (cwd fixed): one call abandoned.
- Base sweep seeds 22-107 s each under machine load (other projects' Godot runs).

## Calls for the owner

(none yet: each kind's signature comes with numbers and a clip; the default flip of all signatures is the first)

## Merge notes

- `NEED director`: `project/dev/gauntlet/gauntlet.gd` declared `KNOWN_FLAGS`: append `"--foe-sig"`.
- `NEED director`: `tools/merge/morning_run.break.test.mjs:134` is a timing test that fails under load.

## Next steps

Signatures one kind a call (gunner plant running, then patrol peek, swat pair, riot wall, rocket still, contractor,
shield screen), blind test after; claw sidestep take at 64 px/m; cop diagonals offline leg build; silhouette test;
cover and shooters finish + mutate pins.

## Builder ledger (so far)

| call | min | verdict |
|---|---|---|
| b1-kind-probe (opus) | 78 | accepted |
| a1-dot-clips (Astra) | 31 | accepted |
| b2-claw-art (opus) | 60 | accepted |
| a2-land-sweep (Astra) | 70 | bounced (hook flake, nothing landed) |
| b6-sig-frame-charge (Astra) | 1 | abandoned (cwd) |
| b4-cop-diagonals (opus) | 56 | accepted (negative result) |
| b5-sig-cause (opus, read-only) | 17 | accepted |
| b8-base-seeds (sonnet) | 49 | accepted |
| j1-blind-judge (sonnet) | 1 | accepted |
| b10a-claw-ship (sonnet) | 12 | accepted |
| a4-land-then-frame (Astra) | 72 | accepted (partial: charge not measured) |
| b9-sig-gunner-plant (Astra) | 60 | accepted (partial: 3/5 bars, no mutate) |
| b13-cop-diag-legs (opus) | 18 | accepted (negative result) |
| b11a-silhouette-tool (sonnet) | 5 | accepted |
| b12-thug-charge (sonnet) | 63 | accepted (partial: take refused by play_take flags) |
| b7-sig-patrol-peek (Astra) | 2 + 37 | bounced (my allowlist), then accepted partial (factory call not wired) |
| b12b-thug-pressure (sonnet) | 66 | accepted (take not readable, final mutate cut off) |
| b7c-peek-wire-measure (sonnet) | 12 | accepted (1 of 4 bars) |
