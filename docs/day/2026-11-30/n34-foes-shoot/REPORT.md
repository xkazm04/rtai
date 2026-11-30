# RTAI n34, package foes-shoot: report (2026-11-30)

Branch `n34-foes`, slot `gtai-wt/n23-loop`, base `main` = `2e64c1baf`. Builder: Claude sub-agent (Opus), about 3.5 h.
Commits: `1e1d30af8`, `ac396f21b`, `6c28befce`, `782decea9`; director: this report and the NEED director flag lines.

**In one paragraph for a player:** the patrol cops, SWAT and contractors keep shooting. A cop's gun reloads while he
walks or waits for a firing slot, and after his squad loses men he breaks for 1.5 s instead of 3 s. On the take, the
wave-1 cops stand over the bodies and keep firing instead of walking off; the air round Rivet is busier and wave 1
clears sooner because the cops stay in reach. F2 (SWAT flank to cover) and F3 (riot rank that holds) were built
behind flags, missed their bars and stay off.

## F1 cops shoot more (ON)
- `project/features/combat/squad/foe_press.gd` (new) wired in `arena_squad.gd` (closed-trigger path), `squad_mind.gd`
  (retreat length), `foe_sig_shift.gd` / `foe_sig_peek.gd` (no double reload), `enemy_roster.gd`; `enemies.json` squad
  `gun_reload: "always"`, `ranged_panic_scale` 1 -> 0.5. A `max_shooters` cap (prologue, pit) resets both to the
  before. `--foe-press=off` is the before.
- 20 paired seeds, average bot, waves 1-4 (`waiting.mjs --idle` at `1e1d30af8`), off -> on:

| measure | off | on | bar |
|---|---:|---:|---|
| ranged idle share of clear in-range time | 33.85 % | **18.99 %** | <= 29 %: PASS |
| rounds per living ranged foe-second | 0.419 | 0.522 | +25 % |
| ranged close+back share | 67.6 % | 70.9 % | not lower: PASS |
| tell (wind-up) share | 3.0 % | 3.1 % | kept (a unit test pins the wind-up before the first round) |
| waves 1-4 damage taken (HP) | 78.52 | 80.69 | paired +2.17, sd 21.2: Calls |

- Idle causes (foe-ticks): morale retreat 22,035 -> 9,926; late cooldown 16,481 -> 2,217; opening cooldown 16,480 -> 1,332.
- Takes (seed 3 wave 1, left `ac396f21b` | right `6c28befce`, following a patrol cop):
  `gtai-masters/n34/foes/press_wave1_side.mp4` (32 px/m, 20 s; foes firing per second 0.8 -> 1.4) and
  `press_wave1_64_side.mp4` (64 px/m, 15 s). Frames at 4/8/12/16 s (`evidence/n34/foes/press/take_frames.jpg`): at 8 s
  the right has more muzzle flashes and the cops stay on Rivet; by 16 s the right has cleared the wave.
- `test_foe_press.gd` 8 tests; mutate `foe_press.gd` **20/20** killed.

## F2 SWAT flank to cover boxes (OFF, MISS)
- `foe_sig_pair_cover.gd`: the flank point is a box corner that sees Rivet, >= 50 deg off the holder's line, 4-16 m from
  the mover, outside the squad's cover-search budget. `--foe-flank=off|cover`; SWAT row `flank_cover` false.
- `project/dev/foes_n34/pair_probe.gd`, 10 seeds x 10 waves: flank share 12.67 -> 13.45 % (bar 20: MISS), median leg
  1.08 -> 1.00 s (bar 1.2: MISS), median distance to goal 20.8 -> 13.7 m, legs that arrived 13/76 -> 19/84.
- Cause: not the goal. A leg is cancelled after about 1 s (about 5 m) by the leg logic in `FoeSigPair._decide`
  (partner inside the danger radius, holder losing sight, mover unavailable).

## F3 riot rank that holds (OFF, MISS)
- `foe_sig_wall_hold.gd` used by `foe_sig_wall.gd`: keeps the rank's left-right order unless a re-sort saves 0.5 m per
  cop; slides a slot behind a prop toward Rivet until it sees him; paces the rank centre at 0.9 x walk, <= 90 deg/s.
  `--foe-wall=off|hold`; riot row `rank_hold` false.
- `project/dev/foes_n34/wall_probe.gd`, 20 seeds x 6 waves, six-signature default. Base: in slot 73.15 %, whole rank
  intact 59.6 % of rank ticks; misses (cop-ticks) near 1-3 m 6,770, line blocked 4,858, far 2,315, no slot 651; no stall
  over 3 s in 20 seeds (worst 1.4 s: that bar already met).
- Hold + pacing, 16 paired seeds: in slot 73.27 -> 72.19 %, intact 60.8 -> 54.4 % (bar 85: MISS); with shove damping
  instead of pacing 70.7 %. Plate 0.5 front unchanged. Pacing removed the slot jumps on Rivet's sidestep and nothing
  improved, so those are not the cause; the "near" misses are the biggest group.

## Tests, lint, scenarios
- Unit (full): 4930 passed, 2 failed (F1 re-pins, both pass after the fix), 2 skipped; one flake `test_audio_driving`
  (radio). Selected re-runs 40/40 and 18/18. Lint 19/19 on every commit. Scenarios 68/68, nothing re-pinned.
- Quest 1, the city sim and parity are untouched (quest 1 has no squads; the prologue resets through the shooter cap).

## Digests and DECISION lines
- Re-pinned on purpose: `test_foe_ranged_panic.gd` (shipped retreat 180 -> 90 ticks). Kept on their old meaning:
  `test_foe_gait.gd` (the legacy trace also sets the old reload and full retreat), `test_player_motion_dash_chase.gd`
  (measures a full 3 s panic run).
- Three `2026-11-30` lines in `docs/decisions.md`: F1 flip; F1 re-pins; F2/F3 kept off with their numbers.

## Flags
`--foe-press`, `--foe-wall`, `--foe-flank` in `launch_args.gd` and the gauntlet's flag list with value checks; debt
baseline updated with `--accept-regression`. Director: the same three added to `project/dev/foes_n31/play_take.gd`
KNOWN (+ value checks in `take_args.gd`) and `project/dev/foes_n33/kind_probe.gd` KNOWN + GAME_FLAGS, so takes and
kind probes can compare by flag.

## Calls for the owner
- **F1 difficulty.** Since the riot plate 0.5 verdict the base already costs the average bot 78.52 HP in waves 1-4 (over
  n33's 71.2 rail). F1 takes it to 80.69 (paired +2.17, sd 21.2: inside noise). F1 stays on because shooters waiting was
  the complaint. To bring waves 1-4 back under 71.2, the plate 0.5 -> 0.75 is the bigger lever.

## Next steps
1. F2: log why each SWAT leg is cancelled in `_decide`; let a leg to a cover corner run until it arrives or `swap_s`
   ends; re-measure with `--foe-flank=cover`.
2. F3: split the "near" misses in `wall_probe` by cause (the token cop's attack step, the steering limit in
   `gaits.steer`, the depth catch-up) before another fix.
3. F1: owner look at `press_wave1_side.mp4`.

Evidence: `evidence/n34/foes/` (`press/`, `pair/`, `wall/`).
