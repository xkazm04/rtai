# Brief b43 (foes n33, items 2 + 3): stomp ring widths a pure static, pin it; pin pose survivors l.186 / l.189; in-game stomp still

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 40 minutes after launch: report and END; part A committed by 20 minutes in, part B by 30.
Pathspec commits (`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file `git add -- <path>` only, with its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`,
reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (one more Godot may run in this tree for films: never stage `evidence/n33/foes/item1/final/**` or masters files); free
only a PID you started, never kill by name. Fix lint and format findings in your own edit and go on. The pre-commit hook can
take ~12 min: start each commit early. Mutate always with `--tests=` and `--max=`.

## A. Stomp ring: make the widths visible to tests (`project/features/combat/squad/foe_walker_view.gd`)

`danger_ring()` (about line 70) draws two `draw_arc` calls with `RING_INK_PX` / `RING_CORE_PX` (`c40d3886d`, ink 7 -> 5);
mutate scored 0/10 on lines 66-75 because nothing observes a canvas draw call. Pull the geometry into a pure static, e.g.
`static func ring_strokes(centre: Vector2, radius_m: float) -> Array[Dictionary]` returning, in draw order,
`{at, radius, colour, width}` for the ink under-stroke and the vermilion core; `danger_ring()` loops over it and draws
(behaviour byte-identical: same order, colours, widths, 96 points, antialias). Pin in
`project/tests/unit/test_foe_walker.gd`: ink first then core; ink width > core width; core colour `Ink.VERMILION`, ink
`Ink.INK`; radius = radius_m * `Ink.PX_PER_M`; `at` = `Ink.px(centre)`; the exact widths (5 and the core constant).
Run `node tools/tests/run_unit.mjs --select=test_foe_walker` green, commit, then
`node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_walker_view.gd --lines=<the ring + static lines> --max=10 --tests=test_foe_walker`
and quote killed/(killed+survived). No look golden may move (if `run_unit.mjs --changed` names a golden that fails, stop
and report: the draw must be identical).

## B. Pose survivors (`project/features/characters/street_patrol_pose.gd`, tests in `project/tests/unit/test_street_patrol_step.gd`)

b38 (`evidence/n33/foes/item3/cop_diag_film.md`, "Mutate (b38, after the pins)") left two survivors: line 186
`placed.origin -= roll * ink.y` -> `+=` and line 189 `ppm * LANDING_EASE` -> `/`. Read the function around lines 160-198.
Write the smallest tests that fail on each mutant and pass on HEAD: (186) a settle call with a non-zero roll (body offset
from `placed * local`) where the rolled drawing must keep the support point `ink.y` fixed: assert where the support point
lands; (189) a continuous step where the landing jumps by more than one tick's ease: assert the eased landing moved by
exactly `ppm * LANDING_EASE` in one call. Apply each mutant by hand, show the test fails, revert (show both runs in your
report). If one is equivalent, say why in one sentence. `--select=test_street_patrol_step` green, commit, then
`node tools/mutate/mutate.mjs --file=project/features/characters/street_patrol_pose.gd --lines=180-198 --max=15 --tests=test_street_patrol_step`.

## C. In-game stomp ring still (only after A and B are committed)

A 32 px/m still of a real war machine stomp ring in the gauntlet (wave 5 is the stomp wave). Use the shipped tooling
(`tools/gauntlet/play_takes.mjs` with `--follow=war_machine`, or `tools/film/` / `project/dev/foes_n33/` probes; read
their headers) at HEAD; pick the frame from the tick the ring is drawn (find it from the war machine's stomp state in the
take summary or by reading frames). Save `evidence/n33/foes/item2/ring/ring_ingame_32.png` (and a 2x crop around the ring)
and append to `evidence/n33/foes/item2/ring/ring.md`: seed, tick, what you see (vermilion ring with a dark rim on the
ground, Rivet in or outside it). Delete any raw `.avi` you made. Never fake a frame: if no ring is drawn in your frames,
say so.

## Append to evidence

`evidence/n33/foes/item2/ring/ring.md` ("Mutate after the static" + C) and `evidence/n33/foes/item3/cop_diag_film.md`
("Mutate (b43)"). Commit.

## Owned files

`project/features/combat/squad/foe_walker_view.gd`, `project/tests/unit/test_foe_walker.gd`,
`project/features/characters/street_patrol_pose.gd` (only if a test needs a tiny pure seam; prefer none),
`project/tests/unit/test_street_patrol_step.gd`, the two evidence md files, `evidence/n33/foes/item2/ring/**`, `build/**`.
Forbidden: everything else (data, `docs/decisions.md`, JOURNAL, REPORT, `evidence/n33/foes/item1/**`, masters, other
worktrees). Any other path: stop and report a NEED.

## End

Report: commits, the static's shape, both mutate scores, per survivor the by-hand kill, the still's path and what it shows,
what you could not do. END.
