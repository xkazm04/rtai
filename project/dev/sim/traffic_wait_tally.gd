class_name TrafficWaitTally
extends RefCounted
## n45 no-standoff: how long cars stand at a junction (dev; traffic_overlap_probe --probe-waits=on
## feeds it every TrafficOverlapTally.SAMPLE_TICKS ticks). It reads the GDScript twin's own state,
## so it can say what holds a car. A wait is the time the first car of a lane stands at one junction
## before it is let in; `free` the part of it with room at its exit; `inside` the time a car that
## was let in stands before it is through.

const LONG_S: float = 20.0
const STILL_MPS: float = 0.3
const LINE_M: float = 26.0

var longest: Dictionary[String, float] = {"wait": 0.0, "free": 0.0, "inside": 0.0}
var over: Dictionary[String, int] = {"wait": 0, "free": 0, "inside": 0}
var worst: Array[String] = []
## Cars that have stood 8 s with neither a queue nor a junction before them.
var heads: Array[String] = []
## Log lines of the cars at one junction (its centre; INF = none), once a second.
var watch: Vector2 = Vector2.INF
var lines: Array[String] = []
var _s: CitySimState
var _cross: CitySimCarCross
var _r: CitySimCarRoute
var _at: Dictionary[int, Vector2] = {}
var _for: Dictionary[int, Dictionary] = {}


func _init(sim: CitySimRef) -> void:
	_s = sim._s
	_r = CitySimCarRoute.new(_s, sim._flow)
	_cross = CitySimCarCross.new(_s, sim._h, _r)


func sample(focus: Vector2, tick: int) -> void:
	var dt: float = TrafficOverlapTally.SAMPLE_TICKS * SimClock.TICK_DT
	for i: int in SimConst.CAP:
		if not _cross.is_car(i) or _s.ndir[i] < 0:
			if _s.alive[i] == 0:
				_forget(i)
			continue
		var here: Vector2 = Vector2(_s.px[i], _s.py[i])
		var j: Vector2 = Vector2(_s.jx[i], _s.jy[i])
		if _at.get(i, Vector2.INF) != j:
			_forget(i)
			_at[i] = j
			_for[i] = {"wait": 0.0, "free": 0.0, "inside": 0.0}
		if here.distance_to(focus) > CitySystem.RA or _s.v[i] > STILL_MPS:
			continue
		if (_s.flags[i] & SimConst.F_PARKED) != 0:
			continue
		if _s.stuck[i] > 8.0 and _s.stuck[i] <= 8.0 + dt and heads.size() < 30:
			heads.append("t%d %s" % [tick, line(i)])
		_r.begin(i)
		var dist: float = (j.x - here.x) * _r.ddx + (j.y - here.y) * _r.ddy
		if _s.res[i] >= 0:
			_add(i, "inside", dt, tick)
		elif dist < LINE_M and _cross._first(i, here.x, here.y, dist):
			_add(i, "wait", dt, tick)
			if _cross.room(i):
				_add(i, "free", dt, tick)
	if watch != Vector2.INF and tick % 60 == 0:
		_watch(tick)


func to_dict() -> Dictionary:
	var out: Dictionary = {"worst": worst, "heads": heads}
	for k: String in longest:
		out["longest_" + k] = snappedf(longest[k], 0.1)
		out["over20_" + k] = over[k]
	return out


func _add(i: int, what: String, dt: float, tick: int) -> void:
	var was: float = _for[i][what]
	_for[i][what] = was + dt
	longest[what] = maxf(longest[what], was + dt)
	if was < LONG_S and was + dt >= LONG_S:
		over[what] += 1
		if worst.size() < 12:
			worst.append("t%d %s %s" % [tick, what, line(i)])


func _forget(i: int) -> void:
	@warning_ignore("return_value_discarded")
	_at.erase(i)
	@warning_ignore("return_value_discarded")
	_for.erase(i)


func _watch(tick: int) -> void:
	for i: int in SimConst.CAP:
		if not _cross.is_car(i):
			continue
		var off: Vector2 = Vector2(_s.px[i], _s.py[i]) - watch
		if maxf(absf(off.x), absf(off.y)) < 34.0:
			lines.append("t%d %s" % [tick, line(i)])


## What car i is about to do and what holds it.
func line(i: int) -> String:
	_r.begin(i)
	var at: String = "%d %.1f,%.1f v%.1f" % [i, _s.px[i], _s.py[i], _s.v[i]]
	var way: String = "%d>%d%s" % [_s.dir[i], _s.ndir[i], " IN" if _s.res[i] >= 0 else ""]
	if CitySimPoliceCars.pursuer(_s, i):
		way += " POLICE"
	if _s.ndir[i] < 0:
		var alone: String = "%s way %s stuck %.1f" % [at, way, _s.stuck[i]]
		return alone + (_nose(i) if _s.v[i] < STILL_MPS else "")
	var x: float = _s.px[i]
	var dist: float = (_s.jx[i] - x) * _r.ddx + (_s.jy[i] - _s.py[i]) * _r.ddy
	var held: String = "first" if _cross._first(i, x, _s.py[i], dist) else "behind"
	held += " room" if _cross.room(i) else " FULL"
	held += " TAKEN" if _cross.taken(i) else " clear"
	var clocks: String = "t2 %.1f sx %.1f stuck %.1f" % [_s.t2[i], _s.sx[i], _s.stuck[i]]
	var line_of: String = "%s way %s dist %.1f %s %s" % [at, way, dist, held, clocks]
	return line_of + (_nose(i) if _s.v[i] < STILL_MPS else "")


## Who stands before the nose of car i.
func _nose(i: int) -> String:
	var out: String = ""
	for j: int in SimConst.CAP:
		if j == i or _s.alive[j] == 0 or _s.mode[j] == SimConst.M_DEAD:
			continue
		var d: Vector2 = Vector2(_s.px[j] - _s.px[i], _s.py[j] - _s.py[i])
		var h: Vector2 = Vector2(_s.hx[i], _s.hy[i])
		if d.dot(h) > 0.0 and d.dot(h) < 10.0 and absf(d.cross(h)) < 2.2:
			var who: Array = [_s.kind[j], j, d.dot(h), d.cross(h), _s.mode[j], _s.v[j]]
			out += " | kind %d #%d %.1f ahead %.1f aside mode %d v%.1f" % who
	return out
