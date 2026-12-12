# n38-core report (Claude Opus 5.5), 00:18-08:00

Branch `n38-core`, 17 commits, clean tree. The journal is in `docs/night/2026-12-11/n38-core/JOURNAL.md`.

## Design note
The engine under all five fights measured them on a floor that lied:
- a 98 m walk back after each death;
- two half-built push mechanisms;
- a camera that cut off Kronk's head;
- a brain that never saw a bot's shot;
- no numbers for idle in reach, losing Rivet, or stun-lock.

Biggest finding: the dev arena's Rivet fires an old Gloria with no table gun behind it. The game (quest 1, the gauntlet) uses the table Gloria, and with that gun every round dazed King, Servo, Krump and Torque, who then landed almost no blows. Every arena number since n7 hid this. Fixed: a gun round's flinch no longer dazes a boss (a 0.4 s stun threshold, `shrug_s`).

## How it plays now, zones off
**Gap 1:**
- Shared drawing paints nothing on the floor (audited). Boss-folder floor paint is listed in the journal: Kronk's landing, pull and magnet rings; Krump's megaphone, shell and backhand cone; Servo's mark, lock and saw rings, carpet lane and drone dive lines.
- Kronk's head is framed at 64 px/m.
- New `--duel-zoom=on` (experiment, default off) eases to 48 px/m in a close duel.

**Gap 2:**
- Rivet respawns 22 m from the boss and is trading blows in about 5 s (was about 10 s of walking).
- With the brain seeing bot shots, Torque answers shots: instant reactions 0 -> 18 against the kiter, 0 -> 25 against the hugger. His out-of-reach non-following against the kiter went from 92 % to 0.
- New number for why a boss stands in reach:
  - King and Kronk wait out the picker's gap after a blow;
  - Krump and Servo have every row cooling down;
  - Torque's own script holds a free row.

**Gap 4:**
- With the game's gun the hugger took 0-15 hp a whole fight from four bosses (539-850 dazes per two fights). Now it takes 258-345 hp and dies 5-6 times against King, Servo and Krump.
- Servo and the Krump suit stop sliding under the blade: 0.35 m per hit -> 0.07 / 0.04.

**Still weak:** Torque's hugger takes only 42 hp and never dies.

## Numbers (humanduel / hug / kite, seeds 1-2, base -> final)
| boss | human bot ttk s, taken hp, deaths | hug taken hp, deaths | kite taken hp, deaths | idle in reach | why idle (gap/cd/held/free) |
|---|---|---|---|---|---|
| King | 61->54, 152->145, 2->2 | 269->356, 4->4 | 144->144, 0 | 7->6 % | 100/0/0/0 |
| Servo | 82->60, 225->183, 3->2 | 408->327, 6->5 | 263->264, 4->4 | 15->22 % | 41/59/0/0 |
| Torque | 84->67, 251->182, 4->2 | 30->60, 0 | 65->89, 0 | 35->25 % | 21/0/24/55 |
| Kronk | 74->64, 174->179, 2->2 | 425->367, 7->5 | 245->264, 3->4 | 32->30 % | 95/0/5/0 |
| Krump | 56->61, 169->174, 2->3 | 239->261, 5 | 381->386, 12->13 | 11->37 % | 44/56/0/0 |

Krump and Servo idle rose because their bodies no longer slide; the gauge used to count the slide as movement.

With the game's gun, dazes / blows landed per two fights:

| boss | hug | kite |
|---|---|---|
| King | 539/3 -> 0/45 | 529/1 -> 0/22 |
| Servo | 794/0 -> 0/73 | 791/1 -> 0/49 |
| Torque | 764/0 -> 0/7 | 850/0 -> 0/24 |
| Krump | 580/0 -> 0/45 | 47/39 -> 0/34 |
| Kronk | 0/78 -> 0/67 (already shrugged) | 0/49 -> 0/50 |

