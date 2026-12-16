class_name RelayImpact02
extends RefCounted
## Each target owns one receipt. Contact and handedness are recorded at
## pulse time, before the next flight update can move the target.

var ordinal: int
var tick := -100
var relative: Vector3
var side: float
var amplified: bool


func record(eye: Vector3, direction: Vector3, center: Vector3, frame: int, boost: bool) -> void:
	ordinal += 1
	tick = frame
	amplified = boost
	var closest := eye + direction * direction.dot(center - eye)
	relative = (closest - center).limit_length(.42)
	side = signf(relative.x) if absf(relative.x) > .035 else signf(-center.x)
	if side == 0.:
		side = 1.


func flinch(frame: int) -> Vector3:
	var t := frame - tick
	if t < 0 or t > 22:
		return Vector3.ZERO
	var attack := sin(t * .392 + .13) * exp(-t * .143)
	var power := attack * (1.42 if amplified else 1.)
	return Vector3(-.413 - relative.y * .33, side * .26, -side * .61) * power
