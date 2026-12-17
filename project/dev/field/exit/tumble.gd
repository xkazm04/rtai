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
	var t: float = crowd.impact[i] * SimClock.TICK_DT
	crowd.x[i] = clampf(crowd.x[i] + crowd.flee[i] * SimClock.TICK_DT, -7.6, 7.6)
	crowd.s[i] += (crowd.launch[i] - 6. * t) * SimClock.TICK_DT
	crowd.height[i] = maxf(-.65, (11.4 - 15.7 * t) * t)
	if crowd.runs[i]:
		crowd.height[i] = maxf(-.66, -8.7 * t)
		crowd.s[i] -= crowd.launch[i] * .47 * SimClock.TICK_DT
	else:
		_deflect(i, car)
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
