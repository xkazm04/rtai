# n45 told-down: report

**Before:** in a boss fight Rivet's health is nowhere, he falls, the picture goes dark 0.6 s later, he stands elsewhere, the boss's bar has jumped.
**Now** (`--told-down-n45`, off by default): the city's health card stands over the souls while he is hurt; when he falls it says DOWN 0/100.
He is seen lying for 0.8 s instead of 0.6 s before the dark, and once he is back a strip says for 4 s: "You went down. The boss is back at full health."
The card's bar now reads the right way round, in the city too: his own brown is what he has, bare paper what he lost, vermilion only at 30 % and under.

## What I expected, and whether it held
- That the boss is always full again: **no.** `BossPhaseBack` heals him to the mark his current phase began at. So there are three wordings: "back at full
  health", "healed up to his last mark", and only "You went down." when he got nothing.
- That a fallen Rivet has to be drawn through crates: **already so.** `RivetSeen` (n44, on for everybody) prints his lying figure over crates and bosses; in all five
  films he can be made out, faintest with Servo in the hut. I added nothing there; what was missing was time before the dark.
- That the city's place for the line would do: **no.** It lies just under Rivet, on the fight. It hangs at the bottom edge instead.

## Earlier work found and used
roam-health (`HudVitals.enter_city`, `VitalsCard`), card-steady (`HudSeeCalm`), bar-clear (the bosses' boxes on the screen), n40 `RoamNotice` (the strip),
n8 death beat, n39 `BossPhaseBack`, and look-whole's numbers 3 and 21 with its seeds.

## Landed, and taken back
- Landed: `ToldDown` (mounts it), `ToldLine` (the strip), the new bar, "DOWN", a shorter way into the dark. Never on a wave's boss, never in a quest: only `BossView` calls it.
- Changed after the first films: the line went see-through half a second after he was back when Servo stood near it; now it is solid for 2.5 s. Badly hurt, the card
  never fades below 65 %.
- Not done: the brief's comparison of two ways for the bar. An ink-hatched bar was rejected by thought, not by a picture. No blind reader was asked.

## See it
`node tools/dev/run.mjs res://dev/arena/arena.tscn --windowed -- --boss=krump --boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-human --seed=5 --told-down-n45=on` (he falls after 20 s)

## Measured
State hash once a second, off against on, until after the fall: the same with Krump (22 s), Kronk (33 s), Servo (40 s), King (49 s), Torque (59 s).
Falls (tick he is back): Krump 1260, Kronk 1896, Servo 2318, King 2844 (seed 5), Torque 3419 (seed 3).
Filmed off and on, same ticks, 1280x720: all five, 10 s each. In none does the card or the line lie on the boss bar, the souls or each other; a unit test holds that too.
At 1920x1080 only Krump was filmed; both sizes draw on the same 1422x800 canvas, so the layout is the same.

## State
- Lint: all 23 checks pass (the commit hook ran them on this commit; a whole run before it failed only on my scratch probe, since deleted).
- Unit: test_told_down, test_hud_vitals_city, test_death_beat, test_crowd_readback: 23 passed in the last form. Before the last change (the line's 2.5 s) also
  test_hud_vitals, test_flag_registry, test_night_umbrella_n45, test_loc, test_boss_bar_clear: 53 passed in all.
- Scenarios `torque_duel` and `quest_collect_call`: 2 of 2, switch off. The other quest scenarios and the full suites were not run.

## Written outside my folders
`features/bosses/boss_view.gd` (one line), `data/loc/en.po` (four texts), `tests/unit/test_told_down.gd` (new), `tests/unit/test_hud_vitals_city.gd` (the list of callers), `docs/decisions.md`.

## What a player will not notice
The 0.2 s more before the dark, by itself. The card and the line are what one sees.

## Still weak
- The wordings for a later phase ("healed up to his last mark", "You went down.") are only unit-tested; every filmed fall was in phase 1.
- The city's card in the new colours was not filmed; it is the same drawing code.
- While a boss stands near the card and Rivet is over 30 %, it goes see-through as in the city (Krump, for about 2 s after he is back) and is hard to read then.
- He still falls small. The handheld layout was not looked at. Hurt between 31 and 82 of 100 was not filmed; 83 was.
- The "on" films of King, Torque and Krump (720p) are from before the line's last change (solid for 2.5 s); those of Servo, Kronk and Krump at 1080p have it.

## Found, not mine
- King, seed 5, tick ~2780 to 2930: a car is drawn over the King's upper body (look-whole number 6's fault again). Same flags as above with `--boss=king`.
- Servo, seed 5, tick ~2100 to 2300: he fights Rivet inside the hut for 4 s (look-whole number 7).

## For the owner
Turn `--told-down-n45` on? I recommend yes.

Takes: `C:/Users/kazda/kiro/gtai-masters/n45/told-down/` (`frames.json`; start with `pair_krump.jpg`).
