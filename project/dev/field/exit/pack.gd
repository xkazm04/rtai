extends RefCounted
## Simultaneous contacts on the rolling road. Inputs are never read here.
## Each car retains its own envelope through spinouts, recovery and landings.
var road := ExitRoad04.new()
var bodies: Array[ExitHull04] = [ExitHull04.new(), ExitHull04.new(), ExitHull04.new()]
var marks: Array[Strike] = [Strike.new(), Strike.new(), Strike.new()]
var _gap: Array[int] = [0, 0, 0]


## One immutable contact sample per pair. Pin a scrape to the overlapping
## faces before the solver opens the gap or throws a driver into a roll.
class Strike:
	var tick: int = -100
	var pose: Transform3D
	var motion: Vector3

	func sample(a: ExitHull04, b: ExitHull04, axis: Vector2, base: Transform3D) -> void:
		var separation: Vector2 = b.center - a.center
		var distance: float = .5 * (separation.dot(axis) + a.radius(axis) - b.radius(axis))
		var tangent: Vector2 = axis.orthogonal()
		var lateral: float = tangent.dot(separation)
		var lower: float = maxf(-a.radius(tangent), lateral - b.radius(tangent))
		var upper: float = minf(a.radius(tangent), lateral + b.radius(tangent))
		var mark := a.center + axis * distance + tangent * (.5 * (lower + upper))
		var y: float = .413 + maxf(a.rise, b.rise)
		var point := Vector3(mark.x, base.origin.y, -mark.y)
		var normal: Vector3 = base.basis.y
		point.y += (y - normal.dot(point - base.origin)) / normal.y
		pose = Transform3D(base.basis, point)


func begin(car: ExitChase04) -> void:
	for id: int in 3:
		if not bodies[id].ready or car.tick <= 1:
			_place(car, id)
		bodies[id].snapshot()


func _place(car: ExitChase04, id: int) -> void:
	var shape: ExitHull04 = bodies[id]
	if id == 0:
		var turn: float = ExitHull04.driver_yaw(car)
		var lane := Vector2(car.x, car.route)
		shape.position(road, car.s, lane, turn, ExitHull04.player_pad(car))
		shape.lift(road.frame(car.s, car.route, car.x), turn, car.lift + .95, .95, car.pitch)
		shape.rise = car.lift
		return
	var i: int = id - 1
	var field := car.rivals
	var lane := Vector2(field.lane(i), field.route(i))
	shape.position(road, field.dist(i), lane, field.angle(i), field.size(i))
	var axis := road.frame(field.dist(i), field.route(i), field.lane(i))
	var height: float = field.pivot(i)
	shape.rise = field.clearance(i)
	shape.lift(axis, field.angle(i), height, height - shape.rise)


func refresh(car: ExitChase04) -> void:
	for id: int in 3:
		_place(car, id)


func resolve(car: ExitChase04) -> void:
	for id: int in 3:
		_gap[id] = maxi(0, _gap[id] - 1)
	settle(car)


func settle(car: ExitChase04) -> void:
	for id: int in 3:
		_place(car, id)
		if not bodies[id].ready:
			bodies[id].snapshot()
	# Resolve again when the second opponent is pressed against the first.
	for cycle: int in 22:
		var adjusted: bool = _contact(car, 0, 1, cycle)
		adjusted = _contact(car, 0, 2, cycle) or adjusted
		adjusted = _contact(car, 1, 2, cycle) or adjusted
		if not adjusted:
			return
	_release(car)


## A late change across the fork can box in all three cars. Once the rail
## takes both lateral impulses, hold the nearest car clear of Rivet first.
## Move the outside driver only as far as the two resolved hulls require.
func _release(car: ExitChase04) -> void:
	var f := car.rivals
	var near: int = 1 if absf(f.pink - car.s) <= absf(f.cyan - car.s) else 2
	var far: int = 3 - near
	_space(car, near, 0)
	_space(car, far, near)


