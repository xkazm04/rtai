extends RefCounted
## Match full-sized shapes from approach to rear clearance. The pickup and
## ramp line still uses the front axle, independent of the obstacle scan.
var _box := ExitHull04.new()
var _bumper := ExitHull04.new()
var _near: Array[ExitFreight04.Drop] = []


func rails(car: ExitChase04) -> void:
	var turn := ExitHull04.driver_yaw(car)
	var limit := ExitHull04.limit(car.s, car.route, ExitHull04.player_pad(car), turn, car.x)
	if absf(car.x) < limit:
		return
	var edge: float = signf(car.x)
	car.x = edge * (limit - .027)
	var closing: float = car.slide * edge
	if closing <= 0.:
		return
	if car.impact > 0:
		car.grip.slide = -edge * .41
		car.grip.speed = maxf(ExitGrip04.MIN_SPEED, car.speed - .072)
		return
	var normal: float = smoothstep(.47, 10.1, closing)
	var penalty: float = 1.72 + normal * 6.37
	car.crash(&"rail", -edge, penalty, 1.7 + closing * .61)
	var safe := ExitHull04.limit(
		car.s, car.route, ExitHull04.player_pad(car), ExitHull04.driver_yaw(car), car.x
	)
	car.x = edge * minf(absf(car.x), safe)


func check(car: ExitChase04) -> void:
	var route: ExitFreight04 = car.freight
	car.rivals.pack.refresh(car)
	_obstacles(car, route)
	while route.next < route.items.size():
		var d: ExitFreight04.Drop = route.items[route.next]
		if car.s + 1. < d.s:
			break
		route.next += 1
		if car.route != d.side:
			continue
		var distance: float = absf(d.x - car.x)
		match d.kind:
			ExitFreight04.Kind.RAMP:
				if distance < 2.37:
					car.airborne = 58
					car.jumps += 1
					car.boost(91)
			ExitFreight04.Kind.PAD:
				if distance < 2.6:
					car.boost(84)
			ExitFreight04.Kind.PARCEL:
				if distance < 2.05:
					car.collected += 1
					car.caught = 32
					car.last_packet = d.x - car.x
					car.grip.speed = minf(car.speed + 2.18, ExitGrip04.MAX_SPEED)


func _obstacles(car: ExitChase04, course: ExitFreight04) -> void:
	_near.clear()
	var f := car.rivals
	var rear: float = minf(car.s, minf(f.pink, f.cyan)) - 12.
	var front: float = maxf(car.s, maxf(f.pink, f.cyan)) + 31.
	var start: int = course.next
	while start > 0 and course.items[start - 1].s >= rear:
		start -= 1
	for i: int in range(start, course.items.size()):
		var drop := course.items[i]
		if drop.s > front:
			break
		if drop.s < rear or drop.hit >= 0:
			continue
		if drop.kind not in [ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG]:
			continue
		var point := drop.spot(car.s)
		var behind: float = minf(absf(point.y - f.pink), absf(point.y - f.cyan))
		if absf(point.y - car.s) > 12. and behind > 12.:
			continue
		if not _touch(car, drop, point):
			_near.append(drop)


## An opponent can knock the rear quarter into a gate after the initial
## pass. Recheck only unbroken props in reach and reconcile the changed yaw.
func after_pack(car: ExitChase04) -> void:
	for drop: ExitFreight04.Drop in _near:
		if drop.hit < 0 and _touch(car, drop, drop.spot(car.s)):
			rails(car)
			car.rivals.pack.settle(car)


func _touch(car: ExitChase04, drop: ExitFreight04.Drop, point: Vector2) -> bool:
	var tug: bool = drop.kind == ExitFreight04.Kind.TUG
	var size: Vector2 = ExitHull04.TUG if tug else ExitHull04.GATE
	_box.position(car.rivals.pack.road, point.y, Vector2(point.x, drop.side), 0., size)
	for id: int in 3:
		var side := car.route if id == 0 else car.rivals.route(id - 1)
		if side == drop.side and _gate(car, drop, point, id):
			return true
	return false


func _gate(car: ExitChase04, drop: ExitFreight04.Drop, point: Vector2, id: int) -> bool:
	var tug: bool = drop.kind == ExitFreight04.Kind.TUG
	var shape: ExitHull04 = car.rivals.pack.bodies[id]
	if id == 0:
		# Thin breakaway props touch the bumper itself. Keep wheel clearance
		# for racing another car, but don't collect a barrier with a mirror.
		_bumper.center = shape.center
		_bumper.right = shape.right
		_bumper.half = ExitHull04.PLAYER
		_bumper.rise = shape.rise
		shape = _bumper
	var separation: Vector2 = _box.center - shape.center
	var dx: float = _box.right.dot(separation)
	var span: float = _box.half.x + shape.radius(_box.right)
	if shape.rise > (2.99 if tug else 1.46) or _box.push(shape) == Vector2.ZERO:
		if id == 0 and car.s + 1. >= point.y and not drop.cleared:
			_clear(car, drop, absf(dx) - span)
		return false
	drop.hit = car.tick
	drop.from = point
	drop.kick = 1. if dx >= 0. else -1.
	if id > 0:
		car.rivals.obstacle(id - 1, drop.kick)
		return true
	if drop.cleared:
		car.dodged -= 1
		if drop.bonus:
			car.passes -= 1
			car.skim = 0
	var square: float = 1. - smoothstep(.51, span, absf(dx))
	var loss: float = (4.72 + square * (11.4 if tug else 9.16)) * clampf(car.speed / 37., .58, 1.2)
	var push: float = (1. - square) * 4.1 + 2.83
	car.crash(&"tug" if tug else &"gate", -drop.kick, loss, push)
	return true


func _clear(car: ExitChase04, drop: ExitFreight04.Drop, gap: float) -> void:
	drop.cleared = true
	car.dodged += 1
	if gap < .687 and car.lift < .3:
		drop.bonus = true
		car.skim = 42
		car.passes += 1
		car.boost(28)
