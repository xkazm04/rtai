class_name VehiclePursuit
extends RefCounted
## Night n39 (sim, only under CarsN39.on()): police cars that hunt the car Rivet drives. From
## wanted level FROM_LEVEL, while he drives, up to MAX_CARS cruisers join one by one on the trail
## he drove, SPAWN_BACK_M behind him (out of view), EPISODE_CARS a wanted episode at the most.
## The first is the tail, the second the flank (VehiclePursuitDrive: follow, PIT, pass and box,
## pin). A cruiser that has him in sight (SIGHT_M, no wall between) keeps the wanted level alive
## (`sees`: the city's heat asks). One whose nose takes STALL_DV m/s in a tick (he brake-checked
## it, or it met a wall) stalls STALL_TICKS. When he is pinned, or out of the car, the cruisers
## stop and their crews get out (VehiclePursuitCrew); with the heat gone they brake where they
## are; one left DROP_M behind is taken off the street. They are service cars: they crash, burn
## on the fuse and blow like any other. The sim's own dispatch is untouched.

const FROM_LEVEL: int = 2
const MAX_CARS: int = 2
const EPISODE_CARS: Array[int] = [0, 0, 4, 6]
const ART: int = 8
const KIND: StringName = &"police_cruiser"
const TRAIL_STEP_M: float = 4.0
const TRAIL_CAP: int = 48
const SPAWN_BACK_M: float = 44.0
const SPAWN_GAP_TICKS: int = 300
const SPAWN_MPS: float = 14.0
const DROP_M: float = 110.0
const SIGHT_M: float = 45.0
const SIGHT_STEP_M: float = 2.5
const STALL_DV: float = 4.5
const STALL_TICKS: int = 110

var level: int = 0
## The hunting cruisers' car ids (the first is the tail), and the trail index each heads for
## (absolute: dropped + array index). A car in `cursor` is a hunting cruiser.
var cars: Array[int] = []
var cursor: Dictionary[int, int] = {}
var trail: PackedVector2Array = PackedVector2Array()
var dropped: int = 0
var tick: int = 0
## Ticks the driven car has stood (under 1 m/s), and whether a cruiser sees Rivet this tick.
var still: int = 0
var sees: bool = false
var drive_by: VehiclePursuitDrive = VehiclePursuitDrive.new()
var crew: VehiclePursuitCrew = VehiclePursuitCrew.new()
var head_in: VehiclePursuitHeadIn = VehiclePursuitHeadIn.new()  # d40: the flank from a side street
## n45 (--cruiser-loose-n45): the way out of what a cruiser has driven into (null: off).
var way_back: VehiclePursuitBack = VehiclePursuitBack.fitted()
## n45 (--chase-bites-n45): the pack's plan: cut him off, lead him, stop round him (null: off).
var plan: VehiclePursuitPlan = VehiclePursuitPlan.fitted()
## n45 (--they-come-n45): they drive on to him when he is on foot (null: off).
var on_foot: VehiclePursuitFoot = VehiclePursuitFoot.fitted()
## The tick each stalled cruiser runs again.
var stall_until: Dictionary[int, int] = {}
## Cruisers sent and stalls so far (evidence and tests).
var sent: int = 0
var stalls: int = 0
var _episode: int = 0
var _next_spawn: int = 0
var _was_vf: Dictionary[int, float] = {}


func _init(events: EventBus) -> void:
	@warning_ignore("return_value_discarded")
	events.wanted_changed.connect(_on_level)


## After the cars stepped: lays the trail, reads the cruisers, lets crews out, sends the next.
func track(svc: VehicleService) -> void:
	tick += 1
	var p: VehicleBody = svc.driving
	still = still + 1 if p != null and p.speed() < 1.0 else 0
	if p != null and (trail.is_empty() or trail[-1].distance_to(p.pos) >= TRAIL_STEP_M):
		@warning_ignore("return_value_discarded")
		trail.append(p.pos)
		if trail.size() > TRAIL_CAP:
			trail.remove_at(0)
			dropped += 1
	var rivet: Vector2 = p.pos if p != null else svc.world.player_pos()
	sees = false
	for k: int in range(cars.size() - 1, -1, -1):
		var b: VehicleBody = body(svc, cars[k])
		var far: bool = b != null and b.pos.distance_to(rivet) > DROP_M
		if b == null or b.state == VehicleBody.State.WRECK or far:
			if far:
				svc.cars.erase(b)
			retire(cars[k])
			continue
		_read(b, svc, rivet)
	if p != null:
		_episode -= head_in.step(self, svc, p)
	if on_foot != null:
		on_foot.step(self, svc)
	if level >= FROM_LEVEL or (p == null and on_foot != null and level > 0):
		crew.step(self, svc, rivet)
	if plan != null:
		plan.step(self, svc)
	var pack: int = cars.size() + crew.holding(svc, rivet)
	var room: bool = pack < MAX_CARS and _episode < EPISODE_CARS[mini(level, 3)]
	if p != null and level >= FROM_LEVEL and room and tick >= _next_spawn:
		_send(svc, p)


