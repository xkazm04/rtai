# n45 kronk-seen: report

`--kronk-seen-n45` (default off, view only). Branch `n45-kronk-seen`.

## How it is now against before
- Before: Rivet, Kronk, the magnet and the ring of scrap were one rust. At Kronk's feet Rivet was one more brown lump.
- With the switch Rivet is the only bronze thing in the fight. Kronk is soot with bright hazard stripes and lamps; his
  magnet is a pale steel disc you find at once.
- Scrap is dull grey while it orbits or lies about. As the hurl gathers it, it goes the magnet's pale steel and flies so.

## Expected, and whether it held
Expected: a clear lightness gap, a reader who finds Rivet in more of the stills, wind-ups no worse.
- The gap held (table).
- **The reader found him in 12 of 12 stills already with the switch off.** What changed is how easily.
- Wind-ups held: Kronk's outline stands further off the floor than before.

## Measured
Every pair is one frozen frame drawn both ways. Hug bot seeds 1 and 7, press bot seed 3, duel bot seed 2; 48 frames with Rivet close.
CIE L* 0 to 100; median, worst tenth in brackets.

| | off | only the scrap dulled | on |
|---|---|---|---|
| Lightness gap, Rivet to Kronk or scrap behind him | 11.9 [6.0] | 12.3 [6.0] | 20.5 [12.3] |
| Colour distance (CIE76), the same pixels | 14.6 [7.2] | 16.5 [7.2] | 27.1 [22.9] |
| Kronk's outline against the street | 12.3 [10.8] | 16.7 [14.7] | 22.4 [20.0] |
| the same, in his wind-ups only | 12.2 [10.6] | 16.3 [14.5] | 21.9 [19.3] |

Blind reading, one helper told nothing, 12 moments each off and on, shuffled and cropped off-centre:

| | off | on |
|---|---|---|
| Rivet found | 12 of 12 | 12 of 12 |
| ease of finding him (1 to 5) | 2.25 | 3.92 |
| ease of finding the magnet | 3.25 | 4.17 |
| ease of reading Kronk's pose | 3.0 | 3.33 |

The helper named nine stills where he is "the same brown as the machine": all nine are off. The reading was done
**before** the last two touches (an edge light on plates and chains, a softer hit flash); it was not repeated.

## Earlier work found and used
- `n44-seen` prints Rivet over everything. Untouched; its frozen-frame meter is the model for mine.
- n37: a warm hit flash on Kronk read as fire, so his flash is pale. Mine is too.
- n40's brace turns his body to dull iron. On soot that was black on black, so the braced body goes to cold iron.
- The colour law: no vermilion and no violet added, amber only where it was.

## What landed, what was taken back
- `63ca79041` the look, a meter, tests. `c81443273` the brace. `8b9f44820` the edge light. `38fd1f1e5` a softer hit flash.
- **The rival that lost:** dulling only the scrap. At Kronk's feet Rivet stands in front of the body, not the scrap.
- Taken back: a pure black Kronk (no rust left, not Kronk); thrown scrap in its old rust (it lands on Rivet in his
  own colour); a hit flash that brought the old orange back.

## See it
`node tools/dev/run.mjs arena --windowed -- --boss=kronk --kronk-seen-n45=on`

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/kronk-seen/` (a before and after film of the same eight seconds, seed 11, and
two pairs of stills).

## Checks
- **Lint:** full run, all 23 checks pass.
- **Unit** `--changed=int-n45`: 8689 passed, 0 failed, 3 skipped. Two numbers in the shader changed during that run
  (the flash); no code after it.
- **Scenarios** `--changed=int-n45`: all 38 pass, run in five parts. They ran on the second commit's code or earlier;
  after that only paint values changed. No digest moved.
- An earlier lint run of mine was cut by my own timeout and showed one tool test red; alone it passes 11 of 11.

## Written outside my folders
`project/dev/kronk_seen/` (the meter, kept until 2027-01-31), `project/tests/unit/test_kronk_seen.gd`,
one line in `docs/decisions.md`, two in `tools/debt/accepted.jsonl` (the meter). `boss_dressing.json` did not need a change.

## For the owner
Turn it on by default? I recommend yes: it is view only and he is still the rusty crane, only sootier.

## Still weak
- Orbiting scrap is dark on the grey street, so the ring is calmer than it was but not quiet.
- Kronk's hooded cultists go dark with him. Their eyes and hooks stay lit; I did not measure how well they read.
- **On the magnet itself the lightness gap is gone:** Rivet and the pale steel are about as light (seed 2, tick 3504:
  2.8 off, 0.6 on). There only the colour parts them (3.2 -> 15.6).
- Close in, Rivet still covers the magnet when it lands on him, with the switch on as well.
- Looked at only in the arena's daylight and in phase 1: not at night or in rain. I tried for the
  storm phase (duel bot, seed 2, ticks 2700 to 3600), but he was still above half health. Frame time was not measured.
