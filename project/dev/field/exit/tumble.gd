extends RefCounted
## Once a crossing has been scored, the performer can rebound on other
## vehicles without charging a second driver. Keep recovery per pool slot.
var _drop := PackedFloat32Array()
var _fall := PackedFloat32Array()


func _init(count: int) -> void:
	@warning_ignore("return_value_discarded")
	_drop.resize(count)
	@warning_ignore("return_value_discarded")
	_fall.resize(count)


func reset_slot(i: int) -> void:
	_drop[i] = .0
	_fall[i] = .0


func scatter(i: int, car: ExitChase04) -> void:
	var crowd := car.crowd
	crowd.impact[i] += 1
	var before: float = crowd.s[i]
	var t: float = crowd.impact[i] * SimClock.TICK_DT
	crowd.x[i] = clampf(crowd.x[i] + crowd.flee[i] * SimClock.TICK_DT, -7.6, 7.6)
	crowd.s[i] += (crowd.launch[i] - 6. * t) * SimClock.TICK_DT
	crowd.height[i] = maxf(-.65, (11.4 - 15.7 * t) * t)
	if crowd.runs[i]:
		crowd.height[i] = maxf(-.66, -8.7 * t)
		crowd.s[i] -= crowd.launch[i] * .47 * SimClock.TICK_DT
	else:
		_deflect(i, car)
	_barricade(i, car, before)
	if crowd.impact[i] >= 68:
		crowd.s[i] = -99.
		crowd.impact[i] = 0


## Struck performers can land on any roof, including another rival's.
## Keep a separate ballistic rebound. It never issues another hit or penalty.
func _deflect(i: int, car: ExitChase04) -> void:
	var crowd := car.crowd
	var pack := car.rivals.pack
	var pos := ExitHull04.plan(pack.road.point(crowd.s[i], crowd.route[i], crowd.x[i]))
	var floor_y: float = -.66
	var dir: float = signf(crowd.flee[i])
	# At the apex the performer can be nearly horizontal, with hands or
	# feet reaching a second vehicle before the hip reaches its bumper.
	var sprawl := smoothstep(13., 42., crowd.impact[i])
	var hands: float = .247 + .362 * sprawl
	var feet: float = .321 + .453 * sprawl
	for body: ExitHull04 in pack.bodies:
		var gap: Vector2 = pos - body.center
		var across: float = body.right.dot(gap)
		var closing: float = body.right.cross(body.center - body.start) - crowd.launch[i] / 60.
		var along: float = body.right.cross(gap)
		var catch_up: float = clampf(signf(along) * closing * 3.12, .0, 1.64)
		if absf(across) > body.half.x + hands or absf(along) > body.half.y + feet + catch_up:
			continue
		if body.rise > crowd.height[i] + 1.77:
			continue
		# Gradually pull the body above the hood in the first few ticks.
		var loft: float = smoothstep(.21, 7.18, crowd.impact[i] + body.rise * 3.1)
		var roof_y: float = minf(body.roof + .071, 4.53) * loft
		if roof_y > floor_y:
			floor_y = roof_y
			dir = 1. if across >= 0. else -1.
	_fall[i] -= 29.6 * SimClock.TICK_DT
	_drop[i] = maxf(-.66, _drop[i] + _fall[i] * SimClock.TICK_DT)
	if floor_y > maxf(_drop[i], crowd.height[i]):
		if _fall[i] < -4. or _drop[i] < .14:
			_fall[i] = 3.25
			crowd.flee[i] = dir * maxf(absf(crowd.flee[i]), 6.4)
			crowd.launch[i] *= .87
		_drop[i] = minf(floor_y, maxf(crowd.height[i], _drop[i]) + .402)
	crowd.height[i] = maxf(_drop[i], crowd.height[i])


## A grounded performer catches the near face of an intact barricade.
## Only the already scored body rebounds. It never breaks the gate or
## converts a later miss into a bonus for the driver.
func _barricade(i: int, car: ExitChase04, before: float) -> void:
	var crowd := car.crowd
	if crowd.height[i] > 1.18 or crowd.s[i] <= before:
		return
	var nose: float = ExitHull04.GATE.y + .79
	for gate: ExitFreight04.Drop in car.freight.items:
		if gate.s > crowd.s[i] + nose:
			break
		if gate.s - nose < before or gate.hit >= 0:
			continue
		if gate.kind != ExitFreight04.Kind.BLOCK or gate.side != crowd.route[i]:
			continue
		var offset: float = crowd.x[i] - gate.x
		var scale: float = ExitHull04.lane_scale(gate.s, gate.side)
		if absf(offset) * scale > ExitHull04.GATE.x + .28:
			continue
		crowd.s[i] = gate.s - nose
		crowd.launch[i] *= -.13
		var side: float = 1. if offset > 0. else -1.
		crowd.flee[i] = side * maxf(2.94, absf(crowd.flee[i]) * .72)
		_drop[i] = maxf(_drop[i], -.53)
		_fall[i] = maxf(_fall[i], 3.64)
		_separate(i, car)
		break


## Two bodies hitting the same face part sideways instead of tracing
## the same path back from the rail. Use their incoming lane order.
func _separate(i: int, car: ExitChase04) -> void:
	var crowd := car.crowd
	for other: int in crowd.count:
		if other == i or not crowd.impact[other] or crowd.launch[other] >= 0.:
			continue
		if crowd.route[i] != crowd.route[other] or absf(crowd.s[i] - crowd.s[other]) > .79:
			continue
		var dx: float = crowd.x[i] - crowd.x[other]
		if absf(dx) >= .64:
			continue
		var side: float = 1. if dx > 0. else -1.
		var step: float = minf(.136, .5 * (.64 - absf(dx)))
		crowd.x[i] = clampf(crowd.x[i] + step * side, -7.6, 7.6)
		crowd.x[other] = clampf(crowd.x[other] - step * side, -7.6, 7.6)
		crowd.flee[i] = side * 6.13
		crowd.flee[other] = -side * 6.13
		_fall[i] = maxf(_fall[i], 4.93)
		break
