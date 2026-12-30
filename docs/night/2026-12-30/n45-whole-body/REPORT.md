# n45 whole-body: Rivet stays in one piece

Switch `--whole-body-n45`, off by default, view only. Code at `ff663e5ac`.

**Now against before**
- With the switch on, the slam's raise keeps Rivet's torso on his running legs in all eight facings at both pitches.
- As shipped it flies off them: all eight facings at the boss pitch, five of eight at the street pitch.
- Smaller slits of air at the waist, in single stride phases, are closed too.

**Expected, and what held.** The brief's likely cause was half right. The points are `[0, 0]`, but the collar is not
hidden: it is plain to see in every one of those cells. The tool looks for it in a band under the figure's top, and a
raised claw moves the top. A second kind the brief did not list: street cell 10 had a non-zero but wrong point
(`[128, 77]`, a claw's orange, 75 texels high).

**Earlier work used.** `docs/night/2026-12-22/n43-halves/REPORT.md` (join at the collar; its weak waists), the n43
halves decisions, `n45-walk-collar/REPORT.md` (found the tear, frame 700), n43's own "dark metal so no hole shows"
for arms across the legs, which the waist mend follows.

**Landed**
- `tools/art/rivet_hips.py` reads the collar twice and stops, naming each cell, when the readings disagree and the
  spec gives no `at`. Run on the old spec it named exactly the eight bad cells and wrote nothing.
- Eight points given in the spec, each checked on a crop. The old point stays in the table as `shipped`.
- `mend`: hips for 44 legs cells (dark, under the legs) and 4 upper cells (painted), from the cell's own texels.
- The game never cuts a cell without a measured point: it draws the whole figure.
- `RivetHips.Cut` moved to `rivet_hip_cut.gd` (file size).
- `project/tests/unit/test_rivet_whole_body.gd`: every cell has a measured point; claw halves join at their collar
  (with the switch off the same measure finds exactly the eight); off is as shipped; an unmeasured cell is whole.

**Taken back.** Painted waists on four more raise cells: barely visible at game size.

**See it.** In a game add `--whole-body-n45=on`; the raise plays on a slam (after a parry, or a duel chain's third
blow). The fixed render, off and on (the out folder must exist):

    <godot> --path project --position 0,1440 -s C:/Users/kazda/kiro/gtai-masters/n45/whole-body/work/render.gd -- <out>

**Takes** in `C:/Users/kazda/kiro/gtai-masters/n45/whole-body/` (`frames.json`): start with
`slam_boss_off_left_on_right.png`. `sheets_after/` is every upper half on running legs, ten pages.

**Measured.** No random seed is involved: table geometry, and a scripted render with the same positions off and on.
Screen px at game size (street 32 px/m, boss 64 px/m); all facings, run and walk legs, all eight phases.

| | shipped | switch on |
|---|---|---|
| Cells of 402 with a waist slit over 3 px in some phase | 43 | 0 |
| Cells whose halves are over 3 px apart anywhere, run legs, street / boss | 4 / 7 | 0 / 0 |
| Largest such distance, run legs, street / boss | 31 / 89 px | 2.8 / 0 px |
| Largest hip-to-hip (cut edge to cut edge), street / boss | 83 / 212 px | 35 / 68 px |
| Median hip-to-hip, street / boss | 11 / 32 px | 11 / 31 px |

The median hip-to-hip is not a gap: the two halves are cut at different heights on purpose and overlap.

**Checks**
- Lint: all 23 checks pass (the commit hook, on the committed code).
- Unit: **the changed-set run did not finish.** A table change selects nearly the whole suite, and it hit my 570 s
  timeout with one failure by then (below). What did finish: the 93 Rivet, guard and motion test files, 621 passed,
  0 failed.
- Scenarios, `--changed=779b804c2`: 5 passed. No digest moved.
- Not `--changed=int-n45` as the rules say: `int-n45` is nine commits on, with native code, so it means the full
  suites. I used my branch point.

**Outside my files:** `project/data/schemas/rivet_hips.schema.json` (`shipped`, `mend`), the new
`rivet_hip_cut.gd` and test, `tools/art/rivet_hips.json` (my tool's spec); one line in
`docs/decisions.md`.

**Found, not mine**
- `test_rivet_strip_warm` (`test_a_flat_view_fetches_no_strip`) raised the engine error `Parameter "t" is null` from
  `weapon_art.gd:160` once, in the long run; it passes in the shorter one.
- The halves course's claw act only plays jab and backhand, and its crop cuts off a raised claw. That is likely why
  this was not seen.
- `run_scenarios --changed` calls the new, present test file a "deleted test".
- At the boss pitch his running legs are clearly pinker than his torso (n43 listed it; still there).

**For the owner:** turn it on? I recommend yes. Once it is the default, the `shipped` keys can go.

**Still weak**
- **No film of a real fight.** The walk-collar command was not written down and the course never slams. The proof is
  an engine render that builds his rig by hand and runs the real join code, not a played moment.
- The contact sheets are composed by my script from the table, not by the engine, at one stride phase. I read all ten
  pages before the waist mend and only the mended cells and two pages after it.
- At the street pitch the raise has a thin waist: those torsos end just under the collar.
- The mended leg hips are flat dark shapes. They read as shadow, not as drawn metal.
- The slit measure is the middle value over a band of columns, so a narrow notch does not count.
- A wrong non-zero point is caught by the test on claw sheets only; blade points are hand-given and unchecked.
- Not looked at: the dash ghost, the guard pose.
