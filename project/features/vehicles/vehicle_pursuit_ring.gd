class_name VehiclePursuitRing
extends RefCounted
## n45 (sim, --chase-bites-n45): the hunting cruisers stop round Rivet's car once it is slow.
## Before, both drove at the same spot before his nose, rolled past it and stood nine metres off.
## Here each takes a place of its own: across his nose, behind his tail, or beside his front when
## his nose is already against something. A cruiser drives round his flank to the front, backs up
## when it has gone too far, and stands there with the brake on. The places leave a car's width
## of play: he can back up, turn and drive out between them. No place where another car stands is
## taken, one of its own or the city's: with none free it stops ASIDE_M off. Sums, products and
## roots only: a replay reproduces it.

enum Slot { FRONT, BACK, LEFT, RIGHT, ASIDE }

## The ring starts under SLOW_MPS and is over once he is faster than GONE_MPS or AWAY_M off.
const SLOW_MPS: float = 5.0
const GONE_MPS: float = 8.0
const AWAY_M: float = 6.0
const REACH_M: float = 40.0
## Each place in his car's own frame (m ahead of him, m to his right).
const PLACE: Array[Vector2] = [
	Vector2(4.9, 0.0), Vector2(-5.4, 0.0), Vector2(2.6, -3.4), Vector2(2.6, 3.4)
]
const ROUND: Vector2 = Vector2(3.0, 3.4)
const THERE_M: float = 0.9
const AIR_M: float = 0.15  ## a place is taken when a standing car leaves less air than this
const ASIDE_M: float = 12.0  ## near enough for its crew (VehiclePursuitCrew.NEAR_M)
const THERE_FROM_M: float = 18.0  ## this near him it brakes for any car that stands
const AGAIN_TICKS: int = 15  ## it looks so often whether its place is still free
const NEARLY_M: float = 3.0
const NOSE_M: float = 2.5
const BRAKE_MPS2: float = 7.0
const FASTEST_MPS: float = 20.0
const CLOSE_M: float = 8.0
const BACK_MPS: float = 4.5
const BACK_FROM_M: float = 12.0
const REST_MPS: float = 0.5
const REST_TICKS: int = 40
const REST_M: float = 8.0

var at: Vector2 = Vector2.INF  ## where he is held (INF: no ring)
var _slot: Dictionary[int, int] = {}
var _rest: Dictionary[int, int] = {}
var _tick: int = 0


## Once a tick: whether there is a ring round `p`.
func step(p: VehicleBody) -> void:
	_tick += 1
	if p == null or p.speed() > GONE_MPS or (at != Vector2.INF and p.pos.distance_to(at) > AWAY_M):
		at = Vector2.INF
		_slot.clear()
		_rest.clear()
	elif at == Vector2.INF and p.speed() < SLOW_MPS:
		at = p.pos


## The stick in `d` for cruiser `b` on its way to its place round `p`; false: not its business
## yet.
func steer(d: VehiclePursuitDrive, b: VehicleBody, p: VehicleBody, svc: VehicleService) -> bool:
	var gap: float = b.pos.distance_to(p.pos)
	if at == Vector2.INF or gap > REACH_M:
		return false
	if not _slot.has(b.id):
		if gap > REST_M and not VehiclePursuitSense.open_to(svc, b.pos, p.pos):
			return false
		_slot[b.id] = _choose(b, p, svc)
	elif _tick % AGAIN_TICKS == 0 and _lost(b, p, svc):
		_slot[b.id] = _choose(b, p, svc)
	var goal: Vector2 = _goal(_slot[b.id], b, p)
	var to: Vector2 = goal - b.pos
	_rest[b.id] = _rest.get(b.id, 0) + 1 if b.speed() < REST_MPS and gap < REST_M else 0
	d.wants = b.pos.direction_to(goal)
	if to.length() < THERE_M or _rest[b.id] >= REST_TICKS:
		d.throttle = 0.0
		d.steer = 0.0
		d.handbrake = true
		return true
	_drive(d, b, to)
	if to.length() > CLOSE_M and d.throttle > 0.0:  # round what stands on the way there
		var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(d.steer, d.throttle))
		d.steer = stick.x
		d.throttle = stick.y
	return true


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_slot.erase(id)
	@warning_ignore("return_value_discarded")
	_rest.erase(id)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_8(0 if at == Vector2.INF else 1)
	for id: int in _slot:
		out.put_32(id)
		out.put_8(_slot[id])
		var rests: int = _rest.get(id, 0)
		out.put_32(rests)


