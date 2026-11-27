# Brief b7c (foes n33, item 1): wire the patrol peek into live play, measure it, film it

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 17:08 wall clock (`date`): report and END. Commit the wiring by 16:45, evidence by
17:05 (pathspec commits `git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`). Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Fix lint and
format findings in your own edit and go on.

## Where it stands

Astra b7 built the patrol cop signature `peek` (`2d1fa455b`: `project/features/combat/squad/foe_sig_peek.gd`,
`foe_sig_peek_site.gd`, `foe_sig_peek_gait.gd`, `FoeSig.make(arch, fighter)`, row `patrol_cop.signature`), evidence
`evidence/n33/foes/item1/sig_peek/sig_peek.md` (`07518b4aa`: none arm, parity, mutate 8/15). It could not wire it:
`project/features/combat/squad/squad_mind.gd:40` calls `FoeSig.make(arch)` without the Fighter, so `make` returns
no peek in play. `SquadMind._init(h: Fighter, ...)` has `h` right there.

## Do

1. `squad_mind.gd:40`: `FoeSig.make(arch, h)`. Nothing else in that file. `tools/godot/check.mjs` on it, lint,
   `node tools/tests/run_unit.mjs --select=test_foe_sig,test_foe_sig_peek,test_foe_sig_charge_pins` green;
   `--foe-sig=none` parity: one seed through `kinds.mjs` (or the way `sig_peek.md` records it) byte-identical to
   `evidence/n33/foes/item1/base/runs/average-1.result.json`. Commit `squad_mind.gd` alone.
2. Measure the on arm: `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_peek/on --seeds=10 --waves=10
   --game-flag=--foe-sig=patrol_cop` (lane lock `build/n33/godot.lock`; another builder may hold it: queueing is normal).
   If 10 seeds cannot finish by 16:58, stop at what is done (the tool writes per-seed runs) and aggregate those.
   Bars, patrol_cop: cover >= 35 % of alive ticks (none 1.3), close+back <= 45 % (none 75), releases/s >= 0.25 (none
   0.38); guard rail: bot damage waves 1-4 mean <= 70.94 HP (none 61.69), paired diff + sd per seed, and say if it falls
   by more than 25 %. Fill the table in `sig_peek.md` (PASS/MISS). Commit the evidence.
3. If the bars mostly pass and time is left: the take, `node tools/gauntlet/play_takes.mjs --seed=1 --wave=1
   --seconds=20 --follow=patrol_cop --left=flags:--foe-sig=none --right=flags:--foe-sig=patrol_cop
   --out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_peek_patrol` (`play_take.gd` already accepts `--foe-sig`);
   ffprobe; look at 3 frames; say what the cops do on each side.

## Owned files

`project/features/combat/squad/squad_mind.gd` (line 40 only), `evidence/n33/foes/item1/sig_peek/**`, `build/**`.
Forbidden: everything else. Astra b15 is editing `foe_sig.gd`, `foe_sig_row.gd`, `foe_sig_pair*.gd`, `enemies.json`,
schema, `test_foe_sig.gd` in this tree right now; another sub-agent owns `foe_sig_charge.gd`, its pins test and
`evidence/n33/foes/item1/sig_charge/**`: never stage those. No stash, amend, rebase, `add -A/./-u`, reset, push.
A peek bug you find: report it with file:line, do not fix it outside line 40.

## End

Report: commits, the table with PASS/MISS, the damage pairs, parity, the take and what it shows, what you could not do. END.
