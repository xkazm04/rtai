# n32 ghost call 08: report

Commits: `n32 ghost 08:` Dent and Tonnage notes (`08-closeups.md`), this report. Films and sheets in `C:\Users\kazda\kiro\gtai-masters\n32\ghost\` (`frames.json` appended and the 32 px/m Tonnage entry updated; the file was rewritten compact by a script, still valid JSON).
Ran: temp worktrees `build/n32/wt08-main` (71ef7a745) and `wt08-head` (c81235e33), one `--import` each (about 2.5 min), then `ghost_n31_take_closeup` and `ghost_n31_take` via `runGodot` (`build/n32/s08/take.mjs`) under the lane lock; ffprobe on every mp4 (14.0, 13.3, 10.3, 16.3 s); every sheet read.
Finding: a Tonnage dump at seed 3 always clears its wave, and the pick cards freeze and dim the world about 4 frames later, so `tonnage_wave` motion is not visible in any gauntlet take; only the end state is (see `08-closeups.md`). Showing the throw needs a lab or a take where survivors keep the wave running.
Not done: Ohm and Kerf 64 px/m (lock contention with 06b ate the time), frame cost. Worktrees removed.
