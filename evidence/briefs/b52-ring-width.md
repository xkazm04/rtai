# Brief b52 (foes n33, item 2): the war machine's stomp ring readable in play at 32 px/m

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 50 minutes after launch: report and END.** Part A committed by 20 minutes in.
Pathspec commits (`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file `git add -- <path>` only, with its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`,
reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; Godot only through
the repo runners; ONE Godot of yours at a time (an Astra builder runs one more in this tree: it owns
`project/features/combat/ai/**`, `project/features/combat/squad/**` EXCEPT `foe_walker_view.gd`, `enemies.json`,
`evidence/n33/foes/item5/**`, `project/dev/foes_n31/waiting_*`; never stage those). Free only a PID you started. Fix lint
and format findings in your own edit and go on. The pre-commit hook can take ~12 min. If `git commit` waits on
`index.lock`, wait and retry; never delete the lock.

## What is wrong (the number)

`evidence/n33/foes/item2/ring/ring.md` "In-game still (b50)" and `ring_ingame_32_right_crop2x.png`: in real gauntlet
play at 32 px/m the stomp ring (`project/features/combat/squad/foe_walker_view.gd` `RING_INK_PX` 5.0 under
`RING_CORE_PX` 3.5, `ring_strokes()`) is about **2 px** wide on screen and reads plain red, no dark rim. The view draws
in world pixels (`Ink.PX_PER_M`; check its value and the camera zoom at 32 px/m) so the on-screen width is the world
width times the zoom. A player in a crowd does not see a 2 px line.

## A. The change (director's DECISION: small effect value, colour law unchanged)

`RING_CORE_PX` 3.5 -> **7.0**, `RING_INK_PX` 5.0 -> **11.0** (at zoom 0.5: a 3.5 px vermilion core with a 1.5 px dark
rim each side; at 64 px/m twice that). Same colours (`Ink.VERMILION` core, `Ink.INK` rim), same arc, same radius.
If the zoom at 32 px/m is not 0.5, scale both so the on-screen core is 3.5 px and the rim 1.5 px at 32 px/m, and say
so. Update the doc comment above the constants and `project/tests/unit/test_foe_ring_strokes.gd` (it pins the widths).
`node tools/tests/run_unit.mjs --changed` green; `node tools/gate/quick.mjs` if it exists. The ring is view only: no
replay digest or golden may move (if a look golden moves, say which, and re-pin only that one with a reason). Commit.

## B. Before beside after in real play, measured on delivered frames

`tools/gauntlet/play_takes.mjs --seed=1 --wave=5 --seconds=20 --ppm=32 --follow=war_machine --left=rev:b5c66eefb
--right=rev:<your part A commit> --name=stomp_ring_width --out=C:/Users/kazda/kiro/gtai-masters/n33/foes` (the same
run as b50; `PROBE_DEPS` already copies `ring_ticks`). Anchor frames on the stomp blast as b50 did (its stills used
the frame 4 before the blast: right side stomp 1 at frame ~416). Both sides are the same rev for the sim, so the same
tick must show the same scene except the ring: check it. Extract the same frame both sides and write
`evidence/n33/foes/item2/ring/width_32_{before,after}.png` + a 2x crop of each around the ring (same box). Measure on
the delivered (mp4) frames, at 4 points of the ring away from other sprites: the on-screen width of the coloured core
(px) and of the dark rim, and the mean core colour's RGB distance to vermilion (`Ink.VERMILION`) and to blood red (the
blood decal colour; take it from a blood pixel in the same frame). Bars: core >= 3 px, rim visible (>= 1 px darker than
the asphalt on both sides), core nearer vermilion than blood red. Then one 64 px/m pair of stills the same way
(`--ppm=64`, name `stomp_ring_width64`; frames only, you may delete its mp4s afterwards if they are not the 32 px/m
take). Append "Width (b52)" to `ring.md` with the table, the frames used and one sentence: what a player now sees.
Delete raw `.avi`s under `build/n31/takes/**` you made. Commit md + pngs + the take summary json.

## C. frames.json order (no Godot)

`C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json`: keep each row's fields byte-identical, change only the
order and drop rows NOT files. Final order, best first: `final_shield_wave9_side.mp4`, `final_rocket_wave4_side.mp4`,
`sig_wall_riot_iso_side.mp4`, `stomp_ring_width_side.mp4` (your row; title "Wave 5: stomp ring 2 px | widened", ppm 32,
before "b5c66eefb", note with seed/tick and the core width before/after), `cop_diag_play32_side.mp4`,
`claw_tell64_side.mp4`, `sidestep_thug64b_side.mp4`, `sidestep_riot64b_side.mp4`, `sig_screen_shield2_side.mp4`,
`sig_plant_gunner2_side.mp4`, `sig_shift_contractor_side.mp4`, `sig_charge_thug_side.mp4`, `sig_pair_swat4_side.mp4`,
`cop_diag_walk32_side.mp4`, `cop_diag_play64_side.mp4`. Drop the rows `sig_wall_riot_side.mp4` and
`stomp_ring_wave5_side.mp4` (keep the files). 15 rows. Check with `ffprobe` that every listed file exists.

## Owned files

`project/features/combat/squad/foe_walker_view.gd` (the two constants and their comment only),
`project/tests/unit/test_foe_ring_strokes.gd`, `evidence/n33/foes/item2/ring/**`, `evidence/n31/foes/takes/stomp_ring_width*`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/stomp_ring_width*` and `frames.json`, `build/**`. Forbidden: everything else,
in particular `docs/decisions.md` (the director writes the line), every other squad/ai file (Astra), the fight lane's
files. Any other path: stop and report a NEED.

## End

Report: commits, test runs, the frames used, the width/colour table before | after, what a player now sees. END.
