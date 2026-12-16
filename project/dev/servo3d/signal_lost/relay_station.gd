class_name RelayStation
extends RefCounted
## The dish tiers are open frusta. The braces and feed turn with the collector.
const ANGLES: Array[float] = [1.2, 1.22, -1.83, -.4, .28, -1.6]

var _dishes: Array[Node3D] = []


func build(parent: Node3D, truss: ShaderMaterial) -> void:
	var bowl: ShaderMaterial = truss.duplicate() as ShaderMaterial
	bowl.set_shader_parameter(&"dish", true)
	var base: RelayBatch = RelayBatch.new()
	var locations: Array[Vector3] = [
		Vector3(-35., 13.42, -36),
		Vector3(-36, 12.63, -72),
		Vector3(57, 11, -9),
		Vector3(-6, 13, 64),
		Vector3(-47, 12, 30),
		Vector3(48, 9, 47)
	]
	for i: int in locations.size():
		var p: Vector3 = locations[i]
		var size: float = [8.12, 6.1, 10.2, 12., 7., 6.][i]
		_stand(base, p, size)
		var dish: Node3D = Node3D.new()
		parent.add_child(dish)
		dish.position = p
		dish.scale = Vector3.ONE * size
		_dishes.append(dish)
		_dish(dish, bowl, truss)
	base.attach(parent, truss)


func pan(seconds: float, express: float) -> void:
	for i: int in _dishes.size():
		var yaw: float = ANGLES[i] + .37 * sin(seconds * .16 + i) + .48 * express
		var tilt: float = .48 + .064 * sin(seconds * .27 + i) - .27 * express
		_dishes[i].rotation = Vector3(tilt, yaw, 0.)


func _dish(parent: Node3D, bowl: ShaderMaterial, truss: ShaderMaterial) -> void:
	var ribs: RelayBatch = RelayBatch.new()
	for i: int in 4:
		var tier: CylinderMesh = CylinderMesh.new()
		tier.bottom_radius = .2 + i * .2
		tier.top_radius = .4 + i * .2
		tier.height = (
			(tier.top_radius * tier.top_radius - tier.bottom_radius * tier.bottom_radius) * .32
		)
		tier.cap_top = false
		tier.cap_bottom = i == 0
		tier.radial_segments = 24
		var plate: MeshInstance3D = MeshInstance3D.new()
		plate.mesh = tier
		plate.material_override = bowl
		plate.position.y = .32 * tier.bottom_radius * tier.bottom_radius + tier.height * .5
		parent.add_child(plate)
	for i: int in 12:
		var radial: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 12.)
		var hub: Vector3 = radial * .31 - Vector3.UP * .071
		var rim: Vector3 = radial * .97 + Vector3.UP * .30
		var elbow: Vector3 = radial * .65 + Vector3.UP * .09
		ribs.bar(hub, rim, .022, RelayBatch.DARK)
		ribs.bar(hub, elbow, .02, RelayBatch.DARK)
		ribs.bar(elbow, rim, .019, RelayBatch.DARK)
		if i % 4 == 0:
			ribs.bar(radial * .69 + Vector3.UP * .14, Vector3.UP * .824, .021, RelayBatch.DARK)
	ribs.box(Vector3.UP * .841, Vector3(.099, .089, .099), RelayBatch.DARK)
	ribs.box(Vector3.UP * .9, Vector3.ONE * .037, RelayBatch.LIGHT)
	ribs.attach(parent, truss)


func _stand(base: RelayBatch, p: Vector3, size: float) -> void:
	base.box(p - Vector3.UP * (p.y * .5 + 2.), Vector3(3.4, p.y + 4., 3.4), RelayBatch.DARK)
	for i: int in 4:
		var leg: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, i * PI * .5)
		base.bar(p, p + leg * size * .43 - Vector3.UP * 7., .5, RelayBatch.DARK)
	for i: int in 3:
		base.box(p - Vector3.UP * (i * 1.6 + .5), Vector3(4.4, .48, 4.4), RelayBatch.IRON)
		base.box(p - Vector3.UP * (i * 1.6 + .5), Vector3(4.44, .15, .41), RelayBatch.LIGHT)
