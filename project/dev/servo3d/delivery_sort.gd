class_name DeliverySort
extends RefCounted
## Lane assignment is visible in the formation itself. Each loaded courier is
## above its locked contact by the cue, whether the run is across or in depth.
const HOVER: float = 3.88
const RELEASE: float = 23.
const SIZE: float = 1.29
const HALF_HEIGHT: float = .27
const LATCH: float = .14

var parcels: Array[MeshInstance3D] = []
var _spare: MeshInstance3D
var _recall: float = 0.
var _out: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]


func setup(kit: DuelKit3D, rig: DuelRig3D) -> void:
	_spare = kit.part(rig, &"Drone", 2)
	_spare.visible = false
	rig.drones.append(_spare)
	for i: int in 3:
		var parcel: MeshInstance3D = kit.part(rig, &"Parcel", 2)
		parcel.visible = false
		parcels.append(parcel)


func _orbit(d: DuelState3D, rig: DuelRig3D, i: int, clear: float) -> void:
	var side: float = 2. * i - 1.
	var t: float = d.tick * SimClock.TICK_DT
	var dock: Vector3 = rig.body.transform * rig.vents[i].position
	var hover := Vector3(
		side * (5.1 + .68 * sin(t * 1.9)), 3.45 + .53 * sin(t * 3 + i), 2.3 + cos(t * 2)
	)
	var active: float = smoothstep(d.INTRO, d.INTRO + 21, d.tick)
	hover += Vector3(side * .37, .24, .12) * active
	if d.move.id == &"sort":
		var lane: float = (
			smoothstep(0, 17, d.duration - d.left) * (1. - smoothstep(51, 74, -d.left))
		)
		hover += Vector3(side * 1.22, .61, 1.73) * lane
	if d.broken and d.move.id == &"sweep":
		clear = smoothstep(.08, .47, clear)
	hover += Vector3(side * 1.74, 1.11, -.52) * clear
	if d.move.id == &"shear" and not d.broken:
		var retreat: float = (
			smoothstep(0, 16, d.duration - d.left) * (1. - smoothstep(19, 41, -d.left))
		)
		hover += Vector3(side * 1.72, .69, -1.871) * retreat
	var drone: MeshInstance3D = rig.drones[i]
	drone.position = dock.lerp(hover, smoothstep(DuelIntro3D.CUT, d.INTRO - 6, d.tick))
	drone.rotation = Vector3(.08 * sin(t), -side * .43, .21 * cos(t * 3 + i))
	if i == 0 and d.move.id == &"drop" and d.left > -32 and d.tick >= d.INTRO:
		_drop(d, rig, drone)


func _drop(d: DuelState3D, rig: DuelRig3D, drone: MeshInstance3D) -> void:
	var over: Vector3 = rig.to_local(DuelKit3D.at(d.target))
	var lock: int = DuelThreat3D.lock_time(d.move.id)
	var launch: float = 1. - smoothstep(lock, d.duration - 6, d.left)
	var turn: float = smoothstep(3, 32, -d.left)
	var fly: float = launch * (1. - turn)
	var lift: float = sin(fly * PI)
	var load_up: float = 1. - smoothstep(1, 21, lock - d.left)
	var release: float = smoothstep(0, 8, lock - d.left)
	over.y = 4.67 - .61 * smoothstep(4., 10., over.length())
	over.y += .33 * release - .15 * load_up
	drone.position = drone.position.lerp(over, fly) + Vector3(-1.21, 1.05, 1.21) * lift
	var pitch: float = .48 * lift * (1. - 2. * turn)
	drone.rotation = drone.rotation.lerp(Vector3(pitch, .27, -.81 * lift), launch * (1. - turn))


func dispatch(d: DuelState3D, rig: DuelRig3D, clear: float) -> void:
	if d.hull > 0:
		for i: int in 2:
			_orbit(d, rig, i, clear)
	if d.broken and _recall > 0. and not d.ended():
		_recall = move_toward(_recall, 0., .064)
		for i: int in 2:
			var spot: Transform3D = rig.drones[i].transform
			rig.drones[i].transform = spot.interpolate_with(_out[i], _recall)
	elif not d.broken and d.move.id not in [&"sort", &"drop"]:
		_recall = 0.
	elif not d.broken and d.tick >= d.INTRO and d.move.id in [&"sort", &"drop"]:
		_recall = 1.
	if d.move.id != &"sort" or d.ended() or d.broken:
		_spare.visible = false
		for box: MeshInstance3D in parcels:
			box.visible = false
	else:
		_formation(d, rig)
	if not d.broken:
		for i: int in 2:
			_out[i] = rig.drones[i].transform


