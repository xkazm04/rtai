extends RefCounted
## An impact transfers the running pose to four constrained limbs.
## All points are local to the road. Only the visual pose is written.
const LIMB := preload("res://dev/field/exit/limb.gd")
const DT := SimClock.TICK_DT
var style: int
var _chains: Array[LIMB] = []
var _spin := Vector3.ZERO
var _axis := Quaternion.IDENTITY
var _head := Quaternion.IDENTITY
var _settle := Quaternion.IDENTITY
var _impact_y: float
var _direction: float
var _crush: bool


func _init() -> void:
	for i: int in 4:
		var joint := LIMB.new()
		joint.set_up(i * 2 + 2, -1. if i < 2 else 1., bool(i % 2))
		_chains.append(joint)


func release(
	parts: Array[Transform3D], lateral: float, speed: float, slide: bool, variant: float
) -> void:
	_direction = signf(lateral) if lateral else 1.
	_crush = slide
	_axis = parts[0].basis.get_rotation_quaternion()
	_head = parts[1].basis.orthonormalized().get_rotation_quaternion()
	_impact_y = parts[0].origin.y
	var turn: float = _direction * (.796 + variant * .432)
	var tilt: float = _direction * PI * .5
	_settle = Quaternion.from_euler(Vector3(.0, turn, tilt))
	var twist := Vector3(
		.801 + variant * .32, _direction * .327, -_direction * (.71 - .23 * variant)
	)
	if style == 1:
		twist = Vector3(
			.34 + variant * .613, _direction * .918, -_direction * (.199 + variant * .164)
		)
	elif style == 0:
		twist = Vector3(-.576 + variant * .318, _direction * .611, _direction * .538)
	var force: float = .837 + variant * .269 if style != 2 else 1.029 + variant * .191
	_spin = twist.normalized() * clampf(speed * .29, 7.8, 13.4) * force
	if _crush:
		_spin = Vector3(.942, turn * .56, _direction * 8.74)
	var impulse := Vector3(-lateral, -5.61, speed * .54)
	for chain: LIMB in _chains:
		chain.release(parts, impulse)


func step(parts: Array[Transform3D], age: int, lift: float) -> void:
	var t: float = age * DT
	var fall: float = smoothstep(.651, .843, t)
	if _crush:
		fall = smoothstep(.021, .164, t)
	var settle: float = .031 + .52 * fall if fall else 0.
	var roll := Quaternion(_spin.normalized(), _spin.length() * DT)
	_axis = (roll * _axis).normalized().slerp(_settle, settle)
	_spin *= .715 if fall > .5 else .996
	var lag: float = .203 - .123 * smoothstep(.0, .53, t)
	var face: Quaternion = _axis * Quaternion(Vector3.RIGHT, -.438 * exp(-t * 3.1))
	_head = _head.slerp(face, lag + .28 * fall)
	var root := Vector3(0, _elevation(t, lift), 0.)
	var hips := Transform3D(Basis(_axis), root)
	parts[0] = hips
	var neck: Vector3 = hips * Vector3(0, .504, 0)
	parts[1] = Transform3D(Basis(_head).scaled(Vector3.ONE * 1.117), neck)
	for chain: LIMB in _chains:
		chain.solve(parts, hips, .0, smoothstep(.0, .093, t) * .311 + .676)


func _elevation(t: float, lift: float) -> float:
	var y: float = maxf(.229, lift + _impact_y)
	if _crush:
		y = lerpf(_impact_y, .201, smoothstep(.0, .106, t))
		y += .049 * absf(sin(t * 29.31)) * exp(-t * 6.37)
		return y
	var land: float = maxf(.0, t - .762)
	var rebound: float = .189 * absf(sin(land * 24.)) * exp(-land * 8.17)
	return maxf(.261 + rebound, y)
