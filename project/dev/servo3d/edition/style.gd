extends Node3D
## Ivory stock, black relief print and spot colours. The plate sits behind all HUD layers.

var _visor: MeshInstance3D
var _scan: MeshInstance3D = MeshInstance3D.new()
var _amber: ShaderMaterial = ShaderMaterial.new()
var _deck: ShaderMaterial = ShaderMaterial.new()
var _sky: ShaderMaterial = ShaderMaterial.new()
var _feet: Array[MeshInstance3D] = []
var _track: EditionViaduct = EditionViaduct.new()


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], _camera: Camera3D) -> void:
	_deck.shader = preload("res://dev/servo3d/edition/dock.gdshader")
	deck.material_override = _deck
	for surface: ShaderMaterial in armor:
		surface.shader = preload("res://dev/servo3d/edition/etch.gdshader")
	for piece: Node in get_tree().get_nodes_in_group(&"Rotor"):
		if piece is MeshInstance3D and get_parent().is_ancestor_of(piece):
			(piece as MeshInstance3D).set_instance_shader_parameter(&"rotor", true)
	for piece: Node in get_tree().get_nodes_in_group(&"Claw"):
		if piece is MeshInstance3D and get_parent().is_ancestor_of(piece):
			_feet.append(piece as MeshInstance3D)
	_light()
	_press()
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
	sun.directional_shadow_max_distance = 51.
	sun.look_at(Vector3(.56, -.54, .9))


func _press() -> void:
	var press: CanvasLayer = CanvasLayer.new()
	press.layer = -1
	add_child(press)
	var rect: ColorRect = ColorRect.new()
	press.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var screen: ShaderMaterial = ShaderMaterial.new()
	screen.shader = preload("res://dev/servo3d/edition/print.gdshader")
	rect.material = screen


func update(duel: DeliveryDuel) -> void:
	_deck.set_shader_parameter(&"worker", duel.player)
	_deck.set_shader_parameter(&"lift", duel.height())
	if _feet.size() == 2:
		var a: Vector3 = _feet[0].global_position
		var b: Vector3 = _feet[1].global_position
		_deck.set_shader_parameter(&"rear", Vector2(a.x, a.z))
		_deck.set_shader_parameter(&"front", Vector2(b.x, b.z))
	_track.service.rotation.y = duel.tick * .0019 - .624
	_aim(duel)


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
