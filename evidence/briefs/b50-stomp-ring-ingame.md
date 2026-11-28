# Brief b50 (foes n33, item 2): find the real war machine stomp ring in gauntlet play, or say there is none

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 45 minutes after launch: report and END.** First commit by 25 minutes in.
Pathspec commits (`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file `git add -- <path>` only, with its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`,
reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; ONE Godot of yours at a
time (another builder runs one Godot in this tree for unit tests and mutate of `street_patrol_pose.gd`; never stage
its files: `project/tests/unit/test_street_patrol_*`, `evidence/n33/foes/item3/**`). Free only a PID you started, never
kill by name. Fix lint and format findings in your own edit and go on. The pre-commit hook can take ~12 min.

## What is known (verify)

- The previous call (b47 B) took `tools/gauntlet/play_takes.mjs --seed=1 --wave=5 --seconds=20 --ppm=32
  --follow=war_machine --left=rev:e4927ff3c --right=rev:52b52d84a --name=stomp_ring_wave5`; summary
  `evidence/n31/foes/takes/stomp_ring_wave5.json` (left `scout_spawn_tick` 3682, take `first_tick` 3622, 1200 frames),
  stills `evidence/n33/foes/item2/ring/ring_ingame_32_{left,right}.png` + `_right_crop2x.png`, notes in `ring.md`
  "In-game still (b47)". The director looked at the crop: a thin (~2 px) red-orange circle with a straight red line
  through it, no war machine body in the crop and no dark ink under-stroke. So it is probably NOT the stomp ring.
- The ring: `project/features/combat/squad/foe_walker_view.gd` `draw_machine()` calls `danger_ring(view,
  walker.landing, radius)` when `FoeWalker.ring_radius(e) > 0` (`foe_walker.gd` ~l.100): only in `EnemyAgent.State.WINDUP`;
  a non-melee attack (shoulder cannon) gives the full `splash_radius_m` at Rivet's position, the melee stomp grows from
  0.25 to 1.0 of `splash_radius_m` over `alt_telegraph_ticks` around the machine's own position. `ring_strokes()` = 5 px
  ink under 3.5 px vermilion. `foe_ordnance_view.gd:28` draws the same ring at a falling shell's target.
- Other circles exist in play (rocket aim, Tonnage crack, ghost, pick views): the one in the crop may be any of them.

## A. Which ticks show the stomp ring (code first, headless)

Find the WINDUP ticks of the war machine in that run, per attack (stomp = `attack.melee`, cannon), with the ring
radius, the machine's and Rivet's positions. Prefer an existing hook: `project/dev/foes_n31/play_take.gd` per-tick
observers, `project/dev/foes_n33/kind_tracks.gd` (samples foes every 6 ticks), `kind_probe`. If none gives the state,
add the smallest observer under `project/dev/foes_n33/` (e.g. `ring_ticks.gd`, + `.uid`) that the take scene or a
headless run of the same seed can call, with no change to any product file. It must use the SAME run as the take
(same seed, profile average, wave 5, same rev): check one known number matches (spawn tick 3682 on the base side).
Do it for both revs (left `rev:e4927ff3c`, right `rev:52b52d84a` or HEAD if `rev_tree` cannot copy your observer:
`tools/gauntlet/rev_tree.mjs` `PROBE_DEPS` lists files copied into base trees; adding yours there is allowed).
Write `evidence/n33/foes/item2/ring/ring_ticks.json` (per side: list of `{tick, attack, melee, radius_m, machine,
rivet, dist_m}` windows) and commit with the observer.

## B. The still

Map each WINDUP window to a video time: frame = tick - take `first_tick` (60 fps, `--fixed-fps 60`; verify on one
frame, e.g. the wave's first spawn). Extract with `ffmpeg -ss` from the per-side mp4s
(`C:/Users/kazda/kiro/gtai-masters/n33/foes/stomp_ring_wave5_{left,right}.mp4`) the frame where a stomp ring is at
full width, both sides. If the machine is off screen in that frame (the camera follows Rivet), say so and re-take
once with `play_takes.mjs ... --follow=war_machine --stalk` or a seed where a stomp lands near Rivet (pick from
`evidence/n33/foes/item1/flip/on6/runs/*.result.json`: one that reaches wave 5 on both sides). Never fake a frame;
never draw on a frame. Replace `ring_ingame_32_{left,right}.png` and the crop only if the new frame shows the stomp
ring; else keep them and write that they show another circle (name the draw call if you found it: grep the
project for `draw_arc`/`draw_circle` with a thin width and red/orange colour, and say which one it is).
Append "In-game still (b50)" to `ring.md`: seed, tick, attack, frame, what each side shows (ring colour against the
ground, the dark rim visible or not at 32 px/m, the war machine in frame, Rivet in or outside the ring). One 2x crop
of the right side. Do NOT add a frames.json row. Delete any raw `.avi` you made (`build/n31/takes/**`). Commit.

## Owned files

`project/dev/foes_n33/ring_ticks.gd` (+ `.uid`) or a small edit of `project/dev/foes_n31/play_take.gd` observers
(dev only), `tools/gauntlet/rev_tree.mjs` `PROBE_DEPS` (+ its test if it pins the list), `evidence/n33/foes/item2/ring/**`,
`evidence/n31/foes/takes/stomp_ring_*`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/stomp_ring_*` (remove any row
`play_takes` upserts into `frames.json` for it, every other row byte-identical), `build/**`. Forbidden: every product
file (`project/features/**`, `project/data/**`, `project/boot/**`), `docs/**`, everything else. Any other path: stop
and report a NEED.

## End

Report: commits; the WINDUP windows per side (count, ticks, stomp vs cannon); the frame used; what the still shows; what
the old b47 circle was. END.
