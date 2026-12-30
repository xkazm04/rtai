# n45 gate-speed: journal

**Seen.** `run_unit.mjs` runs 1472 test files in one engine, `run_scenarios.mjs` 76 scenarios in another.
Unit baseline at 8f378a8c9 on the shared, loaded machine: 633 s wall (import 49 s, load_all 55 s, GUT 476 s),
8733 passed, 0 failed, 3 skipped. **Worst:** GUT alone runs close to its own 600 s limit, so a slower
machine reads a healthy suite as a timeout.
**Different:** `--parts=<n>` puts n engines side by side; one can tell by the wall time (wanted: half or less)
and by the same counts.

## Choices
- **Shared places.** Two ways: (a) a list of clashing files kept in one part, (b) a private `user://` per part
  (`APPDATA` / `XDG_DATA_HOME`, probed: Godot follows it). (b): a list made by reading code misses what
  product code writes on its own (`user://settings.json`, `saves/`, `logs/`). The list file stays, empty.
- **Weights.** JUnit times are test time only (398 s of GUT's 476 s here): load, `before_all` and waits are
  missing. So each file's wall time is taken from GUT's headings as they print; the JUnit is the fallback.
- **`--part=<i>/<n>`** splits by the committed times only: two GitHub jobs with different local histories
  would otherwise split differently and lose files silently.
- **load_all** runs beside the parts (55 s that was serial).
