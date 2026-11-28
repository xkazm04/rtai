# Brief b6 (foes n33, item 1): the per-kind signature frame (`--foe-sig`) + the robot thug's charge

You are the builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`).
**Your worktree is `C:\Users\kazda\kiro\gtai-wt\n33-foes-sig`, branch `n33-foes-sig`** (a side branch of
`n33-foes`; the lane's main worktree `n23-prologue` runs a long measurement on its live tree, so do not
touch it). Read `AGENTS.md` first (repo law). Wall clock: hard stop 70 minutes after launch: report and END.
Commit each finished part as soon as its checks pass, the first by 30 minutes in. Never end with work
uncommitted. Budget ~15-25 minutes for each pre-commit hook on this loaded machine; commit with a pathspec
(`git commit -m "..." -- <paths>`).

## 0. Make the worktree runnable (first 10 minutes)

`node tools/dev/wt_init.mjs --donor=C:/Users/kazda/kiro/gtai-wt/n23-prologue` in your worktree (native DLLs,
import cache, bake; the donor's DLLs are newer than the last `native/` commit). The director allows this one
read-only donor copy from `n23-prologue`; apart from it, never read or write that worktree. The files this
brief cites from it (`b5_cause_and_plan.md`, `base/kinds.md`) were copied into your worktree's `evidence/`. Then
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`
before every Godot run, and one `"$GODOT_BIN" --headless --path project --import` (through the repo's
runGodot tools, e.g. `node tools/godot/check.mjs` triggers it, or the unit runner).
If `git log n33-foes` shows a commit that adds `project/dev/foes_n33/kind_probe.gd` (the per-kind probe,
landing now), `git merge --no-edit n33-foes` into your branch first (no rebase).

## Why

The owner wants each enemy kind to fight its own way. Measured base (`evidence/n33/foes/item1/base/kinds.md`
in n23-prologue, or after the merge in yours): every ranged and melee kind spends 74-91 % of its alive time
closing or backing on one strafe ring. The cause and the plan are in
`evidence/n33/foes/item1/b5_cause_and_plan.md` (read sections 3 and 4 in full: they give the file:line
insertion points). This call lands the frame and the first signature.

## Build

