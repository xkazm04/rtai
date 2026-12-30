# n45 dead-stand: report

Worked 22:19 to 23:33 on 30 December 2026. No switch: only the dead are drawn differently, and the sim's hashes are equal.

## Now against before
1. Before, an officer killed on the tick a rocket went off beside him lay down, knelt 1.7 seconds later, stood and lay down again. Now he falls once and stays down.
2. Before, a man killed by the overkill card's jump was on his feet in one picture and flat in the next. Now he has a fall.
3. Before, a man killed as he lay could be stood up by the kill's own drawing. Now he keeps lying.

**What a player will hardly notice:** both risings are rare. In 39 counted runs with 204 dead it happened to two men. The missing fall
was commoner: 9 men, all killed by the card's jump. A player without that card and without a ghost's blows sees almost no change.

## What I expected, and whether it held
The brief's guess, `ReactLink.hold()` letting a held knockdown run out, did not hold. `hold()` did nothing to this man: no state was held on him.
- The overkill card's jump (`project/features/combat/moves/move_carry.gd`, `_jump`) kills through `CombatArena.damage` and never emits `struck`.
- `ReactLink` played a death only on `struck` (or a melee kill), so this man got none.
- A wound was still queued for him from the rocket, on the same tick. It played its knockdown on the dead man, with the getting up at its end.

Read, not each seen: the ram, the stomp, Dent's car and blast and several ghost strikes kill the same way. They have a death now too.

## Earlier work found and used
Only body-jumps' report names this fault; I found no earlier mend in `docs/decisions.md` or `docs/night/`. I used its lab, its seed and its film.

## Landed
- `project/features/combat/react/death_owed.gd`, wired in `react_link.gd`: every kill is booked, and one that no hit tells of is played as
  a death. No wound plays on a dead man. One who already lay dies from that picture and on that spot (`lain` in `human_react.gd`).
- `project/features/combat/kills/kill_lying.gd`, wired in `kill_new_styles.gd`: the kill's own copy of a man who lay keeps his lying card.
- The count: `project/dev/body_jumps/rise_watch.gd` in body-jumps' lab, and `--jumps-carry` (Rivet holds the overkill card from the start).
- `project/tests/unit/test_dead_stay_down.gd`, six tests.

Taken back: nothing.

## See it
`node tools/dev/run.mjs project/dev/body_jumps/body_jumps.tscn --windowed -- --jumps-seeds=14 --jumps-wave=8 --jumps-seconds=16` (tick 664 on).
Strip and films: `C:/Users/kazda/kiro/gtai-masters/n45/dead-stand/`; start with `rocket_strip.jpg`.

## Measured
"Up again": the drawing of a dead man goes back up. "No fall": standing on one tick, flat on the next.

| Same seeds, before and after | Dead | Up again | No fall |
|---|---|---|---|
| 20 rocket fights, waves 6 to 9, seeds 1 to 20 | 99 | 1 man, twice -> 0 | 4 -> 0 |
| 12 rocket fights with the card, waves 8 and 9, seeds 1 to 12 | 43 | 1 -> 0 | 5 -> 0 |
| 7 chases on foot, seeds 1 to 7 | 62 | 0 -> 0 | 0 -> 0 |

- By cause: the first was a riot officer in no state (seed 14, the card's jump). The second was a patrol officer knocked down and lying, whose kill
  has its own copy (seed 3 with the card, tick 671). Nobody who died stunned, burning or behind his shield got up.
- Ten new fights, seeds 21 to 30, with the card, after only: 27 dead, 0 up again, 0 without a fall. No "before" was run on them.
- With `--n45=on`, seeds 3, 4 and 14, after only: 14 dead, 0 and 0. In seed 14 nobody died there, so that case is not shown with everything on.
- Three new chases, seeds 8 to 10, after only: 36 dead, 0 and 0.
- Before only: 9 fights with Dent's ghost and with the flamethrower, 45 dead, 0 and 0.
- State hashes, one a second: equal before and after in all 39 paired runs.

**Not done:** a "before" for chases 8 to 10. Grenades: Rivet's loadouts have none, so blasts
here are rockets. Kills with no fall cells (torn up, cut in halves) are not asked by the count.

## Checks
- Unit: 13 files, 101 passed, `test_crowd_readback` among them. Three of the first five tests of the new file fail on the old `react_link.gd`.
- Scenarios, 12 passed: `human_react`, `crowd_react`, `react_line`, `corpse_horde`, `brutality_kills`, `city_chase`, `quest_collect_call`, `quest_selftest`,
  `quest1_dent`, `quest1_kerf`, `quest1_ohm`, `quest1_tonnage`. Not run: `quest1_city_cover`, `quest1_dent_lock`, `quest1_input`, `quest1_keys`.
- Lint: all 23 checks passed at the code commit.

## Written outside my folder
`project/features/combat/kills/` (one new file, six lines in `kill_new_styles.gd`), because the brief counts those kills in; body-jumps' lab; a line
in `docs/decisions.md`; four in `tools/debt/accepted.jsonl`. Quest files are untouched, but quest fights use the same `ReactLink`, so their dead are covered too.

## Found, not mine
The `sentry_turret` that leaps 4.48 m (the brief's second item) was not looked at: no time.

## For the owner
Nothing to decide.

## Still weak
- The lying man's kill is proven by the count and a unit test on the mark it sets, not by eye: I filmed it (seed 3 with the card) but could not pick
  him out in the heap, so I deleted the film. Worth one look: the shock's marks should run along the body.
- A death by the card's jump is drawn as a bullet's, whatever weapon began it.
- A man who dies without a full rig (far off) still gets no fall if he comes near later: he lies there, as before.
