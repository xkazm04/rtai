# g02 prop_base mutate

Before (n31): 0 % (0/12), no test read the polygons.
After (commit 55c1d4d55, `PropBase.shapes` pure static + `test_prop_base`, 8 tests): 76.5 % = killed 13 / (13 + 4 survived); 2 invalid (deleted statements that no longer compile). 19 mutants, 762 s.

Survivors (all in the tiny-box guard, line 32 `if inner.size.x <= 0.0 or inner.size.y <= 0.0`):
- 32 boundary `<=` -> `<` (x2): equals-zero case needs an exactly-zero float inner size
- 32 literal `0.0` -> `1.0`: only changes boxes with inner size in (0, 1) m on one axis AND a nonzero other axis
- 32 boolean `or` -> `and`: only differs when exactly one axis collapses

After adding `test_box_exactly_as_wide_as_the_rim_has_no_fill` (rim-width and 0.31 boxes), a `--lines=32` re-run scored 42.9 % (3/7) on that line; the same four still survive (float inner size is not exactly 0 for these boxes, and the guard's both branches yield the same polygon count). Judged equivalent or float-edge; not chased further. Whole-file score stays 76.5 % (bar: > 60 %).
