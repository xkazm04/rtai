class_name EditionPanels
extends Node2D
## Render the helmets once with the live ink material, then slide the cut-ins off the page.
var _faces: Array[TextureRect] = []


func setup(rivet: MeshInstance3D, servo: MeshInstance3D) -> void:
	_portrait(rivet, true)
	_portrait(servo, false)


func opening(duel: DeliveryDuel) -> void:
	var screen: Vector2 = get_viewport_rect().size
	var w: float = minf(screen.x * .305, screen.y * .51)
	var progress: float = duel.ARRIVAL - duel.approach + duel.tick
	var exit: float = smoothstep(3., 25., duel.tick)
	for i: int in _faces.size():
		var card: TextureRect = _faces[i]
		var beat: float = smoothstep(4. + i * 12., 22. + i * 12., progress)
		var slide: float = w * ((1. - beat) + exit)
		card.size = Vector2(w, w * .625)
		card.position.x = -slide if i == 0 else screen.x - w + slide
		card.position.y = screen.y * (.54 if i == 0 else .094)
		var shader: ShaderMaterial = card.material as ShaderMaterial
		shader.set_shader_parameter(&"beat", progress / duel.ARRIVAL)


func _portrait(source: MeshInstance3D, worker: bool) -> void:
	var image: SubViewport = SubViewport.new()
	image.size = Vector2i(640, 400)
	image.transparent_bg = true
	image.own_world_3d = true
	image.msaa_3d = Viewport.MSAA_2X
	image.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(image)
	var head := MeshInstance3D.new()
	head.mesh = source.mesh
	head.material_override = source.material_override
	head.rotation = Vector3(.14, .56, .19) if worker else Vector3(-.14, -.48, .16)
	image.add_child(head)
	var lens := Camera3D.new()
	lens.fov = 31.
	lens.position = Vector3(.158, -.04, 1.029) if worker else Vector3(-.68, .68, 3.99)
	image.add_child(lens)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://dev/servo3d/edition/cut_in.gdshader")
	mat.set_shader_parameter(&"worker", worker)
	var face := TextureRect.new()
	face.texture = image.get_texture()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.material = mat
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(face)
	_faces.append(face)
