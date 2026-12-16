class_name SilentWarden06
extends RefCounted
## Cargo porters follow marked rounds. A sound only supplies a location, and
## losing sight leaves a last known position the porter has to walk over to.
enum Mode { ROUND, LISTEN, TRACK, LOOK, RETURN }
const ARC: float = .483
const REACH: float = 7.21
var at: Vector2
var bearing: float
var mode: Mode = Mode.ROUND
var stride: float = 0.
var certainty: float = 0.
var sees: bool = false
var scrapped: bool = false
var pace: float = 0.
var tracing: bool = false
var angle: float = 0.
var _course: PackedVector2Array
var _post: int = 1
var _walk := PackedVector2Array()
var _lost: int = 0
var _search: int = 0
var _base: float
var _speed: float
var _diverted: bool = false


func _init(points: PackedVector2Array, rank: int) -> void:
	_course = points
	at = points[0]
	bearing = at.direction_to(points[1]).angle()
	angle = bearing
	_speed = 1.526 + .097 * rank
	@warning_ignore("return_value_discarded")
	_walk.append(points[1])


func listen(roof: SilentDeck06, p: Vector2, priority: bool = false) -> bool:
	if scrapped or (mode == Mode.TRACK and sees):
		return false
	if _diverted and not priority:
		return false
	_walk = roof.path(at, p)
	if _walk.is_empty():
		return false
	_diverted = priority
	mode = Mode.LISTEN
	_search = 0
	return true


func advance(roof: SilentDeck06, runner: Vector2, shield: bool) -> void:
	if scrapped:
		return
	sees = _visible(roof, runner, shield)
	var range_to: float = at.distance_to(runner)
	_learn(range_to)
	if sees and certainty >= .172:
		mode = Mode.TRACK
		_diverted = false
		tracing = true
		_walk.clear()
		@warning_ignore("return_value_discarded")
		_walk.append(runner)
	elif mode == Mode.TRACK and tracing:
		tracing = false
		if not _walk.is_empty():
			_walk = roof.path(at, _walk[-1])
	_drive(roof)


func length_now(quiet: bool) -> float:
	return 4.25 if quiet else REACH


func _visible(roof: SilentDeck06, runner: Vector2, shield: bool) -> bool:
	var delta: Vector2 = runner - at
	var d2: float = delta.length_squared()
	var reach: float = length_now(shield)
	if d2 > reach * reach:
		return false
	if d2 > 1.17 and Vector2.from_angle(bearing).dot(delta.normalized()) < cos(ARC):
		return false
	return roof.clear(at, runner, .035)


func _learn(distance: float) -> void:
	if sees:
		var step: float = lerpf(.022, .0074, smoothstep(.88, 7.3, distance))
		certainty = minf(1., certainty + step)
		_lost = 17
	elif _lost > 0:
		_lost -= 1
	else:
		certainty = maxf(0., certainty - .0098)


func _drive(roof: SilentDeck06) -> void:
	if _walk.is_empty():
		_rethink(roof)
	if not _walk.is_empty():
		var delta: Vector2 = _walk[0] - at
		if delta.length_squared() > .0001:
			angle = delta.angle()
		bearing = rotate_toward(bearing, angle, .081 if mode != Mode.ROUND else .057)
		var rate: float = _speed
		if mode == Mode.TRACK:
			rate = 2.74
		elif mode != Mode.ROUND:
			rate = 2.148
		var forward: float = smoothstep(.05, .81, cos(angle - bearing))
		var next: Vector2 = at.move_toward(_walk[0], rate * forward / 60.)
		var moved: float = at.distance_to(next)
		stride += moved
		pace = lerpf(pace, moved * 60., .27)
		at = next
		if at.distance_squared_to(_walk[0]) < .0004:
			_walk.remove_at(0)
	else:
		bearing = rotate_toward(bearing, angle, .064)
		pace = move_toward(pace, 0., .137)


func _rethink(roof: SilentDeck06) -> void:
	if mode == Mode.ROUND:
		_post = (_post + 1) % _course.size()
		_walk = roof.path(at, _course[_post])
	elif mode == Mode.RETURN:
		mode = Mode.ROUND
	elif mode == Mode.LOOK:
		_search -= 1
		angle = _base + 1.173 * sin(float(_search) * .058)
		if _search <= 0:
			_diverted = false
			mode = Mode.RETURN
			_walk = roof.path(at, _course[_post])
	else:
		_base = bearing
		_search = 145 if mode == Mode.TRACK else 102
		mode = Mode.LOOK
