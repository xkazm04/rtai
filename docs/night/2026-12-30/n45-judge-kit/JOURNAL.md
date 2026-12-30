# n45 judge-kit: journal

- **Seen:** `tools/night/` has the round (`rehearse`, `merge`, `collect`, `status`), nothing for ONE lane that has
  come back: the films are laid side by side by hand, the smells are looked for by eye, the reached tests are
  asked for in the lane's own tree (gone once it is cleaned).
- **Worst:** some ten commands a piece, and the answers lie in ten places.
- **Different after:** one command, one page under 120 lines, at most three pictures, in under a minute.
  Told by: running it on `king-cars`, `stop-turn`, `block-men` and timing it.
- **Built on:** `merge/preview.mjs` (merge-tree, tables row by row), `collect.mjs` (`mastersOf`), `lib.mjs`
  (worktrees), `flags/diff.mjs`, `style/check_gd.mjs` (`longFunctions`), `reach_index.mjs`, `film/font.mjs`.
- **Decided:** the test maps read the *merged tree* out of git, not a checkout, so a cleaned lane can be judged
  too. A lane that is in the base already is judged against the first parent of the merge that brought it.
- **Decided:** the guard rule is "a row named after a night (`-nNN`), default on, `sim`, not in
  `comparison_flags`". Eleven older default-on `sim` rows are not there and must not be: the comparison profile
  never names them.
