extends DuelStyle3D
## Inked silhouettes and a static paper grain below the HUD.

var _reveal: EditionReveal = EditionReveal.new()
var _panels: EditionPanels
var _camera: Camera3D
var _accents: EditionAccents = EditionAccents.new()
var _visor: MeshInstance3D
var _helmet: MeshInstance3D
var _fans := EditionFans.new()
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
	_bind()
	_light()
	add_child(_track)
	_scanner()
	_impression()


func _impression() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var page := ColorRect.new()
	layer.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var press := ShaderMaterial.new()
	press.shader = preload("res://dev/servo3d/edition/press.gdshader")
	page.material = press


func _bind() -> void:
	_helmet = hero.helmet
	_visor = rig.body
	_visor.set_instance_shader_parameter(&"visor", true)
	_feet = rig.feet
	add_child(_fans)
	_fans.setup(rig.rotors, rig.drones)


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
	sun.look_at(Vector3(-.14, -.74, .98))


func update(duel: DuelState3D) -> void:
	_reveal.frame(self, duel)
	var charge: float = smoothstep(131., 147., duel.tick) * (1. - smoothstep(157., 165., duel.tick))
	_deck.set_shader_parameter(&"charge", charge)
	_deck.set_shader_parameter(&"bearing", duel.player.direction_to(duel.boss))
	_accents.charge(hero.glove[0], charge, duel.tick)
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
	_fans.motion(duel, _hot)
	_accents.update(duel, _camera)
	if duel.approach or _panels:
		_opening(duel)


func _opening(duel: DuelState3D) -> void:
	if duel.tick >= 26:
		_panels.queue_free()
		_panels = null
		return
	if not _panels and _helmet and _visor:
		_panels = EditionPanels.new()
		add_child(_panels)
		_panels.setup(_helmet, rig)
	if _panels:
		_panels.opening(duel)


func _scanner() -> void:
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


func _aim(duel: DuelState3D) -> void:
	_scan.visible = (
		duel.show_areas
		and _visor != null
		and duel.tick >= 133
		and duel.move.id == &"drop"
		and duel.left > 0
		and not duel.broken
		and not duel.ended()
	)
	if not _scan.visible:
		return
	var lock_on: float = smoothstep(160., 166., duel.tick)
	var emitter := Vector3(0, -.99, .61).lerp(rig.eye_offset, lock_on)
	var start: Vector3 = _visor.to_global(emitter)
	var line: Vector3 = DuelKit3D.at(duel.target, .092) - start
	var lateral: Vector3 = line.cross(Vector3.UP).normalized()
	if lateral.is_zero_approx():
		_scan.visible = false
		return
	var width: float = minf(2.3, line.length() * .20) * (.55 + .45 * smoothstep(0, 32, duel.left))
	_scan.global_transform = Transform3D(
		Basis(lateral * width, line, lateral.cross(line).normalized()), start
	)
	_amber.set_shader_parameter(&"phase", duel.tick * .041)
	_amber.set_shader_parameter(&"alpha", smoothstep(133., 152., duel.tick) * (1. - .41 * lock_on))


func make_lettering() -> DuelPrint3D:
	return EditionLettering.new()
