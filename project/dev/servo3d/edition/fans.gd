class_name EditionFans
extends Node3D
## Inked motion arcs on the twin rotors and sketched airscrews on the parcel couriers.

var _fans: Array[MeshInstance3D] = []
var _swoops: Array[MeshInstance3D] = []
var _airscrews := ShaderMaterial.new()
var _spin: float = 0.
var _tick: int = -1


func setup(rotors: Array[MeshInstance3D], drones: Array[MeshInstance3D]) -> void:
	var strokes: ArrayMesh = _strokes()
	var disc := PlaneMesh.new()
	disc.size = Vector2(2, 2)
	var spinner := ShaderMaterial.new()
	spinner.shader = preload("res://dev/servo3d/edition/disc.gdshader")
	disc.material = spinner
	_fans = rotors
	for fan: MeshInstance3D in rotors:
		fan.set_instance_shader_parameter(&"rotor", true)
		var mark := _attach(self, strokes)
		_swoops.append(mark)
		var blades := _attach(mark, disc)
		blades.position.y = .309
	_airscrews.shader = spinner.shader
	_airscrews.set_shader_parameter(&"small", true)
	var flight: ArrayMesh = _courier()
	for drone: MeshInstance3D in drones:
		_attach(drone, flight).name = &"Airscrews"


func _attach(parent: Node3D, source: Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = source
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part


func _courier() -> ArrayMesh:
	# Two planes at each corner. One is the top view of the fan, one the axle in profile.
	var assembly := SurfaceTool.new()
	assembly.begin(Mesh.PRIMITIVE_TRIANGLES)
	assembly.set_material(_airscrews)
	for s: float in [-1., 1.]:
		for t: float in [-1., 1.]:
			var hub := Vector3(.479 * s, .212, .31 * t)
			_quad(assembly, hub, Vector3(.326, 0., 0.), Vector3(0., -.084, .302))
			_quad(assembly, hub - Vector3.UP * .072, Vector3(.036, 0., 0.), Vector3.UP * .118)
	return assembly.commit()


func _quad(assembly: SurfaceTool, at: Vector3, arm: Vector3, span: Vector3) -> void:
	for corner: int in [0, 1, 2, 2, 1, 3]:
		var x: float = -1. if corner % 2 else 1.
		var y: float = -1. if corner < 2 else 1.
		assembly.set_uv(Vector2(x, y) * (.5 if arm.x > .1 else .043) + Vector2(.5, .5))
		assembly.add_vertex(at + arm * x + span * y)


func motion(duel: DuelState3D, hot: float) -> void:
	if _fans.is_empty():
		return
	if duel.tick != _tick:
		_spin = fposmod(_spin + .053 + .018 * hot, TAU)
		_tick = duel.tick
		_airscrews.set_shader_parameter(&"spin", 4. * _spin)
	for i: int in _fans.size():
		var wheel: MeshInstance3D = _fans[i]
		var stroke: MeshInstance3D = _swoops[i]
		stroke.visible = wheel.is_visible_in_tree() and not duel.broken and not duel.ended()
		if not stroke.visible:
			continue
		var axis: Vector3 = wheel.basis.y
		var x: Vector3 = Vector3.RIGHT.slide(axis).normalized()
		var plane: Basis = Basis(x, axis, x.cross(axis))
		var heading: float = _spin * (i * 2. - 1.)
		var oriented: Basis = wheel.get_parent_node_3d().global_basis * plane
		stroke.global_basis = oriented * Basis(Vector3.UP, heading)
		stroke.global_position = wheel.global_position


func _strokes() -> ArrayMesh:
	# Two register marks above the vanes and a pair of dry sweeps around the outside rim.
	var lines: SurfaceTool = SurfaceTool.new()
	lines.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	lines.set_material(mat)
	for i: int in 6:
		var radius: float = [.791, .676, 1.22, 1.29, 1.206, .858][i]
		var span: float = [1.71, .76, 1.64, .75, .91, .86][i]
		var start: float = [.23, .79, -.85, -.48, 2.7, 3.9][i]
		var height: float = .324 if radius < 1. else .03
		var ink: Color = Color("ffeccc") if radius < 1. else Color("211A16")
		lines.set_color(ink.srgb_to_linear())
		var a: Vector3 = Vector3(sin(start) * radius, height, cos(start) * radius)
		var b: Vector3 = a
		for j: int in range(1, 21):
			var t: float = j / 20.
			var angle: float = start + t * span
			var width: float = (.013 if i % 2 == 0 else .009) * sin(t * PI)
			var p := Vector3(sin(angle), 0., cos(angle))
			var c: Vector3 = p * (radius - width) + Vector3.UP * height
			var d: Vector3 = p * (radius + width) + Vector3.UP * height
			for v: Vector3 in [a, b, c, b, c, d]:
				lines.add_vertex(v)
			a = c
			b = d
	return lines.commit()
