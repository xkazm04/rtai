---
product: "RTAI: Uprising (gtai) - whole codebase (game + engine + toolchain)"
stack: "Godot 4.7.2 GDScript (GUT 9.7.1) + C++ GDExtension sim; zero-dependency Node 24 ES-module tooling under tools/; Python asset tools; Windows 11 host shared by many concurrent agent lanes"
vault: []
vault_subdir: Perfect
base_branch: main
wave_size: 3
lot_caps: {godot: 2}
pool_target: 10
round_shape: pool
cooldown_rounds: 2
commit_format: "<context>: <title>"
context_map: context-map.json
active_runs_ledger: ""
locale_count: 1
---

# /perfect overlay - gtai

**Focus of this loop (owner steer, 2026-12-08, supersedes 2026-11-06):** cover ALL 30 contexts of the
repo-root `context-map.json` (game features, engine, tools, docs) - the project is revived from the
2026-12-06 freeze. Gameplay feel is the strategic centre: the freeze reason was that combat and boss
duels did not feel like a real game. Toolchain contexts stay in the queue but were polished by the
2026-11-06 loop (12 shipped) - score their headroom conservatively.

Map: repo-root `context-map.json` (`gtai.contextmap/1`, 30 contexts, drafted 2026-11-30 by the
ai-registry onboarding, owner-edited; every tracked file lies in one context). The older tooling-only
map `.claude/perfect/context-map.json` is retired; its 12 vault context notes are kept as history.

## Gates

GODOT_BIN must be exported first (on this machine:
`C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`).

- always: `node tools/lint/lint.mjs` (~35 s) and `node tools/tests/run_unit.mjs` (GUT, headless)
- when `project/tests/scenarios/**` or `tools/tests/run_scenarios.mjs` changed: `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd`
- when `native/**` or `tools/gen_constants/**` changed: `node tools/tests/run_parity.mjs`
- when `tools/**/*.mjs` changed: the Node self-tests for tools (none exist at init - see context `tool-selftests`)
- slow: `node tools/evidence/run.mjs --no-bench` (run_in_background; needs a clean tree)
- builder: lint + the unit suite (or the targeted GUT file plus lint when the lot only touches Node tooling)
- when `project/features/**`, `project/boot/**` or gameplay data changed: the context map's `rule` for that context (e.g. city `just bake -- --check`) and the scenarios suite (`node tools/tests/run_scenarios.mjs --changed`)
- visual: a lot that changes play feel or rendering proves it by PLAYING it - a human-like bot or a filmed take of the touched surface (film-reels tools), plus the owner's own path: `res://boot/quest1.tscn` and `res://dev/gauntlet/gauntlet.tscn -- --pick-view`. Report how it feels, not only pixel counts. Godot windows open with `--position 0,1440` (secondary screen).
- load: before a fan-out start `C:/Users/kazda/kiro/gtai-cap/gov/governor.ps1` detached; every builder prefixes Godot/tool runs with `source ../gtai-cap/gov/env.sh` and reads `gtai-cap/gov/RULES.md` (CPU/RAM < 75 %)

## Class B

- `docs/decisions.md` (append a dated line, anchored on your own text)
- `project/addons/VENDORS.md`
- `AGENTS.md` command table rows (append a row; never reorder)
- `justfile` (append a recipe)

## Class C

- the git index
- `.claude/perfect/**` and the vault
- `project/data/generated/**`, `project/features/city/sim/sim_constants.gd`, `native/sim_core/src/sim_constants.h` (codegen outputs; regenerate, never hand-edit)
- `STANDARDS.md` (owner text; a builder may propose a rule, the Director writes it as a DEVIATION/DECISION line)
- `.github/workflows/ci.yml`, `.githooks/*` (tree-wide effect on every lane: Director applies)

## Repo law

Read `AGENTS.md` (operational) and `STANDARDS.md` (wins on conflict) before writing anything. Digest:
- Stage per path. Never `git add -A`/`.`/`-u`, never `git stash`, never `reset --hard`, never amend.
- GDScript: typed everything (warnings are errors), ~200 LOC per file (hard stop 300), functions <= 40
  lines, <= 5 params. No `print()` (use `Log`), no raw keycodes, no hardcoded UI text.
- Node tools are zero-dependency ES modules (`tools/**/*.mjs`, Node 24). Shared helpers live in
  `tools/lib/` - reuse `repo.mjs` (`ROOT`, `run`, `godotBin`, `walk`, `git`) before adding a helper.
- Tools never live inside `project/`; debug-only GDScript lives in `project/dev/` (excluded from exports).
- Data is canonical JSON with a schema (`tools/lib/canonical_json.mjs`, `mini_schema.mjs`).
- Commit `.uid`/`.import` with their source; never commit `.godot/` or `build/`.
- No global RNG, no frame delta in sim code.
- This machine is SHARED with live agent lanes: never kill a Godot process you did not start (by PID only),
  respect `bench.lock` / the image lock, write logs under `build/` (never `/tmp/ev.log`).
- Out of scope walls: generated/concept ART (images are directed by an Opus subagent via Codex image_gen, never
  script-drawn), Steam metadata publishing, `git push`. `native/` sim semantics change only with the parity gate green.
