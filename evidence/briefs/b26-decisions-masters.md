# Brief b26 (foes n33): five owed decisions lines + masters clean-up (no Godot)

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **No Godot in this call** (the lane gate holds the slot). Hard stop 25 minutes after launch: report and
END; commit by 20 minutes in (pathspec commit `git commit -m "..." -- docs/decisions.md`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; the pre-commit hook can take ~12 min on this
machine: start the commit early). Astra edits code in this tree: never stage or revert its files. Never `taskkill /IM`,
never `Stop-Process -Name`.

## 1. Append five lines to `docs/decisions.md` (append-only, at the end, one line each, format of the lines above them)

Read the sources first; quote numbers from them, not from here if they disagree (then say so in the report).

- `- [2026-11-27] DECISION foes n33 thug film: ...` the thug's signature film is take 1 (`sig_charge_thug_side.mp4`, the
  straight charge) + the claw tell take (`claw_tell64_side.mp4`); the circling (token-less thugs hold a ring) is not
  filmable in the gauntlet (three takes: the ring is a 1-2 s moment in a clump, the bot kills a thug within ~1.5 s of
  contact); circling stays in the code. Supersedes the earlier "filmed with the stalk pilot" line. Source:
  `evidence/n33/foes/item1/sig_charge/take2.md` (take 2 and take 3 sections).
- `- [2026-11-27] DECISION foes n33 item 3 S/N walk: ...` the cop S/N walk meets the 4 px boot-slide bar on drawn boots
  (read at 64 px/m, halved: S median 2.5, N median 2.0, worst 4.0); no even-step redraw; diagonals stay parked (10 Codex
  redraws + offline legs missed at 19-25 px); film `cop_sn_walk{32,64}.mp4`. Source:
  `evidence/n33/foes/item3/cop_sn_film.md` (drawn-boot section).
- `- [2026-11-27] DECISION foes n33 swat pair round 3: ...` `EnemyAgent.run_k` 1.6 lets the pair mover truly run on its
  partner's shot (run-pair moments > 4 m/s 0 -> 1898 over 10 seeds; flank 11.2 % misses the 20 % bar; close+back, dmg/min,
  rail pass: 4 of 5); stays an off arm (`--foe-sig=swat`) until a take shows one firing while the other runs. Source:
  `evidence/n33/foes/item1/sig_pair/sig_pair.md` "Round 3" (read the newest take section too, if one landed tonight).
- `- [2026-11-27] DECISION foes n33 contractor signature: ...` "fire, then shift": after each burst the contractor
  strafes `shift_deg` 40 round Rivet at its preferred range at 2.4 m/s, no fire while shifting, fires on arrival;
  replaces the plan's peek+flank (it rode on the parked patrol peek); distinct from SWAT pair / gunner plant / patrol
  press; bar releases/s >= base 0.62. Rejected: contractor peek+flank. Source: `evidence/briefs/b24-contractor-shift.md`
  (a design line: it is being built now, say "being measured").

- `- [2026-11-27] DECISION foes n33 warden and Mulroney: ...` no lane signature: both rows are `explicit_spawn` and in
  `gauntlet.json` `roster_exclude`, so they fight only in the prologue (`project/boot/prologue/**`, not this run's); their
  rows keep their behaviour. Item 1's blind bar counts the 10 kinds the gauntlet spawns. Source: `enemies.json` rows,
  `project/data/tables/gauntlet.json` `roster_exclude`.

## 2. Masters clean-up (`C:\Users\kazda\kiro\gtai-masters\n33\foes\`, not in the repo, no commit)

- Remove the `frames.json` rows `sig_charge_thug2_side.mp4` and `sig_charge_thug64_side.mp4` and delete their files
  (`sig_charge_thug2_*`, `sig_charge_thug64_*`: list them first, delete only those names). Keep every other row.
- Move the `sidestep_thug64_side.mp4` row to the end of the list (the dodge does not read in that clump) and set its
  `note` to say so in one sentence.
- Keep the file valid JSON (`python -c "import json;json.load(open(...))"`), 2-space indent as it is.
- Delete the untracked leftovers in the worktree that a past call left: `evidence/n31/foes/takes/sidestep_thug64.json`,
  `sig_charge_thug.json`, `sig_charge_thug2.json`, `sig_charge_thug64.json` only if `git status` shows them untracked;
  do NOT touch `evidence/n33/foes/item1/sig_plant/parity/` (Astra's) or `bash.exe.stackdump`.

## Owned files

`docs/decisions.md` (append only), `C:\Users\kazda\kiro\gtai-masters\n33\foes\frames.json` + the files named above, the
four untracked json files named above. Anything else: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`,
reset, push.

## End

Report: the five lines as committed, the commit sha, the frames.json rows before -> after, files deleted. END.
