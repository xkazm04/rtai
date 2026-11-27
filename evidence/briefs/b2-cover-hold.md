# Brief b2 (n32 foes item 2, part 1): a token-less cop keeps its cover spot (behind a data switch, off)

You are a builder sub-agent in the worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`, base main `71ef7a745`). Launched ~00:22. **Hard stop 01:22: report and END.** Commit each finished part as soon as its checks pass (first commit by 00:55; the pre-commit hook can take ~12 min on this shared machine, never skip it, never end with a commit sitting in the hook). Never amend, rebase, stash, `git add -A/./-u`, `commit -a`, `reset --hard`; stage per path and commit with `git commit -- <paths>` (builder b1 commits evidence in this tree at the same time).

## The complaint (owner): "Cops stop re-picking cover every 0.2 s (the main reason they walk instead of shoot)"

Cause (n31 measure, `evidence/n31/foes/travel-cause/cause.md`): of ranged foe-ticks with a clear line in range, 61 % are TRAVEL (no fire); walking to cover is 53 % of that, 85 % of those walks > 3 m. `project/features/combat/squad/squad_mind.gd`: `velocity()` calls `_plan` every `PLAN_TICKS` 12; `_plan` draws `seek_cover` anew per 12-tick slot (`draw < cover_bias`, lines 117-120) and, when seeking, takes `EnemySenses.best_cover(e, target, boxes_near(e.pos, 8 m), claims)` = the NEAREST valid spot to where the cop stands now, so a walking cop keeps switching to a new spot and walks on. Read first: `squad_mind.gd`, `features/combat/ai/enemy_senses.gd` (`best_cover`, `cover_spot`, `blocked`, `_segment_hits_rect`), `features/combat/squad/foe_gait_drive.gd` (`moving()`: a cop within FoeGait.ARRIVED_M of its spot is not moving, so it is in FIGHT), `features/combat/ai/enemy_roster.gd` (how `squad.gait` is read: `gait_split`, line ~158), `project/data/tables/enemies.json` squad block + `project/data/schemas/enemies.schema.json`.

## The rule (build exactly this)

A token-less ranged cop that has a cover spot (`_hide` finite, `motion == COVER`) KEEPS it at every plan tick (no new draw, no new `best_cover`) until one of these events, each a named reason:

1. `lost`: the spot is no longer cover against Rivet's current position (the same test `best_cover` accepts a spot with: the segment spot->Rivet hits its box, or `EnemySenses.blocked(spot, rivet, boxes)`; keep the box rect with the spot so the check is cheap);
2. `near`: Rivet inside the urgent distance (`arch.danger_m`, as `FoeGait.urgent`);
3. `panic`: morale breaks (handled before `_plan`; make sure the hold is cleared);
4. `token`: it gets a token (the existing peek flow from `_update_peek` takes over: the holder leaves cover to get a line);
5. `far`: the spot is farther than `arch.attack_m` from Rivet (it could not fire from there; your call, say so in the DECISION).

On an event it re-picks at once (that plan tick); otherwise never on the clock. While it holds the spot (arrived) it is in FIGHT as today. The peek / return flow (`_return_until`, `_hide` after a peek) keeps working.

- Put the rule in a NEW file `project/features/combat/squad/squad_cover_hold.gd` (class `SquadCoverHold`, RefCounted, typed; a static `reason(...) -> StringName` returning `&""` to keep, else the reason) so `squad_mind.gd` stays near 200 lines (hard 300), functions <= 40 lines, <= 5 params.
- Switch: `enemies.json` `squad.cover_hold`: `"legacy"` (today, bit for bit) | `"sticky"`; schema updated; read in `EnemyRoster` like `gait`; launch flag `--foe-cover=legacy|sticky` overrides it (like `FoeGaitDrive.FLAG`). **Ship the data value `"legacy"` in this call** so no digest moves (the default flips in a later call after the measurement).
- Flag plumbing: append `"--foe-cover",  # n32 foes: =sticky a token-less cop keeps its cover spot until an event; =legacy re-picks every 12 ticks` to `project/boot/launch_args.gd` `KNOWN_FLAGS` (one line, append-only) and run `node tools/debt/debt.mjs --update --accept-regression="--foe-cover for n32 foes"` if the ratchet complains; add `--foe-cover` to `project/dev/foes_n31/waiting_probe.gd` KNOWN + GAME_FLAGS and to `project/dev/foes_n31/play_take.gd` / `take_args.gd` the way `--foe-moves` is there (so `waiting.mjs --game-flag=--foe-cover=sticky` and the take tool accept it). Do NOT touch `project/dev/gauntlet/**` (shared read-only); instead write `evidence/n32/foes/need_gauntlet_cover_flag.patch` (the change to gauntlet.gd's KNOWN_FLAGS + its value check, `git diff` form, verified with `git apply --check` and then NOT applied) for the Director.
- Optional, if time allows after the tests: a read-only count in the probe of cover re-picks per cop-second and the reason counts (`project/dev/foes_n31/waiting_cause.gd` / `waiting_tally.gd`, out key `cover_repicks`).

