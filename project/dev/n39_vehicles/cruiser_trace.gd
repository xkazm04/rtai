class_name CarCruiserTrace
extends RefCounted
## Night n40 vehicles (dev): what a hunting cruiser was doing in the RING_TICKS before it lost
## LOSS_HP or more on its own. Every SAMPLE ticks it keeps, per cruiser: second, x, y, forward
## m/s, slip degrees, spin, the gap to Rivet and how far its trail target is (-1 = off the trail),
## and the solid 1 m cells (#) ahead of where it was 4 samples before the loss, rows along its
## heading, 4 m each side. A loss copies the ring into `events` (first EVENTS_CAP).

const RING_TICKS: int = 60
const SAMPLE: int = 3
const LOSS_HP: float = 4.0
const EVENTS_CAP: int = 12

var events: Array[Dictionary] = []
var _ring: Dictionary[int, Array] = {}
var _hp: Dictionary[int, float] = {}


func observe(tick: int, svc: VehicleService, car: VehicleBody) -> void:
	if svc.night == null:
		return
	var pu: VehiclePursuit = svc.night.pursuit
	for b: VehicleBody in svc.cars:
		if not pu.cursor.has(b.id):
			continue
		var ring: Array = _ring.get(b.id, [])
		if tick % SAMPLE == 0:
			ring.append(_row(tick, b, pu, car))
			if ring.size() > RING_TICKS / SAMPLE:
				ring.pop_front()
		_ring[b.id] = ring
		var lost: float = b.hp_lost - _hp.get(b.id, b.hp_lost)
		_hp[b.id] = b.hp_lost
		if lost >= LOSS_HP and events.size() < EVENTS_CAP:
			var at: Array = _row(tick, b, pu, car)
			var ev: Dictionary = {"id": b.id, "hp": snappedf(lost, 0.1), "at": at}
			ev["before"] = ring.duplicate()
			var from: Array = ring[ring.size() - 4] if ring.size() >= 4 else at
			ev["cells"] = _cells(svc, b, from)
			events.append(ev)


func _row(tick: int, b: VehicleBody, pu: VehiclePursuit, car: VehicleBody) -> Array:
	var vf: float = b.vel.dot(b.head)
	var gap: float = b.pos.distance_to(car.pos) if car != null else -1.0
	var i: int = pu.cursor.get(b.id, 0) - pu.dropped
	var target: float = -1.0
	if i >= 0 and i < pu.trail.size():
		target = b.pos.distance_to(pu.trail[i])
	return [
		snappedf(tick * SimClock.TICK_DT, 0.05),
		roundi(b.pos.x),
		roundi(b.pos.y),
		snappedf(vf, 0.1),
		snappedf(b.slip_angle_deg(), 1.0),
		snappedf(b.spin, 0.1),
		snappedf(gap, 0.1),
		snappedf(target, 0.1),
	]


## The solid cells in front of where it was 4 samples earlier, rows along its heading.
func _cells(svc: VehicleService, b: VehicleBody, row: Array) -> Array:
	var rx: float = row[1]
	var ry: float = row[2]
	var at: Vector2 = Vector2(rx, ry)
	var out: Array = []
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	for f: int in range(0, 14):
		var line: String = ""
		for s: int in range(-4, 5):
			var q: Vector2 = at + b.head * f + right * s
			line += "#" if svc.world.solid(q.x, q.y) else "."
		out.append(line)
	return out
