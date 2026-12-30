class_name ChaseCleanTally
extends RefCounted
## What the police of one chase did, read off the city's snapshot each tick (ChaseCleanProbe): the
## police cars that came, those that stood for STOOD_S and more, the officers who got out at a door,
## and on request the way of some cars, a line a tenth of a second.

const STOOD_S: float = 2.0

var step_us: int = 0
var ticks: int = 0
var lines: PackedStringArray = []
var joined: PackedStringArray = []
var _watch: PackedInt32Array = []
var _cars: Dictionary[int, bool] = {}
var _stood: Dictionary[int, bool] = {}
var _out: Dictionary[int, bool] = {}
var _wait: Dictionary[int, int] = {}
var _officers: int = 0
var _cops: Dictionary[int, Vector2] = {}
var _foes: int = 0


func _init(watch: String) -> void:
	for n: String in watch.split(",", false):
		@warning_ignore("return_value_discarded")
		_watch.append(n.to_int())


func see(city: CitySystem, tick: int) -> void:
	ticks += 1
	var snap: PackedFloat64Array = city.sim.snapshot()
	var getting_out: Dictionary[int, bool] = {}
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var slot: int = int(snap[r])
		var kind: int = int(snap[r + 1])
		if kind == SimConst.K_PCAR:
			_car(snap, r, slot, tick)
		elif kind == SimConst.K_COP and int(snap[r + 2]) == SimConst.M_OUT:
			getting_out[slot] = true
			_officers += 0 if _out.has(slot) else 1
	_out = getting_out


## The service's cars on the watch list, by their id made negative (-1: the first).
func watch_own(cars: Array[VehicleBody], tick: int) -> void:
	if _watch.size() < 3 or tick < _watch[0] or tick > _watch[1]:
		return
	for b: VehicleBody in cars:
		if _watch.slice(2).has(-b.id):
			var way: Array = [tick, b.id, b.pos.x, b.pos.y, b.head.x, b.head.y, b.speed(), b.state]
			@warning_ignore("return_value_discarded")
			lines.append("%d own %d at %.2f,%.2f head %.2f,%.2f v %.2f state %d" % way)


## Every officer who changes hands (crowd to fighter), with who was where in the crowd just before:
## one who stood there already is nobody new, whatever a rule that pairs by nearness makes of it.
func hands(stage: ArenaStage, city: CitySystem, tick: int) -> void:
	var now: Dictionary[int, Vector2] = {}
	var snap: PackedFloat64Array = city.sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] < SimConst.SNAP_PROJ_BASE and int(snap[r + 1]) == SimConst.K_COP:
			now[int(snap[r])] = Vector2(snap[r + 4], snap[r + 5])
	for h: Fighter in stage.arena.hostiles.slice(_foes):
		var near: String = ""
		for slot: int in _cops:
			var d: float = _cops[slot].distance_to(h.pos)
			if d < 3.0:
				var gone: String = "taken" if not now.has(slot) else "slot used again"
				gone = gone if not now.has(slot) or now[slot].distance_to(h.pos) > 0.3 else "stays"
				near += " crowd %d %.2f m off (%s)," % [slot, d, gone]
		@warning_ignore("return_value_discarded")
		joined.append("%d %s %d at %s:%s" % [tick, h.archetype, h.id, h.pos, near])
	_foes = stage.arena.hostiles.size()
	_cops = now


func _car(snap: PackedFloat64Array, r: int, slot: int, tick: int) -> void:
	_cars[slot] = true
	_wait[slot] = _wait.get(slot, 0) + 1 if snap[r + 8] < 0.3 else 0
	if _wait[slot] * SimClock.TICK_DT >= STOOD_S:
		_stood[slot] = true
	if _watch.size() < 3 or tick < _watch[0] or tick > _watch[1] or tick % 6 != 0:
		return
	if _watch.slice(2).has(slot):
		var way: Array = [tick, slot, snap[r + 4], snap[r + 5], snap[r + 6], snap[r + 7]]
		way.append_array([snap[r + 8], snap[r + 12], snap[r + 13]])
		@warning_ignore("return_value_discarded")
		lines.append("%d car %d at %.2f,%.2f head %.2f,%.2f v %.1f dir %d next %d" % way)


func to_dict() -> Dictionary:
	return {"cars": _cars.size(), "stood": _stood.size(), "officers_out": _officers}
