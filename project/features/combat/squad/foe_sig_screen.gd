class_name FoeSigScreen
extends RefCounted
## Walk onto the ally-to-Rivet segment until Rivet is close enough to challenge the slab.

const ATTACK_MARGIN_M: float = 0.5


static func target(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var sig: FoeSigRow = e.arch.sig
	if sig == null or sig.kind != &"screen":
		return Vector2.INF
	if e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m + ATTACK_MARGIN_M:
		return Vector2.INF
	var nearest: EnemyAgent = null
	var best_sq: float = INF
	var range_sq: float = sig.ally_m * sig.ally_m
	for ally: EnemyAgent in pit.agents:
		if ally.squad != e.squad or not ally.alive() or ally.melee():
			continue
		var dist_sq: float = e.pos.distance_squared_to(ally.pos)
		if dist_sq <= range_sq and dist_sq < best_sq:
			nearest = ally
			best_sq = dist_sq
	if nearest == null:
		return Vector2.INF
	return nearest.pos.move_toward(pit.rivet_pos, sig.screen_m)
