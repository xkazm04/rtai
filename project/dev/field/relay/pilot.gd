extends RefCounted
## Scripted runner. Steering, aim speed, cells, collisions and pulse reach match live play.

const Run := preload("run.gd")
const Route := preload("route.gd")
const Command := preload("command.gd")


func steer(state: Run, cmd: Command) -> void:
	var gate := state.course.closest_gate()
	var t := state.tick / 60.
	var target_x := sin(t * .91) * .94
	var remaining := (gate.marker - state.meters) if gate else 99.
	if gate and gate.side != 0. and remaining < 7.3:
		target_x = -gate.side * 1.18
	cmd.hop = remaining < state.speed * .39 and gate.side == 0. and state.jump == 0.
	cmd.motion = Vector2(
		clampf((target_x - state.eye.x) * 2. - state.slide * .08, -1., 1.), -.17 * sin(t * .71)
	)
	var next := _choose(state)
	cmd.lift = false
	var desired := Vector2(sin(t * 1.14) * .047, .012)
	cmd.pulse = false
	if gate and gate.side != 0. and remaining < 8.7 and remaining > 3.1 and _prefer_panel(gate):
		var delta := gate.panel(state.meters) - state.eye
		desired = Vector2(atan2(delta.x, -delta.z), asin(delta.normalized().y))
		cmd.lift = state.panel == gate and state.cells >= Run.LIFT
	elif next:
		var delta := next.position - state.eye
		desired = Vector2(atan2(delta.x, -delta.z), asin(delta.normalized().y))
		cmd.pulse = (
			desired.distance_to(state.aim) < .051 and (state.cells > 1 or next.kind == &"relay")
		)
	if state.link.live:
		cmd.pulse = true
	cmd.aim = ((desired - state.aim) * .163).limit_length(.031)


func _prefer_panel(gate: Route.Gate) -> bool:
	return (
		(gate.marker > 56. and gate.marker < 70.)
		or (gate.marker > 135. and gate.marker < 148.)
		or (gate.marker > 246. and gate.marker < 265.)
	)


func _choose(state: Run) -> Route.Flight:
	if state.link.live:
		return state.course.flights[-1]
	for drone: Route.Flight in state.course.flights:
		if drone.passed or drone.layers == 0:
			continue
		var distance := -drone.position.z
		if distance < 3. or distance > (19.8 if drone.kind == &"relay" else 12.4):
			continue
		if state.course.obscured(state.eye, drone.position):
			continue
		return drone
	return null
