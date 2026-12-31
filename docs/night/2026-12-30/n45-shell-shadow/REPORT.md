# n45 shell-shadow: report

`--shell-shadow-n45`, off by default, drawing only. It covers the two shells of Krump's airstrike. Servo is counted, not mended.

## How it is now against before
- **Before**, a case the size of Rivet's arm fell on a flat shadow, and he was hurt on clear floor beside it. **Now** a bomb falls, its air drives streaks of
  grit out over the floor past his feet, and it throws the earth up as far as it hits.
- **Before**, he staggered along Krump's aim, sometimes towards the shell. **Now** he is thrown away from it.
- Hits with clear floor between him and what is drawn: **10 of 31 before, by up to 1.73 m; 2 of 31 now, by 0.15 m.**

## Expected, and whether it held
- That the shadow shows 60 % of the reach: **worse than that.** It was squeezed north to south on a floor that is not, so there it showed 36 %.
- That Servo's landing and the slams have the same fault: **partly.** His vault does not (1 of 5, 0.04 m). His pad slam does (2 of 6, up to 1.14 m).
- That dust alone could say it: **no.** What a player sees longest is the picture the hit freezes. The earth has to be out in that one.

## Earlier work found and used
- n45 krump-call (the burst, its finding is this brief); n38: no zones; n34 `BlastRing`: white spikes over the fighters hid them, so the earth lies under them.
- The rockets' smoke ring at 0.6 of the splash is the owner's own verdict (n34). I left rockets alone and did not count them: neither boss fires any.

## Landed, and not built
- `krump_shell_fall.gd` (bomb, shadow, grit, earth, the stagger's way), small hooks in the three files beside it, the counter `project/dev/shell_shadow/`.
- With this switch on and `--krump-call-n45` off, the shells also burst with the game's own blast instead of the bare disc.
- **Not built:** a shadow as wide as the reach. That is a disc that marks the reach. So there was no contest of two ways, only one way in three forms.

## See it
`node tools/dev/run.mjs arena --windowed --boss=krump --phase=2 --rigs --bot=boss --bot-human --boss-brain=on --duel-kit=on --stance=on --seed=10 --n45=on`

The hit is at tick 835, 14 seconds in. Films and the pair: `C:/Users/kazda/kiro/gtai-masters/n45/shell-shadow/`.

## Measured
"Outside" = clear floor between the edge of Rivet's body and the drawing. "Tell" = the shadow, or with the switch on also the nearest streak of grit at the end of
its run. "Hit" = the burst in the first picture. Human-like bot, 60 s a fight. The sizes are the draw code's own numbers, not counted pixels.

| Krump | hits | outside the tell, off | on | outside the hit, off | on |
|---|---|---|---|---|---|
| first shell, `--n45=on`, seeds 1 to 10 | 15 | 3, up to 1.73 m | 2, 0.15 m | 3, up to 1.41 m | 1, 0.16 m |
| later shells, the same fights | 16 | 7, up to 1.25 m | 0 | 5, up to 0.72 m | 1, 0.09 m |
| both, normal start, seeds 1 to 3, phase 2 | 11 | 3, up to 1.01 m | 0 | 1, 0.13 m | 0 |
| stomp, both starts | 2 | 1, 1.63 m | not touched | 0 | not touched |

He had left the shadow before the shell came down in 4 of the 31 (first shell 3, later 1). Seeds 1 to 5 start in phase 1, 6 to 10 in phase 2.

Servo, `--n45=on`, seeds 1 to 10, 30 to 40 s a fight, against his nearest drawn part or landing dust in the 8 ticks from the hit:

| blow | hits | outside | up to |
|---|---|---|---|
| pad slam | 6 | 2 | 1.14 m |
| vault | 5 | 1 | 0.04 m |
| spin | 4 | 2 | 0.39 m |
| lance | 7 | 3 | 1.48 m |
| led dash | 9 | 3 | 1.66 m |
| backhand, swipe | 55 | 1 | 0.19 m |
| bomb | 1 | 0 | |

The lance and the dash do not come out of the air. Their rows are rough: I measured to the middle of trunk and pads with one radius each, not to the art. In three
normal-start fights the backhand was outside in 4 of 14 (up to 2.32 m) and the swipe in 3 of 5 (up to 0.5 m).

**Same fight:** the state hashes (every 10 s) and lengths are equal off and on in all 13 Krump fights. Frame time was not measured.

## Checks
- **Lint:** the commit hook passed with the final code. The whole lint is still running as this is written.
- **Unit:** 14 files, 106 passed, none failed: the new `test_shell_shadow` (7 tests), `test_crowd_readback`, the flag registry, Rivet's beats, ten of Krump's.
- **Scenarios:** `arena_pit` and `torque_duel` pass. None plays Krump. The full suites were not run, as told.

## Written outside my own folders
The row in `launch_flags.json`, one line in `docs/decisions.md`, two lines in `tools/debt/accepted.jsonl` (the counter is new dev code).

## Found, not mine
- **Servo's pad slam** hits a 2.7 m ring, but his pads cover about 1.8 m of it: seed 5, tick 1394 (4 to 6 in one engine), hurt 1.1 m beside them.
- **Krump's stomp** hits to 4.4 m; before it falls only his body says so (seed 10, tick 1268). When it lands, its dust reaches that far.

## What a player will not notice
That the shadow is deeper, and the last 0.1 m of the spikes. The bomb, the earth and the way Rivet flies are seen at once.

## For the owner
1. Turn `--shell-shadow-n45` on? **I recommend yes**, together with `--krump-call-n45`.
2. The grit runs out from the shell before it lands. It is single streaks, not a ring, but it does tell the reach on the floor. If that is too close to a zone,
   the bomb, the earth and the stagger stand without it.
3. Not needed now, but the other way: the first shell could hit to 2.2 m instead of 3.6 m, what its old shadow showed. That is balance; I changed nothing.

## Still weak
- The grit starts at about a third of the fall. Whether a person reads it as "still too near" was not tested: no blind reader, nobody played it by hand.
- Three shells close together put many streaks on the floor at once.
- On cream ground the streaks are held only by their ink edge. Both films are on asphalt.
