class_name VehiclePursuitBack
extends RefCounted
## n45 (sim, --cruiser-loose-n45, with --car-loose-n45): a hunting cruiser that has driven into
## something backs out of it and goes round, as a driver would. Its stick knew no reverse: with its
## nose on a parked car it stood on the gas until the chase had left it behind. Here one that is on
## the gas and gets nowhere for STUCK_TICKS looks for a way out (VehicleWayOut) and takes it at
## BACK_MPS or less, straight back first where there is room, until its nose is on the open line.
## It drives some ROUND_M down that, and then the pursuit has the wheel again. Stuck again on the
## same spot, it looks for a longer open line. Not beside a car it has stopped (it stands there, and
## its crew gets out), and not through the stall after a crash. Sums, products and roots only: a
## replay reproduces it.

const FLAG: String = "--cruiser-loose-n45"
## Stuck: on the gas for STUCK_TICKS without getting STUCK_M away (pushing a car it has speed).
const STUCK_TICKS: int = 30
const STUCK_M: float = 0.6
const STOPPED_MPS: float = 0.5
const GAS: float = 0.1
const BACK_MPS: float = 4.5
const ROUND_MPS: float = 9.0
const ROUND_M: float = 7.0
const LEG_TICKS: int = 100
const ON_LINE: float = 0.985
## The open line it looks for, and how much more each time it is stuck within AGAIN_M again.
const ROOM_M: float = 10.0
const MORE_M: float = 4.0
const MOST_M: float = 22.0
const AGAIN_M: float = 8.0


class Leg:
	extends RefCounted
	var way: VehicleWayOut = null
	var from: Vector2 = Vector2.ZERO
	var ticks: int = 0
	var straight: bool = false  ## on its way straight back, before the wheel comes round
	var round_it: bool = false  ## on the open line, not yet back in the hunt


## Times a cruiser looked for a way out (evidence and tests).
var times: int = 0
## With --chase-bites-n45 it brakes for any car that stands, not for police cars alone.
var _any: bool = VehiclePursuitPlan.on()
var _stuck: Dictionary[int, int] = {}
var _at: Dictionary[int, Vector2] = {}  ## the place each last got away from
var _legs: Dictionary[int, Leg] = {}
## Where each was stuck last, and how often there (x, y, times).
var _spot: Dictionary[int, Vector3] = {}


static func on() -> bool:
	return LaunchArgs.on(FLAG) and VehicleHull.on()


static func fitted() -> VehiclePursuitBack:
	return VehiclePursuitBack.new() if on() else null


## The hunting cruisers, which meet solid ground as Rivet's car does (VehicleHull); off: none.
static func loose(svc: VehicleService) -> Array[VehicleBody]:
	var out: Array[VehicleBody] = []
	if svc.night == null or svc.night.pursuit.way_back == null:
		return out
	for b: VehicleBody in svc.cars:
		if svc.night.pursuit.cursor.has(b.id):
			out.append(b)
	return out


## Cruiser `b` of the hunt is backing out (its reversing lamps; view only).
static func reverses(pu: VehiclePursuit, b: VehicleBody) -> bool:
	if pu.way_back == null or not pu.way_back._legs.has(b.id):
		return false
	return b.vel.dot(b.head) < -GAS


## The stick in `d` for cruiser `b`, hunting `p`: its way out of something, if it stands against it,
## and never into a police car (`_any`: any car) that stands.
func steer(d: VehiclePursuitDrive, b: VehicleBody, p: VehicleBody, svc: VehicleService) -> void:
	_way(d, b, p, svc)
	VehiclePursuitRoom.ease(d, b, svc, _any)


