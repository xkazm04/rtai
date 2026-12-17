extends RefCounted
## Two opposing racers. A sideswipe upsets the rear, a direct strike lifts the wheels.
## Their engines pull harder in a tow, but never warp them to the player.
var pink: float = 10.4
var cyan: float = 18.6
var roll: Array[int] = [0, 0]
var launch: Array[float] = [0., 0.]
var flipped: Array[bool] = [false, false]
var flips: int = 0
var spinouts: int = 0
var overtakes: int = 0
var side: float = 0.
var place: int = 3
var _lanes: Array[float] = [3., -3.2]


func dist(i: int) -> float:
	return pink if i == 0 else cyan


func lane(i: int) -> float:
	return _lanes[i]


func route(i: int) -> int:
	if not ExitRoad04.split(dist(i)):
		return 0
	return -1 if i == 0 else 1


func step(car: ExitChase04) -> void:
	var rank: int = 1
	for i: int in 2:
		var s: float = dist(i)
		var behind: float = car.s - s
		var pace: float = 38.2 + 3.42 * sin(s * .018 + i * PI) + i * .29
		var tow: float = smoothstep(-8., 17., behind) * (1. - smoothstep(2390., 2570., s))
		pace += tow * 7.12
		if roll[i] > 0:
			pace -= 9.2 * (roll[i] / 85.)
			roll[i] -= 1
		if i == 0:
			pink += pace * car.DT
		else:
			cyan += pace * car.DT
		if dist(i) > car.s:
			rank += 1
		_move(i, car)
	overtakes += maxi(0, place - rank)
	place = rank


func _move(i: int, car: ExitChase04) -> void:
	var s: float = dist(i)
	var dir: float = 1. if i == 0 else -1.
	var target: float = dir * (3.09 + 1.32 * sin(s * .038 + i * 1.74))
	target = _detour(car, i, target)
	if route(i) == 0:
		var near: float = minf(absf(s - ExitRoad04.FORK), absf(s - ExitRoad04.JOIN))
		target = lerpf(-dir * 4., target, smoothstep(0., 52., near))
	elif minf(s - ExitRoad04.FORK, ExitRoad04.JOIN - s) < 14.:
		target = 0.
	if roll[i] > 19:
		_lanes[i] = move_toward(_lanes[i], launch[i] * 6.1, .213)
		return
	_lanes[i] = move_toward(_lanes[i], target, .092)
	if absf(s - car.s) > 3.66 or roll[i] or route(i) != car.route or car.lift > 1.18:
		return
	var dx: float = lane(i) - car.x
	if absf(dx) < 2.64:
		side = 1. if dx >= 0. else -1.
		launch[i] = side
		flipped[i] = car.dash > 0 or absf(car.slide) > 7.6 or absf(dx) < 1.15
		if flipped[i]:
			flips += 1
		roll[i] = 85
		spinouts += 1
		car.crash(&"rival", -side, 2.1 if car.dash else 5.2, 2.86)


func _detour(car: ExitChase04, id: int, target: float) -> float:
	var course := car.freight
	for j: int in range(maxi(0, course.next - 6), course.items.size()):
		var gate: ExitFreight04.Drop = course.items[j]
		var ahead: float = gate.s - dist(id)
		if ahead > 58.:
			break
		if ahead < -3.1 or gate.side != route(id):
			continue
		if gate.kind not in [ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG]:
			continue
		if absf(target - gate.x) < 3.45:
			return -signf(gate.x) * 1.78
	return target
