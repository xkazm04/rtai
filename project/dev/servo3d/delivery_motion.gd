class_name DeliveryMotion
extends RefCounted
## Servo's two attacks share the shoulder, hip and foot sockets. The lead blade uses
## exactly the simulation path. The other blade acts as a high counterweight.
var sweep: float = 0.
var sorting: float = 0.
var _side: float
var _turn: float
var _release: float
var _dip: float
var _stroke: float
var _planted: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _from: Vector3
var _to: Vector3
var _age: int = 0
var _stepping: int = 0
var _lift: float
var _tick: int = -1


func pose(d: DuelState3D, rig: DuelRig3D) -> void:
	sweep = 0.
	sorting = 0.
	var elapsed: int = d.duration - d.left
	if d.tick >= d.INTRO and not d.ended() and not d.broken:
		if d.move.id == &"sweep":
			_coil(d, rig.body, elapsed)
		if d.move.id == &"sort":
			_dispatch(d, rig.body, elapsed)
	_step(d, rig)


func _coil(d: DuelState3D, body: MeshInstance3D, elapsed: int) -> void:
	_side = d.pattern.side
	_dip = 1. - smoothstep(0, 21, d.left)
	_release = smoothstep(30, 60, -d.left)
	sweep = smoothstep(0, 26, elapsed) * (1. - _release)
	_turn = smoothstep(-8, 28, -d.left)
	var twist: float = lerpf(.83, -1.03, _turn)
	var transfer: float = (1. - _turn * 2.) * _side
	var weight: float = sin(_turn * PI)
	body.position += Vector3(transfer * .49, -.41 - weight * .24, -.35 + weight * .54) * sweep
	body.rotation += Vector3(.06 + weight * .23, twist * _side, -.19 * transfer) * sweep


func _dispatch(d: DuelState3D, body: MeshInstance3D, elapsed: int) -> void:
	sorting = smoothstep(0, 24, elapsed) * (1. - smoothstep(44, 75, -d.left))
	_stroke = 0.
	for i: int in 3:
		var frame: float = -d.left - DuelPattern3D.INTERVAL * i
		_stroke += smoothstep(-5, 1, frame) * (1. - smoothstep(1, 13, frame))
	var route: float = clampf(-d.left * .05 - 1., -1., 1.) * d.pattern.side
	body.position += Vector3(.21 * route, .66 - .29 * _stroke, -.32) * sorting
	body.rotation += Vector3(-.37 + .31 * _stroke, .17 * route, -.09 * route) * sorting


func rack(wing: MeshInstance3D, side: float) -> void:
	wing.position.y += .33 * sorting
	wing.rotation.x -= .28 * sorting
	wing.rotation.z += side * (.31 * sorting - .18 * sweep)


func blade(side: float, base: Transform3D, rig: DuelRig3D, d: DuelState3D) -> Transform3D:
	var target: Transform3D
	if sorting > 0.:
		target.origin = Vector3(side * 4.25, 2.98 - _stroke * .91, .23)
		target.basis = Basis(Vector3.BACK, -side * .89) * Basis(Vector3.RIGHT, .31)
		return base.interpolate_with(target, sorting)
	if sweep <= 0.:
		return base
	if side == _side:
		# Only blend towards the path while loading. On every active tick this is exact.
		var point: Vector2 = d.pattern.sweep_at(clampi(-d.left, 0, DuelPattern3D.SWING))
		var at: Vector3 = rig.to_local(DuelKit3D.at(point, .66))
		target.origin = Vector3(side * 3.91, 2.54, -.28).lerp(at, _dip)
		var lift: float = sin(_release * PI)
		target.origin += Vector3(-side * .51, 5.36, 2.91) * lift
		var tilt: float = .12 + .59 * (1. - _dip) + .89 * lift
		target.basis = Basis(Vector3.BACK, side * .11) * Basis(Vector3.RIGHT, tilt)
	else:
		target.origin = Vector3(side * 4.15, 3.24 + .75 * _turn, 1.36 - .74 * _turn)
		target.basis = Basis(Vector3.BACK, -side * .68) * Basis(Vector3.RIGHT, 1.05)
	return base.interpolate_with(target, sweep)


# The forearm bears down on the raised centre cap as the sweeping rotor levels off.
func socket(side: float) -> float:
	if side != _side or sweep <= 0.:
		return -.21
	return lerpf(-.21, .35, _dip * (1. - smoothstep(.12, .55, _release)))


func elbow(side: float, base: Vector3, start: Vector3, end: Vector3) -> Vector3:
	if sorting > 0.:
		return base.lerp(Vector3(2.49 * side, 2.68 - .36 * _stroke, .73), sorting)
	if sweep <= 0.:
		return base
	if side != _side:
		return base.lerp(Vector3(2.45 * side, 2.56, 1.58), sweep)
	var bend: Vector3 = Vector3(.74 * side * (1. - _turn), -.46, .18 + _turn * .93)
	return base.lerp(start.lerp(end, .47) + bend, sweep)


func toe(index: int, rig: DuelRig3D) -> Vector3:
	# At a sudden reversal, allow a small skid instead of crossing the legs.
	var rest: Vector3 = _rest(index, rig)
	var offset: Vector3 = _planted[index] - rest
	return rig.to_local(rest + offset.limit_length(1.34))


func _rest(index: int, rig: DuelRig3D) -> Vector3:
	var side: float = index * 2 - 1
	var stance: Vector3 = Vector3(side * 2.28, 0., -.23 + side * .37)
	return rig.to_global(stance.lerp(Vector3(side * 1.64, 0., -.91 + side * .09), sweep))


# The planted foot stays in world space. A short lead moves the free foot ahead
# of the hips during recovery, with alternating steps on turns and sudden stops.
func _step(d: DuelState3D, rig: DuelRig3D) -> void:
	if _tick == d.tick:
		return
	var spawn: bool = _tick < 0
	_tick = d.tick
	if spawn or d.tick <= d.INTRO or d.ended() or d.broken:
		for i: int in 2:
			_planted[i] = _rest(i, rig)
		_age = 0
		return
	var moving: bool = d.stride.length_squared() > .25
	if _age == 0:
		var a: float = _planted[0].distance_to(_rest(0, rig))
		var b: float = _planted[1].distance_to(_rest(1, rig))
		if maxf(a, b) < .18 and not moving:
			return
		_stepping = 1 - _stepping if moving else (0 if a > b else 1)
		_from = _planted[_stepping]
		_to = _rest(_stepping, rig) + DuelKit3D.at(d.stride) * .17
		_lift = clampf(_from.distance_to(_to) * .21, .14, .46)
	_age += 1
	var u: float = _age / 9.
	_planted[_stepping] = _from.lerp(_to, smoothstep(0., 1., u)) + Vector3.UP * sin(PI * u) * _lift
	if _age == 9:
		_age = 0
