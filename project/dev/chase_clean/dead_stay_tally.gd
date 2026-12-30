class_name DeadStayTally
extends RefCounted
## n45 dead-stay: who goes out of the picture while he is in it, and which officer stays inside a
## car, read off the sim and the fight each tick (ChaseCleanProbe). Whether a body the sim lets go
## is still drawn is the view's affair: DeadStayWatch counts that in a window.

## Half a second under a roof is getting out; longer is sticking.
const STICK_TICKS: int = 30
## Half a police car as it is drawn (CruiserRoom.HALF less its hand's breadth).
const HULL: Vector2 = Vector2(2.3, 0.9)
const JUMP_M: float = 1.5
const HANDOVER_M: float = 0.6


class Man:
	var at: Vector2
	var cop: bool = false
	var dead: bool = false
	var dead_at: int = -1
	var mode: int = 0


## One line a case: "<tick> <why> <who> dead <s> at <offset from the picture's middle>".
var gone: PackedStringArray = []
## Why -> how many, in the picture only.
var count: Dictionary[String, int] = {}
## One line an officer who stayed inside a car: "<tick> <who> <ticks> ...".
var stuck: PackedStringArray = []
var _crowd: Dictionary[int, Man] = {}
var _foes: Dictionary[int, Man] = {}
var _inside: Dictionary[String, Vector3i] = {}
var _names: PackedStringArray = []
var _in_what: Dictionary[String, String] = {}
## Each eighth tick inside: ticks, his mode, where he is from the middle of the car.
var _way: Dictionary[String, String] = {}
var _off: Dictionary[String, float] = {}
var _half: Vector2


func _init(half: Vector2) -> void:
	_half = half


func see(city: CitySystem, stage: ArenaStage, cars: Array[VehicleBody], tick: int) -> void:
	var boxes: Array[Vector4] = []
	_names.clear()
	for b: VehicleBody in cars:
		@warning_ignore("return_value_discarded")
		_names.append("own car %d (%.1f m/s)" % [b.id, b.speed()])
		boxes.append(Vector4(b.pos.x, b.pos.y, b.head.x, b.head.y))
	var crowd: Dictionary[int, Man] = _read(city.sim.snapshot(), boxes, tick)
	var foes: Dictionary[int, Man] = {}
	for h: Fighter in stage.arena.hostiles:
		var m: Man = Man.new()
		m.at = h.pos
		m.cop = true
		m.dead = not h.alive()
		foes[h.id] = _aged(m, _man(_foes, h.id), tick)
	for slot: int in _crowd:
		if not _same(_crowd[slot], _man(crowd, slot)) and not _taken(_crowd[slot], foes, _foes):
			_note("crowd", slot, _crowd[slot], city.focus, tick)
	for id: int in _foes:
		if not foes.has(id) and not _taken(_foes[id], crowd, _crowd):
			_note("foe", id, _foes[id], city.focus, tick)
	_crowd = crowd
	_foes = foes
	_sticks(boxes, city.focus, tick)


## Those still inside when the chase ends count too.
func close(tick: int) -> void:
	_crowd.clear()
	_foes.clear()
	_sticks([], Vector2.ZERO, tick)


func to_dict() -> Dictionary:
	return {"gone_in_picture": count, "gone": gone, "stuck": stuck}


func _read(snap: PackedFloat64Array, boxes: Array[Vector4], tick: int) -> Dictionary[int, Man]:
	var out: Dictionary[int, Man] = {}
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var kind: int = int(snap[r + 1])
		if kind in [SimConst.K_CAR, SimConst.K_PCAR]:
			@warning_ignore("return_value_discarded")
			_names.append("sim car %d (%.1f m/s)" % [int(snap[r]), snap[r + 8]])
			boxes.append(Vector4(snap[r + 4], snap[r + 5], snap[r + 6], snap[r + 7]))
			continue
		var m: Man = Man.new()
		m.at = Vector2(snap[r + 4], snap[r + 5])
		m.cop = kind == SimConst.K_COP
		m.mode = int(snap[r + 2])
		m.dead = m.mode == SimConst.M_DEAD
		out[int(snap[r])] = _aged(m, _man(_crowd, int(snap[r])), tick)
	return out


