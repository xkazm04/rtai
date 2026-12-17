extends RefCounted
## Two opposing racers. A sideswipe upsets the rear, a boost lifts the wheels.
## Their engines pull harder in a tow, but never warp them to the player.
const Strategy := preload("res://dev/field/exit/strategy.gd")
var pink: float = 10.4
var cyan: float = 18.6
var roll: Array[int] = [0, 0]
var launch: Array[float] = [0., 0.]
var flipped: Array[bool] = [false, false]
var flips: int = 0
var spinouts: int = 0
var overtakes: int = 0
var place: int = 3
var pack := preload("res://dev/field/exit/pack.gd").new()
var _apex: Array[float] = [3.38, 3.38]
var _lanes: Array[float] = [3., -3.2]
var _branch: Array[int] = [-1, 1]
var _shove: Array[float] = [0., 0.]
var _pace: Array[float] = [38., 38.]
var _side_speed: Array[float] = [0., 0.]


func dist(i: int) -> float:
	return pink if i == 0 else cyan


func lane(i: int) -> float:
	return _lanes[i]


func route(i: int) -> int:
	if not ExitRoad04.split(dist(i)):
		return 0
	return _branch[i]


func angle(i: int) -> float:
	var k: float = 1. - roll[i] / 85.
	var yaw: float = -ExitRoad04.bend(dist(i), route(i)) * .099
	var deflect: float = -.39 * sin(TAU * k) * (1. - k)
	if roll[i] > 0:
		return yaw + launch[i] * deflect
	return yaw - atan2(_side_speed[i], _pace[i]) * .84


func bank(i: int) -> float:
	var k: float = 1. - roll[i] / 85.
	if flipped[i]:
		return -launch[i] * k * TAU
	return -launch[i] * .105 * sin(k * TAU)


func size(i: int) -> Vector2:
	var tilt: float = bank(i)
	var w: float = 1.65 * absf(cos(tilt)) + .92 * absf(sin(tilt))
	return Vector2(w + .082, ExitHull04.RIVAL.y + .071)


func clearance(i: int) -> float:
	if not flipped[i] or roll[i] == 0:
		return 0.
	# Follow one parabola through the centre of mass. Recompute tyre
	# clearance below it so the roof never creates a second upward bounce.
	var t: float = roll[i] / 85.
	var turn: float = bank(i)
	var extent: float = .92 * absf(cos(turn)) + 1.65 * absf(sin(turn))
	return maxf(.0, .92 + _apex[i] * 4. * t * (1. - t) - extent)


func pivot(i: int) -> float:
	var tilt: float = bank(i)
	var lower: float = .92 * absf(cos(tilt)) + 1.65 * absf(sin(tilt))
	return lower + clearance(i)


func step(car: ExitChase04) -> void:
	for i: int in 2:
		_drive(i, car)
	car.track_contacts()
	pack.resolve(car)
	car.contacts.after_pack(car)
	var rank: int = 1 + int(pink > car.s) + int(cyan > car.s)
	overtakes += maxi(0, place - rank)
	place = rank


func _drive(i: int, car: ExitChase04) -> void:
	var s: float = dist(i)
	var behind: float = car.s - s
	var pace: float = 38.2 + 3.42 * sin(s * .018 + i * PI) + i * .29
	var tow: float = smoothstep(-8., 17., behind) * (1. - smoothstep(2390., 2570., s))
	pace += tow * 6.58
	pace -= 2.44 * smoothstep(2380., 2520., s)
	if roll[i] > 0:
		pace -= 10.4 * (roll[i] / 85.)
		roll[i] -= 1
	pace = Strategy.queue(car, i, pace, _pace[1 - i])
	_pace[i] = move_toward(_pace[i], pace, .29)
	var turn: float = Strategy.target_lane(i, car)
	var dist_m: float = (turn - lane(i)) * ExitHull04.lane_scale(s, route(i))
	var goal: float = clampf(dist_m * 4.2, -6.1, 6.1)
	if roll[i] > 48:
		goal = 0.
	_side_speed[i] = move_toward(_side_speed[i], goal, .41)
	var across: float = (_side_speed[i] + _shove[i]) * car.DT
	_shove[i] *= .956
	nudge(i, Vector2(across, _pace[i] * car.DT))


func nudge(i: int, shift: Vector2) -> void:
	var prior: int = route(i)
	if i == 0:
		pink += shift.y
	else:
		cyan += shift.y
	if not prior and ExitRoad04.split(dist(i)):
		_branch[i] = 1 if lane(i) >= 0. else -1
	var side: int = route(i)
	if prior != side:
		if side:
			_lanes[i] = lane(i) * 2. - side * ExitRoad04.EDGE
		else:
			_lanes[i] = (lane(i) + prior * ExitRoad04.EDGE) * .5
	var request: float = lane(i) + shift.x / ExitHull04.lane_scale(dist(i), side)
	var buffer: float = .143 * absf(ExitRoad04.bend(dist(i), side)) * pivot(i)
	var padding := size(i) + Vector2(buffer, 0.)
	var limit: float = ExitHull04.limit(dist(i), side, padding, angle(i), request)
	_lanes[i] = clampf(request, -limit, limit)
	if absf(request) > limit:
		if request * _shove[i] > 0.:
			_shove[i] *= -.41
		if request * _side_speed[i] > 0.:
			_side_speed[i] *= -.14


func spin(car: ExitChase04, i: int, side: float, dx: float, closing: float) -> void:
	launch[i] = side
	flipped[i] = car.dash > 0 or (closing > 8.2 and (absf(car.slide) > 7.6 or dx < .83))
	if flipped[i]:
		flips += 1
		_apex[i] = 2.93 + .76 * smoothstep(5.5, 14., closing)
	roll[i] = 85
	spinouts += 1
	_shove[i] = side * minf(13.6, 8.9 + closing * .63)
	_side_speed[i] *= .21
	_pace[i] -= 2.3 if flipped[i] else 1.1
	var cost: float = 1.24 + clampf(.39 * closing, .32, 5.4)
	car.crash(&"rival", -side, cost * (.39 if car.dash else 1.), 2.1 + closing * .19)


func rub(i: int, side: float, closing: float) -> void:
	_shove[i] = side * (1.7 + .64 * closing)


func obstacle(i: int, side: float) -> void:
	_pace[i] -= 6.1
	_shove[i] = -side * 5.16


func exchange(a: int, b: int, side: float, closing: float) -> void:
	var push: float = side * minf(7.6, 1.9 + .55 * closing)
	_shove[a] = -push
	_shove[b] = push
	var rear: int = a if dist(b) > dist(a) else b
	_pace[rear] -= closing * .41
