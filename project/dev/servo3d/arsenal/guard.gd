class_name ServoGuard3D
extends RefCounted
## Physical blocking and return casts. One raised rotor for a measured shot,
## two spinning shields for a barrage, crossed arms folding into low pincers.
var kit: DuelKit3D
var _shells: Array[MeshInstance3D] = []
var _brace: float
var _split: float
var _kick: float
var _opening: float
var _type: StringName
var _clash: float
var _stagger: float
var _hands: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]
var _return: Vector3
var _spent: bool
var _visible: bool


func _load(rig: DuelRig3D) -> void:
	var shell: ArrayMesh = ServoHardware3D.new().parcel()
	for i: int in 3:
		var disk := MeshInstance3D.new()
		disk.mesh = shell
		disk.material_override = kit.armor[2]
		disk.visible = false
		rig.add_child(disk)
		_shells.append(disk)


func animate(d: DuelState3D, rig: DuelRig3D) -> void:
	if not d.gear:
		return
	if _shells.is_empty():
		_load(rig)
	var play: bool = ServoReply3D.active(d) and not d.ended() and not d.broken
	if not play:
		if _visible:
			for disk: MeshInstance3D in _shells:
				disk.visible = false
			_visible = false
		_brace = move_toward(_brace, 0., .151)
		return
	_type = d.move.id
	var since := d.tick - d.gear.bounced
	_clash = smoothstep(0., 2., since) * (1. - smoothstep(2., 9., since))
	_stagger = sin(PI * smoothstep(-1., 15., d.tick - d.gear.breached))
	var elapsed: int = d.duration - d.left
	var end: int = DuelThreat3D.last(d.move.id)
	var arc: int = 17 if _type == &"shear" else 3
	_brace = smoothstep(0, 9, elapsed) * (1. - smoothstep(arc, arc + 22, -d.left))
	_split = smoothstep(0, ServoReply3D.GATE, ServoReply3D.GATE - d.left)
	_kick = sin(PI * smoothstep(-7, 12, -d.left))
	_opening = smoothstep(end, end + 17, -d.left)
	for i: int in 2:
		var side: float = i * 2. - 1.
		var base: Transform3D = _guard(d, rig, side)
		var spread := _spread(d, rig, i)
		_hands[i] = base.interpolate_with(spread, _split)
	_braced(d, rig)
	if _type != &"shear":
		_fly(d, rig)


func _guard(d: DuelState3D, rig: DuelRig3D, side: float) -> Transform3D:
	var left: bool = side < 0
	var single: bool = _type == &"mailshot"
	var aim := DuelKit3D.at(d.gear.reply.axis)
	var yaw: float = atan2(aim.x, aim.z) - rig.rotation.y
	var shield := Basis(Vector3.UP, yaw)
	var x: float = side * 1.168
	var y: float = 2.59 + side * .111
	var tilt: float = 1.36
	var reach: float = 1.68 - .24 * _clash - .72 * _stagger
	var bank: float = side * (_clash * .21 + _stagger * .69)
	if single:
		x = -.12 if left else 3.61
		y = 2.88 if left else 4.12
		tilt = 1.44 if left else .47
		x += side * _stagger * 1.16
		y += side * _stagger * .72
		reach += maxf(0., side) * .333
	elif _type == &"shear":
		var grind: float = sin((d.duration - d.left) * .187)
		bank = -side * .179
		tilt = .048 + .122 * grind
		# Keep the leading rim clear of the attacker until the shears close.
		reach = .556 - .108 * side + .091 * _clash
		x = side * (-.283 + .214 * grind - 1.11 * _clash + 2.42 * _stagger)
		y = 1.559 + side * (.615 + .067 * grind + .164 * _clash + .346 * _stagger)
	else:
		x += .19 * sin(d.tick * .132) - side * _clash * .075
		y += side * .23 * sin(d.tick * .147)
	var point: Vector3 = shield * Vector3(x, y, reach)
	var turn := Basis(Vector3.BACK, bank)
	var b: Basis = shield * turn * Basis(Vector3.UP, -.22 * side) * Basis(Vector3.RIGHT, tilt)
	return Transform3D(b, point)


