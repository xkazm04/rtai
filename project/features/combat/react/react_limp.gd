class_name ReactLimp
extends RefCounted
## A human that took a hit and lives (gunplay's armored hp) limps by how hurt it is.

## Limp per hp lost: at 60 % of the hp gone the limp is full.
const GAIN: float = 1.6


static func apply(arena: CombatArena, rigs: CharacterRigs) -> void:
	for h: Fighter in arena.hostiles:
		var rig: CutRig = rigs.rig_for(h.id)
		if rig == null:
			continue
		var hurt: float = 1.0 - h.hp / h.max_hp if h.alive() and h.max_hp > 0.0 else 0.0
		if hurt > 0.0 or rig.react != null:
			HumanReact.on(rig).limp = clampf(hurt * GAIN, 0.0, 1.0)
