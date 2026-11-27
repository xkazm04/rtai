# n32 ghost 10c: Kerf redirect streak minimum length

Commit 2923b7ad9. `KerfRedirectMark.MIN_STREAK_M = 0.8` and static `streak_start(from, to)`; `draw_streak` uses it
(view only, target choice untouched). Early return kept for a zero-length pair (`from.is_equal_approx(to)`).

Deviation from the brief's wording: the close branch triggers when `distance - START_M < MIN_STREAK_M`
(not `distance < MIN_STREAK_M`), because otherwise a pair at 0.8 to 0.95 m would draw 0.65 to 0.8 m and break
the "length >= 0.8 m for every pair with distance > 0" rule. Far pairs (>= 0.95 m) are unchanged.

Tests (test_kerf_redirect_mark): far 2 m pair, close 0.3 m pair, min length over 8 distances. Unit run
(select test_kerf_redirect_mark + test_kerf_lock_jump; test_kerf_sight_line does not exist): 19 passed, 0 failed.
check.mjs ok; lint 18/18 (commit hook).

Mutate (lines 51,55,71,72, 8 mutants): 4 killed / 8 = 50 %. Survivors: three on line 51 (the alpha / zero-length
guard, canvas path, no canvas test) and `<` -> `<=` at line 71 (equal only at exactly 0.95 m, same result by continuity).

Not done: no re-film of s42 (frames not re-rendered).
