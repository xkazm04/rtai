class_name FoeLanding
extends RefCounted
## Feasible foot placement for one partial or whole support, in projected world pixels.
## Intersect the reach of all its drawings. On a tight turn also consider entering
## the neighbouring stance part way through, so the outside foot can catch the load.
const REACH: Vector2 = Vector2(0.23, 0.135)
const ORIGIN: float = 0.43 * SimConst.PX_PER_M
const LIMIT: Vector2 = Vector2(0.25, 0.16)
const REPLANT: float = 0.26 * SimConst.PX_PER_M
const SHORT_STEP: float = 0.76

var book: FoeSupportProfile
var face: Vector2i
var texel: Vector2
var step: float
var backward: bool
var braced: bool
var along: Vector2
var sole: Vector2
var start: int
var distance: float
var _look: Vector2
var _best: float
var _low: Vector2
var _high: Vector2


func _init(registration: FoeSupportProfile) -> void:
	book = registration


func turn(facing: Vector2i, scale_px: Vector2, bearing: Vector2, previous: Vector2) -> void:
	face = facing
	texel = scale_px
	along = bearing
	step = book.length_px(along)
	var angle: float = face.x * PI * (-0.25 if not face.y else 0.25)
	_look = Vector2.DOWN.rotated(angle)
	var fore: float = along.dot(_look)
	backward = fore < -0.15
	if along.is_zero_approx():
		_stand(previous)
		return
	_fit(previous)
	# On a strafe either leg can lead. Keep the closer loaded leg on a tie.
	if book.half > 1 and absf(fore) < 0.55:
		var was_backward: bool = backward
		backward = not backward
		var preferred: float = _best
		_fit(previous, false)
		if _best >= preferred:
			backward = was_backward
	var pivot: float = minf(11.0, book.corner_px)
	if book.first == 1 and previous.is_finite() and previous.distance_to(sole) > pivot:
		var planted: Vector2 = foot(0).move_toward(previous, 7.0)
		if previous.distance_to(planted) + 2.0 < previous.distance_to(sole):
			start = 0
			distance = 0.0
			step = 0.14 * SimConst.PX_PER_M
			sole = planted


## On the spot prefer a loaded leg within reach, with the rest drawing first.
func _stand(previous: Vector2) -> void:
	start = 0
	distance = 0.0
	sole = foot(0)
	if not previous.is_finite():
		return
	_best = INF
	for index: int in 1 if braced else book.count:
		if not book.grounded(face.x, index):
			continue
		var ink: Vector4 = book.ink(face, index)
		var reach: Vector2 = REACH * absf(ink.w - ink.y) * texel.y
		var centre: Vector2 = foot(index) + shoulders(ink) * 0.6
		reach += Vector2(3.0, 0.5)
		var swing: Vector2 = (previous - centre).clamp(-reach, reach)
		var goal: Vector2 = centre + swing * 0.90
		var cost: float = previous.distance_to(goal) + swing.length() * 0.15
		if index > 0:
			cost += book.rest_bias_px
		if cost < _best:
			start = index
			sole = goal
			_best = cost


func _fit(previous: Vector2, reset: bool = true) -> void:
	if reset:
		_best = INF
	for leg: int in 2:
		var base: int = book.first + book.half * leg
		for i: int in book.half:
			if book.grounded(face.x, row_at(base, i)):
				_offer(base, i, previous)


