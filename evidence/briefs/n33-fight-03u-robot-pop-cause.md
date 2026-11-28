# n33 fight 03u-cause: why robots pop to a bigger, different drawing after a hit (read only, no Godot)

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; Astra edits claw-graze files here: do not touch
them). Read `AGENTS.md`. Unattended: never ask, decide and go on. Hard stop 25 minutes. NO Godot. Your only output is
`evidence/n33-fight/03-matrix/03u-cause.md`, committed by pathspec (`git add <it>` then
`git commit -m "n33 fight 03u: cause of the robot hit pop (read only)" -- <it>`; `index.lock`: wait 30 s, retry; the
hook can take 12 min, wait; never amend/stash/reset/`add -A`).

## The symptom (director's look, 64 px/m matrix)
`evidence/n33-fight/03-matrix/after-03n/cells/pistol_robot_thug.png` (Read it; top row = non-lethal hit, frames left to
right, bottom row = the kill): frames 1-3 draw the robot thug SMALLER and in a different pose (the hit flash cell), frames
4-5 a bigger robot in another drawing (alive pose). The scorer saw the same on robot_gunner, sentry_turret, shield_robot,
war_machine: "robots pop to a different, bigger drawing with no flinch; robot reaction stuck at 1.1". Also Read
`gatling_robot_gunner.png`, `katana_shield_robot.png`, `pistol_sentry_turret.png` (same folder) and
`scores_after-03n_notes.md`. How the harness renders: `tools/fight_n33/react_matrix.mjs` and the scene it drives
(`project/dev/fight_n33/**`).

## Answer, with file:line for each claim
1. Which code and which sheet draws the robot on hit frames (1-3) and which on frames 4-5; the scale/anchor each uses
   (px per m, sheet cell size, offsets); why they differ (numbers). Per robot kind (thug, gunner, sentry, shield, war machine).
2. Does the same swap happen in PLAY at 32 px/m (gauntlet path), or only in the harness? Trace the gauntlet's render
   path for a robot hit (react/hit_feel/hit_link/react_link, the card or rig view). Name the condition.
3. Why there is no flinch: what reaction a robot gets on a light-gun hit today (shove? lean? none?) and where.
4. Levers, smallest first, each with the files and the owner by the lane contract: fight owns hit/stagger/knockback/
   block/fall/death cells and `features/combat/react/**`; foes owns the alive idle/walk/run/tell/attack cells, anchors,
   scale. A fix needing an alive-sheet change is a `NEED foes`. Prefer a fight-side lever (the hit cell's scale/anchor
   to the alive pose, a lean/shove on the alive pose instead of a cell swap).
5. A measure for the bar: e.g. figure bbox height and foot point across the hit->alive transition (px at 64 px/m),
   before numbers if you can compute them from the PNGs (python, PIL, run with `-I`), bar = within 10 %.
Report: the file path, the commit, the 5 answers in short. END.