## Commits
- c67e9fc8d respawn 22 m, one push share, drawn height, brain sees bot shots, gap gauges, `--quit-on-down`
- 787e4290b / 9a4bea7e9 / d72d1a464 the lock gauge counts only in-reach hits; base numbers; regression 1 and the zones audit
- cc700a99a / 23f61e35d / a6b2daffe why-idle split
- 796c23ee3 a gun flinch no longer dazes a boss (the stun-lock fix)
- 246373ac6 / 1532ce75b measuring with the game's gun; `numbers.mjs` quits 2 s after the boss falls (4-5x faster)
- 8c2430249 / 80eec0366 / 27950f2e8 Krump's drawn height 4.5 m; `--duel-zoom` and its framing
- 7e507d574 / b7ceb212d / fa8b75ba7 regression 2 (game gun) and 3 (close)
- d77110a74 `tools/bosses/recoil.mjs`

Corrected:
- The first baseline ran in a worktree being edited; re-measured from a clean copy of `int-n38`.
- The first lock gauge counted a kiter's rounds; it now needs Rivet inside an attack's range.
- The C1 Servo push figure was a signed sum; the true figure is 0.35 -> 0.07.
- Krump's drawn height went from 7 m to 4.5 m after measuring a still.

Open point: after the respawn, King reads 0.34 m per hit on the branch against 0.16 on the base. The fights are identical before the death and the push code path is unchanged. Not claimed either way.

## Shared edits
- `brain/boss_brain.gd`: respawn, `BossBody.apply`, the shot check, telemetry (brain flag only).
- `boss_hook.gd`: one line (daze asks `BossBody.shrugs`).
- `boss_cam.gd`: drawn height and duel zoom.
- `boss_feel.gd`, `boss_meter.gd`: telemetry.
- One push share: `combat/fighter.gd`, `combat/weapons/fight_shove.gd`, `combat/hit_feel/hit_link.gd` and `player/player_melee.gd` all read `Fighter.shove_k`. `mass_k` is removed; the default is 1.0, so nothing changes without the brain.
- King's and Kronk's push setters were removed and their values moved to `boss_body.json`: `king_moves.gd`, `king_duel.gd`, `king.json` + schema, `kronk_hook.gd`, `kronk_tuning.gd`, `kronk.json` + schema. `test_kronk_shoved` was folded into `test_boss_body`; `test_king_stride` lost its push test.
- **MERGE NOTE:** the `doc` lines in `king.json` and `kronk.json` still mention the removed keys. Drop those sentences at the merge.
- Also: `dev/bosses/boss_blade_bot.gd`, `tools/bosses/numbers.mjs` and `feel.mjs`, `launch_flags.json` (2 rows), `tools/debt/accepted.jsonl`, `docs/bosses/brain.md` and `feel.md`, `docs/decisions.md` (7 lines).

New files: `boss_respawn.gd`, `boss_body.gd`, `duel_zoom.gd`, `brain/boss_gaps.gd`, `boss_body.json` + schema, `dev/bosses/boss_quit_bot.gd`, `tools/bosses/regress.mjs`, `recoil.mjs`, tests `test_boss_respawn`, `test_boss_body`, `test_boss_gaps`, `test_duel_zoom`.

Flags: `--quit-on-down=<ticks>` (dev), `--duel-zoom=off|on` (experiment, off). Digests unchanged. Unit 6547 passed, 3 known DLL failures, 2 skipped; scenarios 71/71 (rig_stress's time budget not judged); lint 22/22.

## Takes (gtai-masters/n38/core)
c3_gun_lock_before_LEFT_after_RIGHT.mp4, c1_respawn_before_LEFT_after_RIGHT.mp4, final_full_fight_servo_humanbot_s2_32ppm.mp4, c1_servo_shove_before_LEFT_after_RIGHT.mp4, c1_kronk64_t400.png, c6_duel_zoom_off_LEFT_on_RIGHT.mp4.

## Calls for the owner
1. Measure and play the duels with the game's gun (`--weapon=gloria`). Recommended yes, always.
2. Duel zoom: play one fight with `--boss-cam --duel-zoom=on`. Keep it if it feels right; otherwise play at 48 px/m.
3. The electro gun's 1.5 s stun per shot could still chain-daze a boss (not measurable, the bot never fires it). Recommended: a "no new daze for N s after a daze" rule in x-defence's poise work.

## Next
- Tell each boss lane which lever its idle cause points to.
- Check whether Kronk still needs `headroom_m`.
- Settle the King per-hit push.
- Make the game gun the standard measurement.
