extends RefCounted
## Author each anticipation against the shortened or full tell. The last few
## beats, impacts and recoveries stay in collision ticks. Mechanical parts can
## lead or lag the shell without changing a single contact.
var side: float = 1.
var age: int
var lift: float
var prep: float
var stamp: float
var crush: float
var load_arc: float
var squeeze: float
var compression: float
var brace: float
var intake: float
var fire: float
var recoil: float
var ready: float
var punch: float
var thrust: float
var skid: float
var tuck: float
var stagger: float
var hot: float
var offset: Vector3
var tilt: Vector3
var _release: float
var _tools: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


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
	var drop: float = clampf(1. + age / 12., 0., 1.) ** 2
	prep = smoothstep(.01, .13, u) * (1. - smoothstep(.15, .32, u))
	lift = smoothstep(.15, .69, u) * (1. - drop)
	stamp = drop * (1. - smoothstep(13., 36., age)) if u > 0. else 0.
	crush = _beat(-7, 3, 4, 14) if u > 0. else 0.


func _boost(u: float) -> void:
	var fire_up: float = smoothstep(-10., 0., age)
	var last: int = DuelFighter3D.RUSH_TICKS
	ready = smoothstep(.01, .52, u) * (1. - fire_up)
	punch = fire_up * (1. - smoothstep(last + 4, last + 24, age)) if u > 0. else 0.
	thrust = _beat(-5, 2, last - 4, last) if u > 0. else 0.
	tuck = _beat(-30, -12, last + 21, last + 35) if u > 0. else 0.
	skid = _beat(last, last + 4, last + 4, last + 18) if u > 0. else 0.


func _close(u: float, d: DuelState3D, yaw: float) -> void:
	var spread: float = smoothstep(.015, .52, u)
	squeeze = spread * (1. - smoothstep(20., 44., age))
	load_arc = (4. * spread * (1. - spread) + .28 * _beat(-21, -12, -9, 0)) * minf(1., u * 10.)
	compression = _beat(1, 16, 17, 26) if u > 0. else 0.
	if squeeze <= 0.:
		return
	for i: int in 2:
		var p: Vector2 = d.pattern.clamp_at(i, clampi(age, 0, DuelPattern3D.CLOSE))
		var local: Vector2 = (p - d.boss).rotated(yaw)
		_tools[i] = Vector3(local.x, 1.37, local.y)


func _bellows(u: float) -> void:
	brace = smoothstep(.04, .50, u) * (1. - smoothstep(49., 78., age))
	intake = brace * _beat(-51, -14, -8, 0)
	fire = _beat(-3, 2, DuelPattern3D.FIRE, DuelPattern3D.FIRE + 5) if u > 0. else 0.
	recoil = _beat(-2, 4, 4, 16) if u > 0. else 0.


func _shift() -> void:
	var rack: float = 4. * lift * (1. - lift) if age < -12 else 0.
	offset.x = side * (.18 * rack - .31 * ready + .15 * load_arc + .35 * stagger)
	offset.y = .55 * lift - .31 * prep - .32 * stamp - .42 * crush
	offset.y += -.49 * ready + .32 * thrust - .21 * punch - .44 * skid
	offset.y += .26 * load_arc - .17 * squeeze - .33 * compression
	offset.y += -.76 * brace + .26 * intake + .13 * recoil - .27 * stagger
	offset.z = -.36 * lift + .29 * stamp + .21 * crush
	offset.z += -.77 * ready - .42 * punch + .36 * skid + .42 * compression
	offset.z += .19 * brace + .22 * intake - .27 * fire - .35 * recoil
	tilt.x = -.21 * lift + .14 * prep + .24 * stamp + .22 * crush
	tilt.x += .27 * ready + .18 * punch + .12 * thrust - .25 * skid
	tilt.x += -.13 * load_arc + .15 * squeeze + .24 * compression
	tilt.x += .22 * brace - .13 * intake - .14 * recoil + .27 * stagger
	tilt.y = side * (.15 * rack + .29 * ready - .17 * load_arc - .27 * stagger)
	tilt.z = side * (-.14 * rack - .19 * ready - .11 * load_arc - .27 * stagger)


