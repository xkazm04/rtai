# n45 armed-walk: with a gun he is the same robot also when he moves

## Now and before

- Before: with a gun in his hand he became another robot as soon as he walked or ran: other metal, another band at the neck, a claw for the hose.
- Now, with `--armed-body-n45=on`: standing, walking, running and shooting with the pistol, Gloria or the machine pistol, he
  is the bare Rivet with his painted neck, and only the gun arm differs. At both pitches, in all eight facings.
- **Not whole: the reload.** Helmet and painted neck are right there, but the hand with the magazine is still the claw, and
  at the boss pitch he reloads in a crouch that is about 13 % shorter.

## Expected, and did it hold

Expected: the armed walk and run were painted from the bare ones, so the bare cell with only the gun side laid over it is
enough, and the hose comes back by itself. It held. It did not hold for Gloria and the machine pistol at the boss pitch: there
nobody had painted a moving man, only a loose gun. The figures were perfect and the picture was wrong, the gun hung behind his
back. There they now use the pistol's arm, with their own gun and fist from the standing sheets.

## The word about his neck

At 09:45 Athena passed on the owner's word: the stripes are paint on his neck, the steel hoop is void. The bare sheets
with the hoop are no longer used. **All fifty sheets with a gun, the thirty standing ones of armed-body too, were made again from the hoop-free
bare sheets, with no new image. No gun and no facing had to be left out for the neck.** On average per sheet 96 to 99.8 % of the neck is
texel for texel the bare sheet's; the rest is gun or fist in front of it, or neck from the bare step beside it where the bare fist hid it.

When his neck is painted anew, one command makes all fifty again (about 40 s); it reads the bare sheets from one place:
`python -W ignore tools/art/rivet_armed_bare.py sheets C:/Users/kazda/kiro/gtai-art/n45-armed-body`

## Earlier work used

n45 armed-body (the swap by a twin, the arm paintings, the strip scene), n44's stand, the shipped walk, run and armed grids.

## Landed, and taken back

- 20 new sheets (walk, run, reload) and the 30 standing ones made again. Images: 0.
- The switch needs only `--stand-n44`, no longer the two switches of the hoop. Off by default, view only.
- Machine pistol at the boss pitch: the torn muzzles are whole.
- Left out: **the plasma rifle**. Its walk and run worked, its reload had holes at the shoulder. The try is kept as
  `C:/Users/kazda/kiro/gtai-masters/n45/armed-walk/plasma_rifle_walk_run.patch`.
- Drawings that are missing: a reload with the hose hand (all guns), a reload for Gloria, a plasma rifle reload on his bare
  body, and Gloria and the machine pistol in motion at the boss pitch.

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/rivet_armed_body_strip.tscn --windowed --view=tilt70,tilt --gun=pistol --n44=on --armed-body-n45=on`

Also with `--gun=gloria` and `--gun=machine_pistol`.

## Measured

On the sheets, no seed involved. Helmet width / height of the figure, worst of eight facings, in %.

Moving with a gun against the same move without one, before > now:

| | street, run | street, walk | boss, run | boss, walk |
|---|---|---|---|---|
| pistol | 2/3 > 2/1 | 7/6 > 2/2 | 2/2 > 1/0 | 3/3 > 1/2 |
| Gloria | 2/2 > 2/1 | 7/7 > 2/2 | 0/0 > 1/0 | 0/0 > 1/2 |
| machine pistol | 12/7 > 1/0 | 11/7 > 2/2 | 0/0 > 1/0 | 0/0 > 1/2 |

The zeros at the boss pitch are the bare man with the loose gun.

The step from standing to running with a gun (and back), switch off > armed-body this morning > now:

| | street | boss |
|---|---|---|
| pistol | 11/10 > 6/9 > 4/10 | 9/23 > 3/22 > 3/21 |
| Gloria | 11/9 > 5/9 > 4/10 | 10/24 > 3/21 > 3/21 |
| machine pistol | 18/14 > 10/9 > 4/9 | 12/23 > 3/18 > 3/18 |
| bare, to compare | 4/9 | 3/21 |

- What is left of the step is the bare robot's own: **he gets up to 21 % lower when he starts to run at the boss pitch, with or without a gun.**
  This lane does not change that.
- Height of the painted neck in that step, on the street, machine pistol: 76 % > 51 %; the bare robot has 53 %. That too is
  now his own. My ruler takes Gloria's gold for paint, so I have no neck figure for her.
- Where the round starts against the painted barrel: machine pistol, street, the two bad diagonals 11.6 and 6.4 texels > 2.8
  and 4.4. Boss pitch, running: Gloria 0 to 1.5, machine pistol 0 to 5.8.
- Film: gauntlet, seed 2, average bot, 8 waves, ticks 2831 to 3304, once off and once on: the same ticks and the same world,
  only Rivet differs.
- Takes: `C:/Users/kazda/kiro/gtai-masters/n45/armed-walk/` with `frames.json`; best first look: `pair_machine_pistol_boss.png`,
  then `wave_pair.mp4`. There is no strip of Gloria with the switch off.

## Checks

At commit da3989b29, against int-n45 at 43342053a (the state I merged).

- Lint: all 23 checks pass.
- Unit, `--changed=43342053a`, in four parts: 119 + 191 + 249 + 212 = 771 passed, 0 failed, 0 skipped. The full suite was not run.
- Scenarios, `--changed=43342053a`: 5 of 5 passed (city_replay, gunplay_fight, moves_replay, react_line, replay_60s). They
  ran just before the last commit, which changes one picture and no code.
- **My mistake:** I merged int-n45 (acc3c563d) with one unit test red, because I misread "65 passed, 1 failed" as
  green. The machine pistol had lost its gun in one step of the run facing back left. The test found it; da3989b29 repairs it.

## Written outside my own folders

- `rivet_walk.gd`, `rivet_muzzle.gd` (one line each), `rivet_no_flash.gd`, `rivet_hips.gd`, `project/data/tables/rivet_hips.json`.
- `tools/lint/texture_policy.json`, `steam/ai-provenance/2026-12.jsonl`, `docs/decisions.md`, the strip scene in `project/dev/rivet_motion/`, two unit tests.
- In my worktree only: the native DLL, replaced by int-n45's with `sync.mjs`.

## Found, not mine

- **The bare street run has two hoses in one step**: `rivet_run8.png`, front left, sixth step: one hangs behind him, the
  other is in front. My sheets copy the bare man, so they have it too. It needs that one cell painted again.
- `tools/art/rivet_cut_guide.py:40` still opens `rivet_frames_plate.png`, which went away with the hoop. It will stop with an error.
- int-n45 already held a change to Kronk's files when I merged it, and lane n45-kronk-sweep works on the same files. Expect a conflict there.

## For the owner

1. Turn it on? **Yes.** The reason it was held, the steel hoop, is gone. It takes one word in `project/boot/night_umbrella.gd`
   (`HELD`) and the note of the flag; I left both, they are not mine.
2. Paint the reload with the hose hand? **Yes, next.** It is the only move with these guns where he still has the claw.
3. The plasma rifle? **Together with that painting**, so that it changes in all its moves at once.

## Still weak

- Reload: the claw, and the crouch at the boss pitch.
- Small dark scraps and rough edges at the shoulder and the hose, best seen at the boss pitch running right.
- Machine pistol at the boss pitch, standing: facing right a second hand shows under the barrel, facing front left the handle is cut.
- All other guns are as they were: with them he still changes when he draws.
