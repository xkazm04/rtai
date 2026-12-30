class_name CitySpawnSpots
extends RefCounted
## n45 (--traffic-n45): where a new car may appear. The spawner used to drop cars on a random metre
## of a lane, on top of one another and on Rivet's parked sedan. take() answers true, and keeps the
## spot, only when no car of the sim and no car outside it (`outside`, the vehicles feature's hull
## points as x, y pairs) stands within GAP_M along the road and the lane's width across it.

const GAP_M: float = 9.0
## Nor so close before a road's dead end that it cannot turn back.
const EDGE_M: float = 16.0
## In a street that ends before its next junction cars turn back one at a time: a lane there gets a
## car only when this much of it is free, or both lanes fill and nobody can turn.
const BLIND_GAP_M: float = 24.0
## With a car parked in one of its lanes such a street gets none (some still turn into it): those
## behind the parked car and those that turn back would wait for each other's lane.
const BLIND_M: float = 100.0

var outside: PackedFloat64Array = PackedFloat64Array()
var _sim: CitySimBackend = null
var _cars: PackedVector2Array = PackedVector2Array()
var _read: bool = false


func _init(sim: CitySimBackend) -> void:
	_sim = sim


## A new tick: the sim's cars are read again at the first take().
func begin() -> void:
	_read = false


func take(at: Vector2, dir: int) -> bool:
	var ahead: Vector2 = at + Vector2(CitySpawner.DX[dir], CitySpawner.DY[dir]) * EDGE_M
	if _sim.tile_at(ahead.x, ahead.y) == SimConst.T_VOID:
		return false
	if not _read:
		_read_cars()
	var ends: bool = _blind(at, dir) or _blind(at, (dir + 2) % 4)
	if ends and _held(at, dir):
		return false
	var gap: float = BLIND_GAP_M if ends else GAP_M
	for car: Vector2 in _cars:
		if _near(at, car, gap):
			return false
	for k: int in range(0, outside.size() - 1, 2):
		if _near(at, Vector2(outside[k], outside[k + 1]), GAP_M):
			return false
	@warning_ignore("return_value_discarded")
	_cars.append(at)
	return true


## A car outside the sim stands in either lane of this street.
func _held(at: Vector2, dir: int) -> bool:
	for k: int in range(0, outside.size() - 1, 2):
		var d: Vector2 = (Vector2(outside[k], outside[k + 1]) - at).abs()
		if dir % 2 == 1:
			d = Vector2(d.y, d.x)
		if d.x < BLIND_M and d.y < 5.5:
			return true
	return false


## The road runs out of the city in direction dir before it meets a junction.
func _blind(at: Vector2, dir: int) -> bool:
	var step: Vector2 = Vector2(CitySpawner.DX[dir], CitySpawner.DY[dir]) * SimConst.TILE_M
	for k: int in range(0, 16):
		var t: int = _sim.tile_at(at.x + step.x * k, at.y + step.y * k)
		if t == SimConst.T_INTER or t == SimConst.T_VOID:
			return t == SimConst.T_VOID
	return false


## A lane is 4 m from the next: a car in the oncoming lane is not in the way.
static func _near(a: Vector2, b: Vector2, gap: float) -> bool:
	var d: Vector2 = (a - b).abs()
	return maxf(d.x, d.y) < gap and minf(d.x, d.y) < 3.0


func _read_cars() -> void:
	_read = true
	_cars.clear()
	var snap: PackedFloat64Array = _sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			return
		var kind: int = int(snap[r + 1])
		if kind == SimConst.K_CAR or kind == SimConst.K_PCAR:
			@warning_ignore("return_value_discarded")
			_cars.append(Vector2(snap[r + 4], snap[r + 5]))
