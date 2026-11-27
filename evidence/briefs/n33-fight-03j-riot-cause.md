# n33 fight 03j-cause: why the riot cop does not react to bullets (item 3), CAUSE ONLY

You are a builder in the RTAI game repo (Godot 4.7, `gtai`). Read `C:/Users/kazda/kiro/gtai-wt/n23-street/AGENTS.md`.
**Unattended: never ask, decide and go on.** Hard stop **21:35 wall clock**. **No Godot, no tests, no commit, no edit
of any repo file** except the one output file below (another builder, Astra, is editing this tree: touch nothing else).

## The complaint (director's look)
`evidence/n33-fight/03-matrix/after-03h/cells/pistol_riot_cop.png` (top strip, non-lethal pistol hits, ticks +0..+24):
the riot cop stands in the same drawing in all 5 frames, blood drips on the ground, no flinch, no step back, no
shield jolt, no spark. Pattern (d) of `evidence/n33-fight/03-matrix/scores_before_notes.md`: "riot cop never moves
under bullets". The gun-hit shove (03c/03d, `project/features/combat/weapons/fight_shove.gd`, data `hit_feel.json`)
pushes other humans 0.2-0.3 m; `after-03h/table.md` and `comparison.md` have the riot cop's measured push per weapon.
Also read the foes NEED (their JOURNAL line): a riot cop drawn as a card skips `ReactLink.apply` (`react_link.gd:95`).

## Do: answer from the code, with file:line for every claim
1. Which hits the riot cop takes from the front: does the round stop on the shield (blocked) or wound him? What
   decides it (`react_link.gd` `_wound`/`shielded`, `melee_wound.gd`, the arena damage path, `enemies.json` row
   `riot_cop` READ ONLY)? In the matrix the shot comes from the left at his front: what happens to it?
2. Why no drawn reaction: does his rig play the shield family (`HumanReact` kind `shield`), and what does that family
   draw (a cell? a nudge? nothing)? Why does the shove give 0 (mass? shield? `FightShove` skip list)?
3. What a player should see, our call within the brief's law: a shield hit = the shield jolts back + white sparks off
   the slab + a half-step back; a flank/rear hit = the human flinch like the patrol cop. List the smallest code levers
   (file, function, what to change) and which need art (NEED foes if an alive cell) or are ours.
Write it all to `C:/Users/kazda/kiro/gtai-wt/n23-street/evidence/n33-fight/03-matrix/03j-cause.md` (under 120 lines).

## Report: the cause in 5 lines, the lever list. END.
