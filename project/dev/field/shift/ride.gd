extends RefCounted
## Scripted blocking at the street lift uses the clock and the same pose
## functions as free movement. It never writes to the crew's route or ledger.
const BASE := Vector3(11.02, -.106, -6.553)
const ANGLE := -1.237
const STEPS := 196
const BERTHS: Array[Vector3] = [
	Vector3(-.727, 0, -.582), Vector3(.727, 0, -.582), Vector3(.0, 0, .584)
]
var elapsed: int = -1


func done(skip: bool) -> bool:
	elapsed += 1
	return elapsed >= STEPS or (elapsed >= 16 and skip)


func effect() -> StringName:
	match elapsed:
		32, 63, 81:
			return &"footstep"
		117:
			return &"servo"
		144:
			return &"cash_ding"
	return &""


func height() -> float:
	var t := maxf(0., (elapsed - 147.) / 49.)
	return 5.86 * t * t * (1.7 - .7 * t)


func doors() -> float:
	return 1. - smoothstep(116., 141., elapsed)


func board(actors: Array[ShiftActor01], tick: int) -> void:
	for i: int in actors.size():
		var node := actors[i]
		var p := node.position
		var place := BERTHS[i]
		var to := BASE + place.rotated(Vector3.UP, ANGLE)
		to.y = 0.
		var target := to
		if p.x < 9.39:
			target = Vector3(9.78, 0, -6.14 + place.x * .91)
		elif i == 2 and elapsed < 70:
			target = Vector3(9.84, 0, -6.14)
		var floor_pos := Vector3(p.x, 0, p.z)
		var step := maxf(.076, floor_pos.distance_to(to) / maxf(6., 105. - elapsed))
		var next := floor_pos.move_toward(target, step)
		var d := next - floor_pos
		var yaw := atan2(d.x, d.z) if d.length_squared() > .0001 else ANGLE
		node.rotation.y = lerp_angle(node.rotation.y, yaw, .151)
		node.position = next + Vector3.UP * height()
		node.animate(tick, d.length(), false, false)
		if i == 0 and elapsed > 91:
			node.salute(elapsed - 91)


func pan(camera: Camera3D) -> void:
	var weight := smoothstep(.0, 97., elapsed)
	var target := BASE + Vector3(-.158, 1.683 + height() * .47, .061)
	var eye := BASE + Vector3(-6.145, 2.162 + height() * .19, 3.481)
	var end := Transform3D(Basis.IDENTITY, eye).looking_at(target)
	camera.transform = camera.transform.interpolate_with(end, weight)
	camera.fov = lerpf(camera.fov, 41.7, weight)
