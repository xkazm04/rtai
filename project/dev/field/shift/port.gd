extends Node3D
## Rug-lined pontoons follow the nav mesh. Every opening beyond a railing
## looks down into the same reservoir as the band and the overflow channels.
var _vista := preload("res://dev/field/shift/vista.gd").new()
var _market := preload("res://dev/field/shift/market.gd").new()
var _pier := preload("res://dev/field/shift/pier.gd").new()
var _trio := preload("res://dev/field/shift/trio.gd").new()
var _water := ShaderMaterial.new()


func build(paint: Material) -> void:
	const VAULT: Texture2D = preload("res://dev/field/shift/reservoir.png")
	add_child(_vista)
	_vista.build(paint)
	_vista.surface(VAULT)
	var tarmac := ShaderMaterial.new()
	tarmac.shader = preload("res://dev/field/shift/paving.gdshader")
	tarmac.set_shader_parameter(&"rug", preload("res://dev/field/shift/brocade.png"))
	tarmac.set_shader_parameter(&"boards", preload("res://dev/field/shift/marquetry.png"))
	var plaza := SumpKit01.new()
	_deck(plaza, -5.972, 5.206, 5.341, 9.839)
	_deck(plaza, -4.776, -3.407, -1.461, 5.206)
	_deck(plaza, -5.972, -5.034, -2.38, -3.407)
	_deck(plaza, -21.88, -17.496, 6.804, -5.034)
	_deck(plaza, -5.972, -19.855, 6.804, -17.496)
	_deck(plaza, -2.38, -5.034, 6.804, -3.407)
	_deck(plaza, 6.804, -7.792, 10.376, -4.381)
	_deck(plaza, -14.979, -5.034, -11.946, -1.383)
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, plaza.finish(), tarmac)
	_water.shader = preload("res://dev/field/shift/water.gdshader")
	_water.set_shader_parameter(&"pane", VAULT)
	var water := PlaneMesh.new()
	water.size = Vector2(118., 118.)
	var sea: MeshInstance3D = ShiftKit01.mount(self, water, _water, Vector3(0, -.677, 0))
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pier)
	_pier.build(paint)
	add_child(_trio)
	_trio.build(paint)
	add_child(_market)
	_market.build(paint)


func _deck(kit: SumpKit01, x: float, y: float, end: float, far: float) -> void:
	var at := Vector3((x + end) / 2., -.423, (y + far) / 2.)
	var width := end - x
	var depth := far - y
	kit.box(at, Vector3(width, .846, depth), kit.BOTTLE, .048)
	kit.box(at, Vector3(width + .025, .071, depth + .045), kit.INLAY, .057)
	kit.box(at + Vector3.UP * .322, Vector3(width + .057, .081, depth + .061), kit.PLATE)


func sync(c: ShiftCase01, lens: Vector3, lead: Vector3) -> void:
	_vista.sync(c.tick)
	_market.sync(c)
	_pier.sync(c.tick)
	_trio.sync(c)
	_trio.reveal(lens, lead)
	_water.set_shader_parameter(&"beat", c.tick / 60.)
