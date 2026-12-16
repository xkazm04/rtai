extends "res://dev/boss3d/examples/kiln_drive.gd"
## Author each anticipation against the shortened or full tell. The last few
## beats, impacts and recoveries stay in collision ticks. Mechanical parts can
## lead or lag the shell without changing a single contact.


func update(d: DuelState3D, yaw: float) -> void:
	if d.tick < d.INTRO:
		return
	if d.broken or d.ended():
		_unload()
		return
	_release = 0.
	side = d.pattern.side
	age = -d.left
	var id: StringName = d.move.id
	var u: float = clampf(1. - float(d.left) / d.duration, 0., 1.)
	_pulse(u if id == &"pulse" else 0.)
	_boost(u if id == &"rush" else 0.)
	_close(u if id == &"clamp" else 0., d, yaw)
	_bellows(u if id == &"vent" else 0.)
	var struck: float = squeeze if age > 0 else 0.
	stagger = maxf(struck * _beat(18, 26, 29, 47), brace * _beat(38, 48, 57, 78))
	hot = maxf(maxf(lift, ready), maxf(squeeze, brace))
	_shift()


func _unload() -> void:
	# A stagger can interrupt a moving jaw or an airborne fist. Feather the
	# last pose into the damage response instead of popping back to idle.
	_release = minf(1., _release + .24)
	hang = move_toward(hang, 0., .1)
	haul = move_toward(haul, 0., .09)
	valve = move_toward(valve, 0., .1)
	wind = move_toward(wind, 0., .13)
	drag = move_toward(drag, 0., .11)
	prep = move_toward(prep, 0., .12)
	lift = move_toward(lift, 0., .1)
	stamp = move_toward(stamp, 0., .14)
	crush = move_toward(crush, 0., .12)
	load_arc = move_toward(load_arc, 0., .12)
	squeeze = move_toward(squeeze, 0., .08)
	compression = move_toward(compression, 0., .12)
	brace = move_toward(brace, 0., .09)
	intake = move_toward(intake, 0., .13)
	fire = move_toward(fire, 0., .14)
	recoil = move_toward(recoil, 0., .14)
	ready = move_toward(ready, 0., .09)
	punch = move_toward(punch, 0., .11)
	thrust = move_toward(thrust, 0., .16)
	tuck = move_toward(tuck, 0., .1)
	skid = move_toward(skid, 0., .11)
	hot = move_toward(hot, 0., .12)
	stagger = move_toward(stagger, 0., .12)
	offset = offset.move_toward(Vector3.ZERO, .11)
	tilt = tilt.move_toward(Vector3.ZERO, .058)


func _beat(a: int, b: int, c: int, end: int) -> float:
	return smoothstep(a, b, age) * (1. - smoothstep(c, end, age))


func _pulse(u: float) -> void:
	# Accelerating downstroke. The plate stops at zero, then the boiler
	# compresses its suspension before breaking contact with the deck.
	var drop: float = clampf(1. + age / 11., 0., 1.) ** 2
	prep = smoothstep(.0, .11, u) * (1. - smoothstep(.12, .32, u))
	lift = smoothstep(.12, .55, u) * (1. - drop)
	stamp = drop * (1. - smoothstep(6., 28., age)) if u > 0. else 0.
	crush = _beat(-7, 3, 4, 14) if u > 0. else 0.
	# Hold one hammer above the other. On the way out unstick the lead
	# press first, rock back onto the opposite sole and purge the stack.
	hang = lift * _beat(-29, -17, -16, -5)
	haul = _beat(8, 24, 26, 43) if u > 0. else 0.
	valve = _beat(28, 44, 49, 74) if u > 0. else 0.


func _boost(u: float) -> void:
	wind = _beat(-38, -22, -20, -8) if u > 0. else 0.
	drag = _beat(24, 36, 37, 53) if u > 0. else 0.
	var fire_up: float = smoothstep(-9., -1., age)
	var last: int = DuelFighter3D.RUSH_TICKS
	ready = smoothstep(0., .36, u) * (1. - fire_up)
	punch = fire_up * (1. - smoothstep(last + 4, last + 24, age)) if u > 0. else 0.
	thrust = _beat(-5, 2, last - 4, last) if u > 0. else 0.
	tuck = _beat(-30, -12, last + 21, last + 35) if u > 0. else 0.
	skid = _beat(last, last + 4, last + 4, last + 18) if u > 0. else 0.


func _close(u: float, d: DuelState3D, yaw: float) -> void:
	var spread: float = smoothstep(0., .4, u)
	squeeze = spread * (1. - smoothstep(20., 44., age))
	load_arc = (4. * spread * (1. - spread) + .45 * _beat(-23, -12, -8, 0)) * minf(1., u * 10.)
	compression = _beat(1, 16, 17, 26) if u > 0. else 0.
	if squeeze <= 0.:
		return
	for i: int in 2:
		var p: Vector2 = d.pattern.clamp_at(i, clampi(age, 0, DuelPattern3D.CLOSE))
		var local: Vector2 = (p - d.boss).rotated(yaw)
		_tools[i] = Vector3(local.x, 1.37, local.y)


func _bellows(u: float) -> void:
	brace = smoothstep(.0, .47, u) * (1. - smoothstep(49., 78., age))
	intake = brace * _beat(-51, -14, -8, 0)
	fire = _beat(-3, 2, DuelPattern3D.FIRE, DuelPattern3D.FIRE + 5) if u > 0. else 0.
	recoil = _beat(-2, 4, 4, 16) if u > 0. else 0.
