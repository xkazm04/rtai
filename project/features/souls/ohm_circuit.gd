class_name OhmCircuit
extends RefCounted
## n39 ghosts, round 2: Ohm's drop runs a current through Rivet. When Ohm discharges, the
## current also runs along the straight line from Ohm to Rivet and on past him for the same
## length again (far_end), and takes every live exposed hostile (no boss) whose body lies
## within half_m of that line and outside the ring, exactly as the ring takes its own (the ohm
## block's bolt_damage, a machine shorted). Put two knots on one axis through yourself: the
## ring takes one, the line the other; step sideways during his charge and the line swings
## with you. ghost_n39.json ohm_circuit; off with the flag.

## Bodies the line took and the kills among them (a run's count).
var hits: int = 0
var kills: int = 0
## View only: the last discharge's line (m), the struck spots and its tick.
var last_from: Vector2 = Vector2.ZERO
var last_to: Vector2 = Vector2.ZERO
var last_at: PackedVector2Array = PackedVector2Array()
var last_tick: int = -1


## Where the line ends: as far behind Rivet as Ohm stands in front of him.
static func far_end(spot: Vector2, rivet: Vector2) -> Vector2:
	return rivet + (rivet - spot)


## The bodies the line through Rivet would take if Ohm discharged now (not the ring's own).
static func on_line(ghost: GhostDeploy) -> Array[Fighter]:
	var out: Array[Fighter] = []
	var dump: TonnageDump = ghost.dump
	var arena: CombatArena = dump.stage_now.arena
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[OhmStage.GHOST]
	var half: float = dump.dread.tuning.circuit_half_m
	for foe: Fighter in arena.hostiles:
		if not foe.alive() or not foe.exposed or ghost.strike.is_boss(dump.stage_now, foe):
			continue
		if ghost.spot.distance_to(foe.pos) <= row.radius_m + foe.radius_m:
			continue
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(
			foe.pos, far_end(ghost.spot, arena.rivet.pos), ghost.spot
		)
		if near.distance_to(foe.pos) <= half + foe.radius_m:
			out.append(foe)
	return out


## After Ohm's discharge landed (TonnageDump._land): returns the kills the line made.
func run(ghost: GhostDeploy) -> int:
	var dump: TonnageDump = ghost.dump
	if not dump.dread.enabled or ghost.form != OhmStage.GHOST:
		return 0
	var arena: CombatArena = dump.stage_now.arena
	var damage: float = ghost.strike.attacks.num(OhmStage.GHOST, &"bolt_damage")
	var made: int = 0
	last_from = ghost.spot
	last_to = far_end(ghost.spot, arena.rivet.pos)
	last_at = PackedVector2Array()
	last_tick = dump.stage_now.tick
	dump.kerf.chain.relay.discharge(ghost, last_from, last_to)
	for foe: Fighter in on_line(ghost):
		@warning_ignore("return_value_discarded")
		last_at.append(foe.pos)
		if SoulFoes.short(arena, foe, dump.stage_now.tick):
			ghost.strike.release_stuns += 1
		var dir: Vector2 = TonnageDump.push_dir(ghost.spot, foe.pos, ghost.facing)
		arena.hit_dir = dir
		arena.hit_at = foe.pos - dir * foe.radius_m
		arena.damage(foe, damage, arena.rivet.id, &"deploy_ohm", OhmStage.KILL_KIND)
		hits += 1
		made += int(not foe.alive())
	kills += made
	return made
