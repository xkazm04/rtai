class_name DeliveryCargo
extends RefCounted
## Reuse the mounted meshes. Once released, parts move independently of the rig in world space.
var stock: Array[MeshInstance3D] = []
var _return_from: Vector3
var _drop_from: Vector3
var _loose: Array[Part] = []


func load_rack(kit: DuelKit3D, rack: MeshInstance3D) -> void:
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


func fly(d: DuelState3D, rig: DuelRig3D) -> void:
	var parcel: MeshInstance3D = rig.projectile
	parcel.visible = d.move.id == &"drop" and (d.left >= 0 or d.returning > 0) and d.hull > 0
	if not parcel.visible:
		return
	var forward: Vector2 = d.player.direction_to(d.boss)
	# The guarded arc meets the field beside the glove. Keep the lock point at the
	# far edge of the hazard so stepping out never drags the drop along with Rivet.
	var glove: Vector2 = forward * .61 - forward.orthogonal() * .82
	var offset: Vector2 = d.target - d.player
	var edge: float = smoothstep(.17, 1.28, offset.length())
	var guide: Vector2 = glove.slerp(offset.normalized(), edge)
	var contact: Vector2 = d.player + guide * maxf(1., offset.length())
	var catch: Vector3 = DuelKit3D.at(contact, lerpf(1.18, .52, edge) if not d.parry else 1.18)
	if d.returning:
		if d.returning == 23:
			_return_from = catch
		var f: float = 1. - d.returning / 23.
		var end: Vector3 = rig.body.to_global(Vector3(0, .45, 1.26))
		var arc: float = clampf(_return_from.distance_to(end) * .26, .67, 2.1)
		parcel.global_position = _return_from.lerp(end, f) + Vector3.UP * sin(f * PI) * arc
		parcel.rotation = Vector3(PI + f * TAU, -f * PI, .37 * sin(f * PI))
	else:
		var lock: int = DuelThreat3D.lock_time(d.move.id)
		if d.left >= lock or _drop_from == Vector3.ZERO:
			_drop_from = rig.drones[0].to_global(Vector3.DOWN * .42)
		var f: float = clampf(1. - float(d.left) / lock, 0., 1.)
		# Spin past the helmet on the way to the glove. An unguarded parcel
		# completes its arc on the locked point, even when Rivet moved away.
		var target: Vector3 = DuelKit3D.at(d.target, .28)
		var steer: float = smoothstep(.38, .77, f)
		if d.parry <= 0 or offset.length() > d.move.reach:
			steer *= 1. - smoothstep(.83, 1., f)
		target = target.lerp(catch, steer)
		parcel.global_position = _drop_from.lerp(target, f * f)
		parcel.rotation = Vector3(f * PI, f * TAU, sin(f * PI) * .43)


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
