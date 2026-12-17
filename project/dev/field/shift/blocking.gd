extends RefCounted
## This is visual blocking after the lead bot has moved. The actual quay
## position, ordered route, obstacles and choice of leader never change.
const SPACE: Array[float] = [.451, .372, .586]
const LANE := Rect2(-4.52, -3.67, 2.946, 9.047)
var _taken: Array[Vector2] = []
var _widths: Array[float] = []


func begin() -> void:
	_taken.clear()
	_widths.clear()


func lane(q: ShiftQuay01, here: Vector2, order: int) -> Vector2:
	var weight := smoothstep(.54, 1.44, absf(here.y - q.at.y))
	if weight < .005:
		return here
	var x := here.x - q.at.x
	var side := 1. if x > .441 else -1.
	if LANE.has_point(here) and q.at.x < -3.15:
		side = 1.
	if order == 2:
		side *= -1.
	for hand: float in [side, -side]:
		var aim := q.at.x + hand * (.974 if order == 1 else .641)
		var total := clampf(aim - here.x, -1.074, 1.074)
		var candidate := Vector2(here.x + weight * total, here.y)
		var probe := Vector2(signf(total) * .121, 0.)
		if q.accessible(candidate) and q.accessible(candidate + probe):
			return candidate
	return here


func reserve(q: ShiftQuay01, role: int, p: Vector3, prior: Vector3) -> Vector3:
	var at := Vector2(p.x, p.z)
	var previous := Vector2(prior.x, prior.z)
	at = _project(q, at)
	# Test both shoulders in a turn, using the lane nearest the prior step.
	# Two short iterations are enough for a group of three.
	for pass_index: int in 2:
		for i: int in _taken.size():
			var distance := SPACE[role] + _widths[i] + .155
			if _taken[i].distance_to(at) >= distance:
				continue
			at = _beside(q, at, previous, i, distance)
	if not _taken.is_empty():
		at = previous.move_toward(at, .221)
	_taken.append(at)
	_widths.append(SPACE[role])
	return Vector3(at.x, p.y, at.y)


# Keep a profile visible beside the taller medic when the group turns
# away from the camera. The screen-space horizontal axis in the walk lens
# is approximately (1, -.132) in quay coordinates.
func _project(q: ShiftQuay01, at: Vector2) -> Vector2:
	for i: int in _taken.size():
		var d := at - _taken[i]
		var side := d.x - .132 * d.y
		var radius := .937 if i == 0 else .753
		var weight := 1. - smoothstep(1.562, 2.733, absf(d.y))
		var amount := radius * weight - absf(side)
		if amount <= 0.:
			continue
		var hand := signf(side)
		if i == 1 and absf(_taken[0].x - _taken[1].x) > .334:
			hand = signf(_taken[1].x - _taken[0].x)
		var proposal := Vector2(at.x + hand * amount, at.y)
		if q.accessible(proposal):
			at = proposal
	return at


func _beside(q: ShiftQuay01, at: Vector2, previous: Vector2, i: int, spacing: float) -> Vector2:
	var center := _taken[i]
	var away := center.direction_to(at)
	if away.is_zero_approx():
		away = Vector2.RIGHT
	var best := at
	var score := 1.0e6
	for angle: float in [.0, .28, -.28, .56, -.56, .84, -.84, 1.2, -1.2, 1.63, -1.63]:
		var p := center + away.rotated(angle) * spacing
		if not q.accessible(p):
			continue
		var cost := p.distance_squared_to(at) + .43 * p.distance_squared_to(previous)
		for j: int in _taken.size():
			if i != j:
				cost += 5.37 * maxf(0., spacing - p.distance_to(_taken[j]))
		if cost < score:
			best = p
			score = cost
	return best
