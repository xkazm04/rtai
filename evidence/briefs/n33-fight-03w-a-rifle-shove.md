# n33 fight 03w-a: the assault rifle pushes like the pistol (fight helper + a patch for the director) (item 3)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Worktree: the director names it (a branch off `n33-fight`).
Read `AGENTS.md`. **Unattended: never ask, decide and go on.** Hard stop 45 minutes; commit each part as its checks pass
(pathspec only; the hook takes up to 12 min, wait; never END with a commit in the hook; never amend/rebase/stash/reset/
`add -A`/`commit -a`; never skip the hook). Fix lint and format findings in your own edit and go on.
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot at a time.

## Cause: `evidence/n33-fight/03-matrix/03w-cause.md` (read all; lever L1)
The rifle round carries no WeaponSpec, so `ArenaProjectiles.step_shots` takes the bare branch
(`project/features/arena/arena_projectiles.gd:28-31`: damage + struck) and `FightShove.land` never runs: 0 push, 0 stagger.

## Do
1. FIGHT part (commit): `FightShove.bare_spec(id: StringName) -> WeaponSpec` (or the smallest typed equivalent) in
   `project/features/combat/.../fight_shove.gd` (find it): a bullet, light class spec whose push comes from the
   weapon's `hit_feel.json` row (`assault_rifle` `shove_mps` 1.5; the loader maps the hyphen, `hit_feel.gd:60`).
   Unit tests: bare_spec of `assault-rifle` gives the pistol's push and 6-tick hold through `FightShove.land` on a
   living patrol cop; `--hit-shove=off` gives none. Fix the `hit_feel.json` row's doc text if it claims what is not true.
2. PATCH (not committed as a code change outside fight's files): make the 2-4 line change in the bare branch of
   `arena_projectiles.gd` (when Rivet's round wounds a living hostile: `PlayerShock.areas_of(arena).shove.land(...)`
   with `FightShove.bare_spec(<the round's weapon id>)` before `struck.emit`; nothing for enemy rounds or the dead),
   save it as `evidence/n33-fight/03-matrix/03w-a/arena_projectiles.patch` (`git diff -- <that file> > ...`), and
   keep it applied in your worktree ONLY while you measure; revert that file with `git checkout -- <file>` before every
   commit and at the end (`git status` clean of it).
3. MEASURE with the patch applied: `node tools/fight_n33/react_matrix.mjs --label=after-03w --ppm=64` on the
   assault-rifle row only (its `--weapon`/`--kinds` options), then the same with `--hit-shove=off` if the tool can pass
   it. Bars: rifle on patrol cop / swat / contractor / rocket trooper push 0.20 m +-0.01 and 6 stagger ticks (the cell's
   facts / table.md), the flinch kept; riot cop pushed with its block spark kept. Read 2 cells yourself. Run
   `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd` with the patch applied and LIST every
   scenario/digest that moves (do not re-pin: the director re-pins at merge). `03w-a.md`: the table, the moved digests,
   the NEED director text (the patch path, the exact lines), and the DECISION line from the director's JOURNAL 03:12.
   Commit the evidence (+ the patch file).
Owned: `fight_shove.gd`, `hit_feel.json` (doc text of the rifle row), new tests `test_fight_shove_bare*.gd` (+ `.uid`),
`tools/fight_n33/**` (a filter option + its test only if missing), `evidence/n33-fight/03-matrix/03w-a*/**`,
`evidence/n33-fight/03-matrix/after-03w/**`. `arena_projectiles.gd`: patch file only, never committed. Anything else:
stop, NEED. Never stage JOURNAL/REPORT/briefs/decisions.
Report: commits, the patch path, the bars, the moved digests, the cells read. END.
