class_name VehiclePursuitFoot
extends RefCounted
## n45 (sim, --they-come-n45, free roam only): who is wanted on foot is come for. Before, every
## hunting car pulled its handbrake the moment Rivet was out of his car, and a crew got out only
## within 40 m of him: a car farther off neither came nor sent anybody. Here it drives on by the
## road (VehiclePursuitWay) to where the police last knew him to be, brakes STOP_M short of him and
## its crew gets out there; one that cannot get through lets them out where it is. A street police
## car that passes and sees him joins while no crew is with him, within the pack's own numbers.
## They know the place where he got out, and from then on only what one of them sees.

const FLAG: String = "--they-come-n45"
const FROM_LEVEL: int = 1
const NEAR_M: float = 16.0  ## it is there: this near with nothing solid between, or
const SLOW_M: float = 26.0  ## a car this slow already stays where it is from here on
const SLOW_MPS: float = 4.0
const STOP_M: float = 10.0  ## this much road left
const MPS: float = 17.0  ## the city's own police cars drive so on a call
const BEND_MPS: float = 7.0
const BRAKE_MPS2: float = 7.0
const MOVED_M: float = 6.0  ## he is elsewhere: a new way
const AGAIN_TICKS: int = 150
const STANDS_MPS: float = 0.5
const STUCK_TICKS: int = 60  ## it stands so long within a crew's reach: they get out
const STUCK_FAR_TICKS: int = 210  ## or so long far from him (a queue, a thing it drove into)
const WALK_M: float = 70.0  ## from further off no crew sets out on foot
const SEES_M: float = 25.0  ## a street police car that passes him
const PASS_MPS: float = 3.0
const LOOK_TICKS: int = 6
const CELLS: int = 80  ## of a road search a tick, over all cars: under a millisecond

## Where the police saw him last (INF: he drives), and that as a car's body, for the pack's rules
## that ask how near one is.
var known: Vector2 = Vector2.INF
var mark: VehicleBody = null
## Where the street's officers see him this tick (INF: they do not).
var told: Callable = Callable()
## Street cars that stopped for him (evidence).
var joined: int = 0
var _way: Dictionary[int, PackedVector2Array] = {}
var _to: Dictionary[int, Vector2] = {}
var _asked: Dictionary[int, VehiclePursuitWay] = {}  ## searches that run, one at a time
var _until: Dictionary[int, int] = {}
var _stood: Dictionary[int, int] = {}
var _there: Dictionary[int, bool] = {}


static func fitted() -> VehiclePursuitFoot:
	return VehiclePursuitFoot.new() if LaunchArgs.on(FLAG) else null


## Once a tick, after the cruisers were read (`pu.sees`) and before the crews.
func step(pu: VehiclePursuit, svc: VehicleService) -> void:
	if svc.driving != null:
		known = Vector2.INF
		_there.clear()
		_asked.clear()
		return
	var him: Vector2 = svc.world.player_pos()
	var seen: Vector2 = told.call() if told.is_valid() else Vector2.INF
	if known == Vector2.INF or pu.sees or seen != Vector2.INF:
		known = him
	for id: int in _asked:  # the first only: the next waits its turn
		_asked[id].go(CELLS)
		break
	mark = VehicleBody.new(0, svc.profiles[VehiclePursuit.KIND], known, Vector2.RIGHT)
	if pu.level >= FROM_LEVEL and pu.tick % LOOK_TICKS == 0:
		_passing(pu, svc, him)


## The crew of `b` may get out once it stands: beside him, as before, or where it could get to.
func lets_out(b: VehicleBody) -> bool:
	return b.pos.distance_to(known) <= (WALK_M if _there.has(b.id) else NEAR_M)


## The stick in `d` for cruiser `b` while Rivet is on foot.
func steer(d: VehiclePursuitDrive, pu: VehiclePursuit, b: VehicleBody, svc: VehicleService) -> void:
	d.handbrake = true
	if known == Vector2.INF or pu.level < FROM_LEVEL or pu.stalled(b.id) or b.fire_t >= 0.0:
		return
	if not _there.has(b.id) and not _close(b, svc):
		_plan(pu, b, svc)
		if not _way.has(b.id):  # it does not know the way yet: it rolls on
			d.handbrake = false
			return
	if _there.has(b.id) or _close(b, svc) or _way[b.id].is_empty() or _arrived(b):
		_there[b.id] = true
		_halt(d, b)
		return
	_drive(d, b, minf(MPS, VehiclePursuitGap.most_mps(b, pu, svc, known, BRAKE_MPS2)))
	d.throttle = VehiclePursuitGap.ease(b, pu, svc, d.throttle)
	var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(d.steer, d.throttle))
	d.steer = stick.x
	d.throttle = stick.y
	if pu.way_back != null:
		pu.way_back.steer(d, b, mark, svc)
	else:
		VehiclePursuitRoom.ease(d, b, svc)


