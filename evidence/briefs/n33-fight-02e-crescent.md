# n33 fight 02e: the swoosh is a thin crescent centred on Rivet's feet (item 2)

You are a builder in the RTAI game repo (Godot 4.7, internal id `gtai`). Read `AGENTS.md` first.
**Unattended run: never ask a question, never wait for approval; decide and go on.** Hard stop: **55 minutes** from
your start: report and END. **Code committed by minute 35 (after the look), table by minute 50.**
Never amend, rebase, push, stash, `reset --hard`, `git add -A/./-u`, `git commit -a`; never skip the hook.

## Where: the worktree `C:/Users/kazda/kiro/gtai-wt/n33f-02c`, branch `n33-fight-02c` (02c + 02d commits). Commit there.

## Where it stands (02d: `654a9a73a` code, `7208e075c` evidence; read `evidence/n33-fight/02-reach/02d-cause.md`, `after-02d.md`)
The swoosh (`project/features/player/rivet_swipe_view.gd` + helper `rivet_swipe_tip.gd`) now starts on the drawn
katana tip (a tip table per p70 cell) and trails toward the wind-up tip. Director's look at
`evidence/n33-fight/02-reach/look_02d_katana.png`: it touches the blade in every tile now (good), BUT:
- it reads as a **filled pale fan / blob**, not a blade trail: at facing 90 a round cream blob hangs past the
  short downward blade, at 135 a wide pale fan almost as big as Rivet. A player sees a paper flag, not a cut.
- reach: katana 6/8 within +-10 % (135 +10.4 %, 225 +10.7 %): the band is drawn around a centre at gun height
  (0.36 m above the feet) while hit reach is measured from the feet.

## Goal and bars
1. **Centre**: the band's arc centre is Rivet's feet (ground point of the rig root) or its radius is corrected
   along its direction by the lift, your call (DECISION line in `after-02e.md`). Bar: katana 8/8 within +-10 %.
2. **Crescent shape**: the band is a crescent: its radial thickness is greatest just behind the blade tip (at most
   0.30 m at 1 m reach scale, i.e. <= 30 % of the tip distance) and tapers to 0 at the trailing end, with the inner
   edge concave (no filled sector reaching in toward his body), the lead rounded. Its alpha fades along the trail.
   Bar, measured on the look frames: band pixel area per tile at 64 px/m <= 45 % of 02d's at the same tile, and in
   no tile does it extend more than 0.3 m past the drawn tip radially.
3. **LOOK before commit**: re-make the katana strip like 02d (facings 0/45/90/135/315, ticks k7 and k8, 64 px/m)
   to `evidence/n33-fight/02-reach/look_02e_katana.png`, Read it yourself. Bar: in every tile a thin bright arc
   leaves the blade tip and curves back along the path the blade came from. Say in one sentence what a player sees.
4. Tip tables for the chainsaw, electro_baton and plasma_sword cells if time remains (same method as the katana);
   else list them as next.
5. Re-run the five-weapon table (`node tools/melee/blade_volume.mjs --facings=0,45,90,135,180,225,270,315
   --weapons=katana,electro_baton,plasma_sword,chainsaw,hands --label=n33-02e`, then
   `node tools/melee/reach_table.mjs --labels=n33-02e`) into `after-02e.md`.
6. Tests: `node tools/tests/run_unit.mjs --select=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide` green,
   new tests for the centre and the taper; pin the 02c/02d mutate survivors (lines 79-131, 172, 192 of
   `rivet_swipe_view.gd`) with a stub-rig test that drives the per-frame update. Then
   `node tools/mutate/mutate.mjs --file=project/features/player/rivet_swipe_view.gd --max=20 --tests=test_rivet_swipe_reach,test_melee_sweep,test_plasma_wide`
   (02d: 5/19): bar > 50 %. Lint clean (fix lint and format findings in your own edit and go on).
   Commit with a pathspec in the background, log `build/n33/02e/commit.log`, polled.

## Machine law
- Before every Godot run: `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/fight`,
  `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. ONE Godot
  process at a time, through the repo tools, close what you start (by PID). `mem-budget: waiting` = wait.
  No mutate while blade_volume runs.

## Owned files (allowlist)
`project/features/player/rivet_swipe_view.gd`, `rivet_swipe_tip.gd` (+ new helpers beside them with `.uid`),
`project/features/player/melee_smear_view.gd`, `project/tests/unit/test_rivet_swipe_reach.gd`, `test_melee_sweep.gd`,
`test_plasma_wide.gd` (+ a new `test_rivet_swipe_*.gd` with `.uid`), `evidence/n33-fight/02-reach/**`,
`build/n33/02e/**`. Forbidden: `project/features/combat/**`, `project/dev/**`, `tools/**` (use only), Rivet's
walk/run cells, `rivet_motion.json`, souls, characters art, anything in `n23-street`. Other path: stop, `NEED`.

## Report
Commits, the centre DECISION, the area numbers, look sentence + still path, five-weapon table, tests + mutate. END.
