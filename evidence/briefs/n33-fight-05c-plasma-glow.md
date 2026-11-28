# n33 fight 05c: the plasma blade glows again under --plasma-wide, the crescent reads in play, the smear tests pin (item 5)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **45 minutes** from your start: report and END.
Commit each part as its checks pass (pathspec only, log `build/n33/05c/commit.log`; the hook takes up to 12 min, wait
for it; never END with a commit in the hook). Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook.
Where: the director names the worktree (the `n33-fight` head). ONE Godot at a time.

## What we know (read `evidence/n33-fight/05-plasma/05a-cause.md` and `05b.md`)
Under `--plasma-wide` the blade is the held sprite `held_long.png` with a CODE glow (`rivet_swipe.gd:16-19`): amber
halo + a 2.6 px cream core. 05b (`6c1df6c36`) cut the halo alpha 0.95 -> 0.62 and its width 8 -> 6.4 px, so in the
32 px/m take (`gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32.mp4`, 5.70/5.80 s) the on-arm blade reads PALE
CREAM while the off arm's baked blade glows amber, and the off arm's baked cream swoosh reads as a bigger swing than
the on arm's thin amber crescent. Colour law: amber = heat/current (the plasma blade), never teal.

## Do
1. Glow (by +15): restore the halo so the on-arm blade reads as amber as the off arm's at 32 px/m. Start from alpha
   0.95 / 8 px (the n32 02f values); a colour value is yours to pick. Bar, measured on a 32 px/m frame of the held
   blade (both arms, same tick; say which tool/frame): the share of blade pixels that are amber (hue 30-50 deg,
   s >= 0.5) on arm is >= 80 % of the off arm's. A 64 px/m still before the commit; Read it yourself.
2. Crescent read (by +25): on the same frames, the on-arm crescent's visible frames (>= 6) and its peak arc length on
   screen at 32 px/m (>= 80 px), all 8 facings via the 05b probe (`project/dev/fight_n33/plasma/analysis/probe.mjs`).
   If the length misses, widen the band's head (`melee_smear_view.gd` plasma constants) until it meets, keep the
   ink rim and the 150 deg cap. Table into `evidence/n33-fight/05-plasma/05c.md`.
3. Pins (by +35): 05b's mutate of `melee_smear_view.gd` scored 5/15 (survivors include the ink rim, the taper, the
   fade). Add tests in `test_melee_smear_plasma.gd` that pin them; re-run
   `node tools/mutate/mutate.mjs --file=project/features/player/melee_smear_view.gd --max=15 --tests=test_melee_smear_plasma`,
   quote killed/(killed+survived), bar >= 60 %.
4. Take (only if 10+ minutes are left): the 05b take re-made (`plasma_take.gd`/`gauntlet_take.mjs` as 05b did: seed 1,
   granted plasma sword, off | on same ticks) to `C:/Users/kazda/kiro/gtai-masters/n33/fight/05-plasma/plasma_wide_off_on_32_05c.mp4`,
   15-25 s, ffprobe, delete raw .avi; one sentence in `05c.md`: does the on arm now read as a cleaner, equally strong
   cut? The flag stays OFF by default (the owner flips it).
Before every commit: `run_unit --changed` (or the `--select` of the smear/swipe tests if it times out, say so) and
`"$GODOT_BIN" --headless --path project -s res://tests/load_all.gd` 0 failed (dev probes name these constants).

## Owned files (allowlist)
`project/features/characters/rivet_swipe.gd` (GLOW_* only), `project/features/player/melee_smear_view.gd` (plasma
constants), `project/tests/unit/test_melee_smear_plasma.gd`, `test_rivet_swipe*.gd`, `project/dev/fight_n33/**`,
`evidence/n33-fight/05-plasma/05c*`, `build/n33/05c/**`, `C:/Users/kazda/kiro/gtai-masters/n33/fight/05-plasma/**`.
Forbidden: `docs/decisions.md` (the DECISION line goes in `05c.md`), locomotion, `features/combat/ai/**`, `souls/**`,
`boot/prologue/**`, `launch_args.gd`. Other path: stop, NEED.

## Machine law
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Repo tools only;
windowed at `--position 0,1440`; close what you start by PID. Fix lint and format findings in your own edit and go on.

## Report: commits, the amber-share and crescent tables, the still path, mutate score, take path or "not made", look
sentence, what is left. END.
