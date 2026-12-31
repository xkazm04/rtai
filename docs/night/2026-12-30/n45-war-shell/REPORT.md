# n45 war-shell: report

**The red ring stays.** Without it one cannot see in the crowd where the shell lands. What landed is the shot itself, under `--war-stomp-n45`, off by
default, drawing only.

## How it is now against before
- **Before**, the machine stood still while it aimed and fired, and an ice-blue streak slid along the floor. **Now** it leans into the shot, is thrown back by it, and
  smoke stays at the barrel.
- A real shell flies with smoke behind it, and a soft shadow grows and darkens where it comes down.
- The burst's dust runs the 5 m that the shell hits; the blast alone is drawn to 3 m. The ring is the same as before.

## Why the ring stays
I built the version without it and measured it. It is commit "n45(war-shell): the war machine's cannon has no ring".
- **In the crowd** (survival, wave 5, novice, seed 2) the machine fired one shell, from about 2.5 m. The shadow lay under Tonnage's ghost, and the shell was in the air
  only for a moment. Your brief says to leave the ring alone in that case.
- With `--n45=on` the same seed plays another fight. There a shell came from about 5 m, and shell and shadow could be seen.
- **In the clear yard** the landing is found, but not how far it hits: the reader guessed about one robot height (some 2 m). It is 5 m.

## Expected, and whether it held
- That shell and shadow can replace the ring: **half.** They say where, not how far, and not at close range.
- That Krump's way could be taken over: **only the idea.** His shell falls from above. This one bursts on Rivet anywhere on its line, so it has to fly low.

## Earlier work found and used
n45 war-stomp (pose, dust, counting scene), n45 shell-shadow and krump-call (shadow, dust to the reach, no early streaks), n34 `BlastRing` (the blast stays at 60 %
so it hides nobody; the new dust lies under the bodies).

## Landed, and taken back
- **Landed:** `war_shell.gd`; the stomp's dust now also serves the shell; `war_shell_count.gd` counts shells in the stomp's dev scene.
- **Taken back:** the version without the ring; a first shadow that was read as an old stain.

## See it
`node tools/dev/run.mjs survival --windowed --bot=novice --seed=2 --survival-look-n45=on --war-stomp-n45=on` (the shell at about tick 5500)

Films and stills: `C:/Users/kazda/kiro/gtai-masters/n45/war-shell/`; `final_pair.jpg` is what landed. All three films show the version without the ring or the old state.

## Measured
Seed 1, survival's yard, twelve shells from 10 m. From the shot on Rivet walks off, each time faster (0 to 5.5 m/s).

| | Off | On, without the ring |
|---|---|---|
| Ticks from the first sign (the light in the barrel) to the shot | 73 | 73 |
| Ticks before the shot at which the body moves | never | 57 |
| Ticks from the shot to the landing | 39 to 52 | the same |
| Shells that hurt Rivet | 12 | 12 |
| ... while he stood outside the ring (off) or the shadow (on) | 0 | 5, by up to 2.27 m |
| ... with clear floor between him and the burst | 3, by up to 1.17 m | 0 |
| State hash at tick 1881 | `4721a8881bae` | the same |
| Blind reader, six stills: farthest from the true landing | about 0.1 m | about 0.65 m |
| How sure he was (0 to 10) | 8 to 9 | 4 to 9 |

- **What landed** has the ring and the right column's drawings, so nobody stands outside what is drawn. I ran it for six shells with `--n45=on`: the same ticks. It has no
  reader, no crowd film and no off/on hash pair of its own; the last edit only put the ring's drawing back.
- The two readers were different agents. Distances come from the draw code, not from counted pixels.
- Other lanes were running. I measured no frame times.

## Checks
- **Lint:** the commit hook runs it on each of my commits; both went through.
- **Unit:** 75 passed, none failed, over 12 files, with the final drawing code: the new `test_war_shell` (5 tests), `test_war_stomp`, `test_crowd_readback`, the flag registry, the
  walker, its card, the shots.
- **Scenarios:** `enemy_waves` and `street_wave` pass. No quest scenario was run: war-stomp found no quest file that names the machine, and I did not check again.
- The full suites were not run, as told.

## Written outside my own folders
The note of the flag row, one decision line, three debt lines, an early return in `shot_draw.gd`, small hooks in the squad's views, the stomp's dust and its dev scene.

## What a player will not notice
The lean while it aims (0.06 rad) and the longer flash.

## Found, not mine
- A thin red aim line runs from the machine through Rivet during the tell, off and on. It is older; I left it.

## For the owner
1. Turn `--war-stomp-n45` on? **I recommend yes**: the shot is better to look at and nothing is lost.
2. Take the cannon's ring off all the same? **I recommend no, for now.** The body and the shell say "a shot is coming, over there", but nothing tells the 5 m. It could go if
   the machine did not fire its cannon at close range, or if the shell hit less far. Both are balance; I changed nothing.

## Still weak
- With the ring there, the shadow says little that is new.
- On a dark floor the shadow was not looked at; survival's yard is cream.
- Seen from the back in the 55 degree view, the barrel is hidden, so the shell comes out from behind the body.
