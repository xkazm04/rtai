class_name RelayRoute02
extends RefCounted
## Route is measured from the first gangway. Drones enter the next carriage before
## a pulse can reach them. Each gate is only tested as the runner crosses its leading face.

const FINISH := 356.
const NEED := 18
const RANGE := 24.
const RELAY_LAYERS := 7


class Flight:
	extends RefCounted
	var serial: int
	var kind: StringName
	var marker: float
	var layers: int
	var position: Vector3
	var blink: int
	var passed: bool
	var facing: float
	var impact := RelayImpact02.new()

	func _init(id: int, station: float, type: StringName) -> void:
		serial = id
		marker = station
		kind = type
		layers = 1
		if type == &"shield":
			layers = 2
		elif type == &"relay":
			layers = RELAY_LAYERS

	func tag(eye: Vector3, direction: Vector3, frame: int, amplified: bool) -> void:
		if passed or layers == 0:
			return
		impact.record(eye, direction, position, frame, amplified)
		layers = maxi(0, layers - (2 if amplified else 1))
		blink = 11

	func fly(meters: float, t: float) -> void:
		blink = maxi(0, blink - 1)
		var d := marker - meters
		var seed_phase := serial * 3.48
		var sign_x := -1. if serial % 2 == 0 else 1.
		var weave := .61 + minf(.0029 * marker, 1.)
		var w := t * (1.71 + weave * .31) + seed_phase
		var x := sign_x * 2.04 + weave * sin(w)
		var y := 2.92 + sin(.67 * w) * .59
		if serial == 0:
			x = -2.41 + .56 * sin(w)
			y = 3.8 - .48 * sin(1.82 * t)
		elif serial == 1:
			x = 2.33 + .59 * sin(t)
			y = 3.2 + .49 * sin(t)
		elif serial % 4 == 2:
			x = 3.06 * cos(w * .71 - (1.6 if serial == 2 else 0.))
		if kind == &"relay":
			x = sin(t * 2.7) * 3.08
			y = 2.96 + .77 * sin(t * 3.71)
			d = minf(d, 7. + maxf(0., d - 7.) * .479)
		var clearance := smoothstep(1.81, 3.04, absf(x))
		y = minf(y, 3.81 - .63 * clearance)
		position = Vector3(x, y, -d)
		if d < 4.2:
			position.y += (4.2 - d) * 1.17
		facing = -.13 * x + .19 * sin(w * .84)


class Gate:
	extends RefCounted
	var marker: float
	var side: float
	var retract: int
	var passed: bool

	func _init(station: float, lane: float) -> void:
		marker = station
		side = lane

	func lower() -> void:
		passed = true
		retract = 20

	func panel(meters: float) -> Vector3:
		return Vector3(side * .93, 1.066, meters - marker + .03)

	func collides(x: float, height: float) -> bool:
		if side == 0:
			return height < .68
		return x * side > -.41


var distance: float
var flights: Array[Flight] = []
var gates: Array[Gate] = []


func _init() -> void:
	for i: int in 39:
		var kind: StringName = &"post"
		if i >= 6 and i % 3 == 0:
			kind = &"shield"
		if i in [5, 14, 21, 28, 35]:
			kind = &"boost"
		var marker := 6.5 + i * 8.01 + sin(i * 1.68) * 1.81
		var delta := wrapf(marker - 17., -12., 12.)
		if absf(delta) < 1.86:
			marker += (1.86 - absf(delta)) * signf(delta)
		flights.append(Flight.new(i, marker, kind))
	flights.append(Flight.new(39, 354., &"relay"))
	var lanes: Array[int] = [
		0, 1, -1, 0, -1, 0, 1, -1, 1, 0, 0, -1, 1, 0, -1, 0, 1, -1, 0, 1, 0, -1
	]
	for i: int in lanes.size():
		var marker := 28. + i * 14.23 + sin(i * 1.53) * 1.69
		gates.append(Gate.new(marker, lanes[i]))
	animate(0., 0.)


func closest_gate() -> Gate:
	for gate: Gate in gates:
		if not gate.passed:
			return gate
	return null


func clear_path() -> void:
	# A relay unlock can come before the final stack crosses the camera.
	if closest_gate() == gates[-1]:
		gates[-1].lower()


func animate(meters: float, seconds: float) -> void:
	distance = meters
	for gate: Gate in gates:
		gate.retract = maxi(0, gate.retract - 1)
	for drone: Flight in flights:
		if not drone.passed:
			drone.fly(meters, seconds)
			drone.passed = drone.position.z >= 1. or (drone.layers <= 0 and drone.blink == 0)


func acquire(eye: Vector3, direction: Vector3, tolerance: float = .052) -> Flight:
	var best: Flight
	var error := 1.
	for drone: Flight in flights:
		if drone.passed or drone.layers == 0 or drone.position.z > -1.:
			continue
		var delta := drone.position - eye
		var depth := delta.dot(direction)
		if depth < 1. or depth > RANGE:
			continue
		var miss := (delta - direction * depth).length()
		var radius := .615 + depth * tolerance
		if drone.kind == &"relay":
			radius += .729
		if miss < error * radius and not obscured(eye, drone.position):
			error = miss / radius
			best = drone
	return best


func panel_lock(eye: Vector3, direction: Vector3) -> Gate:
	var gate := closest_gate()
	if not gate or gate.side == 0. or gate.marker - distance > 13.:
		return null
	var delta := gate.panel(distance) - eye
	var depth := delta.dot(direction)
	if depth < .21 or gate.marker - distance < .16:
		return null
	return gate if (delta - direction * depth).length() < .83 + .037 * depth else null


func obscured(eye: Vector3, dest: Vector3) -> bool:
	var gate := closest_gate()
	if not gate or gate.side == 0.:
		return false
	var d := (gate.marker - distance) / -dest.z
	if d < 0. or d > 1.:
		return false
	var pos := eye.lerp(dest, d)
	return pos.y < 2.17 and pos.x * gate.side >= -.21
