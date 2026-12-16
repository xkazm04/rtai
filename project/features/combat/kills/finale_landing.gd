class_name FinaleLanding
extends RefCounted
## Fit the particular prone silhouette at the side of cover the actor actually occupied.
## The sim has already reserved a square for loot. That reservation can be across a car.
## Everything below runs once in actor-layer pixels. Never push the fighter or change the map.

const STEPS: Array[int] = [0, 1, -1, 2, -2, 3, -3, 4]
const CHANGE_COST: float = 11.0
const INSET: float = 2.5
const MAX_SLIDE: float = 42.0
const SILL_LIMIT: float = 64.0

var heading: float
var shift: Vector2
var blocked: bool
var _sill: bool
var _score: float = INF
var _road: Rect2
var _boxes: Array[Rect2] = []
var _from: Vector2


func configure(rest: GauntletRest, at: Vector2, end: FinaleMotion, reg: FinaleRegistration) -> void:
	heading = end.heading
	if reg == null or rest == null:
		return
	var ppm: float = SimConst.PX_PER_M
	# The AI's forward limit can cut the road in half at the end of a wave.
	# Keep the drawing on actual pavement, using the current rebuilt street.
	var bounds: Rect2 = rest._road
	if not bounds.grow(0.5).has_point(at / ppm):
		return
	_from = at
	_road = Rect2(bounds.position * ppm, bounds.size * ppm)
	for box: Rect2 in rest._boxes:
		if box.grow(6.0).has_point(at / ppm):
			_boxes.append(Rect2(box.position * ppm, box.size * ppm))
	for step: int in STEPS:
		var angle: float = end.heading + step * PI / 4
		var cell: Rect2 = reg.rest(RigHeadCard.frame_of(angle)).grow(INSET)
		_try(cell, angle, step, end.shift)
		if _score <= 0.001 or (step == -2 and not blocked):
			break
	_boxes.clear()


func _try(cell: Rect2, angle: float, steps: int, slide: Vector2) -> void:
	var start: Vector2 = _from + cell.position + slide
	var body: Rect2 = Rect2(start, cell.size)
	var sill: bool = false
	body.position = start.clamp(_road.position, _road.end - cell.size)
	for pass_index: int in 2:
		for box: Rect2 in _boxes:
			if body.intersects(box):
				var push: Vector2 = same_side(body, box, _from)
				if box.has_point(_from) and _pinched(box, body):
					sill = true
					var left: float = box.position.x - body.end.x
					var right: float = box.end.x - body.position.x
					push = Vector2(left if absf(left) < absf(right) else right, 0)
				body.position += push
				body.position = body.position.clamp(_road.position, _road.end - cell.size)
	var move: Vector2 = (body.position - start).limit_length(SILL_LIMIT if sill else MAX_SLIDE)
	body.position = start + move
	var cost: float = move.length_squared() + pow(steps * CHANGE_COST, 2)
	var clipped: float = _overlap(body)
	if clipped > 1.0:
		cost += 10000.0 + clipped * 18.0
	if cost < _score:
		_score = cost
		shift = move
		heading = angle
		blocked = clipped > 1.0
		_sill = sill


# A moving support can already be on the near side of a van with only a sliver of road
# before the kerb. A straight projection has no legal ground. Slide along the sill
# towards a bumper, spreading the motion over the full release rather than the last pose.
func _pinched(box: Rect2, body: Rect2) -> bool:
	if _from.y > box.get_center().y:
		return _road.end.y - box.end.y < body.size.y
	return box.position.y - _road.position.y < body.size.y


func offset(age: int, fold: float) -> Vector2:
	var weight: float = smoothstep(1.0, 21.0, float(age)) if _sill else smoothstep(0.0, 1.0, fold)
	return shift * weight


func _overlap(body: Rect2) -> float:
	var area: float = maxf(0.0, body.get_area() - body.intersection(_road).get_area())
	for box: Rect2 in _boxes:
		if body.intersects(box):
			area += body.intersection(box).get_area()
	return area


static func same_side(body: Rect2, box: Rect2, start: Vector2) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	var options: Array[Vector2] = []
	if start.x <= box.position.x:
		options.append(Vector2(box.position.x - body.end.x, 0))
	if start.x >= box.end.x:
		options.append(Vector2(box.end.x - body.position.x, 0))
	if start.y <= box.position.y:
		options.append(Vector2(0, box.position.y - body.end.y))
	if start.y >= box.end.y:
		options.append(Vector2(0, box.end.y - body.position.y))
	for test: Vector2 in options:
		if best.is_zero_approx() or test.length_squared() < best.length_squared():
			best = test
	return best
