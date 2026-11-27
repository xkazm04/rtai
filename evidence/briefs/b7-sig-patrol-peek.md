# Brief b7 (foes n33, item 1): patrol cops hold cover and pop out to fire (`--foe-sig` peek)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes` (the side worktree plan is dropped).
Read the frame first: `20043a408` (FoeSig), `d62be8ac7` (charge), the gunner plant commits (b9), and
copy their pattern. Measure arms: only the `on` arm, seeds 1-10, waves 10 (as the base), through `kinds.mjs
--game-flag=--foe-sig=patrol_cop`; the `none` arm is the base `evidence/n33/foes/item1/base/runs/average-{1..10}`
(parity-identical to `--foe-sig=none`); the "waves 4" in Measure below reads "waves 10", the rail is the waves 1-4 damage sum from the same run files. Read `AGENTS.md` first. Wall clock: hard stop 60 minutes after
launch: report and END. Commit each finished part as soon as its checks pass, the first by 30 minutes in;
commit with a pathspec; budget 15-25 min per pre-commit hook. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.

## Context

`FoeSig` (`project/features/combat/squad/foe_sig.gd`, landed by b6: read it and its decisions line) gives
each kind a signature behind `--foe-sig`. Read `evidence/n33/foes/item1/b5_cause_and_plan.md` section 1
(why no cop ever takes cover: every ranged foe holds a token at share 0.9, and the cover branch and the
dormant peek cycle `squad_mind.gd` `_update_peek` need `not e.token`) and section 4 row 3 (the plan).

## Build: signature `peek` for patrol_cop

`project/features/combat/squad/foe_sig_peek.gd` (<= 150 lines; split a helper file if needed):
- A patrol cop with the signature takes cover WITH its token: hide spot from `EnemySenses.best_cover`
  (boxes within `SquadMind.COVER_RADIUS_M`, claims respected, as `_plan` does).
- A **peek spot** beside the box: hide + the box-side direction x (box half-extent + radius + `peek_out_m`),
  accepted only if `map.sight_line(peek, rivet)`; try both sides (side by `e.id` parity first).
- Cycle: HIDE (out of Rivet's sight, at least `hide_s`, its gun cooling) -> step out to PEEK (FIGHT gait,
  settle) -> fire ONE burst (`may_fire` true only at the peek spot) -> back to HIDE. A Rivet within
  `danger_m` or no cover within 8 m or no peek line: today's behaviour (strafe), so the signature never
  freezes a cop in the open.
- Re-pick the hide when Rivet moves so the box no longer blocks his line (SquadCoverHold reasons, or a
  `covers` check each plan tick).
- Row `patrol_cop`: `"signature": {"kind": "peek", "peek_out_m": 0.9, "hide_s": 1.2}` (schema fields if b6
  dropped them). Unit tests: peek spot has the line and hide does not on a one-box layout; `may_fire`
  false at the hide; falls back to strafe with no box.

## Measure (the bar)

Paired seeds 1-10, average bot, gauntlet waves 4, `node tools/gauntlet/kinds.mjs ... --foe-sig=none` vs
`--foe-sig=patrol_cop` (same build). Bars, signature on: patrol_cop cover share >= 35 % of alive ticks (base
2 %), close+back <= 45 % (base 74 %), still firing: releases/s >= 0.25 (base 0.38); guard rail: the bot's
damage taken in waves 1-4 (sum) mean within +15 % of the `none` arm (and say if it falls more than 25 %:
waves too easy is a finding too). Write `evidence/n33/foes/item1/sig_peek/` + a 15-line md with the table
and the per-seed damage pairs. Commit.

## Acceptance

check.mjs clean; lint clean (fix lint and format findings in your own edit and go on); `run_unit.mjs
--changed` green; `--foe-sig=none` parity unchanged (one seed, result JSON identical to the base); mutate
`--file=project/features/combat/squad/foe_sig_peek.gd --max=15 --tests=<your test basenames>` and quote the
score. One appended `docs/decisions.md` line with the numbers.

## Owned files

`project/features/combat/squad/foe_sig_peek*.gd` (+ `.uid`), `foe_sig.gd` (the `make` line),
`squad_mind.gd` (a getter for `_hide` / `_hold` at most, +5 lines), `enemies.json` (patrol_cop's
`signature`), `enemies.schema.json` (fields), `project/tests/unit/test_foe_sig_peek*.gd`,
`evidence/n33/foes/item1/sig_peek/**`, `docs/decisions.md` (one line). Forbidden: react/kills/decay,
`project/dev/gauntlet/**`, prologue, weapons.json, combat.json, art, JOURNAL.md, REPORT.md, other worktrees.
Any other path (incl. a test that pins a default): stop and report a NEED. No stash, no amend, no rebase,
no add -A, never push. One Godot of yours at a time.

## End

Report: files, commits, the table before -> after, the damage pairs, parity, unit line, mutate score, what
you could not do. END.

## Launch notes (director, 15:15; Astra call queued behind b9)

- Frame + two signatures are in: `20043a408` (FoeSig, `--foe-sig`), `d62be8ac7` (charge), `e4c7c2d88` (gunner
  plant: note how `ArenaSquad.step` hands over to a sig that `engages`, and how `foe_sig_row.gd` parses per-kind
  fields; `arena_squad.gd` is at 200 lines: do not grow it, put logic in your sig file).
- **Do NOT append to `docs/decisions.md`** in this call (another builder owns it this hour): put your one decision line
  at the top of `evidence/n33/foes/item1/sig_peek/sig_peek.md` instead.
- Measure only the `on` arm (seeds 1-10, waves 10) via `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on
  --seeds=10 --waves=10 --game-flag=--foe-sig=patrol_cop`; the none arm = `evidence/n33/foes/item1/sig_charge/none`
  (base seeds 1-10, already aggregated: `none/kinds.md`). Pattern for the md: `evidence/n33/foes/item1/sig_charge/sig_charge.md`.
- Commit order: code + tests first (by 30 min), then the evidence. A Claude sub-agent may be editing
  `foe_sig_charge.gd` / its pins test at the same time: never stage those; stage per path.
- Take (if time is left after the evidence commit): `node tools/gauntlet/play_takes.mjs` 32 px/m 20 s
  `--follow=patrol_cop --left=flags:--foe-sig=none --right=flags:--foe-sig=patrol_cop`, wave 1 or 2,
  `--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_peek_patrol`; ffprobe it; say what each side shows.
