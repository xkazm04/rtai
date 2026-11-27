# RTAI n33, lane fight: running report (draft 2, 2026-11-27 17:10, session 5)

Lane `fight`, branch `n33-fight`, worktree `gtai-wt/n23-street`, base `int-n32` = `e4927ff3c`.
Themes: Rivet's combat animations and how every enemy kind takes every weapon. This is the first running report.
Most of the work so far exists as builder output in worktrees and is not yet committed to `n33-fight`. The state of
each item is given honestly below.

## What works (item, evidence, number)

1. **The last kill of a wave is seen (item 1, merged `1b3614b3a`).** On the base the pick cards
   open and freeze the world **1 tick** after the wave's last death: **0 of 30** last deaths fully visible (seeds 1-10,
   3 waves each, `evidence/n33-fight/01-last-kill/before.md`). A fixed 96-tick hold (1.6 s) showed **113 of 119** at 40
   seeds. The misses were katana splits that need 107-112 ticks and a hand-cannon blowback at 99. The hold now waits for
   the last death itself: its remaining ticks plus 10 grace, at least 36 and at most 150. The world keeps running
   while it waits. Result: **118 of 118** last deaths fully visible, 40 of 40 seeds, hold mean 75 ticks (1.25 s), max
   139 (`evidence/n33-fight/01-last-kill/after-01d.md`, commit `44e8f0a79`). Film (gauntlet `--pick-view`, bot,
   32 px/m, 1080p60 side by side, 17.25 s): `gtai-masters/n33/fight/01-last-kill/wave_end_tonnage_seed1_before_after.mp4`.
   Open fault: in that take the hold was the 36-tick floor where the probe gives 75 for the stomp (cause being checked).
   What a player will feel: the wave's best death now plays out in full, and the cards come after it.
2. **Gun hits move the body (item 3, merged `7f5b59a1a`; play film pending).** The cause on the base: the gauntlet never installed
   the hit push, so `knockback_mps` moved nothing. **43 of 43** first gun contacts in the reaction matrix moved
   0 m with 0 stagger (`evidence/n33-fight/03-matrix/03b-cause.md`). After the change (`after-03c/comparison.md`),
   33 of those 43 push the body along the shot (cosine >= 0.99999) and hold a short stagger:
   - pistol 0.20 m / 6 ticks on a patrol cop
   - gloria 0.32 m / 10 ticks
   - plasma rifle 0.27 m / 10 ticks
   - war machine about a quarter of that

   Humans bleed, machines spray metal, 35 and 35 contacts. Off with `--hit-shove=off`. Being committed now (03d), and
   that shove moves the prologue yard fight 2 ticks (pump shot 5744, 5742 with `--hit-shove=off`): pilot digests re-pinned once with a decisions line; quest 1 and city parity unchanged. Robots heavier, turrets bolted (no push).
   What a player will feel: a cop he shoots rocks back a step instead of standing through the round.
3. **The reaction matrix tool (item 3).** `project/dev/fight_n33/matrix/**` + `tools/fight_n33/**` capture every
   gauntlet weapon x enemy kind at 64 px/m: hit frame, reaction, death. The before sheet is
   `evidence/n33-fight/03-matrix/before/`. Director scores 0-3 are in JOURNAL, 12:15. The worst cells: the war machine
   under everything (reaction 0) and machines under light guns, plasma and flame (reaction 0-1).

## What does not (yet)

- **Reach by facing (item 2), not merged.** 02c (branch `n33-fight-02c`, `6be0cb940`) puts the swoosh at hit reach
  in all 8 facings. The katana is within ±10 % in 8 of 8 facings (spread 1 %; n32 had 3 of 8 and 86 %). The chainsaw
  is 8 of 8, the electro baton and plasma sword 7 of 8, the claw 4 of 8 (it runs long between 135 and 270).
  The look fails: in the 64 px/m still the cream swoosh is a wedge away from the sword, not on its path. The swoosh
  follows the sim swing angle, not the blade drawn on that frame. Brief 02d drives the swoosh from the drawn blade.
- **Cops change drawing when hit (item 3).** 03e fixed the height pop (`a820ef7b5`): the hit sprite inherited the
  head's rotation on top of its own lean. Gloria hit frames went from 83-94 px to 92-94 px against a 92 px stand.
  A style pop remains: the hit cells are a thin, small-headed cop, while the living cop (foes' redraw) is chunky. Brief
  03g redraws the patrol cop's hit cells in the living style.
- **The card hold in real play is the 36-tick floor.** The 40-seed probe gives 118 of 118, but in the Tonnage take
  the hold was 36 ticks where the stomp needs about 75. Astra 01f is making the hold judge the last death live.
- **The assault rifle has no push.** Its rounds carry no weapon spec and skip the shove. Brief 03f adds a listener
  in fight code, with no edit to `arena_projectiles.gd`.
- Items 4 (Rivet's move phases), 5 (plasma sword) and 6 (hygiene) have not started. Mutate scores still to raise:
  `last_kill_hold.gd` 25 %, `rivet_swipe_view.gd` 32 %, `human_react.gd` 20 %, `fight_shove.gd` 3/4 scored.

## What blocked or slowed me (minutes)
- Shared tree and the pre-commit hook: about 150 min. Builders edited paths while the director committed them, a
  stale index.lock was left behind, and `tools/merge/morning_run*.test.mjs` timing tests fail under machine load
  (they pass alone). From session 4 each builder works in its own worktree and branch.
- One-slot lane Godot lock: two builder calls starved, about 70 min.
- Astra asked permission and stopped: 4 min. Astra refused a brief that named its own worktree (its wrapper allows only this tree): 4 min; Astra now works in this tree with path commits.
- Disk: C: fell to 9 GB free (shared machine); merged builder worktrees removed, about 10 min.

## Calls for the owner
- The pick-card hold length: by death (36-150 ticks, usually about 1.1 s), against a fixed 1.6 s. A clip follows with
  the films.

## Merge notes
- `project/boot/launch_args.gd` KNOWN_FLAGS: fight appends `--hit-shove`; n33-foes appends its own flags at the same
  place. The conflict is append-only, so keep both lines.
- The gun-hit shove re-pins `test_prologue_pump_tell.gd` (5742 -> 5744) and `scenario_prologue_pilot.gd` digests. This
  is deliberate; see the decisions line `DECISION fight n33 03d`.
- Lane branches `n33-fight-<tag>` are merged into `n33-fight` with `--no-ff`. Baseline conflicts go through
  `tools/debt/merge_baseline.mjs`.

## Next steps
01f (live hold + blade wave-end film), 02d (swoosh on the drawn blade), 03f (rifle push + the item 3 play take), 03g (cop hit cells redrawn), 04a (move phases + pass-through count), the plasma sword, hygiene. First gate running on `7f5b59a1a` (17:00).

## Builder ledger
See JOURNAL `BUILDER` / `ASTRA` lines. Sessions 1-3 ended partial on shared-tree contention. Session 4 uses one
worktree per builder.