func _space(car: ExitChase04, id: int, blocker: int) -> void:
	var shape: ExitHull04 = bodies[id]
	var f := car.rivals
	var sign_s: float = 1. if f.dist(id - 1) >= car.s else -1.
	for step: int in 34:
		var line := Vector2(-shape.lateral.y, shape.lateral.x) * sign_s
		var amount := bodies[0].push(shape, line).length()
		if blocker:
			amount = maxf(amount, bodies[blocker].push(shape, line).length())
		if amount <= .0:
			return
		f.nudge(id - 1, Vector2(.0, minf(.409, amount) * sign_s))
		_place(car, id)


func _contact(car: ExitChase04, a: int, b: int, cycle: int) -> bool:
	var first: ExitHull04 = bodies[a]
	var second: ExitHull04 = bodies[b]
	var push: Vector2 = first.push(second)
	if push == Vector2.ZERO:
		return false
	var f := car.rivals
	var s: float = car.s if a == 0 else f.dist(a - 1)
	var delta: float = f.dist(b - 1) - s
	var pressure: Vector2 = push
	var share: float = .11 if a == 0 else .5
	if a == 0 and cycle >= 2:
		share = .71
	if cycle >= 16:
		var line: Vector2 = Vector2(-second.lateral.y, second.lateral.x)
		var apart := first.push(second, line if delta >= 0. else -line)
		push = apart.limit_length(.134)
		share = 0. if a == 0 else .5
	if _gap[a + b - 1] == 0:
		_react(car, a, b, pressure)
	# Rivet never slides backward along the lap counter. A rival takes the
	# rest of the correction when one driver is pinned against the wall.
	var used: Vector2 = _move(car, a, -push * share)
	var final: Vector2 = _move(car, b, push + used)
	if final.distance_squared_to(push + used) > .0004:
		@warning_ignore("return_value_discarded")
		_move(car, a, final - push - used)
	return true


func _react(car: ExitChase04, a: int, b: int, pressure: Vector2) -> void:
	var f := car.rivals
	var i: int = b - 1
	var driver: ExitHull04 = bodies[a]
	var other: ExitHull04 = bodies[b]
	var offset: float = driver.lateral.dot(other.center - driver.center)
	var side: float = 1. if offset >= 0. else -1.
	var squeeze: float = (driver.center - driver.start - other.center + other.start).dot(
		pressure.normalized()
	)
	var closing: float = clampf(squeeze * 60., .0, 22.)
	_gap[a + b - 1] = 27
	_mark(car, Vector2i(a, b), pressure, closing)
	if a > 0:
		f.exchange(a - 1, i, side, closing)
		return
	if f.roll[i] or maxf(driver.rise, other.rise) > 1.78:
		return
	var force: float = 6.67 if car.dash else 7.33
	if closing < force and pressure.length() < .39:
		f.rub(i, side, closing)
	else:
		f.spin(car, i, side, absf(offset), closing)


func _mark(car: ExitChase04, pair: Vector2i, pressure: Vector2, closing: float) -> void:
	var a: int = pair.x
	var driver: ExitHull04 = bodies[a]
	var other: ExitHull04 = bodies[pair.y]
	if maxf(driver.rise, other.rise) > 1.43:
		return
	var f := car.rivals
	var base: Transform3D
	if a == 0:
		base = road.frame(car.s, car.route, car.x)
	else:
		base = road.frame(f.dist(a - 1), f.route(a - 1), f.lane(a - 1))
	var strike: Strike = marks[a + pair.y - 1]
	var side: float = driver.lateral.dot(other.center - driver.center)
	var travel: float = (driver.center - driver.start).length() * 60.
	strike.tick = car.tick
	strike.sample(driver, other, pressure.normalized(), base)
	strike.motion = Vector3(
		signf(side), clampf(travel, 8., 50.), clampf(.21 + .067 * closing, .24, 1.)
	)


func _move(car: ExitChase04, id: int, by: Vector2) -> Vector2:
	var shape: ExitHull04 = bodies[id]
	var before: Vector2 = shape.center
	if id == 0:
		car.x += shape.lateral.dot(by) / ExitHull04.lane_scale(car.s, car.route)
		car.contacts.rails(car)
	else:
		var shift := Vector2(shape.lateral.dot(by), shape.lateral.cross(by))
		car.rivals.nudge(id - 1, shift)
	_place(car, id)
	return shape.center - before
