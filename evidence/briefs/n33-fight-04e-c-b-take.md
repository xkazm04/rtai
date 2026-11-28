# n33 fight 04e-c-b: the katana crescent hold, in play (take + mutate + write-up)

Read `evidence/briefs/n33-fight-04e-c-crescent-hold.md` (law, allowlist, machine law bind you). Steps 1-4 are DONE in
`4b159771a` on `n33-fight-04e-c` (worktree `C:/Users/kazda/kiro/gtai-wt/n33f-04b`): probe frames >= 60 px 4/1/4/3 ->
10/10/10/10, centre at `ShotLift.GUN_H_M`. Do, in order, ONE Godot at a time, hard stop 45 min:
1. (by +25) The take of step 5: before = `C:/Users/kazda/kiro/gtai-wt/n33f-04e-before` checked out at `d9111a5f3`
   (`git -C <it> checkout --detach d9111a5f3`, `--import` once there), after = `4b159771a`;
   `node tools/fight_n33/gauntlet_take.mjs --seed=15 --target-wave=1 --blade-primary --frames=3000 --from=1500 --ppm=32`
   in each, halves 2x around Rivet, 25 s, to `C:/Users/kazda/kiro/gtai-masters/n33/fight/04-moves/katana_crescent_hold_before_after.mp4`;
   ffprobe; delete raw .avi. Count arc frames per swing (>= 60 px) in the delivered film at 60 fps for 3 swings per arm.
   Extract 4 frames around one swing per arm (`take_k{2,5,8,11}.png`) and Read them: does the crescent read as one cut
   at blade height, and does it hide the cop being cut? `04e-c.md`: the probe table, the film table, the DECISION line
   (from the brief), one honest sentence for a player. Commit `04e-c*` evidence.
2. (by +40) `node tools/mutate/mutate.mjs --file=project/features/player/rivet_swipe_tip.gd --max=10 --lines=139-165
   --tests=test_rivet_swipe_hold,test_rivet_swipe_side,test_rivet_swipe_frame` (run it alone, no other Godot of
   yours; if it times out, `--max=6`). Pin survivors if quick. Quote killed/(killed+survived) in `04e-c.md`. Commit.
3. `node tools/tests/run_unit.mjs --changed` (report pass/fail; if it exceeds 10 min, say so and stop it).
Report: commits, film path + duration, frame counts, the frames read, the sentence, mutate, --changed. END.
