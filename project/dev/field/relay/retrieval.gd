class_name RelayRetrieval02
extends RefCounted
## Once the carrier's rings release, keep the magnetic link on it while the package
## travels home. A short break in aim or trigger pressure lets the tether slip.

const TICKS := 47
const CONE := .969

var live: bool
var drawing: bool
var progress: int
var core: Vector3
var _slack: int


func step(eye: Vector3, direction: Vector3, origin: Vector3, held: bool) -> void:
	var line := eye.direction_to(origin)
	drawing = line.dot(direction) > CONE and held
	if drawing:
		progress = mini(progress + 1, TICKS)
		_slack = 8
	elif _slack > 0:
		_slack -= 1
	else:
		progress = maxi(0, progress - 1)
	var t := float(progress) / TICKS
	var r := maxf(.74, eye.distance_to(origin) - .71)
	var reach := exp(lerpf(log(r), log(.74), t))
	var arch := Vector3.UP * .14 * sin(t * PI)
	core = eye + (line + arch).normalized() * reach
