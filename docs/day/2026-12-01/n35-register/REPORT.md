# RTAI n35, lane register: report (2026-12-01)

Branch `n35-register`, slot `gtai-wt/n23-loop`, base `int-n35` `ddb2e38d5`. Builder: Claude sub-agent (Opus), about 65 min (23:08-00:13).
The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here, condensed.
Commits: `1e34a141b` (R1-R3), `de3742d40` (R4), `cb745b531` (R5), `d35065fd6` (`--new`, `--kind`).

**In short:** every enemy kind has a register row with 14 stages, each with a state and its evidence. Lint (`enemy-register`) refuses a wave
table that spawns a kind that is not `deployed`, a deployed kind with an unwaived fail, and any new waiver. Today's 12 kinds stay deployed with
their honest gaps as 90 waivers (`n35 baseline: <gap>`), a count that may only shrink. No play changes, no flags, no images, no digests.

## R1 register
`project/data/tables/enemy_register.json` + `project/data/schemas/enemy_register.schema.json` (`gtai.enemy_register/1`): `stages` (14:
`{id, title, judge: table|evidence|hand, how, source?}`), `kinds` (12: `{id, art, status, stages}`), `spawners` (gauntlet roster rule, dev pit,
arena pit, arena pit full, prologue), `route_types` (death-route ids that are not weapons, e.g. `electric_shutdown` -> electric).
Stages passed of 14: thug 9, gunner 9, sentry 9, patrol 7, contractor 7, rocket trooper 7, shield robot 7, riot 6, SWAT 6, war machine 4,
Mulroney 4, warden 3. Waivers per stage: hit_react 12, ttk_band 12 (no `ttk.json` yet), deaths_by_type 11, sheets 11, audio 8, tells 7,
silhouette 7, react_matrix 7, dots 5, behaviour 4, fatality 3, feet_scale 2, facings 1.
New gaps it surfaced: the riot cop's baton tell changes 0 px between idle and mid-tell (card hands over to the rig); the war machine cannon draws
the same cell at idle, mid-tell and strike; no attack sheet for patrol, riot, SWAT; every kind has at least one react-matrix cell under 2.

## R2 tool
`tools/enemy/register.mjs` (+ `types.mjs`, `sources.mjs`, `stages.mjs`, `spawn.mjs`, `merge.mjs`, `page.mjs`, `scaffold.mjs`): writes
`docs/enemies/register.md` and `build/enemy/register.json`; `--check` (exit 1 on an unwaived fail, a computed state contradicting the record, a
broken spawn rule, a new waiver, missing hand evidence, a stale page); `--sync`; `--update` (tightens `tools/enemy/waivers.json`);
`--accept-waiver="why"`; `--new=<id> [--art=]` (an `in_pipeline` row, every stage failing); `--kind=<id>` (one kind's open stages with command
and bar). Table stages from data/code; evidence stages from `evidence/n34-react/scores_after.json`, `evidence/n34/looks/silhouette_new`,
`evidence/n34/looks/dots_a`, `evidence/n33/foes/item2/tells/after_run/tells.json`, `evidence/n35/types/ttk.json`; hand stages (facings,
feet_scale) from dated verdicts in `docs/art/cast-audit.md`. Checked against the n35-types tables: 0 issues (hand cannon = blunt).

## R3 enforcement
Lint check `enemy-register` in `tools/lint/lint.mjs`; `tools/enemy/*.test.mjs` in lint's tool tests. Evidence stages stay out of lint
(`evidence/**` is inert for evidence kinds), so `register.mjs --check` judges them. Shown in memory: a kind set `in_pipeline` while a spawner
uses it is refused; a new `enemies.json` row with no register row is refused.

## R4 one list of kinds
Replaced (same output today): `tools/art/silhouette_pack.py` columns, `tools/art/cast_feet.py` (now drops a kind whose card is disabled),
`enemies.schema.json` `squad.signature` (pattern + lint check). Left: `tell_stills.gd` (per-attack distances), `cast_impact_edge.py` (a capture
subset), `owner_take.gd` (choreography), `scenario_enemy_pit.gd:12`, `scenario_arena_squad.gd:187` (digests).

## R5 doc
`docs/enemies/pipeline.md` (statuses, spawners, judges, the 14 stages with commands and bars, deploy steps, waivers). Pointer at the top of
`docs/art/cast-audit.md`. Four `register n35` DECISION lines.

## Checks
Node tests 38 (`tools/enemy/*.test.mjs`). Lint 20/20 on every commit. Mutation (a single-line mutator over a temp copy; `mutate.mjs` is
GDScript-only): `stages.mjs` 26/30, `merge.mjs` 25/30, `spawn.mjs` 13/15, all 11 survivors `??` -> `||` equivalent on these inputs.

## NEED director
1. Add `"tools/enemy/*.test.mjs"` to the Node test glob in `AGENTS.md`.
2. Run `node tools/enemy/register.mjs --check` in the gate; after the n35 merges run `register.mjs` (+ `--sync` / `--update`) and commit the page.
3. `tools/fight_n33/react_matrix.mjs:43` `roster()`: let `--kinds=` name any `enemies.json` kind (an `in_pipeline` kind cannot be scored today).
4. n35-deaths: declare the per-type robot death styles in data, or `death_routes` per robot kind with D4 evidence; repoint the matrix source.
5. n35-types: keep `ttk.json` `gtai.ttk/1` with `face` front|rear (the register reads front rows).

## Call for the owner
Silhouettes are judged on the flat-black sheet (owner's n33 ask); the grey sheet would pass all 12 kinds today, flat black leaves 7 waivers.

## Next steps
Retire waivers cheapest first: hostile audio cues (baton, claw, shove, rocket, turret, war cannon), signatures for the sentry and war machine,
a drawn riot baton tell and a war-cannon tell cell, run sheets.
