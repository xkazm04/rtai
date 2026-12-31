# n45 souls-feel: the four souls do what one asked for

**In three lines**
- **Before:** one press of a soul key in four brought no soul, and the street said nothing; only a chip in the lower left corner shook, and for a soul that is still locked not even that.
- **Now** (`--souls-feel-n45=on`, off by default): a press that is a moment early is kept, and its soul comes as soon as he can. Over ten fights 80 of 104 presses brought a soul before (77 %), 90 of 107 now (84 %).
- When nobody comes, a ring round Rivet says why: a clock, a padlock, or the border of Kerf's reach.

**Expected, and whether it held.** I expected slow or hidden strikes. That was wrong: a soul comes on the tick of the press, strikes after 0.2 to 0.45 s, and hits the man he was pointed at
in 9 of 10 cases. The loss was in the presses that brought nobody. That Kerf would be the worst, I had not expected.

**Earlier work used:** n31's refusal cue on the chip (kept; the ring is added), n39's marks for a soul that is back (the ring speaks the same language), n40's parked cars for Dent (untouched).
Found and heeded: n39 "one teal ring a beat", n31 "no placement marker".

## What landed
1. **A press is kept** (`soul_press.gd`). While another soul stands, the press waits; he fades 8 ticks after his strike instead of standing up to 54 ticks more. A clock with 0.3 s or less left is waited for.
   Kerf waits up to 0.75 s for a man where one points who is a step past his 9 m or behind a wall. One press is kept, the last; it takes the aim of the moment it goes.
2. **The reason is said on Rivet** (`soul_press_view.gd`), 0.5 s: how far the clock has run, a padlock over his helmet, dashes where Kerf's reach ends. As many marks as the number of the key.
3. **The counter** (`project/dev/souls_feel/`): every press of a soul key in whole fights, and what came of it.

**Not touched:** strength, reach, clock, price, portraits. The clock of a soul who makes room still runs whole.
**Taken back:** the first form of Kerf's wait (only for a man past his reach: it saved none of the four refusals); the first padlock (hidden on Rivet's helmet) and marks in the wrong order (Dent, key 1, wore three).