static func _man(all: Dictionary[int, Man], id: int) -> Man:
	return all[id] if all.has(id) else null


func _aged(m: Man, was: Man, tick: int) -> Man:
	if m.dead:
		m.dead_at = was.dead_at if was != null and was.dead else tick
	return m


static func _same(was: Man, now: Man) -> bool:
	if now == null or now.cop != was.cop or (was.dead and not now.dead):
		return false
	return now.at.distance_to(was.at) < JUMP_M


## He changed hands: somebody new stands where he stood.
static func _taken(m: Man, there: Dictionary[int, Man], before: Dictionary[int, Man]) -> bool:
	for id: int in there:
		if not before.has(id) and there[id].at.distance_to(m.at) < HANDOVER_M:
			return true
	return false


func _note(what: String, id: int, m: Man, focus: Vector2, tick: int) -> void:
	var off: Vector2 = m.at - focus
	if absf(off.x) > _half.x or absf(off.y) > _half.y:
		return
	var state: String = "dead" if m.dead else ("down" if m.mode == SimConst.M_DOWN else "alive")
	var why: String = "%s %s" % [what, state]
	count[why] = count.get(why, 0) + 1
	var lay: float = (tick - m.dead_at) * SimClock.TICK_DT if m.dead else 0.0
	var who: String = "officer" if m.cop else "passer-by"
	@warning_ignore("return_value_discarded")
	gone.append("%d %s %d (%s) dead %.1f s at %.1f,%.1f" % [tick, why, id, who, lay, off.x, off.y])


func _sticks(boxes: Array[Vector4], focus: Vector2, tick: int) -> void:
	var now: Dictionary[String, bool] = {}
	for slot: int in _crowd:
		_stick("crowd %d" % slot, _crowd[slot], boxes, now, Vector3(focus.x, focus.y, tick))
	for id: int in _foes:
		_stick("foe %d" % id, _foes[id], boxes, now, Vector3(focus.x, focus.y, tick))
	for key: String in _inside.keys():
		if now.has(key):
			continue
		var s: Vector3i = _inside[key]
		if s.y >= STICK_TICKS:
			var how: String = "getting out" if s.z == SimConst.M_OUT else "mode %d" % s.z
			@warning_ignore("return_value_discarded")
			stuck.append(
				(
					"%d %s %d ticks, began %s, %.0f m off, %s;%s"
					% [s.x, key, s.y, how, _off[key], _in_what[key], _way[key]]
				)
			)
		@warning_ignore("return_value_discarded")
		_inside.erase(key)


func _stick(
	key: String, m: Man, boxes: Array[Vector4], now: Dictionary[String, bool], at: Vector3
) -> void:
	if not m.cop or m.dead:
		return
	for k: int in boxes.size():
		var c: Vector4 = boxes[k]
		var x: Vector2 = Vector2(c.z, c.w)
		var d: Vector2 = m.at - Vector2(c.x, c.y)
		if absf(d.dot(x)) < HULL.x and absf(d.dot(x.orthogonal())) < HULL.y:
			var s: Vector3i = _inside.get(key, Vector3i(int(at.z), 0, m.mode))
			_inside[key] = Vector3i(s.x, s.y + 1, s.z)
			now[key] = true
			_in_what[key] = _names[k]
			if s.y % 8 == 0:
				var by: Vector2 = Vector2(d.dot(x), d.dot(x.orthogonal()))
				_way[key] = _way.get(key, "") if s.y > 0 else ""
				_way[key] += " %d:%d(%.1f,%.1f)%s" % [s.y, m.mode, by.x, by.y, _names[k].right(10)]
			_off[key] = m.at.distance_to(Vector2(at.x, at.y))
			return
