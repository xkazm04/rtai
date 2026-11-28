# n33 fight 03v-cause: why the riot cop never moves when hit (read only, no Godot)

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; Astra edits other files here: touch nothing but
your output). Read `AGENTS.md`. Unattended: never ask, decide and go on. Hard stop 25 minutes. NO Godot. Your only
output is `evidence/n33-fight/03-matrix/03v-cause.md`, committed by pathspec (`git add <it>` then
`git commit -m "n33 fight 03v: cause of the riot cop's missing reaction (read only)" -- <it>`; `index.lock`: wait 30 s,
retry; the hook can take 12 min, wait; never amend/stash/reset/`add -A`).

## The symptom (64 px/m matrix, scored 2026-11-28 by eye)
`evidence/n33-fight/03-matrix/scores_after-03n_notes.md`: "Riot cop: the block spark is clean now, but he never moves
(reaction 0) under every light gun, the katana and the claw. Only the hand cannon knocks him flat." Worst cells:
`claw/riot_cop` 1/0/2 (was 2/1/3), `assault-rifle/riot_cop` 2/0/1. Read the cells
`evidence/n33-fight/03-matrix/after-03n/cells/{pistol,gatling,katana,claw,hand_cannon,plasma_sword}_riot_cop.png`
(top row non-lethal hit left to right, bottom row the kill) and `after-03n/table.md` for what each holds (angle of the
hit: frontal on the shield or not?). Background: `03m.md`/`03m-cause.md` (the card block, `ShieldSparks.card_blocks`,
`ReactLink._on_struck`), `03c` shove (`fight_shove.gd`, `hit_feel.json`).

## Answer, with file:line for each claim
1. For each of those six weapons on the riot cop: is the matrix hit frontal (blocked) or not; what the code does on that
   hit (block spark? shove? stagger? the body's reaction path: full rig vs card); why nothing moves on the drawing.
2. What a blocked hit should look like by the brief (item 3: "shield block" is a reaction; the owner: "smashing through
   enemies and nothing happened"): a shield recoil (the cop and shield pushed back along the blow, a short stagger,
   scaled by weapon weight) is the expected read. What exists to draw it (a block cell? a lean?) and what is missing.
3. Why the plasma sword cuts through the riot shield with no block drawn while the katana shows a block puff (the
   "same weapon class reads differently" pattern): the rule and where.
4. Why claw kills on the riot cop regressed (death 3 -> 2) and claw/contractor/swat/rocket death 3 -> 2 (wounds and
   blood pool gone?) since `before/`: which commit (git log on the react/kills files since the before capture).
5. Levers, smallest first, each with files and owner by the lane contract (fight: hit/stagger/knockback/block/fall/death
   cells and `features/combat/react/**`, `kills/**`; foes: `features/combat/ai/**`, `squad/**`, alive cells). A block
   recoil that lives in react code is fight's. Bars a fix should meet (pixels moved at 64 px/m within N ticks).
Report: the file path, the commit, the five answers in short. END.
