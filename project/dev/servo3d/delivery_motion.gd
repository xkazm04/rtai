class_name DeliveryMotion
extends RefCounted
## A high far-side disc counterbalances the low sweep. Single deliveries use
## one lifting arm. In a volley each arm conducts its courier's downbeat.
var sweep: float = 0.
var sorting: float = 0.
var launch: float = 0.
var _side: float
var _turn: float
var _release: float
var _dip: float
var _stroke: float
var _arc: Vector3
var _offset: Vector3
var _lean: Vector3
var _beat: Vector2
var _route: float
var _tip: float
var _push: float
var _column: float
var _brake: float


func pose(d: DuelState3D, rig: DuelRig3D) -> void:
	if d.tick < d.INTRO:
		return
	if d.ended() or d.broken:
		_brake = minf(1., _brake + .23)
		# The raised return folds over a longer arc even if its blend has almost finished.
		var brake_step: float = .089 * maxf(.36, 1. - _release)
		sweep = move_toward(sweep, 0., brake_step)
		sorting = move_toward(sorting, 0., .12)
		launch = move_toward(launch, 0., .12)
		_offset = _offset.move_toward(Vector3.ZERO, .092)
		_lean = _lean.move_toward(Vector3.ZERO, .085)
	else:
		_brake = 0.
		sweep = 0.
		sorting = 0.
		launch = 0.
		_side = d.pattern.side
		_offset = Vector3.ZERO
		_lean = Vector3.ZERO
		var elapsed: int = d.duration - d.left
		match d.move.id:
			&"sweep":
				_coil(d, rig, elapsed)
			&"sort":
				_dispatch(d, elapsed)
			&"drop":
				_hoist(d, elapsed)
	rig.body.position += _offset
	rig.body.rotation += _lean


func _coil(d: DuelState3D, rig: DuelRig3D, elapsed: int) -> void:
	var age: int = -d.left
	_dip = smoothstep(-18, 0, age)
	_release = smoothstep(DuelPattern3D.SWING + 2, 60, age)
	sweep = smoothstep(0, 27, elapsed) * (1. - _release)
	_turn = smoothstep(-6, DuelPattern3D.SWING, age)
	_tip = smoothstep(-39, -19, age) * (1. - _dip)
	var twist: float = lerpf(.78 + .19 * _tip, -1.11, _turn)
	var transfer: float = (1. - _turn * 2.) * _side
	var weight: float = sin(_turn * PI)
	var lift: float = sin(_release * PI)
	_offset = Vector3(transfer * .53, -.53 - weight * .22, -.53 + weight * .78) * sweep
	_offset.y += lift * .39
	_lean = Vector3(.06 + weight * .23 - .21 * lift, twist * _side, -.27 * transfer) * sweep
	if age <= DuelPattern3D.SWING:
		var point: Vector2 = d.pattern.sweep_at(maxi(0, age))
		_arc = rig.to_local(DuelKit3D.at(point, .66))


func _dispatch(d: DuelState3D, elapsed: int) -> void:
	sorting = smoothstep(0, 30, elapsed) * (1. - smoothstep(44, 75, -d.left))
	_column = float(d.pattern.column)
	_stroke = 0.
	_beat = Vector2.ZERO
	for i: int in 3:
		var frame: float = DeliverySort.RELEASE - d.left - DuelPattern3D.INTERVAL * i
		var knock: float = smoothstep(-8, 1, frame) * (1. - smoothstep(1, 15, frame))
		_stroke += knock
		var hand: float = (i - 1.) * d.pattern.side
		_beat += Vector2(1. - maxf(hand, 0.), 1. + minf(hand, 0.)) * knock
	_route = clampf((DeliverySort.RELEASE - d.left) * .05 - 1., -1., 1.) * _side
	var across: float = _route * (1. - .67 * _column)
	_offset = Vector3(.28 * across, .58 - .46 * _stroke, -.56 + .34 * _stroke) * sorting
	_lean = Vector3(-.26 + .39 * _stroke, .35 * across, -.14 * _route) * sorting


func _hoist(d: DuelState3D, elapsed: int) -> void:
	launch = smoothstep(1., 28., elapsed) * (1. - smoothstep(6, 32, -d.left))
	_push = smoothstep(27, d.duration - DuelThreat3D.lock_time(d.move.id), elapsed)
	_stroke = smoothstep(0., 12., 30 - d.left) * (1. - smoothstep(1, 13, -d.left))
	var kick: float = sin(PI * _push)
	_offset = Vector3(-.39 + .49 * _push, -.28 + .51 * kick - .15 * _stroke, -.37 + .42 * _push)
	_offset *= launch
	var aim: float = lerpf(-.15, .12, _push) + .21 * _stroke
	_lean = Vector3(aim, -.43 * (1. - _push), .21 - .28 * _push) * launch


