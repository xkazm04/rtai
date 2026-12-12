class_name DentBowl
extends RefCounted
## n39 ghosts: Dent turns what he rams into missiles. A body his drop shoves out of the lane
## hits the hostiles standing where it lands: each takes the bowl's damage once, is knocked on
## and held (ghost_n39.json dent_bowl). Aim the lane along the edge of a crowd and the shove
## carries into it. Bosses are not bowled; nothing happens with the flag off.

## Bodies bowled and the kills among them (a run's count).
var hits: int = 0
var kills: int = 0
## View only: the last ram's bowled spots (m), the way each was knocked, and its tick.
var last_at: PackedVector2Array = PackedVector2Array()
var last_dir: PackedVector2Array = PackedVector2Array()
var last_tick: int = -1


## After Dent's ram landed (TonnageDump._land): returns the kills the thrown bodies made.
func run(ghost: GhostDeploy) -> int:
	var dump: TonnageDump = ghost.dump
	if not dump.dread.enabled or ghost.form != DentStage.GHOST:
		return 0
	var arena: CombatArena = dump.stage_now.arena
	var tuning: SoulsN39 = dump.dread.tuning
	var thrown: Array[Fighter] = dump.dread.wounded(arena)
	var hit: Dictionary[int, bool] = {}
	var made: int = 0
	last_at = PackedVector2Array()
	last_dir = PackedVector2Array()
	last_tick = dump.stage_now.tick
	for body: Fighter in thrown:
		for other: Fighter in arena.hostiles:
			if thrown.has(other) or hit.has(other.id) or not _bowls(ghost, body, other):
				continue
			hit[other.id] = true
			var away: Vector2 = ghost.facing.orthogonal()
			var dir: Vector2 = body.pos.direction_to(other.pos) if other.pos != body.pos else away
			@warning_ignore("return_value_discarded")
			last_at.append(other.pos)
			@warning_ignore("return_value_discarded")
			last_dir.append(dir)
			arena.hit_dir = dir
			arena.hit_at = other.pos - dir * other.radius_m
			arena.damage(other, tuning.bowl_damage, arena.rivet.id, &"deploy_dent", &"shot")
			hits += 1
			made += int(not other.alive())
			if other.alive():
				var to: Vector2 = other.pos + dir * tuning.bowl_push_m
				other.pos = DentStage.push_out(dump.stage_now, to, other.radius_m)
				DentLane.stagger(arena, other, tuning.bowl_stagger_ticks)
	kills += made
	return made


## A live exposed hostile (no boss) standing within the bowl's reach of the thrown body.
static func _bowls(ghost: GhostDeploy, body: Fighter, other: Fighter) -> bool:
	if not other.alive() or not other.exposed:
		return false
	if ghost.strike.is_boss(ghost.dump.stage_now, other):
		return false
	var reach: float = ghost.dump.dread.tuning.bowl_reach_m + other.radius_m
	return other.pos.distance_to(body.pos) <= reach
