# n45 neck-arms: the painted neck stays when he takes a rifle, a blade or a launcher

## Now and before

- Before: with pistol, Gloria and machine pistol his neck was painted, with every other weapon the striped band lay round it again like a scarf.
- Now, with `--painted-neck-n45=on` (or `--n45=on`): all ten other weapons a fight hands out have the painted neck too, at both cameras,
  standing, walking, running, striking, shooting and reloading. **Images used: 0.**
- His body is still the older one with those ten: a slightly bigger helmet, other arms. Only the neck was my task, and only the neck changed.

**No image is needed to finish this.** The question to the owner was how many to allow; the pictures made without any come first.

## Which sheets a player really sees

Counted in six gauntlet fights (average bot, seeds 1 to 6, 10 waves, 69,777 ticks): a fifth of a fight, and 30 % of the time he is armed,
he is the older drawing. He moves four fifths of that time, so the running sheets count more than the stand.

| Weapon | Share of the fight | Sheets now painted (cells) | Way (a) alone? | Images by way (c) |
|---|---|---|---|---|
| Flamethrower | 8.8 % | 12 (224) | yes | 7 |
| Plasma sword | 4.1 % | 12 (126) | yes | 4 |
| Electro baton | 2.6 % | 12 (126) | yes | 4 |
| Plasma rifle | 1.7 % | 22 (246) | yes | 7 |
| Katana | 1.0 % | 18 (234) | yes | 7 |
| Rocket launcher | 1.0 % | 16 (128) | yes | 4 |
| Gatling | 0.7 % | 22 (246) | yes | 7 |
| Hand cannon | 0.1 % | 16 (148) | yes | 5 |
| Chainsaw | not drawn from the cards in these six | 12 (126) | yes | 4 |
| Assault rifle | only from contractors and the weapon rack | 16 (148) | yes | 5 |

For comparison: bare hands 33.6 %, Gloria 27.4 %, pistol 11.3 %, machine pistol 7.6 %. Six fights are few; the order of the lower half may change.

- Street view: every weapon has its own stand, walk, run, shot or strike, and most guns a reload. All of them are drawn.
- Boss view: only flamethrower, gatling, katana and plasma rifle have their own walk and run. The rest move on the bare sheets
  with the weapon as a separate piece, and were painted already.
- Rolling, guarding, being hit, knocked down and holding: bare sheets with every weapon, painted already. So is the katana's cut.
- Never in a fight: electro gun, molotov, ray gun, homing shard and mini nuke (range and `--loadout` only). The shotgun has no sheets.

## The three ways

| | (a) painted neck laid over the old body | (b) gun and arms laid on the painted body | (c) a new image |
|---|---|---|---|
| Tried on | the rifle's stand, then all sheets | the rifle's stand, five cells | not tried: no image was free |
| Right at game size | yes | no | reckoned, not seen |
| Cells still wrong | 9 of 1752 untouched, about 20 rough | all five: straight cuts at shoulder and hip, other feet | unknown |
| Images | 0 | 0, but 7 went into the stand of three pistols | 54, at 36 cells a picture as neck-stand had |
| Work left | none | an outline by hand for each cell | drawing, laying in, checking |
| Picture | `way_a.png` | `way_b.png` | none |

Expected: that taking the band away opens a hole down to the shoulders which nobody drew, so that (a) would hold for a few weapons. The hole was
there, but the bare chest of the painted stand fills it. What did not hold: finding the band was the real work, not filling it.

## The reckoning

Way (a) took this one shift for all ten weapons together, the count and the proof included, and no image. Nothing is left to buy.
If new images are wanted all the same (one body with every weapon), in the order he is seen:

| Order | Weapon | Images | Order | Weapon | Images |
|---|---|---|---|---|---|
| 1 | Flamethrower | 7 | 6 | Rocket launcher | 4 |
| 2 | Plasma sword | 4 | 7 | Gatling | 7 |
| 3 | Electro baton | 4 | 8 | Hand cannon | 5 |
| 4 | Plasma rifle | 7 | 9 | Assault rifle | 5 |
| 5 | Katana | 7 | 10 | Chainsaw | 4 |

- 54 images in all. neck-stand made 19 in its second round, from about 14:25 to 17:22 by its commits, so some nine minutes an image with laying in
  and checking. At that pace: about an hour for a weapon with 7, 35 to 45 minutes for one with 4 or 5, a good eight hours for all.
