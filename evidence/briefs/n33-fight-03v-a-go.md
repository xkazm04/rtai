# n33 fight 03v-a-go (Astra, in-tree): five decision lines, then the matrix crop fix + melee re-score

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street`, branch `n33-fight` (the lane head; Claude sub-agents may commit
evidence/briefs/JOURNAL/REPORT here by path: never stage what you did not write). Start with `git log --oneline -5` and
`git status --short`: if your previous call (m13-merge-flip) left uncommitted edits of its own files, commit them only
if their checks pass, else leave them and name them. ONE Godot at a time (the lane gate may hold the other one from
04:40). `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`;
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Never amend/rebase/stash/reset/`add -A`/`commit -a`; never skip the hook (up to 12 min; when it fails on
`tools/film/kill_reel_*.break.test.mjs` run `"$GODOT_BIN" --headless --path project --import` and commit again).
Hard stop 60 minutes from your start; commit each part as its checks pass; report and END.

## 0. Decision lines (first, no Godot; one commit)
Append these five lines, verbatim, at the end of `docs/decisions.md` (one line each, no blank lines between), then
`git add docs/decisions.md` and `git commit -m "n33 fight: decisions 04e-c, 03q-b, 03v, 03w, 04e-c-c" -- docs/decisions.md`:
```
- [2026-11-28] DECISION n33 fight 04e-c: the katana crescent holds its longest arc through the linger at the blade's height instead of collapsing to a 28 px stub by t9 on the feet (view only, `rivet_swipe_view.gd`, `rivet_swipe_tip.gd`).
- [2026-11-28] DECISION n33 fight 03q-b: the hit outline's 1 px tap is sampled in screen pixels on both axes (through the UV derivative it reached 7.13 px at 64 px/m: a bug) and the ink ring is drawn on the contact tick only, flash length kept; 32 px/m frames are identical. Rejected: dropping the ring (the contact tick loses its edge).
- [2026-11-28] DECISION n33 fight 03v: the reaction matrix crop anchors non-lethal strips on the ground and kill strips on body + contact point before any riot fix (an honest measure first); the riot shield reaction gets a weight-scaled slide and tilt next; a melee-block stagger (sim) waits for that take; the plasma sword's cut through the riot shield stays (a mechanic, the owner's call) and gets a drawn burn-through. Rejected: a drawn riot block cell before the view lever is tried.
- [2026-11-28] DECISION n33 fight 03w: the assault rifle's round (no `weapons.json` row, the quest `combat.json` branch, no WeaponSpec) gets the pistol's light shove through `FightShove.bare_spec` in the bare projectile branch (`--hit-shove=off` keeps today); `arena_projectiles.gd` is not fight's, so fight ships the helper, its tests and a patch the director applies. Rejected: a `weapons.json` rifle row (retires the Gloria hand-off: owner's call), a view-side push (breaks SIM-05).
- [2026-11-28] DECISION n33 fight 04e-c-c: no change to the down-screen katana crescent: a cut toward the camera sweeps the ground in front of Rivet on screen and the arc follows the drawn blade tip (about 37 px below the feet at 32 px/m); clamping it above the feet would detach it from the blade. Rejected: the 1 m lift clamp.
```

## 1-3. The matrix crop fix and melee re-score
Execute `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/briefs/n33-fight-03v-a-matrix-crop.md` in this worktree on
`n33-fight` (no new branch). Its hard stop is replaced by this call's (60 min). Pass `--rev=<your crop commit>` to every
capture. Report as that brief says. END.