## Takes the stick over while `b` gets out of something.
func _way(d: VehiclePursuitDrive, b: VehicleBody, p: VehicleBody, svc: VehicleService) -> void:
	if not _legs.has(b.id):
		if not _caught(d, b, p):
			return
		_look(d, b, svc)
	var leg: Leg = _legs[b.id]
	leg.ticks += 1
	var gone: float = b.pos.distance_to(leg.from)
	var stopped: bool = leg.ticks > STUCK_TICKS and b.speed() < STOPPED_MPS
	if leg.straight and gone < leg.way.back and not stopped and leg.ticks <= LEG_TICKS:
		_drive(d, b, -1.0, 0.0, BACK_MPS)
		return
	if leg.straight:
		leg.straight = false
		leg.from = b.pos
		leg.ticks = 0
		stopped = false
		gone = 0.0
	if not leg.round_it:
		var round_yet: bool = leg.way.wheel != 0.0 and b.head.dot(leg.way.line) > ON_LINE
		var there: bool = gone >= leg.way.length or (round_yet and gone > leg.way.length * 0.6)
		if not (there or stopped or leg.ticks > LEG_TICKS):
			_drive(d, b, leg.way.gear, leg.way.wheel, BACK_MPS)
			return
		leg.round_it = true
		leg.from = b.pos
		leg.ticks = 0
		stopped = false
		gone = 0.0
	if (
		not leg.way.found
		or stopped
		or gone > minf(ROUND_M, leg.way.room_m - 3.0) + leg.way.over_m
		or leg.ticks > LEG_TICKS
	):
		_drop(b.id)
		return
	_drive(d, b, 1.0, clampf(b.head.cross(leg.way.line) * 3.0, -1.0, 1.0), ROUND_MPS)


func forget(id: int) -> void:
	_drop(id)
	@warning_ignore("return_value_discarded")
	_spot.erase(id)
	@warning_ignore("return_value_discarded")
	_at.erase(id)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(times)
	for id: int in _stuck:
		out.put_32(id)
		out.put_32(_stuck[id])
		out.put_double(_at[id].x)
	for id: int in _legs:
		out.put_32(_legs[id].ticks)
		out.put_double(_legs[id].way.length)


func _drop(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_stuck.erase(id)
	@warning_ignore("return_value_discarded")
	_legs.erase(id)


## `gear` 1 or -1 at `most` m/s or less; the wheel turned so that the nose goes to `side`'s side.
static func _drive(
	d: VehiclePursuitDrive, b: VehicleBody, gear: float, side: float, most: float
) -> void:
	d.throttle = gear if b.vel.dot(b.head) * gear < most else 0.0
	d.steer = side
	d.handbrake = false


## On the gas and on the same spot, long enough.
func _caught(d: VehiclePursuitDrive, b: VehicleBody, p: VehicleBody) -> bool:
	var his: bool = p.speed() < VehiclePursuitCrew.PIN_MPS
	var by_him: bool = his and b.pos.distance_to(p.pos) <= VehiclePursuitCrew.NEAR_M
	var moved: bool = not _at.has(b.id) or b.pos.distance_to(_at[b.id]) > STUCK_M
	if by_him or d.handbrake or d.throttle < GAS or moved:
		_stuck[b.id] = 0
		_at[b.id] = b.pos
		return false
	_stuck[b.id] = _stuck.get(b.id, 0) + 1
	return _stuck[b.id] >= STUCK_TICKS


func _look(d: VehiclePursuitDrive, b: VehicleBody, svc: VehicleService) -> void:
	var was: Vector3 = _spot.get(b.id, Vector3(INF, INF, 0.0))
	var again: float = was.z + 1.0 if b.pos.distance_to(Vector2(was.x, was.y)) < AGAIN_M else 0.0
	_spot[b.id] = Vector3(b.pos.x, b.pos.y, again)
	var leg: Leg = Leg.new()
	leg.from = b.pos
	leg.way = VehicleWayOut.plan(b, svc, d.wants, minf(ROOM_M + again * MORE_M, MOST_M))
	leg.straight = leg.way.back > 0.0
	_legs[b.id] = leg
	times += 1