- If no image is allowed at all: what is in this branch is the answer. Only the difference between the two bodies stays.
- Ready for a painter in `gtai-art/n45-neck-arms/` (`refs/`, `masks/`, `jobs.json` with the words): the rough cells (11), the flamethrower's stand
  and the plasma sword's stand at street view, one picture each.

## Proof

- **Film pair** `fight_off.mp4` / `fight_on.mp4`: gauntlet, seed 4, average bot, from tick 300, 14 s. Of 140 pairs of frames compared, 139 differ in
  one spot under 60 pixels wide, his neck, and 1 not at all (63 changed pixels in the middle case).
- **Really drawn**: in the off film the flamethrower's run was drawn 598 times and its walk 158 times; in `sword_on.mp4` the painted
  twins of the plasma sword 460 (run), 93 (walk) and 22 (stand).
- **Strips**: `stand_70.png`, `stand_55.png`, `run_70.png`, all ten weapons, before over after. `closeup.png`: eight moments of the pair.
- **Blind reader** (only pictures, no hint), eight drawings: six read as paint on the neck, though the words "bib" and "bandana" fell too. The gatling's
  run at the boss view read as a collar; I mended it afterwards and did not ask again. Named besides: a dark ragged patch under the helmet with the
  rifle at the boss view, a soft brown patch under the stripes with flamethrower and hand cannon.
- **Off**: no GDScript of the game changed; without the switch the shipped sheets are drawn.

## What landed, what was taken back

- 158 painted sheets with their `.import`, the tool that makes them (`tools/art/rivet_paint_old.py`, `tools/art/rivet_paint_band.py`, numbers in
  `tools/art/rivet_paint_old.json`), two tests in `project/tests/unit/test_rivet_paint.gd`.
- Taken back: way (b), two earlier forms of way (a), and a counter I had put into the game for the count.
- Earlier work used: neck-stand's painted stand, its band search `tools/art/rivet_paint_neck.py` and its switch. No new switch.

See it: `node tools/dev/run.mjs res://dev/gauntlet/gauntlet.tscn --windowed --start-loadout=flamethrower,plasma_sword --n45=on`,
and the old neck with `--painted-neck-n45=off` added.

## Tests

- Lint: all 23 checks pass (commit hook).
- Unit: the nine files about his sheets, on the final sheets: 79 passed, 0 failed.
- Scenarios: gunplay_fight, rivet_katana, rivet_pickup, react_line, rifle_rack, rivet_chainsaw: 6 passed, before the last mends to 14 sheets.
- Not run: the full suites and the quest scenarios.

## Outside my own folders

`tools/lint/texture_policy.json` (108 exceptions: the twins are stored as the shipped sheets are), `docs/decisions.md` (one line),
`project/tests/unit/test_rivet_paint.gd`.

## For the owner

1. Keep the painted neck on the older body, without new images? I recommend yes: the fight shows only the neck, and it no longer reads as a scarf.
2. The sheets add 67 MB to the repository. I recommend taking them; leaving out chainsaw, assault rifle and hand cannon would save the least seen part.
3. Should the older body itself be redrawn one day? Not now. If so, flamethrower first, then plasma sword: 11 images for 13 % of a fight.

## Still weak

- Nine cells keep what was there: `flamethrower_diag` 1 and 3 (both views), `plasma_sword_windup` 0 (both views), `electro_baton_windup` 1,
  `rocket_launcher` 5 and `rocket_launcher_left_fire` 0 (boss view). Mostly a hidden neck or a few specks of the band.
- About twenty cells are rough when enlarged; some twenty facings needed a number set by hand, so a redrawn sheet needs a look, not only a run of the tool.
- With the flamethrower a little orange lies at his ear in some running steps. Seen from behind, its tanks hide the neck.
- Electro gun, molotov, ray gun, homing shard and mini nuke keep the band. They are seen on the range only; the tool can do them with `--only=`.

## Found, not mine

- The older drawings differ among themselves: the gatling's looks drawn by another hand, and with the rifle he is slimmer at the boss view.
- At the boss view the plasma sword, baton, katana and chainsaw stands are drawn smaller in their cells than the guns.
