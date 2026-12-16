extends RefCounted
## Rigid mechanical feet. A fixed world anchor holds the weight while the other
## sole swings through an arc to its new stance. Relative yaw untwists the ankle
## without spinning the support foot in place during the wind-up.
var sway: float = 0.
var _anchors: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _yaws: Array[float] = [0., 0.]
var _start: Vector3
var _end: Vector3
var _start_angle: float
var _end_angle: float
var _step: int = 0
var _ticks: int = 0
var _foot: int = 0
var _lift: float = 0.
var _planted: bool = false


## Turn on the same line the move will follow. Lead-in smoothing ends just
## before lock so the pose already shows the final bearing on the cue.
static func bearing(d: DuelState3D, yaw: float) -> float:
	var move: StringName = d.move.id
	var axis: Vector2 = d.facing
	if move == &"rush" and -d.left <= d.RUSH_TICKS:
		var travel: Vector2 = d.origin.direction_to(d.destination())
		if not travel.is_zero_approx():
			axis = travel
	var track: float = 0.
	if d.tick >= d.INTRO and not d.broken and not d.ended():
		var until: int = d.left - DuelThreat3D.lock_time(move)
		track = (1. - smoothstep(0., 12., until)) * (1. - smoothstep(0., 14., -d.left))
	return lerp_angle(yaw, atan2(axis.x, axis.y), lerpf(.16, 1., track))


func place(d: DuelState3D, rig: DuelRig3D, left: Vector3, right: Vector3) -> void:
	var a: Vector3 = rig.transform * left
	var b: Vector3 = rig.transform * right
	# During a boost both feet ride the frame. The rig keys its own landing.
	var jet: bool = d.move.id == &"rush" and d.left <= 0 and -d.left <= d.RUSH_TICKS
	if not _planted or d.tick <= d.INTRO or jet:
		_anchors[0] = a
		_anchors[1] = b
		_yaws.fill(rig.rotation.y)
		_planted = true
		_step = 0
		sway = 0.
		return
	if _step == 0:
		if d.ended() or d.broken:
			sway = 0.
			return
		var moving: bool = d.stride.length_squared() > .36
		var l: float = _anchors[0].distance_to(a)
		var r: float = _anchors[1].distance_to(b)
		if maxf(l, r) < .17 and not moving:
			sway = 0.
			return
		_foot = 1 - _foot if moving and absf(l - r) < .76 else (0 if l > r else 1)
		_start = _anchors[_foot]
		_end = (a if _foot == 0 else b) + DuelKit3D.at(d.stride) * .15
		_start_angle = _yaws[_foot]
		_end_angle = rig.rotation.y
		var reach: float = _start.distance_to(_end)
		_lift = clampf(reach * .25, .13, .52)
		_ticks = 7 if maxf(l, r) > 1.16 else 10
	_advance()
	# Permit a short skid on sudden reversals before either leg can cross.
	_anchors[0] = a + (_anchors[0] - a).limit_length(minf(.78 * absf(left.x), 1.22))
	_anchors[1] = b + (_anchors[1] - b).limit_length(minf(.78 * absf(right.x), 1.22))


func _advance() -> void:
	_step += 1
	var u: float = float(_step) / _ticks
	var high: float = _lift * sin(PI * u)
	var weight: float = smoothstep(0., 1., u)
	_anchors[_foot] = _start.lerp(_end, weight) + Vector3.UP * high
	_yaws[_foot] = lerp_angle(_start_angle, _end_angle, weight)
	sway = (.5 - _foot) * high
	if _step == _ticks:
		_step = 0


func ankle(i: int, rig: DuelRig3D) -> Vector3:
	return rig.transform.inverse() * _anchors[i]


func turn(i: int, rig: DuelRig3D) -> float:
	return clampf(angle_difference(rig.rotation.y, _yaws[i]), -.46, .46)
