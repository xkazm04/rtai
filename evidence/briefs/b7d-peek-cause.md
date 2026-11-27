# Brief b7d (foes n33, item 1): why does the patrol peek almost never engage? (cause only, no product change)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 17:08 wall clock (`date`): commit by 17:03 and END (pathspec commit, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot at a
time; the gauntlet tools take the lane lock `build/n33/godot.lock` (queueing is normal).

## Facts

`project/features/combat/squad/foe_sig_peek.gd` (+ `_site`, `_gait`; `2d1fa455b`, wired live by `b8274d3bd`).
Measured `evidence/n33/foes/item1/sig_peek/sig_peek.md`: with `--foe-sig=patrol_cop` the cops' `cover` class is 3 % of
alive ticks (bar 35), close+back 76 % (unchanged). So `velocity` returns `Vector2.INF` (legacy) nearly always.
Return-INF exits: `FoeGait.urgent(...)` (Rivet close), `map.cover_searches >= mind.cover_ceiling`, `pick` -> null
(no box within `SquadMind.COVER_RADIUS_M`, no `best_cover`, no side spot inside bounds / within attack_m / with a clear
line / with a sight line), `_keeps` false; and the hide/peek cycle needs the token + `not e.sees` at the hide spot.

## Do

Count, per alive patrol-cop tick with the signature on, which exit it took (urgent / ceiling / no box near / box but
no best_cover / no valid side / keeps-false / driven: hiding / driven: peeking / driven: walking to the site). Do it
WITHOUT editing product files: a dev probe `project/dev/foes_n33/peek_cause.gd` (+ `.uid`, declared `KNOWN_FLAGS`) that
replays the same decision on a copy of the state each tick (call `FoeSigPeek.pick` / `FoeGait.urgent` / `_keeps`-like
checks itself on the live pit) inside a gauntlet run like `kind_probe` does (read `project/dev/foes_n33/kind_probe.gd`),
seeds 1-2, waves 1-4. Also count gauntlet boxes: how many cover boxes the street has and the p50 distance from a cop
to its nearest box. Write `evidence/n33/foes/item1/sig_peek/cause.md`: the table of exits (% of ticks), box facts, and
the one or two changes that would move the most ticks into `driven` (file:line, expected share). Commit probe + md.

## Owned files

`project/dev/foes_n33/peek_cause.gd` (+ `.uid`, + a `.tscn` if needed), `evidence/n33/foes/item1/sig_peek/cause.md`,
`build/**`. Read anything. Forbidden: every other path. Astra b15 edits `foe_sig*.gd`, `enemies.json`, schema,
`test_foe_sig.gd` right now; another builder owns `sig_charge/**`: never stage those. No stash, amend, rebase,
`add -A/./-u`, reset, push. Fix lint and format findings in your own edit and go on.

## End

Report: the exit table, box facts, the proposed fix with expected share, commit, what you could not do. END.
