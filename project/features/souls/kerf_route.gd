class_name KerfRoute
extends RefCounted
## A preview or the committed queue. The original distance and target budgets are
## split at the contact. Neither the corner nor the same body can buy another cut.

var targets: Array[Fighter] = []
var corner: Vector2 = Vector2.ZERO
var outgoing: Vector2 = Vector2.ZERO
## Number of queued bodies still before the turn. Negative means straight.
var before: int = -1


## Live cuts always use the current position. A view can trace a provisional route
## through estimates without touching live bodies or the committed queue.
func point(foe: Fighter) -> Vector2:
	return foe.pos


func trace(ghost: GhostDeploy, from: Vector2, first: Fighter, turn: bool) -> void:
	# A bot may ask for a preview before the first pilot tick attaches its stage.
	if ghost.dump.stage_now == null:
		return
	var chain: KerfChain = ghost.dump.kerf.chain
	if not chain.enabled or first == null or point(first) == from or chain.tuning.chain_cuts <= 0:
		return
	var dir: Vector2 = from.direction_to(point(first))
	var reach: float = chain.tuning.chain_reach_m
	if not turn or not _can_turn(ghost, first, dir):
		_file(ghost, first, point(first), dir, reach)
		return
	corner = chain.relay.at
	outgoing = chain.relay.direction
	var leg: float = point(first).distance_to(corner)
	_file(ghost, first, point(first), point(first).direction_to(corner), leg)
	before = targets.size()
	_file(ghost, first, corner, outgoing, reach - leg)


func _can_turn(ghost: GhostDeploy, first: Fighter, dir: Vector2) -> bool:
	var stage := ghost.dump.stage_now
	var chain: KerfChain = ghost.dump.kerf.chain
	var offset: Vector2 = chain.relay.at - point(first)
	return (
		offset.dot(dir) > 0.0
		and offset.length() <= chain.tuning.chain_reach_m
		and absf(dir.cross(offset)) <= chain.tuning.chain_half_m
		and not ghost.strike.is_boss(stage, first)
		and GhostDeploySpot.clear(stage, point(first), chain.relay.at)
	)


func _file(ghost: GhostDeploy, first: Fighter, start: Vector2, dir: Vector2, reach: float) -> void:
	var tuning: SoulsN39 = ghost.dump.kerf.chain.tuning
	var head: int = targets.size()
	if head >= tuning.chain_cuts:
		return
	var stage := ghost.dump.stage_now
	for foe: Fighter in stage.arena.hostiles:
		var offset: Vector2 = point(foe) - start
		var ahead: float = offset.dot(dir)
		if foe == first or ahead <= 0.0 or ahead > reach or targets.has(foe):
			continue
		if not foe.alive() or not foe.exposed or ghost.strike.is_boss(stage, foe):
			continue
		if absf(dir.cross(offset)) > tuning.chain_half_m + foe.radius_m:
			continue
		if not GhostDeploySpot.clear(stage, start, point(foe)):
			continue
		var index: int = targets.size()
		while index > head and (point(targets[index - 1]) - start).dot(dir) > ahead:
			index -= 1
		@warning_ignore("return_value_discarded")
		targets.insert(index, foe)
	if targets.size() > tuning.chain_cuts:
		@warning_ignore("return_value_discarded")
		targets.resize(tuning.chain_cuts)


## Both the forecast and each live cut check the two sides of the actual corner.
func clear_leg(ghost: GhostDeploy, start: Vector2, end: Vector2, turning: bool) -> bool:
	var stage := ghost.dump.stage_now
	if turning and not GhostDeploySpot.clear(stage, start, corner):
		return false
	return GhostDeploySpot.clear(stage, corner if turning else start, end)


func write_state(out: StreamPeerBuffer, last: Vector2, line: Vector2) -> void:
	out.put_utf8_string("kerf_route")
	out.put_32(before)
	for v: Vector2 in [corner, outgoing, last, line]:
		out.put_float(v.x)
		out.put_float(v.y)