- Game design doctrine (owner verdicts, binding): bosses react and duel up close, no floor-hazard crutches,
  slowness lives in movement/aim/reaction not tell length; most enemies near Rivet's scale and dangerous to a
  moving player (humongous ones rare); "too easy" is never answered by health alone; Rivet wears a rigid hazard
  collar, never a scarf; no wall on a zebra crossing unless the road is closed. Colour/FX details are the
  Director's call, gameplay/scope/balance/design are the owner's.

## Context sources

The repo-root map is the queue and the name source (`.ai/registry-map.json` joins it to the registry
subjects, per-pair conformant/deviation state). No Personas ledger (`.personas/` absent): coverage emission
is skipped. Lane REPORT.md files under `docs/{day,night,eve}/<date>/<lane>/` carry a "What blocked or
slowed the lane" section - that is the primary evidence of tooling friction; cite it.

## Smoke

No app smoke for this loop: verification is running the changed tool against the real repo and against
a planted fault (TST-05 spirit: every new guard proves it can fail).

## Opportunity arcs

- Friction most cited across 20+ lane reports (2026-11-02..05): GODOT_BIN unset -> "import exit -1" /
  stale counts; `-s` parse errors hang Godot with exit 0; stale class cache after merges; evidence run
  refusing a dirty tree; bench lock and machine contention (wall-clock budgets flake, bench never ran);
  shared `user://` and `/tmp` paths racing between lanes; LFS pointers copied as assets; silently ignored
  launch args; files hitting the 300-LOC hard stop; full unit run not fitting the end-of-session window.
- Debt signals at init: `project/dev/` is 17.4k LOC / 189 files (features are 38k); ~200 distinct `--flag`
  strings; A/B "old default one flag away" flags accumulate; 22 DEVIATION lines with re-check triggers
  nobody checks; `evidence/` is 550 MB / 447 entries; the Node tooling has no tests of its own (TST-06).

## Vetoes

- No 3D/Unreal work (3D spike frozen; revisit only as a Godot 3D arc inside the 2D game, owner-prompted).
- No coolant pools / floor hazards / arena gimmicks to make a weak boss fight harder.

- Do not re-propose GUT vs gdUnit4 (settled 2026-11-02, docs/decisions.md).
- CI is defined but not run remotely; do not make remote CI a prerequisite for any direction.

## User taste

- Outcome-value over cosmetic churn: a direction must remove measured friction or prevent a named class
  of debt. Heavy custom tooling is welcome (owner, 2026-11-06).
- Gameplay first (owner, 2026-11-25): play feel (movement, AI engagement, melee hit registration, impact,
  readability, ghost deployment) beats colour-law details; never spend a slate slot on tertiary visuals.

## Skill improvement log
- 2026-11-06 (session 1): (1) A builder's new tool did `rmSync(dest,{recursive,force})` on an argument-derived path and the whole project/ vanished mid-wave (recovered from git + sibling worktree DLLs). Briefs for any tool that deletes must REQUIRE marker-file-only deletion + realpath refusal of repo/src paths, and forbid `rm -rf` outright. (2) The base branch here is advanced by the int-day lane from another worktree (850 commits landed mid-wave): re-check `git log main` before landing, expect merge-not-ff. (3) Three builders in one Godot project need a gate lock (.godot/ import + user:// races); the wave-local godot-lock.mjs worked - the run-ledger direction should absorb it. (4) The pre-commit hook lints the whole tree (~35-50 s) on every commit: a sibling's mid-edit file fails your commit; candidate direction.
- 2026-11-06 (session 1, waves 2-3): (5) Builders kept failing the whole-tree pre-commit hook on a sibling's half-written file and used --no-verify (C2, A2) - the staged-lint-hook candidate is the fix, and until then briefs should keep the "foreign-only failure -> retry once -> --no-verify, say so" rule. (6) A Director `git commit --only docs/decisions.md` swept a builder's in-flight decision line: Class-B whole-file --only cuts both ways; the Director should commit Class-B files only at quiescence. (7) Ask builders for a measured "hypothesis count" (B2: 9 of 10 historical budget misses would have read CONTENDED) - it turned a claim into evidence cheaply. (8) The PoF evidence envelope's kind enum is a wire contract: new evidence goes into an existing kind's metrics/artifacts (decisions precedent), not a new kind.
- 2026-12-08/09 (session 2, whole codebase, 10/10 shipped): (9) The gate lock must be a FIFO from the start: an mkdir lock with polling let one lot's back-to-back runs starve its sibling ~30 min; a ticket queue (oldest live ticket takes the lock) fixed it - port it into the skill's shared-resource reference. (10) Low-memory reaps kill BACKGROUND jobs (gates, multi-hour measurement batches) and their pollers silently; run long batches in the foreground, one call per boss/seed group, and never let a builder stack a watcher on a reaped job. (11) Gameplay directions: a default-on balance change that measurably worsens pacing lands default OFF behind its flag and goes to the owner as a decision - the builder's "default on is the point" is not the owner's verdict; check how the flag is read (an absent flag read as "!= off" ignores the registry default). (12) A brief's evidence can name the wrong thing (Mertz vs the war_machine boss wave) - builders who verified before building caught it; keep "verify the premise" in every gameplay brief. (13) A dead builder (account error) mid-direction: salvage its WIP as a scoped --no-verify "wip(...)" commit and hand a finisher the SHA - lost nothing.
