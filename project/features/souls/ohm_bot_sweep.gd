class_name OhmBotSweep
extends RefCounted
## A single input sample can visit over two thousand cursor positions. Resolve the
## profile and classify the nearby bodies just once, before entering the grid.

const MACHINE_BONUS: int = 10

var _radius: float
var _half: float = -1.0
var _require_fit: bool
var _points: Array[Vector2] = []
var _values: Array[int] = []
var _fits_alone: Array[bool] = []
var _priority: int = 0


func _init(nearby: Array[BotView.Hostile], radius: float, require_fit: bool) -> void:
	_radius = radius
	_require_fit = require_fit
	var circuit: bool = SoulsN39.on()
	if circuit:
		_half = SoulsN39.shipped().circuit_half_m
	for foe: BotView.Hostile in nearby:
		_add(foe, special(foe, circuit))


static func special(foe: BotView.Hostile, circuit: bool) -> bool:
	return foe.archetype == &"sentry_turret" or (circuit and NewFoes.is_kind(foe.archetype))


## Every miss lowers the best possible score. Stop when even hitting all remaining
## bodies would only tie the best clear spot. Keep the original segment test.
func score_at(from: Vector2, spot: Vector2, maximum: int, high: int) -> int:
	var far: Vector2 = OhmCircuit.far_end(spot, from)
	var fit: bool = not _require_fit
	var machines: int = 0
	var score: int = maximum
	for i: int in _points.size():
		if not fit and i >= _priority:
			return 0
		var point: Vector2 = _points[i]
		var hit: bool = spot.distance_to(point) <= _radius
		if not hit and _half >= 0.0:
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(point, far, spot)
			hit = near.distance_to(point) <= _half
		if hit:
			machines += int(_values[i] > 1)
			fit = fit or machines >= 2 or _fits_alone[i]
		else:
			score -= _values[i]
			if score <= high:
				return 0
	return score if fit else 0


## The only bodies that can qualify a drop go first. Traversal of the cursor grid
## stays in its original order, including ties at the shortest reach.
func _add(foe: BotView.Hostile, alone: bool) -> void:
	var priority: bool = foe.robot or alone
	var i: int = 0 if priority else _points.size()
	_priority += int(priority)
	@warning_ignore("return_value_discarded")
	_points.insert(i, foe.pos)
	@warning_ignore("return_value_discarded")
	_values.insert(i, 1 + MACHINE_BONUS if foe.robot else 1)
	@warning_ignore("return_value_discarded")
	_fits_alone.insert(i, alone)
