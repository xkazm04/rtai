# n45 hit-felt: a boss's blow is felt like one in the street

Behind `--hit-felt-n45`, off by default. Only the picture.

## Now against before
1. Before: in a boss arena no hit gave the red edge or the hurt push, and three of Krump's four heavy blows (22 to 26 % of
   Rivet's health) did not shake either. Now every hit there tints and pushes, every heavy one shakes.
2. Before: Rivet lost oil to the tazer alone. Now a blow of 15 % of his health or more costs him oil, in every mode.
3. The street and survival were already answered: a round is exactly as it was.

**Expected** (the brief): ordinary hits answer weakly, because `player_hit` is rarely sent. **Held?** Half. Nights n36 and
n39 had closed that for the street; nobody had noticed that the boss arena never mounts that layer.

## What answers a hit (seed 7, 40 s each, hits answered within 3 ticks)
| mode | hit by | n | most health | red edge | push | shake | sparks | flinch | oil | pad |
|---|---|---|---|---|---|---|---|---|---|---|
| street | pistol | 15 | 1.2 % | 15 | 15 | 0 | 14 | 15 | 0 | 15 |
| street | pounce | 1 | 18 % | 1 | 1 | 1 | 1 | 1 | 0 -> 1 | 1 |
| survival, off | pistol / pounce | 15 / 3 | 1.2 / 18 % | all | all | 0 / 3 | all | all | 0 | all |
| Kronk | sweep | 2 | 17 % | 0 -> 2 | 0 -> 2 | 2 | 2 | 2 | 0 -> 2 | 2 |
| Kronk | magnet | 1 | 4 % | 0 -> 1 | 0 -> 1 | 1 | 1 | 1 | 0 | 1 |
| Krump | medal | 18 | 3 % | 0 -> 18 | 0 -> 18 | 0 | 18 | 18 | 0 | 18 |
| Krump | megaphone | 3 | 22 % | 0 -> 3 | 0 -> 3 | 1 -> 3 | 3 | 3 | 0 -> 2 (the third took 6 %) | 3 |
| Krump | shell | 1 | 26 % | 0 -> 1 | 0 -> 1 | 0 -> 1 | 1 | 1 | 0 -> 1 | 1 |

"Pad" counts pulses asked of a rumble node the counter adds; no pad was held. A desktop has no rumble row, so there it stays still.

**Too much?** Shakes in the worst second: street 1 and 1, Krump 1 and 1, Kronk 1 -> 2. The camera is more than 1 px off for
187 -> 297 of 2392 ticks (Krump), 410 -> 416 (Kronk), 162 and 162 (street). Hits on Rivet by Krump are never closer than 31
ticks; the edge is gone after about 20. Seed 8, Krump: 27 hits, edge and push 0 -> 27, shakes 1 and 1.
**State hashes are equal** off and on: street, Kronk, Krump on two seeds, and Kronk and survival with `--n45=on`.
**With `--n45=on`:** Kronk's edge and push 0 -> 2, oil 0 -> 1; survival's oil 0 -> 1, nothing else moves.

## Earlier work found and used
n36 hudfx U2 (`HitTone`, `FeelCam.hurt`, its numbers unchanged), n39 `HitSpray` and `RivetBeats`, d5 `CombatBlood.hit_robot`,
n45 sound-gaps (listen to `damaged`, never send `player_hit`; the shape of its counter).

## Landed
- `HitFelt` (`project/features/hud/hit_felt.gd`), mounted by `CombatOverlays.feel_hits`: with the overlays only the oil,
  without them (the boss arena) edge and push too. A light hit pushes at most once in 8 ticks, fire never. The setting
  "hit reaction" and reduced motion count; the setting reduced motion now also reaches the arena's view (switch on).
- `tools/hits/hit_count.mjs` with `project/dev/hit_felt/`: the counter; `--shots` saves a still 4 ticks after a hit.

**Left out:** the whole `CombatOverlays` in the arena (enemy bars and numbers over the boss's own bar); oil for every round
(15 in 40 s, each dripping 6 s). Both were decided on the counts, not filmed.

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --boss=krump --boss-brain=on --duel-kit=on --stance=on --hit-felt-n45=on`
Takes: `C:/Users/kazda/kiro/gtai-masters/n45/hit-felt/` (`krump_off.mp4`, `krump_on.mp4`: seed 7, ticks 440 to 739).

## State
- Lint: all 25 checks pass at the code commit (two inherited debt rises left for the merge).
- Unit: 45 passed over `test_hit_felt` (new), `test_hudfx`, `test_hit_tone`, `test_impact_spray`, `test_handheld_rumble`, `test_crowd_readback`.
- Scenarios, switch off: 16 passed (`city_chase`, `rivet_city_fight`, `arena_pit`, eight of quest 1, three of the prologue, two quest). Full suites not run.
- `nogo.mjs`: no quest file touched. Quest 1 mounts `CombatOverlays`, so with the switch on a hard blow spills oil there too; that was not played.
- Load: shared computer, one engine at a time; nothing here is a time measurement.

## Written outside my folders
`project/features/hud/combat_overlays.gd`, one line in `project/dev/arena/arena_game.gd`, one flag row, `docs/decisions.md`, one debt line.

## Found, not mine
With this switch off, the setting "reduced motion" does not reach the hit camera (`FeelCam`) in the boss arena: only
`CombatOverlays.attach` hands it to the view, and the arena does not call it. Other effects ask `MotionPolicy` themselves.
Read in the code, not tried.

## For the owner
Switch it on? Recommendation: yes. Watch one Krump duel; if the red over the pale floor is too much, the number is `MAX_PEAK` in
`project/features/hud/hit_tone.gd` (shared with the street).

## Weak
- The brief's baton, Kronk's slam and the tazer never hit Rivet in these runs: no still, no count. A baton goes through the same `damaged` signal.
- Free roam, King, Torque and Servo were not counted. The arena line serves all five bosses alike.
- What a player will not notice: the oil after Krump's shell, under the edge and the ring. After Kronk's sweep it can be seen.
- Fire on Rivet did not occur in any run; only a unit test holds that it never pushes.
