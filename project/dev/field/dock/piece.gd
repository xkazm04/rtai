class_name DockPiece08
extends RefCounted
## Pixel positions are footprint centres in a 1280 by 800 command surface.
## Runtime targets are serial numbers. Defeated units never retain each other.
enum Role { SCOUT, BREACH, MARINE, FORGE, WALL, SENTRY, TANK, TRUCK, RADIO }
const HEALTH: Array[int] = [180, 250, 91, 1350, 390, 236, 335, 219, 1710]
const RANGE: Array[int] = [226, 283, 206, 0, 0, 255, 257, 359, 0]
const POWER: Array[int] = [17, 72, 13, 0, 0, 19, 45, 37, 0]
const RELOAD: Array[int] = [35, 122, 42, 0, 0, 26, 107, 157, 0]
const PACE: Array[float] = [96., 65., 67., 0., 0., 0., 41., 50., 0.]
const RADIUS: Array[float] = [14., 16., 13., 49., 19., 26., 27., 26., 51.]
const HEIGHT: Array[float] = [50., 60., 48., 136., 97., 73., 77., 77., 139.]
var role: Role
var id: int
var at: Vector2
var hp: int
var selected: bool
var facing: int
var rest: int
var stun: int
var fire_tick: int = -200
var hurt_tick: int = -200
var dead_tick: int = -1
var last_move: int = -100
var travel: float
var aim: int = -1
var goal: Vector2
var path := PackedVector2Array()
var lane: int
var focus: int = -1
var queued: Array[Vector3] = []


func _init(serial: int, kind: Role, pos: Vector2) -> void:
	role = kind
	at = pos
	goal = pos
	id = serial
	hp = HEALTH[role]
	facing = -1 if hostile() else 1
	rest = 6 + (serial * 19) % 29


func hostile() -> bool:
	return role in [Role.MARINE, Role.TRUCK, Role.TANK, Role.RADIO]


func selectable() -> bool:
	return hp > 0 and role in [Role.SCOUT, Role.BREACH]


func mobile() -> bool:
	return PACE[role] > 0.


func artillery() -> bool:
	return role in [Role.BREACH, Role.TRUCK, Role.TANK]


func height() -> float:
	return HEIGHT[role]


func radius() -> float:
	return RADIUS[role]


func center() -> Vector2:
	return at - Vector2(0, height() * .36)


func reach(other: DockPiece08) -> float:
	return RANGE[role] + other.radius()


func reaches(other: DockPiece08) -> bool:
	return at.distance_squared_to(other.at) <= reach(other) * reach(other)


func fraction() -> float:
	return maxf(0., float(hp) / HEALTH[role])


func walk(tick: int, grid: DockLanes08) -> void:
	if path.is_empty():
		return
	# Crowd spacing may take a walker out of the centre of its A* cell.
	# Steer towards the furthest clear step to avoid backtracking.
	var node: int = mini(3, path.size() - 1)
	while node > 0 and not grid.clear_line(at, path[node]):
		node -= 1
	var before := at
	var next := at.move_toward(path[node], PACE[role] / 60.)
	if not grid.allowed(next):
		grid.order(self, goal)
		return
	at = next
	last_move = tick
	travel += before.distance_to(at)
	if absf(at.x - before.x) > .1:
		facing = 1 if at.x > before.x else -1
	if at.distance_squared_to(path[node]) < 4.:
		path = path.slice(node + 1)
	elif node > 0 and at.distance_squared_to(path[0]) > at.distance_squared_to(path[1]):
		path.remove_at(0)


## A move is satisfied at the destination cell, within a footprint when
## another robot already holds that cell. A focus order waits for a kill.
func route(s: DockFront08, point: Vector2, target: int, append: bool) -> void:
	if not append:
		queued.clear()
	elif not queued.is_empty() or not path.is_empty() or s.living(focus):
		queued.append(Vector3(point.x, point.y, target))
		return
	focus = target
	s.grid.order(self, point)


func resume_orders(s: DockFront08) -> void:
	if focus >= 0:
		if s.living(focus):
			return
	elif not path.is_empty() and at.distance_squared_to(goal) > 30. * 30.:
		return
	while not queued.is_empty():
		var order: Vector3 = queued.pop_front()
		var target := int(order.z)
		if target >= 0 and not s.living(target):
			continue
		var point := s.units[target].at if target >= 0 else Vector2(order.x, order.y)
		focus = target
		s.grid.order(self, point)
		return