func stance(s: float) -> Vector3:
	var h: float = squeeze + .35 * brace
	var x: float = 1.21 + .32 * h + .04 * lift - .12 * ready
	var z: float = .08 + s * .29 + (s * .19 - .29) * brace - .28 * squeeze
	z += side * s * .43 * ready * (1. - tuck) - 1.03 * tuck
	return Vector3(s * x, 0., z)


func tool(i: int, rest: Vector3) -> Vector3:
	var s: float = 2. * i - 1.
	var lead: float = .5 + .5 * side * s
	var press := Vector3(s * 3.04, .89, 1.98 + s * .21)
	var fist := Vector3(s * 2.91, 3.74 + .13 * lead, 1.43)
	var set_back := Vector3(s * (2.99 - lead * .71), 1.48 + .34 * lead, -1.69 + 3.16 * lead)
	var ram := Vector3(s * (1.16 + .86 * skid), 1.08 + .07 * thrust, 1.47 + .63 * skid)
	var at: Vector3 = rest.lerp(Vector3(3.04 * s, .92, .57), prep) + (fist - rest) * lift
	at += (Vector3(s * 3.04, .89, 1.55) - rest) * stamp
	at += (set_back - rest) * ready + (ram - rest) * punch
	# Arc around the retracting foot and keep both rams close on the charge.
	at += Vector3(s * 1.71, 1.19 - .31 * lead, 1.09 - .74 * lead) * (4. * ready * punch)
	# Carry a stopped ram clear of the boiler while the broken pose loads.
	if age <= DuelFighter3D.RUSH_TICKS:
		at += Vector3(s * .53, .59, .87) * (4. * punch * (1. - punch) * _release)
	else:
		at += Vector3(s * .51, .44, .42) * (4. * punch * (1. - punch))
	at = at.lerp(press, brace).lerp(_tools[i], squeeze)
	at += Vector3(s * .98, 1.14, -.85) * load_arc
	if age <= DuelPattern3D.CLOSE:
		var recoil_arc: float = _release * smoothstep(2., 10., age)
		at += Vector3(s * .95, .75, .59) * (4. * squeeze * (1. - squeeze) * recoil_arc)
	else:
		# Unfold the wrists outwards before drawing them back past the knees.
		at += Vector3(s * 1.18, .79, .77) * (4. * squeeze * (1. - squeeze))
	at.y -= .24 * compression
	return at


func shoulder(i: int, joint: Vector3, at: Vector3) -> Vector3:
	var s: float = 2. * i - 1.
	var rise := Vector3(s * 2.79, 2.83 + .31 * lift - .36 * crush, 1.13)
	rise.y = maxf(at.y + 1.54, rise.y)
	var bearing: Vector3 = joint.lerp(rise, lift + stamp)
	bearing = bearing.lerp(Vector3(s * 2.67, 2.85, at.z * .91), ready)
	bearing = bearing.lerp(Vector3(s * 2.06, 3.21 - .46 * skid, .24), punch)
	var press := Vector3(s * 2.59, 2.43 + .51 * intake + .21 * recoil, .57 + s * .15)
	var target := Vector3(s * (3.77 - 1.23 * compression), 3.42 - .42 * compression, 1.49)
	target += Vector3(s * .72, .6, -.8) * load_arc
	var hinge: Vector3 = bearing.lerp(press, brace).lerp(target, squeeze)
	# Maintain clearance between the collars and the press's upper lugs.
	hinge.y = maxf(at.y + 1.68, hinge.y)
	return hinge


static func link(part: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis: Vector3 = b - a
	var side_axis: Vector3 = axis.cross(Vector3.BACK).normalized()
	part.transform = Transform3D(Basis(side_axis, axis, side_axis.cross(axis).normalized()), a)
