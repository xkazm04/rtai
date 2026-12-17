extends MailMetal
## A run of equally spaced hotel windows. One UV unit corresponds to one
## arched bay. The physical glazing, piers and balcony rails are separate.


static func material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("galleria.gdshader")
	mat.set_shader_parameter(&"clouds", SKY)
	mat.set_shader_parameter(&"galleries", preload("galleria.png"))
	mat.set_shader_parameter(&"city", OFFICES)
	mat.set_shader_parameter(&"weathering", GRAIN)
	return mat


func glazing(p: Vector3, wide: Vector3, rise: float, cells: Rect2, tint: Color) -> void:
	var a := p - wide * .5 + Vector3.UP * rise * .5
	var b := a + wide
	var d := a - Vector3.UP * rise
	var c := d + wide
	var uv := cells.position
	var tip := cells.end
	_surface.set_normal((d - a).cross(b - a).normalized())
	_surface.set_color(tint.srgb_to_linear())
	_pane(a, uv)
	_pane(b, Vector2(tip.x, uv.y))
	_pane(c, tip)
	_pane(a, uv)
	_pane(c, tip)
	_pane(d, Vector2(uv.x, tip.y))


func _pane(p: Vector3, uv: Vector2) -> void:
	_surface.set_uv(uv)
	_surface.add_vertex(p)
