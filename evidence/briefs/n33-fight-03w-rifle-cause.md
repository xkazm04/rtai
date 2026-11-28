# n33 fight 03w-cause: the assault rifle moves nobody (read only, no Godot)

Worktree `C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; others edit other files here: touch nothing but
your output). Read `AGENTS.md`. Unattended: never ask, decide and go on. Hard stop 25 minutes. NO Godot. Your only
output is `evidence/n33-fight/03-matrix/03w-cause.md`, committed by pathspec (`git add <it>` then
`git commit -m "n33 fight 03w: cause of the assault rifle's missing push (read only)" -- <it>`; `index.lock`: wait 30 s,
retry; the hook can take 12 min, wait; never amend/stash/reset/`add -A`).

## The symptom
The assault rifle fills the matrix's worst list (`evidence/n33-fight/03-matrix/scores_after-03n_notes.md`:
`assault-rifle/patrol_cop` 1/1/1, `swat` 1/1/1, `riot_cop` 2/0/1, `contractor`, `rocket_trooper`; it also draws no
electric bolts on the war machine where every other gun does). JOURNAL 14:33 (03c): "the picked-up rifle has no
WeaponSpec and calls arena damage directly, bypassing FightAreas"; `03v-cause.md`: "0 knockback and 0 stagger on every
human, never reaches the shove". Read the cells `after-03n/cells/assault-rifle_*.png` and `gatling_patrol_cop.png` for
comparison, and `03b-cause.md`, `03c` notes in `after-03c/comparison.md`.

## Answer, with file:line for each claim
1. The rifle's whole hit path from the trigger to the victim (who fires it: Rivet in the gauntlet? which file spawns its
   rounds, which applies damage), and every point where it differs from the gatling's/pistol's path (FightAreas,
   `fight_shove.gd`, hit_feel class, `ReactLink`, the war machine's bolts `shock_arcs_view.gd`).
2. Why it is "assault-rifle" (hyphen) when other ids are snake_case; is it in `weapons.json`/`combat.json`/`hit_feel.json`.
3. Levers, smallest first, with files and owner: fight owns `weapons.json`, `combat.json`, `hit_feel.json`,
   `features/combat/react/**`, `kills/**`, `shot_draw.gd`; `arena_projectiles.gd` / arena code is NOT fight's (NEED
   director with exact lines). Prefer a lever that routes the rifle through the same hit path as the gatling (one
   data row, or a react-side hook keyed on the hit) so the same weapon class reads the same everywhere. Say which digests
   or tests would move.
4. Bars a fix should meet: on the matrix cells, rifle on patrol cop = the gatling's push (0.19 m, 6 ticks) and flinch;
   bolts on the war machine.
Report: the file path, the commit, the answers in short. END.
