# n33 fight 02e-b: the swoosh is a thin crescent (item 2, continues 02e-a)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first, then the full
brief `evidence/briefs/n33-fight-02e-crescent.md` (in `C:/Users/kazda/kiro/gtai-wt/n23-street`; same goals, same
allowlist, same machine law) and the state file `C:/Users/kazda/kiro/gtai-wt/n33f-02c/build/n33/02e/state.md`.
**Unattended run: never ask a question, never wait for approval; decide and go on.**
Hard stop: **60 minutes** from your start: report and END. **Crescent code + look committed by minute 40;
table + mutate after.** Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`;
never skip the hook (it takes up to 12 minutes on this machine: commit in the background, log
`build/n33/02e/commit-b.log`, poll it; an uncommitted edit at your END is lost work).

## Where: worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c`, branch `n33-fight-02c`. Commit there.

## Done already (02e-a, `1aa829143`): goal 1, the band centred on his feet. Katana 135/225 still +10.4/+10.7 %:
the centre was NOT the cause. `after-02e.md` has an uncommitted measured section: commit it with your evidence.

## Your goals, in this order
A. **Goal 2 crescent shape** (the important one; the director's look: at facing 90 a round cream blob past the short
   blade, at 135 a pale fan near Rivet's size = a paper flag, not a cut). Bars from the brief: radial thickness
   greatest just behind the tip, <= 30 % of the tip distance, taper to 0 at the trailing end, concave inner edge, no
   filled sector toward his body, alpha fading along the trail; band pixel area per tile at 64 px/m <= 45 % of 02d's
   at the same tile; never more than 0.3 m past the drawn tip radially. Measure the area on the look frames
   (02d look frames are in `evidence/n33-fight/02-reach/`; if 02d's raw tile areas are missing, re-render 02d's
   strip from commit `7208e075c` in a temp worktree: `git worktree add <Temp>/n33f-02d-base 7208e075c`, remove it after).
B. **Goal 3 LOOK** before the commit: `evidence/n33-fight/02-reach/look_02e_katana.png` (facings 0/45/90/135/315,
   ticks k7 and k8, 64 px/m). Read it yourself. One sentence: what a player sees.
C. **The 135/225 excess**: split the katana's 135/225 reach with the tool's own per-layer mask (which layer - band,
   baked strike cell, smear, wound mark - owns the farthest pixel). If it is the band, fix it inside A. If it is the
   baked strike cell, do NOT redraw art: write the octant and the overshoot in `after-02e.md` as next.
   `tools/melee/blade_volume.mjs --facings=135,225` crashes without facing 0 (reads f0.ticks): you MAY fix that one
   tool bug in `tools/melee/blade_volume.mjs` (+ its test if one exists) as its own commit.
D. Goal 5 table (five weapons, eight facings) into `after-02e.md`; goal 6 tests (taper test, survivor pins), then
   mutate `rivet_swipe_view.gd` `--max=20 --tests=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide`
   (02d: 5/19), bar > 50 %. Goal 4 (tip tables for other weapons) only if time remains.

## The lane's Godot right now
Two other Godot users hold the lane's two slots: a gate (PowerShell pid **35112**, ends about 19:25) and an Astra
call. **Your first Godot run waits until pid 35112 has exited** (`tasklist //FI "PID eq 35112"`, poll every 2 min;
do the code and tests' code first). Then one Godot process at a time, through the repo tools, close what you start
(by PID). `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` before every run.
`mem-budget: waiting` = the machine is full: wait. No mutate while blade_volume runs.

## Allowlist (adds one path to 02e's): `tools/melee/blade_volume.mjs` (+ `tools/melee/*.test.mjs` for it).
Fix lint and format findings in your own edit and go on. Any other path: stop and report a NEED.

## Report (keep the state file current as you go, append-only, with times)
Commits, area numbers per tile (02d vs 02e), the 135/225 split verdict, look sentence + still path, table, tests,
mutate score, what is left. END.
