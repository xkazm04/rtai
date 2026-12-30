class_name DoctorWalk
extends InputSource
## Rivet's stick in the city: he stands for a while, as an owner looking at the street does, then
## walks along it to show more of it, and turns when something stops him.

const STAND_TICKS: int = 480
const LOOK_TICKS: int = 30
const STUCK_M: float = 0.4
const LEG_TICKS: int = 420
## East first, south (off the pavement), west, north.
const WAYS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

## () -> where he is (m).
var where: Callable
var _way: int = 0
var _since: int = 0
var _at: Vector2 = Vector2.INF
var _looked: int = 0


func _init(p_where: Callable, seed: int) -> void:
	where = p_where
	_way = 0 if seed % 2 == 1 else 2


func sample(tick: int) -> TickInput:
	if tick < STAND_TICKS:
		return TickInput.new()
	if tick - _looked >= LOOK_TICKS:
		var now: Vector2 = where.call()
		var stuck: bool = _at.is_finite() and now.distance_to(_at) < STUCK_M
		if stuck or tick - _since > LEG_TICKS:
			_way = (_way + 1) % WAYS.size()
			_since = tick
		_at = now
		_looked = tick
	var stick: Vector2i = WAYS[_way] * TickInput.AXIS_MAX
	return TickInput.new(0, stick.x, stick.y)
