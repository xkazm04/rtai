# Brief b17 (foes n33, item 2): the tell audit: does every big attack show a readable pose at 32 px/m? (measure only)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 45 minutes after launch: report and END; commit by 35 minutes in (pathspec commit,
message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`, never `--no-verify`). Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; Godot only
through `tools/dev/run.mjs` (or the repo's film tools); windowed runs `--position 0,1440`; one Godot at a time. Fix
lint and format findings in your own edit and go on.

## Why

Owner: "a sidestep out of a drawn baton or claw swing is safe"; item 2 of the lane: every melee and big ranged attack
has a tell a player SEES at 32 px/m (pose and timing, no UI marker): the riot baton raise, the thug claw draw-back,
the rocket trooper's aim, the robot gunner's plant/spin-up (`--foe-sig=robot_gunner`, `foe_sig_plant.gd`: it sets
`EnemyAgent.State.WINDUP` for `plant_s` 0.9 s), the shield robot's lunge, the turret's TELL, the war machine's stomp.
Ask the cause before any fix: we do not know which of these the card views actually DRAW.

## Do (read, then render; no product change)

1. **Read (15 min):** for each kind above, which state/timer drives its tell in the sim and which cell or pose its
   view (`*_card_view.gd`, `ArenaSquadLooks`, the cop rig) draws during that state. Table: kind | sim tell state +
   duration (s) | drawn tell (cell/clip name, or "none: walk/idle cell") | file:line.
2. **Render (20 min):** a probe `project/dev/foes_n33/tell_stills.gd` (+ `.uid`, a declared `KNOWN_FLAGS`, pattern
   `project/dev/foes_n32/foe_strike_pose.gd`) that, per kind, draws the figure at 32 px/m (and 64) facing the camera
   diagonal (SE) in three moments: idle/aim, mid-tell, strike/first round; writes one contact PNG per ppm to
   `evidence/n33/foes/item2/tells/` and a JSON with, per kind, the silhouette difference idle vs mid-tell at 32 px/m
   (changed pixels inside the union bbox, and the bbox growth in px). A kind whose view has no tell pose scores 0.
3. **Write** `evidence/n33/foes/item2/tells/tells.md`: the table, the numbers, and per kind one line READS / WEAK /
   NONE (bar: READS = >= 60 changed px at 32 px/m and a tell >= 0.4 s). Commit the probe + evidence.

## Owned files

`project/dev/foes_n33/tell_stills.gd` (+ `.uid`), `evidence/n33/foes/item2/tells/**`, `build/**`. Read anything.
Forbidden: every other path (no product edits: this is a measure). No stash, amend, rebase, `add -A/./-u`, reset, push.
Other builders work in the same tree: stage only your paths.

## End

Report: the table, the contact sheet paths, READS/WEAK/NONE per kind, commits, what you could not do. END.
