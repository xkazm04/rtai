class_name DeliveryCargo
extends RefCounted
## Reuse the mounted meshes. Once released, parts move independently of the rig in world space.
var stock: Array[MeshInstance3D] = []
var _loose: Array[Part] = []


func load_rack(kit: DeliveryKit, rack: MeshInstance3D) -> void:
	for j: int in [0, 2, 4, 5, 6]:
		var box: MeshInstance3D = kit.part(rack, &"Parcel", 1)
		box.position = Vector3((j % 3 - 1) * .84, floorf(j / 3.) * .7 - .7, .381)
		box.scale = Vector3(.84, .72, .61)
		stock.append(box)


func unload(returns: int, basis: Basis, phase: int, crash: int) -> void:
	for j: int in mini(stock.size(), returns):
		var slot: int = (j % 2) * 5 + floori(j * .5)
		if not stock[slot].top_level:
			stock[slot].visible = false
	if phase != 1 and crash != 1:
		return
	for j: int in stock.size():
		var box: MeshInstance3D = stock[j]
		if not box.visible or box.top_level or (crash == 0 and j % 5 < 3):
			continue
		var side: float = -1. if j < 5 else 1.
		var speed: Vector3 = Vector3(side * (4.6 + j % 3), 4.1 + j % 2, 5.3 + j % 3)
		if crash == 0:
			# Clear the rising arms before the racks open.
			speed = Vector3(side * (3.4 + j % 2), 6.4 + (j % 3) * .9, 6.6 + (j % 2) * 1.2)
		var spin: Vector3 = Vector3(7 + j % 3, 5, side * -6)
		var rest: Basis = basis * Basis(Vector3.UP, j * 2.41)
		_loose.append(Part.new(box, basis * speed, basis * spin, rest, crash == 0))


func release_rack(obj: MeshInstance3D, basis: Basis, side: float) -> void:
	var speed: Vector3 = Vector3(side * 4.1, 2.1, -3.2)
	var spin: Vector3 = Vector3(-2.51, side * .91, -side * 3.1)
	var rest: Basis = basis * Basis(Vector3.UP, side * .45) * Basis(Vector3.RIGHT, -PI * .5)
	_loose.append(Part.new(obj, basis * speed, basis * spin, rest, false))


func release_drone(obj: MeshInstance3D, basis: Basis, side: float) -> void:
	# Aim clear of the rotor rims, even if a drone was still above its drop point.
	var aim: Vector3 = Vector3(side * 6.25, 0, .28) - obj.position
	var speed: Vector3 = Vector3(aim.x * 1.55, .52, maxf(-4.5, aim.z * 1.44))
	var spin: Vector3 = Vector3(1.17, side * 4.1, -side * 5.8)
	var rest: Basis = basis * Basis(Vector3.UP, side * 2.13) * Basis(Vector3.RIGHT, PI)
	_loose.append(Part.new(obj, basis * speed, basis * spin, rest, false))


func advance() -> void:
	for i: int in range(_loose.size() - 1, -1, -1):
		if _loose[i].step():
			_loose.remove_at(i)


class Part:
	var mesh: MeshInstance3D
	var velocity: Vector3
	var spin: Vector3
	var rest: Basis
	var discard: bool
	var size: Vector3
	var age: int = 0
	var bounce: int = 0

	func _init(
		obj: MeshInstance3D, speed: Vector3, angular: Vector3, flat: Basis, temporary: bool
	) -> void:
		mesh = obj
		size = obj.global_basis.get_scale()
		mesh.top_level = true
		velocity = speed
		spin = angular
		rest = flat
		discard = temporary

	func step() -> bool:
		age += 1
		var dt: float = SimClock.TICK_DT
		var pose: Basis = mesh.global_basis.orthonormalized()
		if bounce > 0:
			pose = pose.slerp(rest, .23) if bounce < 18 else rest
			bounce += 1
		else:
			pose = Basis.from_euler(spin * dt) * pose
		var scale: float = 1. - smoothstep(59, 78, age) if discard else 1.
		if scale < .001:
			mesh.visible = false
			return true
		var xf: Transform3D = Transform3D(pose * Basis.from_scale(size * scale), Vector3.ZERO)
		var floor_y: float = -(xf * mesh.get_aabb()).position.y
		velocity.y -= 32. * dt
		xf.origin = mesh.global_position + velocity * dt
		if xf.origin.y <= floor_y:
			xf.origin.y = floor_y
			if bounce == 0:
				bounce = 1
				velocity.y *= -.23
			else:
				velocity.y = 0.
			velocity *= Vector3(.65, 1, .65)
		mesh.global_transform = xf
		return not discard and bounce > 23
