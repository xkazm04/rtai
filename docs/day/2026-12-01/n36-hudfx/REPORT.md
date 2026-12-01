# RTAI n36, lane hudfx: report (2026-12-01)

Branch `n36-hudfx`, slot `gtai-wt/n35-recoil`, 6 commits on `22ffdc242`. Builder: Claude sub-agent (Opus), about 3 h (11:20-14:20). The builder
could not write this file; the director saved its final message here, condensed. Evidence `C:\Users\kazda\kiro\gtai-masters\n36\hudfx\` (`frames.json`).

**In short:** enemy health bars, damage numbers and Rivet's hit reaction are three settings (all on by default) in quest 1, the gauntlet and
survival. Unit, lint and 68 scenarios pass; no digest moved.

## Settings
`PlayerSettings` loads/saves `enemy_bars`, `hit_reaction`, `damage_numbers` (missing or non-bool loads on). The pause card's settings panel has three
on/off rows under the device rows (`SETTINGS__ENEMY_BARS`, `__HIT_REACTION`, `__DAMAGE_NUMBERS`, `__ON`, `__OFF` in `en.po`). Quest 1 holds
`PlayerSettings.shared()`. Overlays read their setting every frame. Flag `--hud-fx` (=off is the before).

## U1 enemy bars
Over every living enemy with more than 1 hp and any enemy that has taken damage (bosses keep their top bar): every robot, and any human a hit left
alive (squad humans all spawn at 1 hp). Width by max hp (cop 22 px, thug 43, war machine 60); ink frame, cream track, gunmetal fill, vermilion
under 30 %, a pale tail for the hp just lost. Placed over the drawn head from the card / rig on screen (0.93 of the cell; about 28 px clear at
64 px/m). Fixed on film: robots draw a card while their rig is hidden (the bar fell back to a guess); an ink fill merged with the frame at 32 px/m.

## U2 Rivet's hit reaction
A blood-red edge tone, up in 2 ticks, gone in 21 (0.38 s), stronger with the share of hp lost, capped at 0.55 alpha (a small hit never dims a
stronger tone). `FeelCam.hurt` kicks the camera along the blow, 2.5-7 px, once per tick; a hit of 15 %+ of his hp also plays the existing shake.
The kick skips the per-tick kick budget (a held gatling's recoil would refuse it) but respects the overall cap. No kick under reduced motion or
`--feel=off`; the tone stays.

## U3 damage numbers
`CombatArena.damage()` emits `damaged(victim, amount, weapon, at, k)`: `amount` = hp actually lost (a kill reports what was left); `k` = the
armour x type scale that hit took (deviation: a 5th argument, because `TypeHint.read` reads only the front plate). Numbers thrown up and out from
the drawn chest, alternating sides, fade after ~0.7 s; hits on one victim within 14 ticks add into one pulsing number; a kill pops 1.45x (a 1 hp
human's one-hit kill shows only that pop, "1"); size on a log scale; bright cream effective, cream normal, grey resisted, ink-outlined; hp units,
one decimal under 10 (never "0"), whole above.

## U4 mounts
`CombatOverlays.attach(view, stage)` mounts all three once per view (screen px, under the HUD). Quest 1 calls it; `GauntletHud.mount_beside`
covers the gauntlet, survival and dev HUDs built on it. The range can call `CombatOverlays.attach` or reuse `GauntletHud`.

## Before -> after, feel
Before: a foe's round hitting Rivet moved and tinted nothing (FeelCam skipped Rivet; `player_hit` only fired for the robo-tazer); no bars, no
numbers. After (survival seed 15 wave 6, 30 s, average bot, same ticks): 5 hits -> 5 red tones of 15-21 frames, peak +15.9 redness; frames outside
the tones identical at the edges. Bars make the nearly dead thug obvious at 32 px/m; Tonnage's stomp throwing "3.3 / 4.2" plus a kill pop reads like
an RPG hit; a 7 hp hit gives a clear red edge, 1 hp hits a faint flash. Weak spots: two numbers on one victim can overlap; a run of "1" pops on a
cop crowd is a little noisy. Chainsaw stream merge covered by tests, not film.
Files: `survival_w6_s15_32_before_left_after_right.mp4`, `_after.mp4`, `_before.mp4`, `still_64_before_left_after_right.png`, `still_64_after.png`,
`still_32_hit_tone_before_left_after_right.png`, `still_32_numbers_bars.png`. Tools `evidence/n36/hudfx/take.mjs`, `tone_measure.py`.

## Checks
New `test_hudfx`, `test_damage_number_feed`, `test_hit_tone`; extended `test_player_settings`, `test_settings_panel_pad`. Full unit 5245 passed,
0 failed (1 known flaky); lint 20/20; scenarios 68. Mutation: `damage_number_feed.gd` 15/20, `hit_tone.gd` 17/20, `enemy_bars.gd` 7/20 (before its
maths moved into tested functions; survivors in draw code). No digest moved. 5 DECISION lines. Movie Maker recorded at the 1280x800 viewport
(filmed at 1080p via a git-excluded `project/override.cfg`, removed). `take.mjs` now fails on a non-zero exit.

## Calls for the owner
1. A 1 hp human's kill: the "1" pop, or no number (only robots and hurt humans get numbers)?
2. The red tone at ~0.24 alpha for a 1 hp hit and 0.33 for 7 hp: right, or no tone for small hits?
3. Bars over the 2-hp human kinds (riot, SWAT, Mulroney)? Today none, because squad humans all spawn at 1 hp.
