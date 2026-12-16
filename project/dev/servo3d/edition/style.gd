extends Node3D
## Ink on the silhouettes and materials. The live scene and HUD retain independent colour.

var _panels: EditionPanels
var _camera: Camera3D
var _accents: EditionAccents = EditionAccents.new()
var _visor: MeshInstance3D
var _fans: Array[MeshInstance3D] = []
var _swoops: Array[MeshInstance3D] = []
var _boss: ShaderMaterial
var _hot: float = 0.
var _scan: MeshInstance3D = MeshInstance3D.new()
var _amber: ShaderMaterial = ShaderMaterial.new()
var _deck: ShaderMaterial = ShaderMaterial.new()
var _sky: ShaderMaterial = ShaderMaterial.new()
var _feet: Array[MeshInstance3D] = []
var _track: EditionViaduct = EditionViaduct.new()


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], camera: Camera3D) -> void:
	_camera = camera
	add_child(_accents)
	_deck.shader = preload("res://dev/servo3d/edition/dock.gdshader")
	deck.material_override = _deck
	for surface: ShaderMaterial in armor:
		surface.shader = preload("res://dev/servo3d/edition/etch.gdshader")
		(surface.next_pass as ShaderMaterial).shader = preload(
			"res://dev/servo3d/edition/print.gdshader"
		)
	armor[0].set_shader_parameter(&"worker", true)
	_boss = armor[1]
	var strokes: ArrayMesh = _strokes()
	for piece: Node in get_tree().get_nodes_in_group(&"Rotor"):
		if piece is MeshInstance3D and get_parent().is_ancestor_of(piece):
			var fan: MeshInstance3D = piece as MeshInstance3D
			fan.set_instance_shader_parameter(&"rotor", true)
			_fans.append(fan)
			var mark: MeshInstance3D = MeshInstance3D.new()
			mark.mesh = strokes
			mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mark)
			_swoops.append(mark)
	for piece: Node in get_tree().get_nodes_in_group(&"Claw"):
		if piece is MeshInstance3D and get_parent().is_ancestor_of(piece):
			_feet.append(piece as MeshInstance3D)
	_light()
	add_child(_track)
	_scanner()


func _light() -> void:
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	_sky.shader = preload("res://dev/servo3d/edition/factory.gdshader")
	_sky.set_shader_parameter(&"town", preload("res://dev/servo3d/edition/city.png"))
	env.sky.sky_material = _sky
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	add_child(sun)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 39.
	sun.shadow_blur = .72
	sun.look_at(Vector3(.91, -.81, .632))


func update(duel: DeliveryDuel) -> void:
	_deck.set_shader_parameter(&"worker", duel.player)
	_deck.set_shader_parameter(&"lift", duel.height())
	if _feet.size() == 2:
		var a: Vector3 = _feet[0].global_position
		var b: Vector3 = _feet[1].global_position
		_deck.set_shader_parameter(&"rear", Vector2(a.x, a.z))
		_deck.set_shader_parameter(&"front", Vector2(b.x, b.z))
	_hot = move_toward(_hot, 1. if duel.phase == 2 else 0., .036)
	_boss.set_shader_parameter(&"overdrive", _hot)
	_track.service.rotation.y = duel.tick * .0019 - .624
	_aim(duel)
	_motion(duel)
	_accents.update(duel, _camera)
	if duel.approach or _panels:
		_opening(duel)


func _opening(duel: DeliveryDuel) -> void:
	if duel.tick >= 26:
		_panels.queue_free()
		_panels = null
		return
	if not _panels:
		for piece: Node in get_tree().get_nodes_in_group(&"Helmet"):
			if piece is MeshInstance3D and get_parent().is_ancestor_of(piece):
				_panels = EditionPanels.new()
				add_child(_panels)
				_panels.setup(piece as MeshInstance3D, _visor)
				break
	if _panels:
		_panels.opening(duel)


func _scanner() -> void:
	for piece: Node in get_tree().get_nodes_in_group(&"Hub"):
		if piece is MeshInstance3D and get_parent().is_ancestor_of(piece):
			_visor = piece as MeshInstance3D
	var triangle: ImmediateMesh = ImmediateMesh.new()
	_amber.shader = preload("res://dev/servo3d/edition/scan.gdshader")
	triangle.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _amber)
	for p: Vector2 in [Vector2.ZERO, Vector2(-1, 1), Vector2(1, 1)]:
		triangle.surface_set_uv(p)
		triangle.surface_add_vertex(Vector3(p.x, p.y, 0))
	triangle.surface_end()
	_scan.mesh = triangle
	_scan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_scan)


func _aim(duel: DeliveryDuel) -> void:
	_scan.visible = (
		_visor != null
		and duel.tick >= duel.INTRO
		and duel.move.id == &"drop"
		and duel.left > 0
		and not duel.broken
		and not duel.ended()
	)
	if not _scan.visible:
		return
	var start: Vector3 = _visor.to_global(Vector3(0, .49, 1.17))
	var line: Vector3 = DeliveryKit.at(duel.target, .092) - start
	var lateral: Vector3 = line.cross(Vector3.UP).normalized()
	if lateral.is_zero_approx():
		_scan.visible = false
		return
	var width: float = minf(1.48, line.length() * .13) * (.55 + .45 * smoothstep(0, 32, duel.left))
	_scan.global_transform = Transform3D(
		Basis(lateral * width, line, lateral.cross(line).normalized()), start
	)
	_amber.set_shader_parameter(&"phase", duel.tick * .041)


func _motion(duel: DeliveryDuel) -> void:
	for i: int in _fans.size():
		var wheel: MeshInstance3D = _fans[i]
		var stroke: MeshInstance3D = _swoops[i]
		stroke.visible = wheel.is_visible_in_tree() and not duel.broken and not duel.ended()
		if not stroke.visible:
			continue
		var axis: Vector3 = wheel.basis.y
		var x: Vector3 = Vector3.RIGHT.slide(axis).normalized()
		var plane: Basis = Basis(x, axis, x.cross(axis))
		var heading: float = duel.tick * (.052 + .016 * _hot) * (i * 2. - 1.)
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
		var ink: Color = Color("ffeccc") if radius < 1. else Color("171327")
		lines.set_color(ink.srgb_to_linear())
		var a: Vector3 = Vector3(sin(start) * radius, height, cos(start) * radius)
		var b: Vector3 = a
		for j: int in range(1, 21):
			var t: float = j / 20.
			var angle: float = start + t * span
			var width: float = (.024 if i % 2 == 0 else .014) * sin(t * PI)
			var p := Vector3(sin(angle), 0., cos(angle))
			var c: Vector3 = p * (radius - width) + Vector3.UP * height
			var d: Vector3 = p * (radius + width) + Vector3.UP * height
			for v: Vector3 in [a, b, c, b, c, d]:
				lines.add_vertex(v)
			a = c
			b = d
	return lines.commit()
