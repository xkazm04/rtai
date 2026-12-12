class_name VehiclePursuit
extends RefCounted
## Night n39 (sim, only under CarsN39.on()): police cars that hunt the car Rivet drives. From
## wanted level FROM_LEVEL, while he drives, up to MAX_CARS cruisers join one by one on the trail
## he drove, SPAWN_BACK_M behind him (out of view). A cruiser follows that trail (so it never
## cuts through a block), and inside RAM_M it leaves the trail: it aims at the rear quarter of
## his car, led by his speed, and rams it (the hit spins him: VehicleContacts.pair's lever), then
## drops back for a beat before the next one; when
## he is slow it rounds his flank and stops across his nose (the pin). When Rivet gets out, or the
## heat is gone, the cruisers brake where they are; one left DROP_M behind is taken off the
## street. They are service cars: they crash, burn on the fuse and blow like any other.
## The sim's own dispatch (cars that bring officers on foot) is untouched.

const FROM_LEVEL: int = 2
const MAX_CARS: int = 2
const ART: int = 8
const KIND: StringName = &"police_cruiser"
const TRAIL_STEP_M: float = 4.0
const TRAIL_CAP: int = 48
const SPAWN_BACK_M: float = 44.0
const SPAWN_GAP_TICKS: int = 300
const SPAWN_MPS: float = 14.0
const RAM_M: float = 14.0
const PIN_MPS: float = 5.0
## The closing speed a cruiser allows itself: CLOSE_MPS at the bumper, CLOSE_PER_M more per m.
const CLOSE_MPS: float = 7.0
const CLOSE_PER_M: float = 0.35
## After a ram (the gap under TOUCH_M) a cruiser eases off for BACKOFF_TICKS: shunt, drop back,
## come again, so Rivet has a beat to answer each hit.
const TOUCH_M: float = 5.0
const BACKOFF_TICKS: int = 80
const PIN_SIDE_M: float = 2.9
const DROP_M: float = 110.0
const REACH_M: float = 5.0
## A corner on the trail: BEND_AHEAD points ahead (20 m) lying more than BEND_CROSS off the
## nose (the sine of the angle) is taken at BEND_MPS.
const BEND_AHEAD: int = 5
const BEND_CROSS: float = 0.3
const BEND_MPS: float = 9.0

var level: int = 0
## The cruisers' car ids, and the trail index each heads for (absolute: _dropped + array index).
var cars: Array[int] = []
var cursor: Dictionary[int, int] = {}
var trail: PackedVector2Array = PackedVector2Array()
## The stick of the last drive() call.
var throttle: float = 0.0
var steer: float = 0.0
var handbrake: bool = true
## Cruisers sent so far (evidence and tests).
var sent: int = 0
var _dropped: int = 0
var _tick: int = 0
var _next_spawn: int = 0
var _pilot: VehicleAutopilot = VehicleAutopilot.new()
var _entry: float = 99.0
var _hold: bool = false
var _backoff: Dictionary[int, int] = {}


func _init(events: EventBus) -> void:
	@warning_ignore("return_value_discarded")
	events.wanted_changed.connect(func(l: int) -> void: level = l)


## After the cars stepped: lays the trail, sends and drops cruisers.
func track(svc: VehicleService) -> void:
	_tick += 1
	var p: VehicleBody = svc.driving
	if p != null and (trail.is_empty() or trail[-1].distance_to(p.pos) >= TRAIL_STEP_M):
		@warning_ignore("return_value_discarded")
		trail.append(p.pos)
		if trail.size() > TRAIL_CAP:
			trail.remove_at(0)
			_dropped += 1
	for k: int in range(cars.size() - 1, -1, -1):
		var b: VehicleBody = _body(svc, cars[k])
		var far: bool = b != null and b.pos.distance_to(svc.world.player_pos()) > DROP_M
		if b == null or b.state == VehicleBody.State.WRECK or far:
			if far:
				svc.cars.erase(b)
			@warning_ignore("return_value_discarded")
			cursor.erase(cars[k])
			@warning_ignore("return_value_discarded")
			_backoff.erase(cars[k])
			cars.remove_at(k)
	if p != null and level >= FROM_LEVEL and cars.size() < MAX_CARS and _tick >= _next_spawn:
		_send(svc, p)


