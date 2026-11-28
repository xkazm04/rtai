# Brief b37 (foes n33): three owed decisions lines + one scratch delete. No Godot.

Builder in lane `foes`, run n33. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Hard stop 15 minutes.
Pathspec commit only (`git commit -m "..." -- docs/decisions.md`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`). No stash, amend, rebase, `add -A/./-u`, reset, push. Do NOT run Godot.

1. Append these three lines, verbatim, at the END of `docs/decisions.md` (append-only; another lane may have added lines:
   just append after the last line; keep the file's line ending style):
   - `- [2026-11-28] DECISION foes n33 rocket still: the rocket trooper's punish-a-standing-Rivet signature stays OFF in the default. The base trooper already hits a still Rivet 84 % (moving 76 %); the signature reaches 97 % only by cutting the aim tell 0.80 -> 0.35 s, which removes the player's one warning, and rocket volleys already pushed the waves 1-4 rail over (b23c). One flag turns it on (`--foe-sig=<flip list>+rocket_trooper`); numbers in evidence/n33/foes/item1/sig_still/sig_still.md (round 3). Rejected: shipping it on.`
   - `- [2026-11-28] DECISION foes n33 blind dot test: stopped after four protocols (12 judges). Protocol j3 (8 s clips, same-kind partners marked, three judges per pack): base 7 of 9 kinds named by >= 2 of 3 judges, flipped default 3 of 9 (bar 8 of 10: MISS both; thug and gunner never named). Reported as a MISS with its direction; the per-kind behaviour table and the play takes are the item 1 evidence. Numbers in evidence/n33/foes/blind/j3_score.md. Rejected: a fifth protocol.`
   - `- [2026-11-28] DECISION foes n33 stomp ring: ink under-stroke 7.0 -> 5.0 so the war machine's stomp ring reads vermilion (danger) at 32 px/m, not blood red; numbers in evidence/n33/foes/item2/ring/ring.md.`
   Before writing, check that the two cited evidence files exist (`ls`); if `sig_still.md` lives at a different path under
   `evidence/n33/foes/item1/`, cite the real path. Commit.
2. `git ls-files evidence/n33/foes/item2/ring/b/` : if it lists files, `git rm -r -- evidence/n33/foes/item2/ring/b` and commit
   ("remove accidental ring scratch dir"); if it is only untracked, delete the directory. Nothing else.

Report: the commit shas, what you deleted. END.
