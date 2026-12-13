class_name TonnagePin
extends RefCounted
## n39 ghosts, round 2: where Tonnage lands matters. A body that lives through his dump with
## its centre inside the tonnage block's own crush circle (crush_m, 2 m) of the landing spot is
## pinned under his fists: held hold_ticks, its attack ended (a pouncer drops its leap, a winch
## its cable); no boss. A cop dies anywhere in the 7 m circle; a machine with more hp than the
## dump only stops when he lands ON it. So the centre is a choice: the middle of the crowd for
## the kills, or the heavy for the pin. ghost_n39.json tonnage_pin; off with the flag.

## Bodies pinned (a run's count).
var pins: int = 0
## View only: the last dump's pinned bodies, its tick and how long they are held.
var last: Array[Fighter] = []
var last_tick: int = -1


## The live exposed hostiles (no boss) with their centre inside the crush circle of `spot`.
static func under(ghost: GhostDeploy, spot: Vector2) -> Array[Fighter]:
	var out: Array[Fighter] = []
	var dump: TonnageDump = ghost.dump
	var reach: float = ghost.strike.attacks.num(HaulerStage.GHOST, &"crush_m")
	for foe: Fighter in dump.stage_now.arena.hostiles:
		if not foe.alive() or not foe.exposed or ghost.strike.is_boss(dump.stage_now, foe):
			continue
		if spot.distance_to(foe.pos) <= reach:
			out.append(foe)
	return out


## After Tonnage's dump landed (TonnageDump._land): pins what still stands under him.
func run(ghost: GhostDeploy) -> void:
	var dump: TonnageDump = ghost.dump
	if not dump.dread.enabled or ghost.form != HaulerStage.GHOST:
		return
	var arena: CombatArena = dump.stage_now.arena
	last.clear()
	last_tick = dump.stage_now.tick
	for foe: Fighter in under(ghost, ghost.spot):
		if arena.squad_ai == null or not arena.squad_ai.owns(foe):
			continue  # nothing to hold a body the squad does not own with: no clamp either
		DentLane.stagger(arena, foe, dump.dread.tuning.pin_hold_ticks)
		last.append(foe)
		pins += 1
