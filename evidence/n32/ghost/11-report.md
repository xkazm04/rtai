# n32 ghost call 11: pin the mutate survivors

Commit 24f6234f4: `KerfRedirectMark.draws(from, to, alpha)` factored out of `draw_streak` (no behaviour change);
test `test_streak_draw_guard` (alpha 0 / -0.1 false, 0.01 with a 2 m pair true, equal points false, 1 mm apart true:
`is_equal_approx` treats 1 mm as different). Select test_kerf_redirect_mark + test_kerf_lock_jump: 20 passed. Lint clean on the staged files.

## Part A mutate (kerf_redirect_mark.gd, lines 27,28,50,51,67-76, test_kerf_redirect_mark): 6/(6+2) = 75.0%
The four guard mutants on line 51 are now killed (were 3 survivors in 10c). Left, both not pinnable:
- line 69 `draw_polyline(legs, col, w, true)`, `true -> false`: the antialias flag of a canvas draw call, view only, no canvas in a unit test.
- line 76 `<` -> `<=`: at exact equality both branches return the same point (`from + dir*START_M == to - dir*MIN_STREAK_M`), equivalent.

## Part B mutate (ghost_deploy_strike.gd lines 165-172, test_dent_drop + test_ghost_deploy_attacks): 5/(5+0) = 100.0%
No survivors, no test added, ghost_deploy_strike.gd untouched.

Not done: nothing.
