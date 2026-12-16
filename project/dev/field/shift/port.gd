extends Node3D
## Walkable quay and harbour. All moving elements follow the case clock.
var _vista := preload("res://dev/field/shift/vista.gd").new()
var _market := preload("res://dev/field/shift/market.gd").new()
var _pier := preload("res://dev/field/shift/pier.gd").new()
var _water := ShaderMaterial.new()


func build(paint: Material) -> void:
	add_child(_vista)
	_vista.build(paint)
	var tarmac := ShaderMaterial.new()
	tarmac.shader = preload("res://dev/field/shift/paving.gdshader")
	var plaza := ShiftKit01.new()
	plaza.box(Vector3(.323, -.457, -8.468), Vector3(12.91, .915, 23.06), plaza.SLAB, .08)
	plaza.box(Vector3(-13.934, -.457, -10.872), Vector3(15.601, .915, 12.722), plaza.SLAB, .067)
	plaza.box(Vector3(9.36, -.457, -6.27), Vector3(5.169, .915, 6.061), plaza.SLAB, .059)
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, plaza.finish(), tarmac)
	_water.shader = preload("res://dev/field/shift/water.gdshader")
	var water := PlaneMesh.new()
	water.size = Vector2(700., 700.)
	var sea: MeshInstance3D = ShiftKit01.mount(self, water, _water, Vector3(0, -3., 0))
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pier)
	_pier.build(paint)
	add_child(_market)
	_market.build(paint)


func sync(c: ShiftCase01) -> void:
	_vista.sync(c.tick)
	_market.sync(c)
	_pier.sync(c.tick)
	_water.set_shader_parameter(&"beat", c.tick / 60.)