## The stick for `b` this tick when it is a cruiser (true), else nothing (false).
func drive(b: VehicleBody, svc: VehicleService) -> bool:
	if not cursor.has(b.id) or b.state == VehicleBody.State.WRECK:
		return false
	var p: VehicleBody = svc.driving
	throttle = 0.0
	steer = 0.0
	handbrake = p == null or level < FROM_LEVEL
	if handbrake:
		return true
	_hold = false
	_pilot.reach_m = REACH_M
	var s: Vector2 = _pilot.steer_throttle(b, _aim(b, p) - b.pos, _entry)
	steer = s.x
	throttle = s.y
	if _hold:  # across his nose: stay there
		throttle = 0.0
		handbrake = true
	if absf(steer) > 0.9 and b.vel.dot(b.head) > 15.0:
		throttle = -0.4  # a corner on the trail: slow for it
	var gap: float = b.pos.distance_to(p.pos)
	if b.speed() - p.speed() > CLOSE_MPS + gap * CLOSE_PER_M:
		throttle = -0.6  # closing too fast for the gap: a shunt, not a wreck
	if gap < TOUCH_M and p.speed() >= PIN_MPS:
		_backoff[b.id] = _tick + BACKOFF_TICKS  # it hit him: drop back before the next one
	if _tick < _backoff.get(b.id, 0):
		throttle = minf(throttle, -0.3)
	return true


## Where cruiser `b` steers: the next trail point, or inside RAM_M the rear quarter (or the nose
## of a slow car) of `p`. Sets _entry, the speed to arrive with.
func _aim(b: VehicleBody, p: VehicleBody) -> Vector2:
	_entry = 99.0
	var to: Vector2 = p.pos - b.pos
	var d: float = to.length()
	if d > RAM_M:
		var i: int = cursor[b.id] - _dropped
		while i < trail.size() and (i < 0 or trail[i].distance_to(b.pos) < REACH_M):
			i += 1
		cursor[b.id] = i + _dropped
		if i >= trail.size():
			return p.pos
		# the trail bends within BEND_AHEAD points: come down to the corner's speed first
		var far: Vector2 = trail[mini(i + BEND_AHEAD, trail.size() - 1)] - b.pos
		if far.length() > 1.0 and absf(b.head.cross(far.normalized())) > BEND_CROSS:
			_entry = BEND_MPS
		return trail[i]
	cursor[b.id] = _dropped + trail.size()
	var side: float = 1.0 if p.head.cross(-to) >= 0.0 else -1.0
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	if p.speed() < PIN_MPS:
		# the pin: round his flank first, then across his nose, arriving stopped
		if -to.dot(p.head) < 1.0:
			_entry = 6.0
			return p.pos + p.head * 3.0 + right * side * PIN_SIDE_M
		var nose: Vector2 = p.pos + p.head * 4.6
		_entry = 0.0
		_pilot.reach_m = 1.0
		_hold = absf(to.dot(right)) < 1.2 or nose.distance_to(b.pos) < 1.8 or -to.dot(p.head) > 7.0
		return nose
	var lead: float = d / maxf(b.speed(), 8.0)
	return p.pos + p.vel * lead - p.head * 1.6 + right * side * 0.9


func _send(svc: VehicleService, p: VehicleBody) -> void:
	var back: int = trail.size() - 1 - ceili(SPAWN_BACK_M / TRAIL_STEP_M)
	if back < 0:
		return
	var at: Vector2 = trail[back]
	for o: VehicleBody in svc.cars:
		if o.pos.distance_to(at) < 6.0:
			return
	if svc.world.solid(at.x, at.y) or at.distance_to(p.pos) < SPAWN_BACK_M * 0.6:
		return
	var b: VehicleBody = svc.spawn_parked(KIND, at, trail[back + 1] - at, ART)
	b.vel = b.head * SPAWN_MPS
	cars.append(b.id)
	cursor[b.id] = _dropped + back + 1
	sent += 1
	_next_spawn = _tick + SPAWN_GAP_TICKS


static func _body(svc: VehicleService, id: int) -> VehicleBody:
	for b: VehicleBody in svc.cars:
		if b.id == id:
			return b
	return null


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(level)
	out.put_32(_tick)
	out.put_32(_next_spawn)
	out.put_32(_dropped)
	out.put_32(trail.size())
	for id: int in cars:
		out.put_32(id)
		out.put_32(cursor[id])