1. **The frame** exactly as b5 section 4 "Common frame" says:
   - `project/features/combat/squad/foe_sig.gd` (`class_name FoeSig`): `const FLAG := "--foe-sig"`;
     `static func on(roster, id) -> bool` (flag wins over the data value `squad.signature`; values `none`,
     `all`, or `kind+kind`; read like `SquadCoverHold.sticky`, `squad_cover_hold.gd:31-33`);
     `static func make(arch) -> FoeSig` returning the kind's subclass or null; virtuals
     `velocity(mind, pit, map) -> Vector2` (`Vector2.INF` = no override), `may_fire(mind, tick) -> bool`
     (true = no veto), `turn_cap(mind) -> float` (-1 = the row's).
   - `project/features/combat/squad/foe_sig_row.gd` (`FoeSigRow.from_row`) parsing the optional per-row
     `signature` object (b5's schema; you may drop fields no signature uses yet, but keep `kind`), + the
     Archetype field and the 2-line call in `enemy_roster.gd` `_read_foe` (enemy_roster.gd is ~244 lines:
     keep it under 300).
   - `project/data/schemas/enemies.schema.json`: the row `signature` object and `squad.signature`
     (`enum ["none","all"]`). `project/data/tables/enemies.json`: `squad.signature: "none"` (keys sorted).
   - Hooks: `SquadMind._init` (`sig`), `SquadMind.velocity` after `_update_peek` (squad_mind.gd ~l.77),
     `ArenaSquad._ranged` `ready` (arena_squad.gd ~l.179). Keep both files <= 230 / 210 lines.
   - `"--foe-sig",  # n33 foes: none|all|kind+kind per-kind signature (FoeSig)` appended to `KNOWN_FLAGS`
     in `project/boot/launch_args.gd` after the `--foe-gun-damage` line; accept the debt rise with
     `node tools/debt/debt.mjs --update --accept-regression="--foe-sig for n33 foes"` and commit the baseline.
   - Unit test `project/tests/unit/test_foe_sig.gd`: flag parsing (none / all / `robot_thug+swat`), data
     default, `make` returns null for kinds without a signature row.
   - **Parity: `--foe-sig=none` must be bit-identical to today.** Run one plain gauntlet seed (the same
     way `tools/gauntlet/kinds.mjs` / `evidence/n33/foes/item1/parity` did it, or `tools/gauntlet/` runner;
     seed 1, 4 waves, average bot) on your branch with `--foe-sig=none` and without the flag, and compare
     against the same run on `--rev=n33-foes` (the base). Result JSONs identical = pass. Commit the frame
     after this check (commit 1).
2. **robot_thug charge** (b5 table row 2): `project/features/combat/squad/foe_sig_charge.gd`. Never strafe,
   never ring: velocity is `direction_to(rivet) * speed_mps` (route via the mind's walk when blind), also
   without a melee token: it closes to `attack_m` and stands there facing Rivet, so the claw comes the
   moment a token frees. Separation: keep only the lateral part (no push away from Rivet). Its hit stagger
   is already 0; leave the finish/dent stuns (Rivet's moves). Row: `"signature": {"kind": "charge"}` on
   `robot_thug`. Unit test: a charging thug's velocity points at Rivet within 10 degrees in 3 set-ups
   (token, no token, side of Rivet). Commit 2.
3. **Measure** (only if time remains after commit 2; else say so): the thug appears from wave 6. Run
   `node tools/gauntlet/kinds.mjs` (if merged in) with waves 8, seeds 1-3, average bot, `--foe-sig=none`
   vs `--foe-sig=robot_thug` (pass the game flag the way the tool passes extra args; read it), write
   `evidence/n33/foes/item1/sig_charge/` and a 10-line md: the thug's close / back / hold / side shares and
   distance band before -> after, dmg/min, life. Bar: thug `back` share <= 2 % and `side` <= 3 % with the
   signature on. Commit the evidence (commit 3).

## Acceptance

`node tools/godot/check.mjs <each changed .gd>` clean; `node tools/lint/lint.mjs` clean on your files (fix
lint and format findings in your own edit and go on); `node tools/tests/run_unit.mjs --changed` green
(quote its line); `node tools/achievements/gen.mjs --check` untouched; the parity check above passes.
Mutate (after commit 2, cap it): `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig.gd
--max=15 --tests=test_foe_sig` and quote killed/(killed+survived).

## Repo law (short)

Typed GDScript, warnings are errors, `Log` not print, files ~200 lines (hard 300), functions <= 40 lines,
<= 5 params, no global RNG, no frame delta (SimClock.TICK_DT). Stage per path, never `git add -A/./-u`, no
stash, no amend, no rebase, no reset --hard, never push. Commit `.uid` with every new `.gd`. One Godot of
yours at a time via the repo tools; kill only your own PIDs. `docs/decisions.md`: append ONE line at the end
(`- [2026-11-27] DECISION foes n33 item 1: --foe-sig frame + robot_thug charge, default none until the
per-kind evidence; ...` with your parity result).

## Owned files (allowlist)

`project/features/combat/squad/foe_sig*.gd` (+ `.uid`), `squad_mind.gd`, `arena_squad.gd` (the hooks only),
`project/features/combat/ai/enemy_roster.gd` (the 2-3 lines), `project/data/tables/enemies.json`
(`squad.signature`, the thug's `signature`), `project/data/schemas/enemies.schema.json`,
`project/boot/launch_args.gd` (one KNOWN_FLAGS line), `tools/debt/baseline.json` (debt tool only),
`project/tests/unit/test_foe_sig*.gd` (+ `.uid`), `evidence/n33/foes/item1/sig_charge/**`,
`docs/decisions.md` (one appended line). Any test that pins a default you must move: stop and report a
NEED with its name. Forbidden: `project/features/combat/react/**`, `kills/**`, `decay/**`,
`project/dev/gauntlet/**`, `project/boot/prologue/**`, `weapons.json`, `combat.json`, every art file,
`JOURNAL.md`, `REPORT.md`, the `n23-prologue` worktree, other lanes' worktrees. Any other path: stop and
report a NEED.

## End

Report: files, commits (hashes), the parity result, the unit line, the mutate score, the thug numbers
before -> after if measured, what you could not do and why. END.
