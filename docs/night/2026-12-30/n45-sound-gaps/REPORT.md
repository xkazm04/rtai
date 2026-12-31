# n45 sound-gaps: what is seen is heard

**Nobody has listened to any of this.** Everything here is counted: what happened, which sound was asked for within
50 ms, whether it got a voice, and what level is left at the ear. Behind `--sound-gaps-n45`, off by default.

## Now against before
1. Before: Rivet was hit and heard a round on concrete (street) or nothing (every boss). Now each hit plays his own hit sound.
2. Before: Kronk's own sounds (63 asked in 40 s) never started and the King's played at -80 dB, because their audio measured
   from the corner of the map. Now they are heard from where Rivet stands; other bosses' mapped strikes have a sound too.
3. Before: free roam ran two radios, engines, sirens and city beds at once and two footsteps a step. Now one of each.

**Expected:** a few mute events and voices running out. **Held?** Half: no sound was ever cut off for want of a voice.
The big faults were a wrong ear and two audios on one bus, which nobody had suspected.

## Earlier work found and used
n7-melee `HitCues`/`TellCues` (the pattern), n39 impact ("counted, not judged"), n37-king's report ("Not heard, not filmed"),
the comment in `king_ground_fx.gd` that a second service would take the listener, n32's rule that enemy guns keep their own cues.

## The table (seed 7, chase seed 3; started and above -60 dB within 50 ms, before -> after)
A sound that merely fell near the event counts as "heard" in the tool's table, so this one names the event's own cue.

| event | mode | n | own sound before | after |
|---|---|---|---|---|
| Rivet hit by a round | street 40 s | 15 | 0 (concrete tick) | 15 |
| Rivet hit by a round | roam | 7 | 0 (concrete tick) | 6 (1 refused, both voices busy) |
| Rivet hit by a boss | Kronk / King | 3 / 5 | 0 / 0 | 3 / 5 |
| round batted back | street | 19 | 0 | 17 (2 refused in the 3-tick cooldown) |
| round batted back, or claw on a riot shield | roam | 12 + 8 | 0 | 17 of 20 (3 refused in the cooldown) |
| Kronk's slams and stomp | Kronk | 7 | 0 (refused as "far") | 7 |
| sweep, pull, hurl let go | Kronk | 10 | 0 | 10 |
| coins and the gang's leap | King | 15 | 0 | 15 |
| Rivet's steps refused | street | 139 / 123 | 28 (45 s) | 1 (40 s) |
| Rivet's steps refused | roam | 194 asked (two a step) / 97 | 33 | 0 |
| beds sounding at once | chase | 4 kinds | 2 each | 1 each |

- **Events without a sound that stay so:** Rivet's missed swing (no whoosh in the bank), Krump's megaphone, a car's light knock beyond 45 m.
- **Sounds without an event:** none found. **Cut off for want of voices:** none in any run.
- **Same file over and over:** `projectile_end` has one file (80 in a row on a boss); rounds on a body now alternate two.
  `blood_spurt` has one file and stays (28 in a row in the street). `foe_claw`, `foe_shield`, `foe_baton` have one file each.
- **Loudest / quietest cue at the ear:** perfect parry ring +5.6 dB, Gloria +1.6 dB / servo -13 dB, a far civilian death -27 dB.
- **Warnings against hits:** the boss's warning sits at -1 dB, my new hits on metal at -5 to -6 dB. Gloria's own shot is louder
  than the warning (+1.6 against -1). That was so before and is left alone (overall loudness was not mine).

## Landed
- `SoundEar`: audio with no place of its own hears from the host's, and never keeps the window's ear.
- `SoundGaps` and `gaps` rows in `audio_cues.json`: moment -> existing cue. `StageHooks.leave_to_city`; `MenuSound`; a car door.
- `tools/audio/sound_count.mjs` (`run`, `table`, `take`, `levels`) and `project/dev/sound_count/`: the counter.

**Taken back:** airstrike first borrowed `blast`, which brings 20 s of fire crackle: now `bottle_burst`. The King's tyres ask
every tick: once audible they screeched 21 times in 40 s, held to 10.

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --boss=kronk --boss-brain=on --duel-kit=on --stance=on --sound-gaps-n45=on`

## State
- Lint: all 24 checks pass (one inherited debt rise, `prop_occlusion.gd`, left for the merge).
- Unit: 74 passed over ten files near the change, `test_crowd_readback` among them; after the last edits to the tests 43 passed over four. New: `test_sound_gaps`.
- Scenarios: `city_chase` and `rivet_city_fight` pass (switch off). The full suites were not run.
- Same state hash off and on after 2400 frames: street, chase, roam, Kronk, King. Torque, Krump and Servo were run at two
  lengths, so their hashes cannot be compared.
- Load: shared machine; 1 to 10 % of the frames came late, which shifts a voice's end by a frame or two, not the counts.
- Free roam was counted again in its last form (same hash). Krump was not: his airstrike now asks for `bottle_burst`, and only
  the test that the cue exists covers it; the recount was cut by the time limit.
- Take: Kronk, seed 7, seconds 3 to 13, `C:/Users/kazda/kiro/gtai-masters/n45/sound-gaps/`: mean -21.4 dB off, -19.9 on; peak
  0.67 and 0.77 of full scale (no clipping); 3 dB or more louder in 56 of 200 windows of 50 ms.

## Written outside my folders
One line in `project/features/menus/menu_stack.gd`; one flag row; `audio_cues` table and schema; `docs/decisions.md`; one debt line for the dev counter.

## Found, not mine
- Gloria's shot is louder than any boss warning (`shot_gloria` -1 dB gain, `attack_telegraphed` -4).
- `Events.player_hit` is only sent for the tazer and the city's police, so the rumble, the oil and the shake that wait for it
  may miss ordinary rounds too. I only counted the sound. `project/features/combat/combat_arena.gd`, `damage()`.

## For the owner
Listen to one Kronk duel with the switch on, headphones, one minute. Recommendation: on, if his hit sound is not too much under
fire (15 in 40 s in the street, +1 dB). It is one number: `player_hit` `gain_db` in `audio_cues.json`.

## Weak
- Whether any of it sounds good. The strikes borrow street foes' sounds, and one file each means they repeat.
- The menu clicks and the car door are proven by unit tests only; the chase starts seated, before the ear is placed.
- `--n45=on` as a whole and quest 1 were not counted. Torque, Krump and Servo ran 35 s before and 40 s after.
- What a player will not notice: the steps' third voice.
