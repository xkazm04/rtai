class_name DeliverySort
extends RefCounted
## Two orbiting couriers and a third from the spine form up behind their assigned
## marks. Their parcels detach independently. The simulation owns every impact.
const HOVER: float = 5.06
const RELEASE: float = 23.
const SIZE: float = 1.29
const HALF_HEIGHT: float = .27
const LATCH: float = .14

var parcels: Array[MeshInstance3D] = []
var _spare: MeshInstance3D


func setup(kit: DuelKit3D, rig: DuelRig3D) -> void:
	_spare = kit.part(rig, &"Drone", 2)
	_spare.visible = false
	rig.drones.append(_spare)
	for i: int in 3:
		var parcel: MeshInstance3D = kit.part(rig, &"Parcel", 2)
		parcel.visible = false
		parcels.append(parcel)


func dispatch(d: DuelState3D, rig: DuelRig3D) -> void:
	var active: bool = d.move.id == &"sort" and not d.ended() and not d.broken
	if not active:
		_spare.visible = false
		for box: MeshInstance3D in parcels:
			box.visible = false
		return
	var launch: float = smoothstep(0, 15, d.duration - d.left)
	_spare.position = Vector3(0, 3.86, -1.52)
	_spare.rotation = Vector3.ZERO
	for i: int in 3:
		var side: float = (i - 1) * d.pattern.side
		var courier: MeshInstance3D = _spare if i == 1 else rig.drones[0 if side < 0 else 1]
		var until: int = d.left + i * DuelPattern3D.INTERVAL
		var mark: Vector3 = rig.to_local(DuelKit3D.at(d.pattern.marks[i]))
		_flight(courier, mark, side, until, launch)
		_parcel(i, courier, mark, until, launch)


func _flight(drone: MeshInstance3D, mark: Vector3, side: float, until: int, launch: float) -> void:
	var enter: float = 1. - smoothstep(26, 40, until)
	var leave: float = 1. - smoothstep(-38, -7, until)
	var weight: float = launch * (1. - leave)
	var sideward: float = side * (4.72 - .84 * enter)
	var stage: Vector3 = Vector3(sideward, 4.91 + .89 * (1. - absf(side)), 2.67)
	var high: float = HOVER + .15 * (1. - absf(side))
	var over: Vector3 = mark + Vector3.UP * high
	var curve: float = sin(enter * PI)
	var flight: Vector3 = stage.lerp(over, enter)
	flight += Vector3(side * .62, .68, 0.) * curve
	flight.y += (1. - enter) * sin(until * .21) * .15
	flight.y += smoothstep(0, 6, RELEASE - until) * .54
	flight.z += 1.26 * sin(leave * PI)
	drone.position = drone.position.lerp(flight, weight)
	if drone == _spare:
		drone.visible = weight > .04
		drone.position.y += 2.11 * sin(weight * PI)
	var bank: Vector3 = Vector3(
		.28 * curve - .38 * sin(leave * PI), -side * .46, .30 * side * curve
	)
	drone.rotation = drone.rotation.lerp(bank, weight)


func _parcel(i: int, courier: MeshInstance3D, mark: Vector3, until: int, launch: float) -> void:
	var box: MeshInstance3D = parcels[i]
	var size: float = SIZE * launch * (1. - smoothstep(3, 12, -until))
	box.visible = size > .01
	if not box.visible:
		return
	var turn: float = clampf(1. - until / RELEASE, 0., 1.)
	var grip: Vector3 = courier.position - courier.basis.y * (LATCH + HALF_HEIGHT * size)
	var pose: Basis = courier.basis
	if turn > 0.:
		var high: float = HOVER + (.15 if i == 1 else 0.)
		var origin: Vector3 = mark + Vector3.UP * (high - LATCH - HALF_HEIGHT * SIZE)
		var kick: float = smoothstep(0, 4, -until) * (1. - smoothstep(4, 10, -until))
		pose *= Basis(Vector3.UP, turn * PI * (1. if i == 1 else -1.))
		pose *= Basis(Vector3.RIGHT, turn * PI + .21 * kick)
		grip = origin.lerp(mark + Vector3.UP * (HALF_HEIGHT * size), turn * turn)
		grip.y += .18 * kick
	box.transform = Transform3D(pose.scaled(Vector3.ONE * size), grip)
