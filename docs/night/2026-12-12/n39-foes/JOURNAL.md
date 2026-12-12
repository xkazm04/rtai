# n39 foes: JOURNAL

## Design note (2026-12-12 22:10)

**What I saw.** Filmed the base gauntlet (seed 3, average bot, wave 4, 20 s at 32 px/m:
`gtai-masters/n39/foes/base_wave4_before.mp4`). Riot cops and patrol cops walk in, Rivet stands in
the middle of the lane and shoots; his health goes 106 -> 100 over 15 s and he never has to move.

**The questions the cast asks today** (`enemies.json` docs, the n33 signatures, the take):
patrol cop / contractor / SWAT = "shoot me before my burst, use cover"; riot cop and shield robot =
"get round my front"; robot thug = "keep your distance from a slow claw"; robot gunner / rocket
trooper / turret / war machine = "step off a slow, announced round". Every one of them is answered
by standing off and shooting, or by one sidestep with no follow-up.

**The worst three things a player would notice.**
1. Nothing closes the distance suddenly, so backing up and shooting answers the whole street.
2. Nothing moves Rivet against his will, so where he stands never matters.
3. No street attack rewards a timed dodge or parry with a window: defence only avoids damage.

**Approaches weighed.** A shield-bearer (the riot cop and the shield robot already ask it); a
lobber (the rocket trooper already asks "leave the spot"); an elite duellist (the richest, but it
is a boss in small and the unify lane is rewriting boss logic tonight); a leaper; a hook unit.

**Chosen.** Two machines, each a new question, both drawn from generated sheets:
- **Pouncer** (question 1 and 3): circles at 6 m, folds down (0.7 s, the body is the tell, the aim
  locks for the last 0.22 s), leaps the locked line and skids past. Sidestep in the lock = a 0.9 s
  open landing; roll = it passes through; raised guard = it bounces (0.6 s); perfect parry = 1.6 s
  on its back. Shooting it while it circles provokes the leap (the answer to kiting); a rush is
  answered with a told rake.
- **Winch** (question 2 and 3): holds 7 m, winds the hook arm back (0.8 s, locked for the last
  0.25 s), throws, and reels a caught Rivet in to a piston punch. Roll or sidestep the throw = it
  stands reeling its cable in (0.9 s); parry the hook = 1.6 s open; hit it during the reel = the
  cable is cut; parry the punch on arrival = 1.6 s open. A raised guard does not stop the hook
  (the answer to turtling); a rush meets the punch and its knockback.
Machines, so their deaths are the robot type deaths that exist. Damage rows sit beside their
neighbours (pounce 6, rake 3.6, punch 8, hook 0; claw is 3.6, the shield's slab 28): nobody knows
Rivet's final weapons, the kinds are dangerous by position and tempo, not by a big number.
Rejected: a third kind before these two are filmed.

## Cycle 1 (22:00 - 22:30): the two kinds exist

- Art: 4 generated sheets (`gtai-art/foes-n39`, 2 per kind: move = stand / walk a / walk b / hit,
  attack = tell a / strike a / tell b / strike b; five facing bands each). All four kept first
  try. `tools/art/new_foe_pack.py` keys the green, finds the 20 figures, and packs a 5 x 8 card per
  kind on one foot point and one scale (`project/features/combat/foes/art/`).
- Sim: `NewFoes` (flag, hand-off), `NewFoeBrain` (phases on absolute ticks), `PouncerBrain`,
  `WinchBrain`, `NewFoeStrike` (hit / parried / blocked / missed), `new_foes.json` + schema.
- View: `NewFoeCard` (the pose row is the brain's pose), `NewFoeMarks` (shadow, cable and hook).
- Gauntlet: `NewFoeWaves.mix` replaces the composer's last picks under the flag (wave 2 one
  pouncer, wave 3 one winch, wave 4 both, one more every third wave, 5 at most).
- Tests: 24 pass (`test_new_foe_pouncer`, `test_new_foe_winch`, `test_new_foes`).
- Shared hook lines: `arena_squad.gd` (2), `arena_robot_rigs.gd` (1), `robot_deaths.gd` (1),
  `gauntlet_composer.gd` (1).
