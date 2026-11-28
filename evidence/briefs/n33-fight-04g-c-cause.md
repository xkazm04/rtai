# n33 fight 04g-c: why 18 claw swings still overlap an untouched body with the graze on (read only, no Godot)

Owner's complaint: "Melee weapons are visible smashing through enemies and nothing happened". The claw (Rivet's bare
hand weapon) measure: swings where the DRAWN claw/pincer/crescent overlaps a living body that gets no event.
Read `evidence/n33-fight/04-moves/04g.md`, `04g-b.md`, `04f-cause.md` (if present), and the scorer the 04g/04g-b runs
used (find it: `score_streets.py` under `tools/` or `project/dev/fight_n33/`; `git log -5 --stat -- evidence/n33-fight/04-moves/04g-b`).
Data: `evidence/n33-fight/04-moves/04g-b/score.json` and `raw.zip` (unzip into `build/n33/04g-c/`, never into evidence).
Graze code: `git show 423bd0bcd` (2.0 m band beyond the 1.4 m reach, angular padding, cut ticks only).
Question: for each of the 18 swings (and the 39 no-event-within-3 swings), classify the leftover overlap:
(a) body edge beyond 2.0 m from Rivet (give the distances), (b) outside the graze angle (give the bearing vs the sector),
(c) outside the cut window (which phase: wind-up r0-3, follow r8-11), (d) the body was mid-death/stagger already,
(e) scorer artefact (drawn geometry approximated, e.g. the 04a taper vs the drawn crescent). Count each class.
Then the lever that would bring untouched swings to <= 12 and no-event to <= 25 with the fewest changes: e.g. graze band
per octant from the drawn reach, graze also on the first follow ticks, or the scorer's geometry fixed. Say which DPS
does NOT move. Write `evidence/n33-fight/04-moves/04g-c-cause.md` (table + lever + one paragraph). Commit only that
file: `git add <it>` then `git commit -m "n33 fight 04g-c: cause of the claw overlaps left after the graze (read only)" -- <it>`.
Another builder (Astra) works in this tree: touch nothing else; if the commit is refused, leave it uncommitted and say so.
Python is allowed for the analysis (scripts under `build/n33/04g-c/`). Never amend/rebase/stash/reset/add -A.
Hard stop 30 minutes: report and END.
