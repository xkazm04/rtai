# n32 ghost 07: Dent tail

- Lab re-run on HEAD (8b6a7dbe9): identical to 03-dent-path-head (see 07-dent-tail.md). Committed.
- Mutate `dent_lane.gd --max=8 --tests=test_dent_drop,test_ghost_deploy_attacks`: killed 5 / (5 + 3) = 62.5 %.
  Survivors: :28 `or -> and` (pinned: test_reaches_needs_a_live_exposed_foe), :49 `< -> >=` (pinned:
  test_a_body_on_the_line_in_the_open_goes_left_of_the_aim), :46 `* -> /` (NOT pinned: needs an
  ArenaStage with a wall box beside an on-line body to make the tie-break differ; CollectCallStage has no walls).
- test_dent_drop: 10 passed. Mutants not re-run after the pins.
- Not done: mutate of ghost_deploy_strike.gd (time), part 3 (play take, deferred by the director).