func _spread(d: DuelState3D, rig: DuelRig3D, i: int) -> Transform3D:
	var side: float = i * 2. - 1.
	if _type == &"shear":
		var xz: Vector2 = d.pattern.clamp_at(i, maxi(0, -d.left))
		var goal := rig.to_local(DuelKit3D.at(xz, .627))
		goal += Vector3(side * .982, 2.4, -.92) * _opening
		var b := Basis(Vector3.UP, side * .1) * Basis(Vector3.RIGHT, .192 + _opening * .78)
		return Transform3D(b, goal)
	var height: float = 2.63 + side * .13
	var x: float = 1.64 + .732 * _kick
	var turn: float = .37
	if _type == &"salvo":
		height = 1.932 + side * .37
		x = 2.79 + .45 * _kick
		turn = .88
	var facing := Basis(Vector3.BACK, side * turn) * Basis(Vector3.RIGHT, .901)
	var go := Vector3(side * x, height + _kick * .38, 2.65 - .74 * _kick)
	return Transform3D(facing, go)


func _braced(d: DuelState3D, rig: DuelRig3D) -> void:
	var low: bool = _type == &"shear"
	var raise: float = -.487 if low else -.313
	var slide: float = .169 if low else .49
	var dip: float = .24 if low else -.138
	var punch: float = -.53 if low else .43
	var offset := Vector3(
		d.pattern.side * .17, raise + _kick * punch, -.511 + _split * slide - _kick * .41
	)
	rig.body.position += offset * _brace
	var turn: float = .261 * d.pattern.side
	var angle: float = .188
	var bank: float = -.078 * d.pattern.side
	if low:
		turn = .348 + .311 * sin((d.duration - d.left) * .152)
		bank = .315
		angle = .281
	elif _type == &"mailshot":
		turn = .66
		bank = -.26
	else:
		turn = 0.
		bank = 0.
		angle = .116
	var rotate := Vector3(angle + dip * _split, turn * (1. - _split), bank * (1. - _split))
	rotate.x -= _clash * .11 + _stagger * .241
	rig.body.rotation += rotate * _brace


func elbow(side: float, base: Vector3) -> Vector3:
	if _brace <= 0:
		return base
	var place := Vector3(side * 2.39, 3.54, .32)
	if _type == &"shear":
		place = Vector3(side * 2.76, 1.73 + .54 * side, .429)
		place.y += _split * .528
	elif _type == &"mailshot":
		place = Vector3(side * 2.84, 3.24 + .872 * side, .16 - .52 * side)
	return base.lerp(place, _brace)


func blade(side: float, base: Transform3D) -> Transform3D:
	if _brace <= 0:
		return base
	return base.interpolate_with(_hands[1 if side > 0. else 0], _brace)


func _fly(d: DuelState3D, rig: DuelRig3D) -> void:
	if d.left > 0:
		_spent = false
	var count: int = 1 if _type == &"mailshot" else 3
	_visible = true
	for i: int in 3:
		var disk: MeshInstance3D = _shells[i]
		var a: int = -d.left
		disk.visible = i < count and a >= -14 and a <= ServoReply3D.FLIGHT and not _spent
		if d.returning:
			_spent = true
			disk.visible = i == 0
			if i == 0:
				_send_back(d, rig, disk)
			continue
		if not disk.visible:
			continue
		var lane: int = 0 if i == 0 else (-1 if i == 1 else 1)
		var t: float = smoothstep(-14, 0, a)
		var point: Vector2 = ServoReply3D.shot(d, lane, maxi(0, a))
		var start := rig.body.to_global(Vector3(lane * .72, -.03, 1.21))
		var end := DuelKit3D.at(point, 1.18 + .074 * cos(a * .35))
		disk.global_position = start.lerp(end, t)
		disk.scale = Vector3.ONE * smoothstep(-15, -4, a)
		disk.rotation = Vector3(.18, .32 * a, lane * .23)


func _send_back(d: DuelState3D, rig: DuelRig3D, disk: MeshInstance3D) -> void:
	if d.returning == 14:
		_return = DuelKit3D.at(d.player + d.player.direction_to(d.boss) * .631, 1.22)
	var t: float = 1. - d.returning / 14.
	disk.global_position = _return.lerp(rig.eye(), t) + Vector3.UP * sin(PI * t) * 1.12
	disk.rotation = Vector3(-t * PI * .54, t * TAU * 1.13, -.17)
