# n33 fight 06a: why a flagged take does not replay, and the smallest fix (CAUSE ONLY, no Godot, no product edits)

You are a builder in the RTAI game repo (Godot 4.7, `gtai`), worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`
(branch `n33-fight`). Read `AGENTS.md` and `STANDARDS.md` (the SIM-05 replay rules). **Unattended: never ask.**
Hard stop 25 minutes from your start. Run NO Godot (the lane's two slots are taken). Edit no product file.
Write exactly one file: `evidence/n33-fight/06-hygiene/06a-cause.md`, commit it alone
(`git add evidence/n33-fight/06-hygiene/06a-cause.md` then `git commit -m "n33 fight 06a: cause of flagged takes not replaying (read only)" -- evidence/n33-fight/06-hygiene/06a-cause.md`;
the hook may take up to 12 min: wait for it). Never amend/rebase/stash/reset/`add -A`. Astra works in this tree on
other files: do not touch or stage anything else.

## Question
A replay log (`gtai.replay/1`, `project/core/replay/replay_log.gd`, `--replay=<file>`) does not record the sim flags a
run played with (`--melee-sweep`, `--plasma-wide`, and every other launch flag that changes the sim: see
`project/boot/launch_args.gd` `KNOWN_FLAGS`, `project/boot/cast_flags.gd`, and where flags set static vars such as
`RivetThrust.staged`, `RivetLean`, ...). So a take of a flagged run re-made with `--replay` diverges or plays unflagged.
Answer, with file:line for every claim:
1. Where the header is written and read; what it holds today (version, seed, scene, ...).
2. Which flags change sim results (list each: flag -> the code it sets -> sim or view only). Group: sim-affecting,
   view-only, tooling-only. Be exhaustive on `cast_flags.gd` and the flags the gauntlet reads.
3. The order on replay: are flags applied before the first tick? Where would recorded flags be re-applied so the
   replay equals the take (and what wins if the command line also names one)?
4. The smallest fix: a header field (e.g. `"flags": ["--melee-sweep", ...]` sorted) written from the parsed launch
   args filtered to the sim-affecting set (or all non-tooling flags), and re-applied on replay through the same
   routing code; whether old logs without the field still load (they must); the schema/version question
   (`gtai.replay/1` add-optional vs /2) with your recommendation; the tests to add (file names under
   `project/tests/unit/`), and which digests/tapes could move (should be none).
5. The files the fix touches and their current line counts (300 hard limit), and any lint rule it meets
   (`launch-flags`, `flag-routes`, layers: core must not name a features class).
Keep the file under 120 lines. Then report (the file path, commit hash, the 5 answers in 10 lines) and END.
