class_name StreetCarSlip
extends RefCounted
## Part of --street-wrecks-n45: an officer whose way leads straight into a car does not walk on the
## spot at it. A man who circles Rivet has no route, only a direction, and against a car's flat end
## nothing carried him aside (one stood there for 13 s). After WAIT_TICKS of going nowhere he walks
## along the hull at his own pace to the nearer corner that has room, and on from there as before.

const WAIT_TICKS: int = 10
const TOUCH_M: float = 0.06
## Going into the hull: this share of his speed.
const INTO: float = 0.4
## Going nowhere: less than this share of the way he wants.
const HELD: float = 0.25
const LEAST_MPS: float = 0.5
const CORNER_M: float = 0.1

## Fighter id -> ticks held, the way round he has chosen (1 or -1), where he stood.
var _held: Dictionary[int, int] = {}
var _side: Dictionary[int, float] = {}
var _was: Dictionary[int, Vector2] = {}


## After the bodies and the cars have moved. `hulls`: the cars on the ground.
func step(arena: CombatArena, hulls: Array[VehicleBody]) -> void:
	var was: Dictionary[int, Vector2] = _was
	_was = {}
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if mind == null or h.brain_owned or not h.alive():
			continue
		var free: bool = arena.tick >= mind.stun_until and mind.agent.vel.length() > LEAST_MPS
		var hull: VehicleBody = _into(h, mind.agent.vel, hulls) if free else null
		if hull == null:
			_forget(h.id)
		else:
			var from: Vector2 = was.get(h.id, Vector2.INF)
			_press(arena, h, mind.agent, hull, from)
		_was[h.id] = h.pos
	for id: int in _held.keys():
		if not _was.has(id):
			_forget(id)


func _press(arena: CombatArena, h: Fighter, e: EnemyAgent, hull: VehicleBody, was: Vector2) -> void:
	var stride: float = e.vel.length() * SimClock.TICK_DT
	if not _side.has(h.id):
		var stands: bool = h.pos.distance_to(was) < stride * HELD
		var ticks: int = _held.get(h.id, 0)
		_held[h.id] = ticks + 1 if stands else 0
		if _held[h.id] < WAIT_TICKS:
			return
		_side[h.id] = _way_round(arena, h, hull)
	var along: Vector2 = _normal(h.pos, hull).orthogonal() * _side[h.id]
	h.pos = _kept(arena, h.pos + along * stride, h.radius_m)
	e.pos = h.pos


func _forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_held.erase(id)
	@warning_ignore("return_value_discarded")
	_side.erase(id)


## The hull he touches and walks into (null: none).
static func _into(h: Fighter, vel: Vector2, hulls: Array[VehicleBody]) -> VehicleBody:
	for b: VehicleBody in hulls:
		if b.pos.distance_to(h.pos) > VehicleCover.HALF.x + VehicleCover.HALF.y + h.radius_m:
			continue
		var gap: float = h.pos.distance_to(_near(h.pos, b))
		if gap < h.radius_m + TOUCH_M and vel.normalized().dot(-_normal(h.pos, b)) > INTO:
			return b
	return null


## 1 or -1: along the hull to the nearer corner a man has room to come round; 0 = neither has.
static func _way_round(arena: CombatArena, h: Fighter, b: VehicleBody) -> float:
	var out: Vector2 = _normal(h.pos, b)
	var best: float = 0.0
	var least: float = INF
	for side: float in [1.0, -1.0]:
		var along: Vector2 = out.orthogonal() * side
		var half: Vector2 = VehicleCover.HALF
		var reach: float = absf(along.dot(b.head)) * half.x
		reach += absf(along.dot(b.head.orthogonal())) * half.y
		var way: float = reach - (h.pos - b.pos).dot(along) + h.radius_m + CORNER_M
		var end: Vector2 = h.pos + along * way
		if way < least and _kept(arena, end, h.radius_m).distance_to(end) < CORNER_M:
			best = side
			least = way
	return best


## `at` on the squad's floor and out of every solid.
static func _kept(arena: CombatArena, at: Vector2, radius: float) -> Vector2:
	var floor_m: Rect2 = arena.squad_ai.pit.bounds
	return arena.walls.push_out(at, radius).clamp(floor_m.position, floor_m.end)


static func _near(p: Vector2, b: VehicleBody) -> Vector2:
	var frame: Transform2D = Transform2D(b.head, b.head.orthogonal(), b.pos)
	return frame * (frame.affine_inverse() * p).clamp(-VehicleCover.HALF, VehicleCover.HALF)


static func _normal(p: Vector2, b: VehicleBody) -> Vector2:
	return _near(p, b).direction_to(p)


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in _held:
		out.put_32(id)
		out.put_32(_held[id])
		var side: float = _side.get(id, 0.0)
		out.put_8(int(side))
