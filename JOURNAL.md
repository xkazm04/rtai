# JOURNAL - n32 lane ghost (branch n32-ghost, worktree n25-yard)

## Session 1 (2026-11-27 00:04 - 01:34)

- 00:07 MILESTONE read: main 71ef7a745; n31-ghost REPORT; decisions tail.
- 00:10 FINDING item 1 premise is stale: on main the gauntlet street already installs
  BrutalityHook (melee n31 03p3, `GauntletSession.open_street`), and
  `tests/integration/test_gauntlet_ghost_kill_feed.gd` pins Tonnage dump `stomp` -> tonnage_crush,
  `deploy_ohm` -> ohm_shock, `deploy_kerf` -> kerf_split. Open: Dent kills (`deploy_dent`, kind
  `shot`, `ghost_deploy_strike.gd:_hit`) have no row -> generic bullet fall; Tonnage `stomp_wave`
  keeps the thrown death by design. So item 1's before number is a measure of the share per ghost,
  not ~100 %. Measuring it is call 01.
- 00:12 DECISION lane Godot lock: `build/n32/godot.lock` (noclobber, "<tag> <pid>"), one Godot at a
  time between my builders; docs/decisions.md is appended by one builder at a time (01 owns it
  until it commits its line).
- IMAGES 0/25
- 00:14 BUILDER RUNNING 01-killstyles (opus) since 00:13, brief evidence/briefs/n32-01-ghost-kill-styles.md
- 00:14 BUILDER RUNNING 02-kerfjump (sonnet) since 00:13, brief evidence/briefs/n32-02-kerf-relock-view.md
- 00:14 briefs ready for the next slot: n32-03-dent-path.md (item 3), n32-04-ghost-kill-takes.md (item 1 films)
