# wk03 CB-05: execution openings, captured and blind-judged

- Capture: `node tools/fight_n33/react_matrix.mjs --ppm=64` over 8 kinds x {katana, plasma_sword, electro_baton},
  `--game-flags=--execution-open=on` and `=off` (build/cb/react/exec-{on,off}, 24 cells each).
- Judges: 3 fresh blind Opus judges, one A/B pair per weak cell (14 cells), each judge its own shuffle
  (`judge_pairs.py`, key `judge-key.json`); reaction 0-3 in the first ticks, and which take reads better.
- Scores per cell and arm: `judge-scores.json`.

Result:
- Blade cells (11): the judges see no difference between the arms (every blade pair "same"). Under this fresh
  judging all 11 already reach reaction 2 in at least 2 of 3 judges on BOTH arms (judge 1 gave 1 to katana on the
  patrol cop, contractor, SWAT and rocket trooper and to plasma sword on the riot cop): the routes2 W3 reframing
  already lifted them.
- Baton lock on the thug and gunner: judges 1 and 3 both pick the `on` take as reading better (2 of 3 confirm the
  change), but reaction >= 2 only from 1 of 3 judges: not enough to retire those cells.
- Baton on the rocket trooper (the launcher drop): not built.
- `--execution-open` stays off: the bar (14 cells to reaction 2, blind-confirmed) is met by the before arm for
  the blade cells and missed for the baton cells.
