# Brief b19c (foes n33, item 2): the thug claw take + mutate + claw_tell.md (b19b steps 3-5)

Read `evidence/briefs/b19b-thug-strike-row.md` in full: it is your brief, with these changes.

- Steps 1-2 are DONE: `b56bb4c2b` (draw-back + lock from `swing_left`) and `dfe90e885` (strike row 2 / recovery
  row 3 from `swing_tick + telegraph`). Do not edit `foe_thug_card_view.gd` unless the take shows the fix does not
  reach the screen; then say so with frames and stop (do not invent a second fix).
- Do steps 3, 4, 5 only. Hard stop 19:15 (report and END); take + strip committed by 18:55; mutate + md by 19:10.
- An Astra builder (b18 riot wall) runs in this tree at the same time and has `foe_sig_wall.gd`,
  `test_foe_sig_wall.gd`, `enemies.json`, schema, `evidence/n33/foes/item1/sig_wall/**` dirty: never stage, read
  or revert them. Stage only your own paths (`git add <path>`, then `git commit -m ... -- <your paths>`).
- Godot: at most one of yours at a time (the lane allows two; Astra holds the other). A `mem-budget: waiting`
  line means the machine is full: wait, do not kill anything you did not start.
- The take is `--left=rev:e4927ff3c --right=HEAD`: HEAD carries Astra's dirty files only if the tool builds from
  the working tree; use `--right=rev:dfe90e885` if `play_takes.mjs` accepts a rev there (read its header), so the
  right side is exactly the claw fix and nothing half-built.
- The pre-commit hook can take ~12 minutes on this machine: commit early. If the hook fails on
  `tools/film/kill_reel_*.break.test.mjs`, run a Godot `--import` and commit again (never `--no-verify`).
- If no seed/wave in `evidence/n33/foes/item1/sig_charge/none/runs/*.json` is thug-majority, take the highest thug
  share at waves 6-10 and say so.