## The first place nobody has: before his nose while there is road before it, else behind him; at
## his front on its own side when a car stands before his nose already.
func _choose(b: VehicleBody, p: VehicleBody, svc: VehicleService) -> int:
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	var side: int = Slot.RIGHT if (b.pos - p.pos).dot(right) >= 0.0 else Slot.LEFT
	var other: int = Slot.LEFT if side == Slot.RIGHT else Slot.RIGHT
	var order: Array[int] = [Slot.FRONT, Slot.BACK, side, other]
	if VehiclePursuitSense.open_m(p, svc, 0.0, NOSE_M * 2.0) < NOSE_M:
		order = [Slot.BACK, side, other]
	elif _stood_on(b, p, Slot.FRONT, svc):
		order = [side, Slot.BACK, other]
	for s: int in order:
		var q: Vector2 = _place(p, PLACE[s])
		if not svc.world.solid(q.x, q.y) and not _taken(b, p, s, svc):
			return s
	return Slot.ASIDE


## The place of `b` is no longer free, and it is not in it yet; or it has none and looks again.
func _lost(b: VehicleBody, p: VehicleBody, svc: VehicleService) -> bool:
	var s: int = _slot[b.id]
	if s == Slot.ASIDE:
		return true
	return b.pos.distance_to(_place(p, PLACE[s])) > NEARLY_M and _taken(b, p, s, svc)


func _taken(b: VehicleBody, p: VehicleBody, slot: int, svc: VehicleService) -> bool:
	for id: int in _slot:
		if id != b.id and _slot[id] == slot:
			return true
	return _stood_on(b, p, slot, svc)


## A car stands where `b` would stand in `slot`: one of the pack, a car left there, the city's.
static func _stood_on(b: VehicleBody, p: VehicleBody, slot: int, svc: VehicleService) -> bool:
	var q: Vector2 = _place(p, PLACE[slot])
	for o: VehicleBody in svc.cars:
		var stands: bool = o != b and o != p and o.speed() < 1.0
		if stands and VehiclePursuitRoom.air(q, p.head, o.pos, o.head) < AIR_M:
			return true
	var recs: PackedFloat64Array = svc.world.cars_near(q, REST_M)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var spot: Vector2 = Vector2(recs[r + 2], recs[r + 3])
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		if recs[r + 6] < 1.0 and VehiclePursuitRoom.air(q, p.head, spot, head) < AIR_M:
			return true
	return false


## The place itself, or first a point beside him for one that has to get round him to his front.
static func _goal(slot: int, b: VehicleBody, p: VehicleBody) -> Vector2:
	var rel: Vector2 = b.pos - p.pos
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	var side: float = 1.0 if rel.dot(right) >= 0.0 else -1.0
	if slot == Slot.ASIDE:
		return b.pos if rel.length() <= ASIDE_M else p.pos + rel.normalized() * ASIDE_M
	if slot == Slot.FRONT and rel.dot(p.head) < ROUND.x - 1.5:
		return _place(p, Vector2(ROUND.x, ROUND.y * side))
	if slot == Slot.BACK and rel.dot(p.head) > -ROUND.x:
		return _place(p, Vector2(-ROUND.x - 1.5, ROUND.y * side))
	return _place(p, PLACE[slot])


static func _place(p: VehicleBody, off: Vector2) -> Vector2:
	return p.pos + p.head * off.x + Vector2(-p.head.y, p.head.x) * off.y


## To the point `to` from it, as fast as it can still stop for; in reverse when it lies behind.
static func _drive(d: VehiclePursuitDrive, b: VehicleBody, to: Vector2) -> void:
	var dist: float = to.length()
	var way: Vector2 = to / maxf(dist, 0.01)
	var vf: float = b.vel.dot(b.head)
	var want: float = minf(sqrt(2.0 * BRAKE_MPS2 * dist), FASTEST_MPS)
	d.handbrake = false
	if b.head.dot(way) < 0.0 and dist < BACK_FROM_M:
		d.steer = clampf(b.head.cross(way) * 3.0, -1.0, 1.0)
		d.throttle = clampf((-minf(want, BACK_MPS) - vf) * 0.6, -1.0, 1.0)
		return
	var turn: float = b.head.cross(way)
	d.steer = clampf(turn * 3.0, -1.0, 1.0)
	if b.head.dot(way) < 0.0:
		d.steer = 1.0 if turn >= 0.0 else -1.0
	d.throttle = clampf((want - vf) * 0.6, -1.0, 1.0)