func forget(id: int) -> void:
	@warning_ignore_start("return_value_discarded")
	_way.erase(id)
	_to.erase(id)
	_asked.erase(id)
	_until.erase(id)
	_stood.erase(id)
	_there.erase(id)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(joined)
	out.put_double(known.x)
	out.put_double(known.y)
	for id: int in _way:
		out.put_32(id)
		out.put_32(_way[id].size())
		var stood: int = _stood.get(id, 0)
		out.put_32(stood)


func _close(b: VehicleBody, svc: VehicleService) -> bool:
	var near: float = NEAR_M if b.speed() > SLOW_MPS else SLOW_M
	return b.pos.distance_to(known) <= near and VehiclePursuit.clear(svc, b.pos, known)


## On the brake in its lane, then it stands.
static func _halt(d: VehiclePursuitDrive, b: VehicleBody) -> void:
	d.handbrake = b.vel.dot(b.head) < 1.0
	d.throttle = 0.0 if d.handbrake else -1.0


## Keeps the way of `b` in order. While a new one is looked for it goes on by the old one.
func _plan(pu: VehiclePursuit, b: VehicleBody, svc: VehicleService) -> void:
	var old: bool = not _way.has(b.id) or pu.tick >= _until[b.id]
	if not _asked.has(b.id) and (old or _to[b.id].distance_to(known) > MOVED_M):
		var line: Array[int] = VehiclePursuitGap.in_line(pu, svc, known)
		_asked[b.id] = VehiclePursuitWay.ask(svc, b, known, line)
	if _asked.has(b.id) and _asked[b.id].done:
		_way[b.id] = _asked[b.id].found
		_to[b.id] = _asked[b.id].to
		_until[b.id] = pu.tick + AGAIN_TICKS
		@warning_ignore("return_value_discarded")
		_asked.erase(b.id)
	if not _way.has(b.id):
		return
	var way: PackedVector2Array = _way[b.id]
	while way.size() > 1 and VehiclePursuitWay.passed(b, way):
		way.remove_at(0)
	_way[b.id] = way


## It is at the end of its way, or gets no further on it.
func _arrived(b: VehicleBody) -> bool:
	var left: float = VehiclePursuitWay.left(b, _way[b.id])
	_stood[b.id] = _stood.get(b.id, 0) + 1 if b.speed() < STANDS_MPS else 0
	var far: bool = b.pos.distance_to(known) > VehiclePursuitCrew.FOOT_M
	return left <= STOP_M or _stood[b.id] >= (STUCK_FAR_TICKS if far else STUCK_TICKS)


## Down its way: slow for the next bend and for the place it stops at.
func _drive(d: VehiclePursuitDrive, b: VehicleBody, most: float) -> void:
	var way: PackedVector2Array = _way[b.id]
	var vf: float = b.vel.dot(b.head)
	var aim: Vector2 = way[mini(roundi(clampf(vf * 0.1, 0.0, 2.0)), way.size() - 1)]
	d.wants = b.pos.direction_to(aim)
	var turn: float = b.head.cross(d.wants)
	d.steer = clampf(turn * 3.0, -1.0, 1.0)
	if b.head.dot(d.wants) < 0.0:
		d.steer = 1.0 if turn >= 0.0 else -1.0
	most = minf(
		most, sqrt(2.0 * BRAKE_MPS2 * maxf(VehiclePursuitWay.left(b, way) - STOP_M, 0.0)) + 1.0
	)
	most = minf(
		most, sqrt(BEND_MPS * BEND_MPS + 2.0 * BRAKE_MPS2 * VehiclePursuitWay.to_bend(b, way))
	)
	d.throttle = clampf((most - vf) * 0.6, -1.0, 1.0)
	d.handbrake = false


## A police car of the street that drives past him and sees him: it is the next of the pack.
func _passing(pu: VehiclePursuit, svc: VehicleService, him: Vector2) -> void:
	var most: int = VehiclePursuit.MAX_CARS if pu.level >= VehiclePursuit.FROM_LEVEL else 1
	if pu.cars.size() >= most or pu.crew.holding(svc, him) > 0:
		return
	var recs: PackedFloat64Array = svc.world.cars_near(him, SEES_M)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var at: Vector2 = Vector2(recs[r + 2], recs[r + 3])
		if recs[r + 1] < 0.5 or recs[r + 6] < PASS_MPS or not VehiclePursuit.clear(svc, at, him):
			continue
		var slot: int = int(recs[r])
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		var b: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, at, head, int(recs[r + 7]))
		b.vel = head * recs[r + 6]
		b.hp_lost = svc.traffic.lost_of(slot)
		b.state = svc.rules.state_for(b.hp_lost, false)
		svc.traffic.forget(slot, svc.world)
		svc.world.take_car(slot)
		pu.join(b.id)
		joined += 1
		return
