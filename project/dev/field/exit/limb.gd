extends RefCounted
## Two-link position solver. Lengths are enforced in the moving road
## frame. The root follows the still airborne or sliding torso.
const DT := SimClock.TICK_DT
var _joint := Vector3.ZERO
var _tip := Vector3.ZERO
var _old_joint := Vector3.ZERO
var _old_tip := Vector3.ZERO
var _reach := Vector2.ZERO
var _arm: bool
var _side: float
var _slot: int


func set_up(slot: int, side: float, arm: bool) -> void:
	_slot = slot
	_arm = arm
	_side = side
	_reach = Vector2(.323, .402) if arm else Vector2(.43, .526)


func release(pose: Array[Transform3D], impulse: Vector3) -> void:
	var hand := pose[_slot + 1]
	_joint = hand.origin
	_tip = _joint - hand.basis.y * _reach.y
	var out := Vector3(_side * (3.28 if _arm else 1.83), 0., 0.)
	var speed: Vector3 = out + impulse * (.591 if _arm else -.117)
	_old_joint = _joint - speed * DT * .52
	_old_tip = _tip - speed * DT


func solve(pose: Array[Transform3D], anchor: Transform3D, ground: float, weight: float) -> void:
	var offset := Vector3(.248 * _side, .396, 0) if _arm else Vector3(.114 * _side, 0, 0)
	var base: Vector3 = anchor * offset
	var down: Vector3 = -anchor.basis.y
	var out: Vector3 = anchor.basis.x * _side
	var rest: Vector3 = out * .81 + down * .162 if _arm else down + .261 * out
	_predict(base, rest.normalized(), ground)
	for i: int in 4:
		var delta_tip: Vector3 = _tip - _joint
		var excess: Vector3 = delta_tip - delta_tip.normalized() * _reach.y
		_joint += excess * .47
		_tip -= excess * .53
		_joint = _length(base, _joint, _reach.x, ground + .093)
		var upper: Vector3 = (_joint - base).normalized()
		var axis: Vector3 = rest.normalized() if _arm else down
		upper = _limit(upper, axis, 1.72 if _arm else 1.44)
		_joint = _length(base, base + upper, _reach.x, ground + .081)
		var lower: Vector3 = _limit(_joint.direction_to(_tip), upper, 2.24 if _arm else 2.19)
		_tip = _length(_joint, _joint + lower, _reach.y, ground + .044)
	_store(pose, base, weight)


func _predict(base: Vector3, rest: Vector3, ground: float) -> void:
	var g := Vector3.DOWN * 18.7 * DT * DT
	var v: Vector3 = (_joint - _old_joint) * (.71 if _joint.y < ground + .124 else .947)
	var w: Vector3 = (_tip - _old_tip) * (.73 if _tip.y < ground + .096 else .969)
	_old_joint = _joint
	_old_tip = _tip
	var settle: float = .066 if _arm else .116
	_joint += (g + v).limit_length(.178)
	_joint = _joint.lerp(base + rest * _reach.x, settle)
	_tip += (g + w).limit_length(.219)


func _length(root: Vector3, tip: Vector3, reach: float, floor_y: float) -> Vector3:
	var d: Vector3 = root.direction_to(tip)
	if d.is_zero_approx():
		d = Vector3.RIGHT * _side
	var cutoff: float = clampf((floor_y - root.y) / reach, -1., 1.)
	if d.y < cutoff:
		var along := Vector3(d.x, 0, d.z).normalized()
		if along.is_zero_approx():
			along = Vector3.RIGHT * _side
		d = along * sqrt(maxf(0., 1. - cutoff * cutoff)) + Vector3.UP * cutoff
	return root + d * reach


func _limit(v: Vector3, axis: Vector3, max_angle: float) -> Vector3:
	var opening: float = axis.dot(v)
	if opening > cos(max_angle):
		return v
	var lateral: Vector3 = (v - axis * opening).normalized()
	if lateral.is_zero_approx():
		return axis
	return axis * cos(max_angle) + lateral * sin(max_angle)


func _store(pose: Array[Transform3D], root: Vector3, weight: float) -> void:
	var upper: Basis = pose[_slot].basis
	var lower: Basis = pose[_slot + 1].basis
	var first := Quaternion(-upper.y, root.direction_to(_joint))
	var second := Quaternion(-lower.y, _joint.direction_to(_tip))
	upper = (Basis(Quaternion.IDENTITY.slerp(first, weight)) * upper).orthonormalized()
	lower = (Basis(Quaternion.IDENTITY.slerp(second, weight)) * lower).orthonormalized()
	pose[_slot] = Transform3D(upper, root)
	pose[_slot + 1] = Transform3D(lower, root - upper.y * _reach.x)