func stance(side: float) -> Vector3:
	var z: float = -.23 + side * .37 - .35 * sorting
	var base := Vector3(side * (2.28 - .32 * launch + .19 * sorting), 0., z + .24 * launch)
	return base.lerp(Vector3(1.48 * side, 0, -1.14 + .14 * side * _side), sweep)


func rack(wing: MeshInstance3D, side: float) -> void:
	wing.position.y += .19 * sorting + .19 * launch
	wing.rotation.x -= .24 * sorting + .24 * launch
	wing.rotation.z += side * (.32 * sorting - .24 * sweep + .09 * launch)


func blade(side: float, base: Transform3D) -> Transform3D:
	var target: Transform3D
	if sorting > 0.:
		var stroke: float = _beat.x if side < 0. else _beat.y
		var span: float = 5.48 + .14 * stroke - .75 * _column
		var reach: float = .02 + .86 * stroke + .81 * _column
		target.origin = Vector3(side * span, 4.46 - stroke * 1.43 - .19 * side * _route, reach)
		target.basis = Basis(Vector3.BACK, -side * .63) * Basis(Vector3.RIGHT, .95 + .23 * stroke)
		return base.interpolate_with(target, sorting)
	if launch > 0.:
		return base.interpolate_with(_serve(side), launch)
	if sweep <= 0.:
		return base
	if side == _side:
		var load_up := Vector3(side * (3.99 + .29 * _tip), 1.24 - .38 * _tip, -.11 - .65 * _tip)
		target.origin = load_up.lerp(_arc, _dip)
		var tilt: float = .13 + .25 * (1. - _dip) + .93 * sin(_release * PI)
		target.basis = Basis(Vector3.BACK, side * .095) * Basis(Vector3.RIGHT, tilt)
		var blade_pose: Transform3D = base.interpolate_with(target, sweep)
		# Fold the disc up on the return so the recovery cannot read as a second swing.
		var tuck: float = _return_arc()
		blade_pose.origin += Vector3(0., 3.33, 1.85) * tuck
		# Pull clear of the rack as a stagger folds the counterbalanced torso.
		blade_pose.origin.z += 3.12 * sweep * (1. - sweep) * _brake * _turn * (1. - _release)
		blade_pose.basis *= Basis(Vector3.RIGHT, -1.31 * tuck)
		return blade_pose
	target.origin = Vector3(side * 4.81, 3.81 + .54 * _turn, 1.96 - 1.43 * _turn)
	target.basis = Basis(Vector3.BACK, -side * .68) * Basis(Vector3.RIGHT, 1.05)
	return base.interpolate_with(target, sweep)


func _return_arc() -> float:
	var weight: float = minf(1., sweep / maxf(.001, 1. - _release))
	return sin(_release * PI) * weight


func _serve(side: float) -> Transform3D:
	if side > 0.:
		return Transform3D(Basis(Vector3.RIGHT, .14), Vector3(3.79, .91 + .36 * _push, 2.26))
	var pass_out := Vector3(-3.64 - 1.24 * _push, 2.12 + .49 * _push - .66 * _stroke, 2.26)
	pass_out.z += .86 * _push + .37 * _stroke
	return Transform3D(Basis(Vector3.RIGHT, .21 + .83 * _push), pass_out)


func socket(side: float) -> float:
	var bearing: float = 0.
	if side == _side and sweep > 0.:
		bearing = minf(1., sweep * 2.) * (1. - smoothstep(.12, .55, _release))
	elif side > 0.:
		bearing = launch
	return lerpf(-.21, .35, bearing)


func elbow(side: float, base: Vector3, start: Vector3, end: Vector3) -> Vector3:
	if sorting > 0. or launch > 0.:
		var reach: Vector3 = start.lerp(end, .47) + Vector3(.34 * side, -.54, .38)
		return base.lerp(reach, maxf(sorting, launch))
	if sweep <= 0.:
		return base
	if side != _side:
		return base.lerp(Vector3(2.64 * side, 2.84, 1.67), sweep)
	var bend := Vector3(.65 * side * (1. - _turn), -.33, .38 + _turn * .71)
	return base.lerp(start.lerp(end, .47) + bend, sweep)
