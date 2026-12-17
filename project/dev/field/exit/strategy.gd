extends RefCounted
## Read the current pack before each rival advances. The returned target is
## in road lane units while the queue returns a speed in metres per second.


static func target_lane(i: int, car: ExitChase04) -> float:
	var s: float = car.rivals.dist(i)
	var dir: float = 1. if i == 0 else -1.
	var target: float = dir * (3.09 + 1.32 * sin(s * .038 + i * 1.74))
	target = _detour(car, i, target)
	if car.rivals.route(i) == 0:
		var near: float = minf(absf(s - ExitRoad04.FORK), absf(s - ExitRoad04.JOIN))
		target = lerpf(-dir * 4., target, smoothstep(0., 82., near))
	elif minf(s - ExitRoad04.FORK, ExitRoad04.JOIN - s) < 33.:
		target = 0.
	return _pass(car, i, target)


## The taper can become a single-file queue. Predict the fork at low urgency
## until a driver commits, then leave a full vehicle length plus stopping room.
static func queue(car: ExitChase04, id: int, pace: float, other_pace: float) -> float:
	var s: float = car.rivals.dist(id)
	var ahead: float = ExitRoad04.FORK - s
	if ahead < -33.:
		ahead = ExitRoad04.JOIN - s
	if ahead < -6. or ahead > 81.:
		return pace
	var branch: int = (
		car.rivals.route(id) if car.rivals.route(id) else (1 if car.rivals.lane(id) > 0. else -1)
	)
	var next: int = 1 - id
	var rival: int = (
		car.rivals.route(next)
		if car.rivals.route(next)
		else (1 if car.rivals.lane(next) > 0. else -1)
	)
	var driver: int = car.route if car.route else (1 if car.x > 0. else -1)
	var slow: float = pace
	var gap: float = car.s - s
	# Start making room for the second driver *before* the first car
	# reaches the seam. At 40 m/s there is only one second left to open
	# the two cars' length along the road if neither can turn away.
	var lead: bool = s < ExitRoad04.FORK and ahead < 44. and gap < 0.
	var full: bool = (
		branch == driver and (lead or branch == car.route or (branch == rival and ahead < 34.))
	)
	if full and gap < .0 and gap > -8. and car.speed >= 27.:
		slow = maxf(slow, minf(car.speed + (8. + gap) * 2.71, 51.))
	elif branch == driver:
		slow = _follow(slow, gap, car.speed)
	if branch == rival:
		slow = _follow(slow, car.rivals.dist(next) - s, other_pace)
	var blend := smoothstep(44., 81., ahead) if full else smoothstep(31., 64., ahead)
	return lerpf(pace, slow, 1. - blend)


static func _follow(pace: float, gap: float, leader: float) -> float:
	if gap < 0. or gap > 15.:
		return pace
	return minf(pace, maxf(17., leader + (gap - 8.) * 2.73))


static func _pass(car: ExitChase04, id: int, target: float) -> float:
	var delta: float = car.s - car.rivals.dist(id)
	if delta < -5. or delta > 19. or car.route != car.rivals.route(id):
		return target
	if absf(car.rivals.dist(id) - ExitRoad04.FORK) < 38.:
		return target
	if car.route and absf(car.rivals.dist(id) - ExitRoad04.JOIN) < 48.:
		return target
	var line: float = car.x + .21 * car.slide
	var weight: float = smoothstep(-5., 3., delta) * (1. - smoothstep(11., 19., delta))
	var dir: float = 1. if car.rivals.lane(id) > line else -1.
	if line * dir > 1.72 and delta > 6.:
		dir = -dir
	if (target - line) * dir > 4.23:
		return target
	var aim: float = clampf(line + dir * 4.23, -5.36, 5.36)
	return lerpf(target, aim, weight * .94)


static func _detour(car: ExitChase04, id: int, target: float) -> float:
	var course := car.freight
	for j: int in range(maxi(0, course.next - 6), course.items.size()):
		var gate: ExitFreight04.Drop = course.items[j]
		var ahead: float = gate.s - car.rivals.dist(id)
		if ahead > 58.:
			break
		if ahead < -3.1 or gate.side != car.rivals.route(id):
			continue
		if gate.kind not in [ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG]:
			continue
		if absf(target - gate.x) < 4.42:
			return -signf(gate.x) * 1.78
	return target