## Tests (GUT, `project/tests/unit/test_squad_cover_hold.gd`; copy the setup of an existing squad test, e.g. `test_arena_squad.gd` / `test_foe_squad_map.gd`)

- sticky: a token-less patrol cop with a valid spot behind a box keeps the SAME spot (and stays within ARRIVED_M of it once arrived) for 300 ticks (5 s) of a still Rivet 7 m off on the far side of the box.
- sticky: Rivet steps round so the box no longer covers the spot: the cop's goal changes within 30 ticks (0.5 s).
- sticky: Rivet inside danger_m -> leaves; token granted -> the peek flow runs.
- legacy: the switch at `"legacy"` leaves every existing test green unchanged.
- `SquadCoverHold.reason` on each of the 5 reasons and the keep case.

## Checks (run each; every Godot run holds the lane lock)

- Every shell that starts Godot: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
- **Lane lock**: builder b1 runs a long probe batch that takes `build/n31/godot.lock` per run (~15-25 s each). Run every Godot-starting command (import, check.mjs, unit tests, mutate, smoke) through the lock: write a tiny `build/n32/b2-locked.mjs` that imports `withLaneLock` from `tools/gauntlet/waiting.mjs` and runs its argv with `spawnSync(..., {stdio: 'inherit'})` under tag `b2`. Never delete a lock that is not yours. (The waiting.mjs smoke below takes the lock itself: do not wrap it.)
- First: one `"$GODOT_BIN" --headless --path project --import` (through the lock) so the class cache is fresh.
- `node tools/godot/check.mjs` on your changed .gd; `node tools/tests/run_unit.mjs --select=test_squad_cover_hold,test_arena_squad,test_foe_squad_map,test_squad_budget,test_squad_burst,test_foe_gait,test_enemy_ai` (plus any test naming SquadMind that fails); then `node tools/tests/run_unit.mjs --changed`.
- `node tools/lint/lint.mjs` clean in your files (fix lint and format findings in your own edit and go on).
- With the data at `"legacy"`: no digest moves.
- After the commit: `node tools/mutate/mutate.mjs --file=project/features/combat/squad/squad_cover_hold.gd --max=20 --tests=test_squad_cover_hold` (through the lock, budget 15 min); quote killed/(killed+survived); pin a survivor with a test if cheap.
- One smoke with the switch on: `node tools/gauntlet/waiting.mjs --profiles=average --seeds=1 --seed0=3 --waves=4 --tag=b2 --game-flag=--foe-cover=sticky --out=build/n32/b2-smoke` (live tree, no --rev) exits 0 with SCRIPT ERROR 0; quote its idle share and its `travel_cause` (cover + cover_short) share of TRAVEL against 53 % in `evidence/n31/foes/travel-cause/cause.md`.
- Append one line to `docs/decisions.md`: `- [2026-11-27] DECISION foes n32 cover hold: ...` (the rule, the 5 reasons incl. your call on `far`, shipped at legacy, flag `--foe-cover`).

## Allowlist (any other path: stop and report a NEED)

`project/features/combat/squad/squad_mind.gd`, new `project/features/combat/squad/squad_cover_hold.gd(.uid)`, `project/features/combat/ai/enemy_roster.gd`, `project/features/combat/ai/enemy_senses.gd` (only to expose a helper), `project/data/tables/enemies.json` (squad block only), `project/data/schemas/enemies.schema.json`, `project/boot/launch_args.gd` (one KNOWN_FLAGS line), `tools/debt/baseline.json` (through the debt tool only), `project/dev/foes_n31/**`, new `project/tests/unit/test_squad_cover_hold.gd(.uid)`, existing `project/tests/unit/*` naming SquadMind (only if forced; it should not be), `docs/decisions.md` (one appended line), `evidence/n32/foes/need_gauntlet_cover_flag.patch`, `build/n32/**`.
Forbidden: `project/dev/gauntlet/**`, `*_card_view.gd`, `project/features/combat/kills/**`, `shot_draw.gd`, `project/features/souls/**`, `project/boot/prologue/**`, `tools/gauntlet/**` (b1 edits there), other worktrees, `main`.

## Report (your last message)

Files, commits (sha + subject), commands with their result lines, test names, mutate score, the smoke numbers, what you could not do, anything outside the allowlist that is needed. Then END.
