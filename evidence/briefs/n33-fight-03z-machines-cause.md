# n33 fight 03z: how the war machine and the sentry turret take every weapon, and what is fight's to change (read only)

You are a read-only investigator in the RTAI game repo (Godot 4.7, `gtai`), worktree
`C:/Users/kazda/kiro/gtai-wt/n23-street` (branch `n33-fight`; Astra commits in this tree: do NOT edit any file except
the one output below, never run Godot, never stash/reset/switch). **Unattended: never ask.** Hard stop **05:00**;
commit by then.

## The complaint
The lane brief: "the war machine under everything" is among the worst rows. Matrix after-03n
(`evidence/n33-fight/03-matrix/scores_after-03n.json`, notes `scores_after-03n_notes.md`, cells
`evidence/n33-fight/03-matrix/after-03n/cells/*_{war_machine,sentry_turret}.png`: look at them): per weapon, the war
machine reaction is mostly 1 ("pale frame; drawing switch; barely moves"), the turret reaction 0 ("no motion"). Guns draw
yellow stun bolts on the war machine except the assault rifle (03w: the rifle round has no spec). Robots (thug,
gunner, shield) get `MachineJolt` on branch `n33-fight-03u` (not merged; read it with `git show
n33-fight-03u:project/features/combat/react/machine_jolt.gd` and `git show n33-fight-03u -- project/features/characters/cast_far_card.gd`).
The 03u cause says the turret and war machine draw in foes' own views (`foe_turret_card_view.gd:70-73`,
`foe_war_card_view.gd:63-66`).

## Answer, with file:line for every claim
1. A table: weapon (every gauntlet weapon) x {war_machine, sentry_turret} -> what draws the hit, the reaction and the
   death (which file, which owner), the scores, and why it is weak.
2. Is the war machine's reaction 1 a size question (a big machine should barely move: is that right for the owner's
   "few huge slow enemies" rule, where most enemies are near Rivet's scale), a missing cue (no dent, no spark scale, no
   part thrown), or a drawing switch? What would make a hit READ on a heavy machine without moving it much: a jolt of a
   few px, sparks and dents at the contact point, a part knocked loose, a stagger of its gun?
3. What fight can do in its own files (`features/combat/react/**`, `kills/**`, `decay/**`, impact effects, the shared
   `MachineJolt` helper) without editing foes' views; what needs foes (exact lines for a `NOTE foes`: e.g. calling
   `MachineJolt` from `foe_turret_card_view.gd` / `foe_war_card_view.gd`); start numbers for each lever; digests moved yes/no.
4. Rank the levers by how much a player would feel them.

## Output
`evidence/n33-fight/03-matrix/03z-cause.md` (under 140 lines). Commit only it, by pathspec:
`git add evidence/n33-fight/03-matrix/03z-cause.md` then
`git commit -m "n33 fight 03z: cause of the weak war machine and turret reactions (read only)" -- evidence/n33-fight/03-matrix/03z-cause.md`
(the hook can take 12 min: wait; never skip it). Report the answers in short and END.