## One command
`node tools/dev/run.mjs project/dev/souls_feel/souls_look.tscn --windowed -- --bot=average --seed=302 --waves=3 --start-loadout=ghost_kerf,ghost_ohm,ghost_dent,ghost_tonnage --souls-feel-n45=on`
(seven seconds in, Kerf's key goes down while Ohm stands). To play it: `gauntlet` with the same `--start-loadout` and the switch, without `--bot`.

## Measured, before and after
`souls_gauge` plays whole street fights without a picture: from wave 3, 2400 ticks each, all four souls in hand. The hand points at the nearest foe, waits like a person, presses one time in four blindly.

| | off | on |
|---|---|---|
| Presses that brought a soul, seeds 300-304 | 38 of 53 | 47 of 57 |
| The same, five new seeds 305-309 | 42 of 51 | 43 of 50 |
| **All ten** | **80 of 104 (77 %)** | **90 of 107 (84 %)** |
| Refused: another soul stands, or nobody in Kerf's reach | 12 | 2 |
| Refused: clock still running | 12 | 15 (now with a ring) |
| Dent / Tonnage / Kerf / Ohm | 16/22, 21/23, 18/28, 25/31 | 23/26, 24/28, 20/25, 23/28 |
| Came and hit the man pointed at | 71 of 80 | 78 of 90 |
| Came and hit nobody | 4 | 5 |
| Kills by souls | 163 | 165 |

**How far to trust it.** On the new seeds the share hardly moves (82 % to 86 %), and ten fights are few: a fight goes another way after the first press that differs.
What is solid is the row the mend is about: 12 refusals became 2. Of 16 presses that were kept, all brought the soul, after 2 to 30 ticks; 13 hit somebody, 10 the man pointed at.
Of the two left, one is a Kerf whose man stayed out of reach (seed 308, tick 1131). The other (seed 309, tick 2140) is a press made while Rivet wore a full form, see below.

**What I got wrong on the way:** the counter at first took a refused press for a good one when the same key was pressed again within a second. That flattered both sides. It is mended, and the table is from a new count of all ten fights.

**A boss on the street** (the war machine Torque, seeds 300 and 301): wave 5, 9 of 16 presses brought a soul before, 10 of 14 now; wave 10, 15 of 28 before, 17 of 24 now. Refused because another soul stood: 6 before, 0 now.
With the switch on, one of these fights (wave 10, seed 301) was over at tick 1387; with it off the same fight still ran at 2400. Most likely Rivet died; one fight says nothing either way, but I did not look into it.
The brief asked for two bosses. This is one: the gauntlet has no other, and my hand cannot play the arena of King or Kronk yet.
**City, normal start:** all four souls are locked there. Keys 2, 3 and 4: before, nothing at all; now a padlock over Rivet each time (`city-on.mp4`).
**With every switch of the night** (`--n45=on`): seeds 300 to 302, 22 of 41 presses brought a soul before, 28 of 37 now. The switch does come on under `--n45=on` (tried in the city too).
Seven presses there were still refused as "busy", all in seed 302 from tick 974 to 1429, with no soul on the street: Rivet wore a full form, and in a form no soul can be called (read from the rule in the code, which has no other way to "busy"; not watched). That rule I left alone.
**But it showed a fault in my own ring:** it drew a full clock, as if the soul were ready. It now shows how much of the form's time has run. A test holds it; I have not filmed it.

## Checks
- **Switch off, same game:** seeds 300 and 301 (`--feel-hand=hasty`) end on `dc3f4b5f...` and `3173fa7b...`, the two hashes written down before I had any code.
- **Unit:** 20 files near the change, 154 passed, 0 failed, 0 skipped. After the last mend of the ring: 17 passed, 0 failed (3 files) (13 tests are mine: `test_souls_feel.gd`, `test_souls_ring.gd`).
- **Scenarios:** 10 passed (ghost_attacks, souls_powers, quest1_keys, quest1_input, quest1_dent_lock, quest1_dent, quest1_kerf, quest1_ohm, quest1_tonnage, moves_replay); no digest moved.
- **Lint:** all checks green in the commit hook. After the scenarios only the ring's picture (`soul_press_view.gd`, no simulation), its test, `project/dev/souls_feel/` and papers changed; the two hashes above were taken again afterwards: unchanged.
- Not run, as the brief says: the full suites.

## Written outside `project/features/souls/`
- `project/data/tables/launch_flags.json`: the row `souls_feel_n45`. The brief said it was there; it was not, so I added it.
- `docs/decisions.md`: one line. `tools/debt/accepted.jsonl`: my rises, all in `project/dev/souls_feel`.
- New: `project/dev/souls_feel/`, `project/tests/unit/test_souls_feel.gd` and `test_souls_ring.gd`, this folder.
- No quest file, no image, no colour but the souls' own teal.

## Found, not mine
- Key 1 is both "Dent" and "into a car". Outside the gauntlet a car close by may take the press. By reading only; no seed, not tried.

## For the owner to decide
**May a soul leave the street 8 ticks (0.13 s) after his strike when the next one is called?** Two souls can then follow each other faster; their clocks are unchanged, and kills over ten fights did not rise.
I recommend yes: play one gauntlet with the switch, calling Ohm and then Kerf at once.

## Still weak
- **In a full form every soul key is refused**, for as long as the form lasts. The ring says how long; whether a player understands it I do not know.
- **Kerf's wait does not always pay.** When the man dies or stays behind the wall, Kerf still comes and cuts nobody.
- **On pale city pavement the ring is faint**; the padlock over the helmet is what one sees. On dark asphalt both read.
- The clock ring speaks up mostly for keys pressed blindly. Whether it nags somebody who hammers the keys, only a person can say.
- **Not done from the brief:** ten minutes of city, King and Kronk, a film sheet of every soul (I saw Ohm, Kerf and Tonnage's arrival, not Dent), the frame time of the ring.
- The hand is a program. Nobody has played this yet.

## What a player will not notice
That a press was kept: he will only find that the soul came. And that the soul before left early.

## Takes (`C:/Users/kazda/kiro/gtai-masters/n45/souls-feel/`)
`kerf-after-ohm-off/on.mp4` (seed 302, from tick 370, the worst case), `why-off/on.mp4` (seed 303, from tick 410), `far-on.mp4`, `city-on.mp4`, two stills at tick 450.
