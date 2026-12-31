# end-tidy: the end card of a run says only true and useful things

**Three of the four points are done**, behind `--gauntlet-end-n45` and `--survival-look-n45`, no new switch. The Workshop button is left out: the workshop has no way back.

## Before and now
- **The time:** a fall in wave 1 said "Waves cleared: 0, in 0:00". Now it says "Stood for 0:03", and in a later wave "Stood for 0:07, waves cleared: 1".
- **The clock:** the panel jumped from 3.0 s to 0.0 s while he lay there. Now it stands at 3.0 s. In survival the count of foes left stands too; it used to vanish.
- **Scrap:** the gauntlet's card has a line "Scrap earned: 34" when there is some.

**Expected, and whether it held:** I expected only wave 1 to be wrong. The old time was wrong in every wave: it added up the cleared waves, so the wave that felled him was missing and overlapping waves counted twice. It now runs from the start of the first wave to his fall, pauses between waves included, the card choice not.

**Earlier work used:** gauntlet-end's card, its key-press script `end_flow.gd` and its stills as the "before".

**Also changed:** if something fells him before the first wave, the card names no "wave 0". Only unit-tested.

## The Workshop button: left out
Opening it is one call, as on the old card. But `workshop_panel.gd` has no button back, does not listen to Esc and gives the keys nothing to start on. The player would have to close the window. The test menu's own Workshop button leads into the same dead end today. I read this in the code and did not try it in a window.

## See it
`node tools/dev/run.mjs gauntlet --windowed --pick-view --gauntlet-end-n45=on`

Stills with `frames.json` are in `C:/Users/kazda/kiro/gtai-masters/n45/end-tidy/`. The pair is `before/over_45.png` and `gauntlet/over_45.png`: same seed and frame, but the first is 1280x800 and the second 1280x720.

## Measured
Seed 1, in a window, `end_flow.gd` with simulated key presses; one blow fells him.

| | Gauntlet, wave 1 | Survival, wave 1 | Survival, wave 2 |
|---|---|---|---|
| Window | 1280x720 | 1920x1080 | 1280x800 |
| First wave to his fall | 181 ticks | 181 ticks | 406 ticks |
| The card says | 0:03 | 0:03 | 0:07 |
| Panel at the fall, then under the card | 3.0 s, 3.0 s | 13 left, 13 left | 14 left, 14 left |
| Key left from the fight | ignored | ignored | ignored |
| Then | Enter: next street | Esc: the menu | Enter: next yard |

- **The longest card** (twelve cards and 34 scrap, put in by the script) fits at 1280x720: nothing cut off, nothing touching. An earlier take of it at 1920x1080 fitted too.
- **Switches off:** both windows close on the tick he dies (488 and 185), as before.
- **Load:** other lanes were running; I measured no frame times.

## Tests
- **Lint:** all 25 checks pass. The debt check names one rise that came with the base (`prop_occlusion.gd`), left for the merge.
- **Unit:** 72 passed, 0 failed, over eleven files including `test_crowd_readback`.
- **Scenarios:** `street_wave` and `enemy_waves` pass. Full suites not run.
- **Quest check:** "no quest file touched".

## Written outside my folder
- `project/dev/test_menu/run_end.gd` and `run_end_page.gd`, `project/dev/gauntlet/gauntlet_hud.gd` and `end_flow.gd`, `project/dev/survival/survival_hud.gd`.
- Four texts in `en.po`, two unit files, one decision, three debt lines.

## What a player will not notice
That overlapping waves no longer count twice. The standing clock is a small thing in a corner.

## Found, not mine
- The workshop's dead end, above.
- If the window is made larger while the card is up, the dark behind it covers only the old size. Seen in the gauntlet when my script resized the window; not mended.

## For the owner
Nothing new to decide. My recommendation: give the workshop a way back first, then put its button on the card.

## Still weak
- More than twelve taken cards were not tried; a very long run could outgrow the card.
- Overlapping waves and scrap from a wave really cleared were not seen on the gauntlet's card; the scrap in the still was put in by the script.
- Survival's card has no scrap line, because the brief asked for it in the gauntlet only. It would be a one-line change.
