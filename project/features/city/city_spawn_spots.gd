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
## free_near(): half a parked car with room to open a door, and how far it looks (along, across).
const HALF: Vector2 = Vector2(2.9, 1.4)
const KERB_HALF: Vector2 = Vector2(2.9, 0.95)
const REACH: Vector2 = Vector2(14.0, 10.0)
const STEP_M: float = 0.5
## A roof is drawn this far north of its wall: a car nearer to one seems to stand on it.
const ROOF_M: float = 5.0

## false (--free-spot-n45 alone): only the cars outside the sim are kept clear, the street fills up
## as it did before n45.
var queues: bool = true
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
	if not queues:
		return _clear_of(outside, at)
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
	if not _clear_of(outside, at):
		return false
	@warning_ignore("return_value_discarded")
	_cars.append(at)
	return true


## The free place nearest `want` for a parked car heading `head` (an axis): no building, prop or
## kerb car under it, no car of the sim on it and `man` not in it. In a street it is a piece of the
## kerb strip, out of the lane (a car left in a lane held up the whole street behind it); with none
## in reach, or off the street, the nearest place of the kind `want` is on. Sideways costs three
## times as much as along. `want` when nothing is free. The chunks round `want` must be resident.
func free_near(want: Vector2, head: Vector2, man: Vector2) -> Vector2:
	_read_cars()
	var road: bool = _sim.cell_at(want.x, want.y) in [SimConst.C_LANE, SimConst.C_PARK]
	var at: Vector2 = _nearest(want, head, man, _at_kerb) if road else Vector2.INF
	if at == Vector2.INF:
		at = _nearest(want, head, man, _stands.bind(road))
	return at if at != Vector2.INF else want


func _nearest(want: Vector2, head: Vector2, man: Vector2, fits: Callable) -> Vector2:
	var best: Vector2 = Vector2.INF
	var cost: float = INF
	for i: int in range(-roundi(REACH.x / STEP_M), roundi(REACH.x / STEP_M) + 1):
		for k: int in range(-roundi(REACH.y / STEP_M), roundi(REACH.y / STEP_M) + 1):
			var c: float = absf(i) + 3.0 * absf(k)
			var at: Vector2 = want + (head * i + head.orthogonal() * k) * STEP_M
			if c < cost and not _in_hull(man - at, head) and fits.call(at, head):
				best = at
				cost = c
	return best


## The strip between sidewalk and lane, where the city's own kerb cars stand: nothing but
## kerb-side asphalt under it and the lane along one side (not a corner).
func _at_kerb(at: Vector2, head: Vector2) -> bool:
	if not _clear_of_cars(at) or not _on(at, head, KERB_HALF, [SimConst.C_PARK]):
		return false
	var side: Vector2 = head.orthogonal() * (KERB_HALF.y + 0.5)
	for way: Vector2 in [side, -side]:
		if _on(at + way, head, Vector2(KERB_HALF.x, 0.4), [SimConst.C_LANE]):
			return true
	return false


func _stands(at: Vector2, head: Vector2, road: bool) -> bool:
	var codes: Array[int] = [SimConst.C_LANE, SimConst.C_PARK]
	if not road:
		codes.append(SimConst.C_WALK)
	if not _clear_of_cars(at) or not _on(at, head, HALF, codes):
		return false
	var half: Vector2 = (head * HALF.x).abs() + (head.orthogonal() * HALF.y).abs()
	for x: int in range(floori(at.x - half.x), ceili(at.x + half.x)):
		for y: int in range(floori(at.y + half.y), ceili(at.y + half.y + ROOF_M)):
			if _sim.cell_at(x + 0.5, y + 0.5) == SimConst.C_BUILD:
				return false
	return true


func _clear_of_cars(at: Vector2) -> bool:
	for car: Vector2 in _cars:
		if _near(at, car, GAP_M):
			return false
	return true


## Every 1 m cell under a box of half size `size` (along `head`, across it) is one of `codes`.
func _on(at: Vector2, head: Vector2, size: Vector2, codes: Array[int]) -> bool:
	var half: Vector2 = (head * size.x).abs() + (head.orthogonal() * size.y).abs()
	for y: int in range(floori(at.y - half.y), ceili(at.y + half.y)):
		for x: int in range(floori(at.x - half.x), ceili(at.x + half.x)):
			if not _sim.cell_at(x + 0.5, y + 0.5) in codes:
				return false
	return true


static func _in_hull(d: Vector2, head: Vector2) -> bool:
	return absf(d.dot(head)) < HALF.x and absf(d.dot(head.orthogonal())) < HALF.y


static func _clear_of(points: PackedFloat64Array, at: Vector2) -> bool:
	for k: int in range(0, points.size() - 1, 2):
		if _near(at, Vector2(points[k], points[k + 1]), GAP_M):
			return false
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
