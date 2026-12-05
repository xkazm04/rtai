class_name DuelKit
extends RefCounted
## `--duel-kit` (experiment, default off): Rivet's faster melee for a boss duel. On, the blades
## (claw, katana, plasma sword, electro baton) run the `duel` block of their table row: a three-hit
## chain a held attack keeps going (MeleeTable.duel), a step toward the enemy ahead on every swing
## (MeleeStep), and a swing's recovery that a roll or a dash cuts short (MeleeStep.cancel_into).
## Off: the single swing, byte for byte.

## The flag lives on MeleeHit (a leaf class: MeleeTable reads it while it loads, inside the melee
## classes' static-init cycle, where neither this script nor LaunchArgs is up yet).
static var on: bool:
	get:
		return MeleeHit.duel
	set(value):
		MeleeHit.duel = value
