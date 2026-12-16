class_name RelayLead
extends RefCounted
## View-only estimate for the end of the wind-up. Keep a short track of each visible foe
## while the contact is live. A stun, quick reversal or death can still spoil the turn.

const HISTORY_TICKS: int = 2
const STALE_TICKS: int = 5
const MAX_LEAD_M: float = 1.05

var _samples: Array[Dictionary] = []
var _ticks: Array[int] = []


class Forecast:
	extends KerfRoute
	var spots: Dictionary[int, Vector2] = {}

	func point(foe: Fighter) -> Vector2:
		return spots.get(foe.id, foe.pos)


func watch(arena: CombatArena, tick: int) -> void:
	if not _ticks.is_empty() and _ticks[-1] == tick:
		return
	if not _ticks.is_empty() and (_ticks[-1] > tick or tick - _ticks[-1] > STALE_TICKS):
		_ticks.clear()
		_samples.clear()
	while _ticks.size() > 1 and _ticks[1] <= tick - HISTORY_TICKS:
		_ticks.remove_at(0)
		_samples.remove_at(0)
	var points: Dictionary[int, Vector2] = {}
	for foe: Fighter in arena.hostiles:
		if foe.alive() and foe.exposed:
			points[foe.id] = foe.pos
	_samples.append(points)
	_ticks.append(tick)


func forecast(ghost: GhostDeploy, ahead: int) -> KerfRoute:
	var stage := ghost.dump.stage_now
	var route: Forecast = Forecast.new()
	if _ticks.size() < 2 or ahead < 1:
		return route
	var age: int = _ticks[-1] - _ticks[0]
	var before: Dictionary = _samples[0]
	for foe: Fighter in stage.arena.hostiles:
		if not foe.alive() or not foe.exposed or not before.has(foe.id):
			continue
		var last: Vector2 = before[foe.id]
		var offset: Vector2 = (foe.pos - last) * (float(ahead) / age)
		if offset.is_zero_approx():
			continue
		var to: Vector2 = foe.pos + offset.limit_length(MAX_LEAD_M)
		route.spots[foe.id] = GhostDeploySpot.clip(stage, foe.pos, to)
	return route
