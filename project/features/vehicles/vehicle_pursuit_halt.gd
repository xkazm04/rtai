class_name VehiclePursuitHalt
extends RefCounted
## n45 (sim, --chase-bites-n45): the end of a chase by car that is no wreck. Once a crew is out
## at his standing car, its officers hold their pistols at him and do not fire (`holding`: the
## city's heat asks) for HALT_TICKS: that is his moment. One of them runs to his door meanwhile,
## so he sees it run out. Back out, turn and go, and it is over. If he is still there at the end
## of it, they pull him out: he stands on foot among them, and the fight goes on there. No draws:
## a replay reproduces it.

const HALT_TICKS: int = 160
const FETCH_FROM: int = 30  ## from here one runs to his door, as soon as one can
const LAST_CALL: int = 108  ## one is sent again if the first had to leap from the car meanwhile
const FETCH_M: float = 0.9
const ROUND_TICKS: int = 48  ## round a corner of the car first: this long before the next leg
const CORNER: Vector2 = Vector2(3.1, 1.7)
const STILL_MPS: float = 2.5
const MOVED_M: float = 3.0
const AGAIN_TICKS: int = 12  ## no room for him on any side: they try again

## Times the officers took aim at a car they had stopped, times he got away from that, arrests.
var halts: int = 0
var broke: int = 0
var arrests: int = 0
var fetched: int = 0
## True while they aim at him and hold their fire.
var holding: bool = false
var _ticks: int = 0
var _sent: bool = false
var _next: int = FETCH_FROM
var _at: Vector2 = Vector2.INF


func step(pu: VehiclePursuit, svc: VehicleService) -> void:
	var p: VehicleBody = svc.driving
	if p == null or p.fire_t >= 0.0 or p.state == VehicleBody.State.WRECK or svc.doors.car != null:
		_over()
		return
	if _ticks > 0 and p.pos.distance_to(_at) > MOVED_M:
		broke += 1
		_over()
	if _ticks == 0:
		if p.speed() >= STILL_MPS or not _crew_by(pu, svc, p):
			return
		_at = p.pos
		halts += 1
		if svc.night.fuse.one_more != null:
			svc.night.fuse.one_more.stopped(p, svc.rules.hp - p.hp_lost)
	_ticks += 1
	holding = true
	_sent = _sent and _ticks != LAST_CALL
	if not _sent and _ticks >= _next and _ticks % AGAIN_TICKS == 0:
		_fetch(svc, p)
	if _ticks >= HALT_TICKS and (_ticks - HALT_TICKS) % AGAIN_TICKS == 0:
		_pull_out(svc, p)


func write_state(out: StreamPeerBuffer) -> void:
	for n: int in [_ticks, halts, arrests]:
		out.put_32(n)


func _over() -> void:
	_ticks = 0
	_sent = false
	_next = FETCH_FROM
	holding = false
	_at = Vector2.INF


## One runs to his door, or first to a corner of the car from which the door is in sight.
func _fetch(svc: VehicleService, p: VehicleBody) -> void:
	var out: Vector2 = _way_out(svc, p)
	if out == Vector2.INF:
		return
	var spot: Vector2 = _beside(p, out)
	if svc.world.crew.fetch(svc, spot):
		_sent = true
		fetched += 1
		return
	var side: Vector2 = p.head.orthogonal()
	for k: Vector2 in [Vector2(-1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1)]:
		var q: Vector2 = p.pos + p.head * CORNER.x * k.x + side * CORNER.y * k.y
		if VehicleDoorPath.clear(svc, q, spot, 0.25) and svc.world.crew.fetch(svc, q):
			_next = _ticks + ROUND_TICKS
			return


static func _crew_by(pu: VehiclePursuit, svc: VehicleService, p: VehicleBody) -> bool:
	for id: int in pu.crew.parked:
		var c: VehicleBody = VehiclePursuit.body(svc, id)
		if c != null and c.pos.distance_to(p.pos) <= VehiclePursuitCrew.NEAR_M:
			return true
	return false


## Where he will stand: outside his own door, or at the first side that is open (INF: none is).
static func _way_out(svc: VehicleService, p: VehicleBody) -> Vector2:
	var r: float = svc.doors.radius
	var door: Vector2 = VehicleDoorPath.driver_door(p, r)
	var out: Vector2 = door + p.head.orthogonal() * svc.doors.step_out_m
	return (
		out if VehicleDoorPath.clear(svc, door, out, r) else VehicleDoorPath.clear_side(svc, p, r)
	)


## The officer's place: a step past him, at the car's side.
static func _beside(p: VehicleBody, out: Vector2) -> Vector2:
	return out + (out - p.pos).normalized() * FETCH_M


func _pull_out(svc: VehicleService, p: VehicleBody) -> void:
	var out: Vector2 = _way_out(svc, p)
	if out == Vector2.INF:
		return  # no room for him on any side: they stay where they are
	p.vel = Vector2.ZERO
	if not (svc.doors.enabled and svc.doors.begin(svc, p, p.pos, false)):
		svc.finish_exit(p, out)
	arrests += 1
