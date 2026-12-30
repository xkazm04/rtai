# n45 collar-rest: report

**Before** (`--walk-collar-n45=on` alone): guarding, rolling, hit or holding a man, the steel hoop turned back into the
old twisted band, in 24.7 % of the frames of a bot's bare-clawed wave.
**Now, with `--collar-rest-n45=on` as well:** no frame of that wave draws an old sheet, nor of the King fight.
**Off (the default):** the shipped sheets, untouched. One exception that needs walk-collar on: the slam fix below.

## Expected, and whether it held

- Expected: under one moment in twenty with the old collar. **Held: 0 % by sheet**, at both pitches and in the boss fight.
  The count is by sheet: 14 of the 128 roll cells are as shipped, because no collar or only a sliver of it
  shows there. By the roll's timing I estimate under 1 % of the wave's frames.
- Expected: nothing but the collar changes. **Held.** On the sheets no pixel changed farther than 50 texels to the side or
  40 up or down from the collar's middle. In the films the difference is one patch at his neck.

## Earlier work used

walk-collar: its image wording, its packer (`rivet_plate.py`), its texture swap that leaves every table keyed by the shipped
sheet, and its fight film. Its rejected way (one painted hoop carried by code) was not tried again.

## Landed

- Nine twin sheets: guard, beat (hit, deflect, fall), roll and knock-down at both pitches, the hold at the street
  pitch (the boss pitch has no hold sheet). Under `project/features/characters/art/view/p70/stand/` and `project/features/characters/art/view/p55/stand/`.
- The slam cells of the two `rivet_blows_plate.png`: the scrap of the old collar under his chin is gone. This edits
  walk-collar's own twins, so it shows with `--walk-collar-n45=on` alone.
- `project/features/characters/rivet_collar.gd`: which twin is drawn; the guard pose wears its twin after the step is placed.
- `tools/art/rivet_plate_rest.py`: makes the pictures to paint, and packs them.
- `project/dev/rivet_motion/collar_census.tscn`: plays any fight and counts which of his sheets is on screen.
- `project/tests/unit/test_rivet_collar_rest.gd`: six tests, on, off, and on without walk-collar.

Coming from a sheet with a weapon he keeps the old collar through a roll, guard, hold or knock-down, as his armed sheets have it.
Nothing was taken back. **Images: 4 of 8, no retry.** Eleven provenance lines.

## See it

    node tools/film/take.mjs claw_yard --unit=tick --from=200 --seconds=16 --out=fight.mp4 -- --yard=play --bot-style=duel --n44=on --walk-collar-n45=on --collar-rest-n45=on

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/collar-rest/` with `frames.json`; `off_left_on_right.mp4` first, then `fight_pairs.png`.

## Measured

2400 frames a run, headless, the default seed; off and on gave the same frames per sheet, so it is the same fight.

| Share of frames that draw an old sheet, bare-handed | Before | After |
|---|---|---|
| Wave, street pitch | 24.7 % (guard 16.4, roll 5.1, hold 1.8, beat 1.4) | 0 % |
| Wave, boss pitch | 22.9 % (guard 16.4, roll 5.1, beat 1.4) | 0 % |
| King in the arena (only the roll) | 14.6 % | 0 % |

- Films, same ticks: 296 of 960 frames of the wave differ, 94 of 720 of the King fight, at his neck.
- The hoop's orange, as the game grades it (red, 0 to 255): street 215 to 230 (walk 225), boss 189 to 195 (walk 180).

## Checks

- Lint: all 23 pass.
- Unit, `--changed=int-n45`: 8751 passed, 0 failed, 3 skipped (it ran the full suite, because `int-n45` has moved on).
- Scenarios, `--changed=int-n45`: 71 passed.

## Outside my folders

- `project/features/player/player_guard_view.gd`: one line, puts the twin on. `rivet_guard_prop.gd`: one lookup by the shipped name.
- `tools/lint/texture_policy.json`: one exception, the street pitch's knock-down twin is lossless as its shipped sheet is.
- `tools/debt/accepted.jsonl`: one line, for the census scene.
- `docs/decisions.md` (four lines), `steam/ai-provenance/2026-12.jsonl` (eleven lines).

## Found, not mine

- `project/dev/showcase/car_knock_clip.tscn` refuses every launch flag, so no switch can be seen in it. I loosened it for one run
  and put it back.

## For the owner

**Switch both collars on by default?** I recommend yes: bare-handed he now wears one collar throughout. What still
changes it is drawing a weapon.

## Still weak

- Armed sheets and the slide (off today) have the old collar, so it changes whenever he draws or puts away a weapon.
- At the arena's zoom the bolts are too small to read; the hoop is a striped band with a pale edge, and in the roll less orange
  shows than on the shipped plate.
- The knock-down was seen in one run of the street pitch only; no bot is ever knocked down. The boss pitch's was judged on the sheet.
- Bots played every fight; nobody has played it by hand.
