extends RefCounted
## Conversation close-ups are anchored to a person or their work surface.
## Follow the party again as soon as the player returns to the walkable quay.
const REBUTTAL: Array[int] = [
	ShiftCase01.Page.PROVE,
	ShiftCase01.Page.TESTIFY,
	ShiftCase01.Page.OWE,
	ShiftCase01.Page.WARNING,
	ShiftCase01.Page.FAVOR
]
const RESULT: Array[int] = [ShiftCase01.Page.FINDING, ShiftCase01.Page.RETRY]
const HEIGHTS: Array[float] = [1.71, 2.26, 1.469]
var _mix: float = 0.
var _angle: float = 0.
var _eye := Vector3.ZERO
var _target := Vector3.ZERO


func view(c: ShiftCase01, camera: Camera3D, at: Vector3) -> void:
	if c.quay.open and not c.debt and c.mode == ShiftCase01.Mode.WALK:
		_arrival(camera, at)
		if c.ride.elapsed >= 0:
			c.ride.pan(camera)
	var close: bool = c.mode == ShiftCase01.Mode.TALK
	var shoot: bool = false
	if close and c.site == ShiftQuay01.Site.DESK and c.page in REBUTTAL:
		var tight := c.page in [ShiftCase01.Page.TESTIFY, ShiftCase01.Page.WARNING]
		_eye = Vector3(-1.073, 2.17, 4.77) if tight else Vector3(-1.717, 2.458, 5.842)
		_target = Vector3(1.751, 2.074, -.674) if tight else Vector3(1.36, 1.785, -.657)
		_angle = 38.3 if tight else 40.7
		shoot = true
	elif close and c.page in RESULT:
		var side := -1. if c.site == ShiftQuay01.Site.SCALE else 1.
		var distance := 4.986 if c.leader == 2 else 4.657
		_eye = Vector3(.986 * side, 2.193, distance)
		_target = Vector3(.026, HEIGHTS[c.leader] - (.489 if c.leader == 0 else .323), -.121)
		_angle = 39.
		shoot = true
	var blend: float = 1. if shoot else .0
	_mix = move_toward(_mix, blend, .028 if shoot else .042)
	if _mix <= .0:
		return
	var u := smoothstep(.0, 1., _mix)
	var follow := (
		Vector3(.028, .042, -.182) * smoothstep(13., 161., c.age) if shoot else Vector3.ZERO
	)
	var end := Transform3D(Basis.IDENTITY, at + _eye + follow).looking_at(at + _target)
	camera.transform = camera.transform.interpolate_with(end, u)
	camera.fov = lerpf(camera.fov, _angle, u)


func _arrival(camera: Camera3D, at: Vector3) -> void:
	var exit := ShiftQuay01.SPOTS[ShiftQuay01.Site.EXIT]
	var left := Vector2(at.x, at.z).distance_to(exit)
	var phase := 1. - smoothstep(1.48, 9.61, left)
	if phase <= .0:
		return
	var end := Transform3D(Basis.IDENTITY, at + Vector3(-3.538, 3.318, 7.883))
	end = end.looking_at(at + Vector3(1.37, 1.436, -.831))
	camera.transform = camera.transform.interpolate_with(end, phase)
	camera.fov = lerpf(camera.fov, 41.53, phase)
