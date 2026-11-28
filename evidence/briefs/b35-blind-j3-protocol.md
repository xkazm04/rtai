# Brief b35 (foes n33, item 1): blind dot test, protocol j3 (8 s, same-kind partners marked), both packs re-rendered

Builder (sonnet) in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. **Hard stop 40 minutes after launch: report and END. Commit the tool change as soon as its test
passes, the packs after.** Pathspec commits only (`git commit -m "..." -- <paths>`), message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`, amend, rebase, stash, `add -A/./-u`, reset, push;
the pre-commit hook can take ~10 min. **No Godot** (everything here is Node + ffmpeg on recorded tracks). Astra and other
builders work in this tree: never stage or revert their files.

## Why

Item 1's blind test (bar: from a clip of one enemy's behaviour with the sprite replaced by a dot, a judge names 8 of 10
kinds): base pack 4/18 clips, flipped pack 1/18 (`evidence/n33/foes/blind/{base,flip}/score.md`). The judge's reasons
(`blind/flip/answers.json`): a riot cop's wall advance read as a thug's charge because only one dot was the subject and its
rank-mates were anonymous grey rings; the SWAT pair likewise. The signatures that are group behaviours (riot wall, SWAT
pair, shield screen) cannot show in a 4 s single-dot clip. Protocol j3, applied to BOTH packs so before | after stay fair.

## Do

1. `tools/gauntlet/dot_clips.mjs` (read it whole first; it renders `gtai.foes-tracks/1` recordings to mp4 + a contact sheet
   with a shuffled `key.json`): add two options, defaults unchanged so the old packs reproduce byte-identically:
   - `--seconds=<n>` (default 4): clip length; the contact sheet keeps 8 panels spread over the clip (or 16 panels in a
     4x4 grid when seconds >= 8: pick what stays legible, say which).
   - `--partners`: other enemies of the SAME kind as the subject, alive within 12 m of it, are drawn as a second colour
     (filled, smaller than the subject dot, e.g. pale cyan-free light blue-grey `[150, 170, 200]`; NOT teal, not red);
     other enemies stay grey rings. The legend line in the judge brief will say "same kind as the subject".
   Add or extend its node test (`tools/gauntlet/*.test.mjs` if one exists for dot_clips; else a small one) for: defaults
   reproduce the old output; a partner is coloured only when same kind and within 12 m. Run
   `node --test "tools/gauntlet/*.test.mjs"` and `node tools/lint/lint.mjs`. Commit.
2. Re-render both packs from the SAME tracks and the SAME subject picks as the original packs (read `blind/base/key.json`,
   `blind/flip/key.json` and the commit that made each pack, `git log -- evidence/n33/foes/blind/base`, to find the tracks
   files, seeds and `--per-kind`/`--seed` used). Windows: 8 s, centred where the original 4 s window was (or starting at it
   if centring would run past the subject's death). Output `evidence/n33/foes/blind/base_j3/` and `blind/flip_j3/` (clips,
   sheets, key.json). Shuffle with a NEW seed (the judges must not map old clip numbers). Check 3 sheets yourself by eye
   (Read the png): subject dot, partners coloured, Rivet white. Commit.
3. Write the judge brief `evidence/briefs/j3-blind-judge.md` for those packs, copied from `evidence/briefs/j2-blind-judge-flip.md`
   with: the pack dir as a placeholder `<PACK>`, 8 s clips, the new legend line for partners, and "watch the mp4 frames
   (ffmpeg -vf fps=4) as well as the sheet". The kind lines: for the base pack, the base behaviour lines from
   `blind/base`'s judge brief (`evidence/briefs/` j1 or the one that judged base; find it); for flip, the j2 lines. Two
   sections in one file, `## Kind lines: base` and `## Kind lines: flip`. Commit.

## Owned files

`tools/gauntlet/dot_clips.mjs`, `tools/gauntlet/*dot_clips*.test.mjs`, `evidence/n33/foes/blind/base_j3/**`,
`evidence/n33/foes/blind/flip_j3/**`, `evidence/briefs/j3-blind-judge.md`, `tools/debt/baseline.json` only via
`node tools/debt/debt.mjs --update`. Read-only: the old packs. Any other path: stop and report a NEED.

## End

Report: the options added, test results, the tracks and picks reused, the two pack dirs with clip counts, what you saw on the
3 sheets, commit hashes, what you could not do. END.