func _offer(base: int, phase: int, previous: Vector2) -> void:
	var travel: float = phase * step
	_bounds(base, travel)
	var mid: Vector2 = (_low + _high) * 0.5
	var slack: Vector2 = ((_high - _low) * 0.5).max(Vector2.ZERO)
	var gap: Vector2 = (_low - _high).max(Vector2.ZERO)
	var cost: float = gap.length() * 0.30 + phase * 1.5
	var target: Vector2 = mid
	if previous.is_finite():
		slack += Vector2(5.5, 3.0)
		target = mid.lerp(previous, 0.80).clamp(mid - slack, mid + slack)
		if book.first == 0:
			var before: Vector2 = target
			target = previous.move_toward(target, REPLANT)
			cost += before.distance_to(target) * 0.5
		cost += target.distance_to(previous)
		var cell: int = row_at(base, phase)
		var ink: Vector4 = book.ink(face, cell)
		var reach: Vector2 = REACH * absf(ink.w - ink.y) * texel.y
		var error: Vector2 = (foot(cell) + shoulders(ink) - target).abs() - reach
		cost += error.max(Vector2.ZERO).length()
		var breach: Vector2 = (_low - target).max(target - _high).max(Vector2.ZERO)
		cost += maxf(0.0, breach.length() - 3.5) * 1.4
		if book.first == 0:
			cost += maxf(0.0, foot(cell).distance_to(target) - ORIGIN) * 2.5
	if cost < _best:
		_best = cost
		sole = target
		start = base
		distance = travel


func carry(direction: Vector2, speed: float) -> bool:
	distance += speed
	var span: float = step * book.half
	if distance < span:
		return false
	along = direction
	if start < book.first:
		step = book.length_px(direction)
		_fit(sole - direction * distance)
		return true
	var steps: int = floori(distance / span)
	# Keep fractional progress when a corner or wall slide changes the stride.
	step = book.length_px(direction)
	distance = fmod(distance, span) * step * book.half / span
	if steps % 2:
		start = book.first + book.half if start == book.first else book.first
	if book.half > 2:
		backward = book.retreats(face, start, _look, along)
	_bounds(start, distance)
	# If the drawings have no shared reach, shorten this step and fit once more.
	if book.half > 2 and (_low - _high).max(Vector2.ZERO).length() > 5.0:
		step *= SHORT_STEP
		distance *= SHORT_STEP
		_bounds(start, distance)
	sole = (_low + _high) * 0.5 if _low.is_finite() else Vector2.ZERO
	# In reverse the first drawing can be airborne. Do not fit the next plant to it.
	var cell: int = row()
	if book.half > 1 and not book.centred and book.grounded(face.x, cell):
		var ink: Vector4 = book.ink(face, cell)
		var reach: Vector2 = REACH * absf(ink.w - ink.y) * texel.y + Vector2(2.5, 1.0)
		var goal: Vector2 = Vector2(ink.x, ink.y) * texel + shoulders(ink)
		sole = sole.clamp(goal - reach, goal + reach)
	return true


func row_at(base: int, phase: int) -> int:
	return base + (book.half - phase - 1 if backward else phase)


func row() -> int:
	return row_at(start, mini(floori(distance / step + 0.00001), book.half - 1))


func foot(cell: int) -> Vector2:
	var ink: Vector4 = book.ink(face, cell)
	return Vector2(ink.x, ink.y) * texel


## Ideal shoulder registration for this drawing, relative to its authored location.
func shoulders(ink: Vector4) -> Vector2:
	var correction: float = clampf(-ink.z * texel.x * 0.80, -11.0, 11.0)
	return Vector2(correction, 0.0)


func _bounds(base: int, from: float) -> void:
	_low = -Vector2.INF
	_high = Vector2.INF
	var pad: Vector2 = Vector2.ONE * (FoeSupportProfile.HALF_BOX if book.centred else ORIGIN)
	for index: int in range(floori(from / step + 0.00001), book.half):
		var cell: int = row_at(base, index)
		if not book.grounded(face.x, cell):
			continue
		var ink: Vector4 = book.ink(face, cell)
		var shoe: Vector2 = Vector2(ink.x, ink.y) * texel
		var reach: Vector2 = REACH * absf(ink.w - ink.y) * texel.y
		var neutral: Vector2 = shoe + shoulders(ink) * 0.8
		var front: Vector2 = along * maxf(0.0, index * step - from)
		var rear: Vector2 = along * ((index + 1) * step - from)
		_low = _low.max((neutral - reach).max(shoe - pad) + front.max(rear))
		_high = _high.min((neutral + reach).min(shoe + pad) + front.min(rear))
