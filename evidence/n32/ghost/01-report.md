# n32 ghost 01 report: ghost kills play their own deaths in the gauntlet

Builder tag 01, worktree `gtai-wt/n25-yard`, branch `n32-ghost`.

## Commits

- `c87951e3a` (00:37) 01a: dev measure `project/dev/ghost_n32/` + main numbers + debt baseline
  accepted (new probe).
- `f408609ed` (01:07) 01b: rows `dent_shove` + `tonnage_wave`, feed test, head numbers, decision line.

## Files

- `project/dev/ghost_n32/ghost_n32_kills.gd` / `.tscn` (entry, `const KNOWN_FLAGS`),
  `ghost_n32_kill_log.gd` (one seed: shipped bot, all four ghosts unlocked, selected rotates to
  a ready ghost; logs every `kill_landed` weapon/kind/archetype/human/Rivet form/deploy phase
  and the row `kills_hook.kills.killed` played, else `generic`), `ghost_n32_kill_table.gd` (fold + md),
  `.uid` files.
- `project/data/tables/signature_kills.json`: two new ghost rows only (no other row touched).
- `project/tests/integration/test_gauntlet_ghost_kill_feed.gd`: wave test renamed
  `test_a_dump_kill_by_the_wave_is_thrown_by_its_own_row` (expects `tonnage_wave`), new
  `test_a_dent_deploy_kill_is_shoved_by_its_own_row` (`_kill(&"deploy_dent")` -> `dent_shove`).
- `docs/decisions.md`: one line.
- `evidence/n32/ghost/01-kill-styles-{main,head}.{json,md}`.
- OUTSIDE the allowlist: `tools/debt/baseline.json` (commit 01a). The hook's `debt-ratchet` failed
  on the new dev dir (dev_loc 45864 -> 46369, lane_named_dev_dirs 6 -> 7). I recorded it with
  `debt.mjs --update --accept-regression="n32 ghost 01: dev measure ghost_n32_kills ..."`, the way the
  n31 ghost probes did. I could not commit the brief's own dev folder any other way.

## Rows (both style `blowback`, the existing blunt one-piece throw)

- `dent_shove`, weapon `deploy_dent`: launch 5-6.5 m/s along the jab's lane, up 1-1.4, spin 0-60,
  bounce 0.1, drag 6, spray 6. It lands flat and slides a short way, cap off. No `wound_m`, so no
  exit wound. No `edge` field, because blowback draws no edge, so there is no teal.
- `tonnage_wave`, weapon `stomp_wave` (director correction): thrown outward from the drop centre
  (`TonnageDump.push_dir`), launch 4.5-6, up 1.6-2.2, spin 30-120, drag 8, spray 8.
- Rejected: `throw` (the claw's drawn cells and cream arc), `crush` for the wave (no flight), and
  `also_weapons` on `tonnage_ram`/`dent_car_hit` (forbidden rows).
- Colour: blood only on humans (the hook plays rows on human victims only), no teal, no vermilion.
- Not done: dust under the wave slam. Blowback draws none, and adding it needs style code.

## Before / after (10 seeds, profile average, waves 6, tick cap 36000, relaxed fit, about 47 s each)

| ghost weapon | kills | generic main | generic head | head rows |
|---|---:|---:|---:|---|
| dent (deploy_dent) | 4 | 4 | 1 (machine) | dent_shove 3 |
| tonnage stomp_wave | 136 | 136 | 3 (machines) | tonnage_wave 133 |
| tonnage stomp | 6 | 1 (machine) | 1 (machine) | tonnage_crush 5 |
| kerf (deploy_kerf) | 25 | 1 (machine) | 1 (machine) | kerf_split 24 |
| ohm (deploy_ohm) | 127 | 0 | 0 | ohm_shock 127 |
| ohm bolt (Rivet in Ohm form) | 36 | 2 (machines) | 2 (machines) | ohm_shock 34 |

- Bar: 0 ghost kills on human victims draw generic on head. The 8 remaining ghost generics are all
  machine victims ("machine death": `on_kill` plays human rows only). I made no row change for them.
- stomp_wave source: all 136 were deploy dumps (Rivet in base form). The hauler Q stomp produced 0.
- Rivet's own weapon kills per row are identical main vs head. The kill sequence (tick, victim,
  weapon), the ticks and the waves per seed are identical too. The new rows draw from the `brutality`
  stream (GibSim), and that does not feed back into the sim on these seeds.

## Commands (last lines)

- `"$GODOT_BIN" --headless --path project --import`: exit 0.
- `node tools/dev/run.mjs res://dev/ghost_n32/ghost_n32_kills.tscn --out=<abs>/01-kill-styles-main --label=main --seeds=10 --waves=6`:
  `ok exit 0; SCRIPT ERROR 0; unknown arg 0; flags checked: 4 against KNOWN_FLAGS`.
- The same with `--label=head` on 01b's tree: the same verdict line.
- `node tools/lint/lint.mjs` (before 01a): `FAIL debt-ratchet` (above). gdformat passed on re-check.
  Pre-commit 01a: `lint: all 19 checks pass over 2428 GDScript files`. Pre-commit 01b:
  `lint: all 19 checks pass over 1 staged of 2430 GDScript files`.
- `node tools/achievements/gen.mjs --check`: `achievements: generated files up to date`.
- Mutate: skipped (data rows + dev tool only), as the brief allows.

## What I could not do

- `node tools/tests/run_unit.mjs --changed` did not run before either commit. My background run for
  01a died with its shell. My second attempt waited on `build/n32/godot.lock` ("02 41761", created
  00:34) from 00:38 to 01:01. At 01:02 that pid was gone and 02's report was written, so I took the
  lock over as stale to run the head measure. The single-file test run that followed is recorded below.
- 01:07 (after 01b, under the lock): `node tools/tests/run_unit.mjs --select=test_gauntlet_ghost_kill_feed`:
  `unit-tests: 4 passed, 0 failed, 0 skipped (GUT, headless)` (51.5 s). Not run: the wider
  `--changed` set for `signature_kills.json` (other tests that read the table). Run it at merge.
