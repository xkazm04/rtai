# Brief b15 (foes n33, item 1): SWAT advance in pairs, one suppresses while the other moves and flanks (`--foe-sig` pair)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Wall clock: hard stop 65
minutes after launch: report and END. Commit each finished part as soon as its checks pass: code + tests by 30
minutes in, evidence by 55; commit with a pathspec (`git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`); budget 15-25 min per pre-commit hook; never `--no-verify`.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Fix lint and format findings in your own edit and go on.

## Context (read, then copy the pattern)

The per-kind signature frame `FoeSig` (`project/features/combat/squad/foe_sig.gd`, `20043a408`), `--foe-sig=<kind>`,
the row `signature` parsed by `foe_sig_row.gd`, and the signatures already built: thug charge
(`foe_sig_charge.gd`), gunner plant (`foe_sig_plant.gd`, `e4c7c2d88`: how `ArenaSquad.step` hands a foe to a sig that
`engages`, how `may_fire` closes the legacy trigger) and patrol peek (`foe_sig_peek*.gd`, b7, may have landed just
before you: `git log --oneline -15`). `arena_squad.gd` is at 200 lines: do not grow it; logic goes in your sig file.
Plan row: `evidence/n33/foes/item1/b5_cause_and_plan.md` section 4, row 6 (swat), and section 1 (why nobody flanks:
every ranged foe holds a token at share 0.9; cover / flank need `not e.token`).

## Build: signature `pair` for swat

`project/features/combat/squad/foe_sig_pair.gd` (<= 150 lines; a helper file if needed):
- Pair live swat members by id order (0-1, 2-3, ...; an odd one and a lone survivor are solo = today's behaviour).
  Partner lookup via `pit.agents` by id; when a partner dies, the other is solo.
- Roles: the **suppressor** stops (FIGHT gait, settled), keeps firing (`may_fire` true); the **mover** does not fire
  (`may_fire` false) and walks to `EnemyBrain.flank_spot` (or the side of Rivet away from the suppressor's line,
  >= 60 deg off it, at the kind's preferred distance), at run speed. Roles swap every `swap_s` (deterministic clock
  from `pit.tick` + pair index) or when the mover arrives (within 1 m).
- A Rivet within `danger_m` of either member, or no line to Rivet for the suppressor: today's behaviour for that tick.
- Row `swat`: `"signature": {"kind": "pair", "swap_s": 2.5}` (schema field `swap_s` number 0.5-10 if new; keys sorted).
- Unit tests `project/tests/unit/test_foe_sig_pair.gd`: two swat -> exactly one suppressor and one mover; mover
  `may_fire` false; roles swap after `swap_s`; a lone swat is solo (returns no override).

## Measure (the bar)

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_pair/on --seeds=10 --waves=10
--game-flag=--foe-sig=swat` (lane lock; queueing is normal). The none arm = base seeds 1-10
(`evidence/n33/foes/item1/sig_charge/none`, aggregated `none/kinds.md`; parity-identical to `--foe-sig=none`).
Bars, swat with the signature: flank >= 20 % of alive ticks (base 0), hold+fire+cover >= 25 % (base 14), close+back
<= 50 % (base 84), releases/s >= 0.40 (base 0.62), dmg/min within +-25 % of none, life p50 within +-30 %; guard rail:
the bot's damage taken in waves 1-4 (sum), paired mean diff and sd (pattern: `sig_charge/sig_charge.md`). Write
`evidence/n33/foes/item1/sig_pair/sig_pair.md` (table PASS/MISS, per-seed damage pairs, your decision line at the
top: `- [2026-11-27] DECISION foes n33 swat pair: ...` with the numbers). Commit.

## Acceptance

`node tools/godot/check.mjs` clean on your files; `node tools/lint/lint.mjs` clean; `node tools/tests/run_unit.mjs
--changed` green; `--foe-sig=none` unaffected (one seed, result JSON byte-identical to base seed 1:
`evidence/n33/foes/item1/base/runs/average-1.result.json`); mutate
`node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_pair.gd --max=15 --tests=test_foe_sig_pair,test_foe_sig`
and quote killed/(killed+survived); pin a survivor if time allows.

## Take (after the evidence commit, if time is left)

`node tools/gauntlet/play_takes.mjs --seed=<a seed with >= 2 swat in wave 3 or 4, from your on runs> --wave=<n>
--seconds=20 --follow=swat --left=flags:--foe-sig=none --right=flags:--foe-sig=swat
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_pair_swat`; ffprobe (15-40 s, 1080p60); look at 3 frames;
say what the pair does on each side. If `play_take.gd` refuses `--foe-sig`, check `git log -1 -- project/dev/foes_n31/play_take.gd`
(another builder adds the flag); if it is still missing, add `"--foe-sig"` to its declared list yourself (one line, commit alone).

## Owned files

`project/features/combat/squad/foe_sig_pair*.gd` (+ `.uid`), `foe_sig.gd` (the `make` line), `foe_sig_row.gd`
(the `swap_s` field), `enemies.json` (swat's `signature`), `enemies.schema.json` (the field),
`project/tests/unit/test_foe_sig_pair.gd` (+ `.uid`), `project/tests/unit/test_foe_sig.gd` (only an assertion that pins
`make(swat) == null`: switch it to an unsigned kind such as `contractor`), `evidence/n33/foes/item1/sig_pair/**`,
`build/**`, `project/dev/foes_n31/play_take.gd` (the one flag line, see Take). Forbidden: `docs/decisions.md` (the
line goes in your md), react/kills/decay, `project/dev/gauntlet/**`, prologue, weapons.json, combat.json, art,
JOURNAL.md, REPORT.md, other worktrees, other sig files. Any other path: stop and report a NEED. No stash, no amend,
no rebase, no `add -A/./-u`, no reset, never push. One Godot of yours at a time.

## End

Report: files, commits, the table before -> after with PASS/MISS, the damage pairs, parity, unit line, mutate score,
the take and what it shows, what you could not do. END.

## Launch notes (director, 16:05; queued behind Astra b7)

- First thing: `git status --short`. If `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json`, `enemies.schema.json` or
  `test_foe_sig.gd` show uncommitted edits (b7 died mid-change), do not edit or stage them: report a NEED and END.
- The lane gate (`tools/gate/run.mjs`) may run beside you from ~17:00: it holds one lane Godot; your kinds.mjs queues.
