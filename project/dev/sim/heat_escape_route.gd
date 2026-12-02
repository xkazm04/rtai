extends RefCounted
## wk 02 CL-16: the escape probe's drive along the road graph. A breadth-first search over the
## loaded road tiles (SimConst T_ROAD_H, T_ROAD_V, T_INTER; 8 m tiles) picks the reachable road
## tile farthest from the last-seen point that the drive has not used yet, and the drive follows
## the tile centres at a fixed speed; at the end of a leg it plans the next one from where it is.

const TILE: float = SimConst.TILE_M
const MAX_NODES: int = 1500
const ROADS: Array[int] = [SimConst.T_ROAD_H, SimConst.T_ROAD_V, SimConst.T_INTER]
const STEPS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var at: Vector2
var speed_mps: float
var legs: int = 0
var _sim: CitySimBackend
var _away: Vector2
var _path: PackedVector2Array = PackedVector2Array()
var _used: Dictionary[Vector2i, bool] = {}


func _init(sim: CitySimBackend, start: Vector2, away_from: Vector2, mps: float) -> void:
	_sim = sim
	at = start
	_away = away_from
	speed_mps = mps


## Moves `dt` seconds along the route; the new position.
func step(dt: float) -> Vector2:
	var left: float = speed_mps * dt
	while left > 0.0:
		if _path.is_empty():
			_plan()
			if _path.is_empty():
				return at
		var to: Vector2 = _path[0] - at
		if to.length() <= left:
			at = _path[0]
			left -= to.length()
			_path.remove_at(0)
		else:
			at += to.normalized() * left
			left = 0.0
	return at


func _road(t: Vector2i) -> bool:
	return ROADS.has(_sim.tile_at((t.x + 0.5) * TILE, (t.y + 0.5) * TILE))


func _plan() -> void:
	var start: Vector2i = Vector2i(floori(at.x / TILE), floori(at.y / TILE))
	var came: Dictionary[Vector2i, Vector2i] = {start: start}
	var queue: Array[Vector2i] = [start]
	var best: Vector2i = start
	var best_d: float = -1.0
	while not queue.is_empty() and came.size() < MAX_NODES:
		var t: Vector2i = queue.pop_front()
		var centre: Vector2 = (Vector2(t) + Vector2(0.5, 0.5)) * TILE
		if not _used.has(t) and centre.distance_to(_away) > best_d:
			best = t
			best_d = centre.distance_to(_away)
		for s: Vector2i in STEPS:
			var n: Vector2i = t + s
			if not came.has(n) and _road(n):
				came[n] = t
				queue.append(n)
	_path = _route(came, start, best)
	legs += 1


func _route(
	came: Dictionary[Vector2i, Vector2i], start: Vector2i, goal: Vector2i
) -> PackedVector2Array:
	var tiles: Array[Vector2i] = []
	var t: Vector2i = goal
	while t != start:
		tiles.push_front(t)
		t = came[t]
	var out: PackedVector2Array = PackedVector2Array()
	for tile: Vector2i in tiles:
		_used[tile] = true
		@warning_ignore("return_value_discarded")
		out.append((Vector2(tile) + Vector2(0.5, 0.5)) * TILE)
	return out