func _formation(d: DuelState3D, rig: DuelRig3D) -> void:
	var elapsed: int = d.duration - d.left
	var launch: float = smoothstep(0, 15, elapsed)
	var lock: int = d.duration - DuelThreat3D.lock_time(d.move.id)
	_spare.position = Vector3(0, 4.21, -1.52)
	_spare.rotation = Vector3.ZERO
	for i: int in 3:
		var side: float = (i - 1) * d.pattern.side
		var courier: MeshInstance3D = _spare if i == 1 else rig.drones[0 if side < 0 else 1]
		var until: int = d.left + i * DuelPattern3D.INTERVAL
		var mark: Vector3 = rig.to_local(DuelKit3D.at(d.pattern.marks[i]))
		var gather: float = smoothstep(3 + 3 * i, lock - 6 + 3 * i, elapsed)
		_flight(courier, mark, side, until, gather)
		_parcel(i, courier, mark, until, launch)
		_visibility(parcels[i], d, until)


## During an invulnerable dodge let the suit show through a crate passing
## directly across Rivet. Opaque again once the worker has cleared it.
func _visibility(box: MeshInstance3D, d: DuelState3D, until: int) -> void:
	box.transparency = 0.
	if not box.visible or not d.dodge or until > 7:
		return
	var chest: Vector3 = DuelKit3D.at(d.player, 1.39 + d.height())
	var gap: float = box.global_position.distance_to(chest)
	var crossing: float = 1. - smoothstep(.72, 1.32, gap)
	box.transparency = .86 * crossing * smoothstep(0., 3., d.dodge)


func _height(mark: Vector3, side: float) -> float:
	var close: float = 1. - smoothstep(1.34, 2.64, mark.length())
	return HOVER + .39 * (1. - absf(side)) + 1.87 * close


func _flight(drone: MeshInstance3D, mark: Vector3, side: float, until: int, gather: float) -> void:
	var leave: float = smoothstep(4, 33, -until)
	var weight: float = gather * (1. - leave)
	var over: Vector3 = mark + Vector3.UP * _height(mark, side)
	var arc: float = sin(weight * PI)
	var inward: float = 1. - smoothstep(0., .39, leave)
	# At the rim the whole delivery line can slide back past the hub.
	# Side couriers take the high route to keep clear of the rotor sweep.
	var behind: float = 1. - smoothstep(.47, 2.45, mark.z)
	var high: float = .91 + 1.51 * behind if side != 0. else 1.64
	var bank: Vector3 = Vector3(.51 * arc * (2. * inward - 1.), -side * .46, .83 * side * arc)
	over.y += smoothstep(0, 6, RELEASE - until) * .44
	var dip: float = smoothstep(RELEASE, RELEASE + 5., until)
	dip *= 1. - smoothstep(RELEASE + 6., RELEASE + 18., until)
	over.y += .09 * sin(until * .15) * smoothstep(RELEASE, RELEASE + 12., until)
	over.y -= .32 * dip
	drone.position = (
		drone.position.lerp(over, weight) + Vector3(side * .87, high, 1.52 + 1.41 * behind) * arc
	)
	drone.rotation = drone.rotation.lerp(bank, weight)
	if drone == _spare:
		drone.visible = weight > .009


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
		var high: float = _height(mark, float(i - 1))
		var origin: Vector3 = mark + Vector3.UP * (high - LATCH - HALF_HEIGHT * SIZE)
		var kick: float = smoothstep(0, 4, -until) * (1. - smoothstep(4, 10, -until))
		pose *= Basis(Vector3.UP, turn * PI * (1. if i == 1 else -1.))
		pose *= Basis(Vector3.RIGHT, turn * PI + .21 * kick)
		grip = origin.lerp(mark + Vector3.UP * (HALF_HEIGHT * size), turn * turn)
		grip.y += .18 * kick
	box.transform = Transform3D(pose.scaled(Vector3.ONE * size), grip)