## The stick for `b` this tick when it is a hunting cruiser (true), else nothing (false).
func drive(b: VehicleBody, svc: VehicleService) -> bool:
	if not cursor.has(b.id) or b.state == VehicleBody.State.WRECK:
		return false
	var p: VehicleBody = svc.driving
	var d: VehiclePursuitDrive = drive_by
	d.throttle = 0.0
	d.steer = 0.0
	if p == null and on_foot != null:
		on_foot.steer(d, self, b, svc)
		return true
	d.handbrake = p == null or level < FROM_LEVEL or stalled(b.id)
	if not d.handbrake:
		var flank: bool = cars.find(b.id) > 0
		var role: VehiclePursuitDrive.Role = (
			VehiclePursuitDrive.Role.FLANK if flank else VehiclePursuitDrive.Role.TAIL
		)
		if plan == null or not plan.steer(d, self, b, p, svc):
			d.stick(self, b, p, role, svc)
		if way_back != null:
			way_back.steer(d, b, p, svc)
	return true


func stalled(id: int) -> bool:
	return tick < stall_until.get(id, 0)


## The trail index past its end (a cruiser beside him follows no trail).
func trail_end() -> int:
	return dropped + trail.size()


## Cruiser `id` hunts no more (wrecked, dropped, or parked with its crew out).
func retire(id: int) -> void:
	cars.erase(id)
	@warning_ignore("return_value_discarded")
	cursor.erase(id)
	fresh(id)


## What the pack knew of cruiser `id` (its stall, its strikes, its way round something) is over.
func fresh(id: int) -> void:
	@warning_ignore("return_value_discarded")
	stall_until.erase(id)
	@warning_ignore("return_value_discarded")
	_was_vf.erase(id)
	drive_by.forget(id)
	crew.forget(id)
	head_in.forget(id)
	if way_back != null:
		way_back.forget(id)
	if plan != null:
		plan.forget(id)
	if on_foot != null:
		on_foot.forget(id)


static func body(svc: VehicleService, id: int) -> VehicleBody:
	for b: VehicleBody in svc.cars:
		if b.id == id:
			return b
	return null


func write_state(out: StreamPeerBuffer) -> void:
	var counts: Array[int] = [level, tick, _next_spawn, dropped, trail.size(), still, stalls]
	counts.append(_episode)
	for n: int in counts:
		out.put_32(n)
	out.put_32(drive_by.pits)
	crew.write_state(out)
	out.put_8(1 if sees else 0)
	for id: int in cars:
		out.put_32(id)
		out.put_32(cursor[id])
		var until: int = stall_until.get(id, 0)
		out.put_32(until)
	if CarsN40.on():
		head_in.write_state(out)
	if way_back != null:
		way_back.write_state(out)
	if plan != null:
		plan.write_state(out)
	if on_foot != null:
		on_foot.write_state(out)


## One cruiser after its step: a nose hit stalls it; a clear line to Rivet is a sighting.
func _read(b: VehicleBody, svc: VehicleService, rivet: Vector2) -> void:
	var vf: float = b.vel.dot(b.head)
	if _was_vf.get(b.id, vf) - vf >= STALL_DV and not stalled(b.id) and b.fire_t < 0.0:
		stall_until[b.id] = tick + STALL_TICKS
		stalls += 1
	_was_vf[b.id] = vf
	if sees or stalled(b.id):
		return
	sees = b.pos.distance_to(rivet) <= SIGHT_M and clear(svc, b.pos, rivet)


## No solid cell on the line from `a` to `b` (sampled every SIGHT_STEP_M, the ends left out).
static func clear(svc: VehicleService, a: Vector2, b: Vector2) -> bool:
	var to: Vector2 = b - a
	var d: float = to.length()
	var s: float = 3.0
	while s < d - 2.0:
		var q: Vector2 = a + to * (s / d)
		if svc.world.solid(q.x, q.y):
			return false
		s += SIGHT_STEP_M
	return true


func _send(svc: VehicleService, p: VehicleBody) -> void:
	var ahead: int = head_in.send(self, svc, p)
	if ahead != VehiclePursuitHeadIn.PASS:
		if ahead >= 0:
			_join(ahead, trail_end())
		return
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
	_join(b.id, dropped + back + 1)


## A police car of the street hunts too (n45, VehiclePursuitFoot).
func join(id: int) -> void:
	_join(id, trail_end())


func _join(id: int, at: int) -> void:
	cars.append(id)
	cursor[id] = at
	sent += 1
	_episode += 1
	_next_spawn = tick + SPAWN_GAP_TICKS


func _on_level(l: int) -> void:
	level = l
	if l == 0:
		_episode = 0
