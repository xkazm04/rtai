class_name SilentActor06
extends "res://dev/field/silent/rig.gd"
## Poses for movement, operations and combat share the same rigid links.
var _short: bool


func carry(s: SilentRun06, target: int = -1) -> void:
	var m: SilentMotion06 = s.runner
	_bundle.visible = s.papers > 0
	position = SilentArt06.world(m.at)
	_stance(s, target)
	_pace = lerpf(_pace, clampf(m.speed / 1.53, 0., 1.), .29)
	var phase: float = m.gait
	var work: bool = s.operating >= 0
	var low: float = 1. if m.tucked and not work else (.0 if m.loud or work else .42)
	_kneel = move_toward(_kneel, low, .062)
	var shift: float = sin(phase * 2.) * .038 * _pace + _idle(s.tick) * .018
	var pelvis: float = .943 - .24 * _kneel + shift
	frame.position.y = pelvis + .292
	frame.rotation.x = .114 + .186 * _kneel + .08 * _pace
	frame.rotation.y = sin(phase) * .121 * _pace
	head.rotation.x = -frame.rotation.x - .057
	head.rotation.y = (.104 * _kneel + _idle(s.tick) * .136) * (1. - _pace)
	for i: int in 2:
		var side: int = i * 2 - 1
		var cycle: float = phase + i * PI
		_leg(i, pelvis, cycle, .342)
		arms[i].rotation.z = side * (.29 + _kneel * .235)
		arms[i].rotation.x = .29 + sin(cycle) * .614 * _pace
		wrists[i].rotation.x = -.705 + sin(cycle) * .077 * _pace
		if work:
			arms[i].rotation.x = -.42 + .135 * sin(s.press * .192 + i * PI)
			wrists[i].rotation.x = -1.426
	_attack(s.orders.shot)


func _stance(s: SilentRun06, target: int) -> void:
	var m: SilentMotion06 = s.runner
	var yaw: float = PI * .5 - m.face
	var ready: bool = m.speed < .04 and s.orders.can_act() and s.operating < 0
	ready = ready and s.orders.shot.viable(s, target)
	if ready:
		var mark: Vector2 = s.watch.guards[target].at
		yaw = PI * .5 - m.at.direction_to(mark).angle()
		_short = m.at.distance_to(mark) <= s.orders.shot.GRIP
	var rate: float = .22 if _motion else TAU
	rotation.y = rotate_toward(rotation.y, yaw, rate) if s.age > 1 else yaw
	_aim = move_toward(_aim, 1. if ready else .0, .13)


func muzzle() -> Vector3:
	if _tall:
		return head.to_global(Vector3(.0, -.33, .85))
	if _claw.visible:
		return _claw.to_global(Vector3(.0, .04, .81))
	return _hand.to_global(Vector3(.0, .22, .888))


func _attack(shot: SilentShot06) -> void:
	var fight: bool = shot.active() and not shot.incoming
	_hand.visible = fight and not shot.blade
	_claw.visible = fight and shot.blade
	if not shot.active():
		_ready_pose()
		return
	var t: float = shot.age
	if shot.incoming:
		var pain: float = smoothstep(23., 27., t) * (1. - smoothstep(29., 48., t))
		frame.rotation.x -= pain * .524
		head.rotation.x -= pain * .215
		return
	var raise: float = maxf(_aim * .57, smoothstep(0., 14., t)) * (1. - smoothstep(38., 55., t))
	var kick: float = smoothstep(18., 21., t) * (1. - smoothstep(22., 34., t))
	frame.rotation.x = lerpf(frame.rotation.x, -.14 * kick, raise)
	head.rotation.x = -frame.rotation.x - .084
	arms[0].rotation.z = lerpf(arms[0].rotation.z, .119, raise)
	arms[0].rotation.x = lerpf(arms[0].rotation.x, -.918 - .024 * kick, raise)
	wrists[0].rotation.x = lerpf(wrists[0].rotation.x, -.95 - .29 * kick, raise)
	arms[1].rotation.x -= raise * .87
	if shot.blade:
		_cut(t, raise)
	else:
		if shot.finisher:
			frame.rotation.y -= raise * .134
			arms[1].rotation.z -= raise * .941
			wrists[1].rotation.x -= raise * .438
		var aim := SilentArt06.world(shot.dest, 1.864 + kick * .55)
		_hand.look_at(aim, Vector3.UP, true)


func _ready_pose() -> void:
	if _aim <= .0:
		return
	_hand.visible = not _short
	_claw.visible = _short
	_hand.rotation = Vector3(1.237, .0, .0)
	_gap(.17)
	arms[0].rotation.x -= _aim * .687
	wrists[0].rotation.x -= _aim * .364
	frame.rotation.y -= _aim * .166
	head.rotation.y += _aim * .105


func _cut(t: float, lift: float) -> void:
	var cut: float = smoothstep(14., 26., t) * (1. - smoothstep(37., 55., t))
	frame.rotation.y += -.971 * lift + 1.46 * cut
	frame.rotation.x += .232 * cut
	arms[0].rotation.x += -.47 * lift
	arms[0].rotation.z += -.638 * lift + .941 * cut
	var jaw: float = smoothstep(18., 23., t) * (1. - smoothstep(31., 46., t))
	_gap(.496 - jaw * .523)
	position += basis.z * (.406 * cut)


func _gap(spread: float) -> void:
	for i: int in 2:
		_jaws[i].rotation.y = spread * (2 * i - 1)


func scan(g: SilentWarden06, tick: int) -> void:
	position = SilentArt06.world(g.at)
	rotation = Vector3(0., PI * .5 - g.bearing, 0.)
	frame.rotation.x = 0.
	_pace = lerpf(_pace, clampf(g.pace / 1.25, 0., 1.), .214)
	var phase: float = g.stride * 3.47
	var pelvis: float = 1.428 + .046 * sin(phase * 2.) * _pace
	frame.position.y = pelvis
	frame.rotation.z = cos(phase) * .053 * _pace
	head.rotation.x = .051 + .107 * g.certainty + .037 * _idle(tick)
	head.rotation.y = sin(phase + .733) * .063 * _pace
	paint.set_shader_parameter(&"panic", g.certainty)
	paint.set_shader_parameter(&"crushed", .0)
	for i: int in 2:
		_leg(i, pelvis, phase + i * PI, .495)
	if g.struck >= 0:
		_topple(g, tick - g.struck)


func _topple(g: SilentWarden06, t: int) -> void:
	var hit: float = smoothstep(0., 5., t) * (1. - smoothstep(6., 23., t))
	frame.rotation.x -= hit * .423
	if not g.scrapped:
		return
	var fall: float = smoothstep(2., 19., t)
	var skid: float = smoothstep(0., 28., t)
	var bounce: float = sin(minf(PI, maxf(0., t - 19.) * .251))
	var axis := Vector3(g.force.y, 0., -g.force.x)
	quaternion = Quaternion(axis, fall * 1.431 - bounce * .231) * quaternion
	position += SilentArt06.world(g.force * skid * .392, fall * .324 + bounce * .227)
	head.rotation.y += fall * .689
	paint.set_shader_parameter(&"crushed", fall)
