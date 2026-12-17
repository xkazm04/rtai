extends RefCounted
## Mount illustrated facades in front of lit towers, reserving space for the float.
var _brick := ShaderMaterial.new()
var _casino := ShaderMaterial.new()
var _glass := ShaderMaterial.new()
var _tower := BoxMesh.new()
var _wall := QuadMesh.new()


func _init() -> void:
	_glass.shader = preload("res://dev/field/exit/tower.gdshader")
	_brick.shader = preload("res://dev/field/exit/facade.gdshader")
	_brick.set_shader_parameter(&"masonry", preload("res://dev/field/exit/facades.png"))
	_casino.shader = _brick.shader
	_casino.set_shader_parameter(&"masonry", preload("res://dev/field/exit/casino.png"))
	_tower.size = Vector3(19, 46, 19)


func sync(age: float) -> void:
	_brick.set_shader_parameter(&"time", age)
	_casino.set_shader_parameter(&"time", age)


func build(section: Node3D, side: int, k: int, s: int, outer: bool) -> void:
	var jitter: float = sin(k * 12.67 + side * 2.093)
	var ledge: float = 11.31 + jitter * 1.07
	var sector: bool = (s > 471 and s < 926) or (s > 1152 and s < 1531) or s > 2184
	var place: bool = sector != ((k + side) % 6 == 3)
	var wall: MeshInstance3D = ExitCast04.mount(section, _wall, _casino if place else _brick)
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall.position = Vector3(side * ledge, 9.8 + jitter, 0)
	wall.rotation.y = -side * (1.387 + jitter * .162)
	wall.scale = Vector3(17.5, 26. + jitter * 3., 1.)
	var panel: float = 1. if jitter < 0 else 3.
	if (k + side) % 4 == 2:
		panel = 0. if side == -1 else 2.
		wall.rotation.y = -side * 1.11
		wall.position.x = side * 13.4
	wall.set_instance_shader_parameter(&"panel", panel)
	var clear: float = 10.24 + absf(cos(wall.rotation.y)) * 8.95
	if k % 7 in [1, 2] and (side == 1) == (k % 14 <= 2):
		clear = 15.92
	wall.position.x = side * maxf(absf(wall.position.x), clear)
	if not outer:
		wall.rotation.y = -side * 1.487
		wall.position.x = side * 10.74
		wall.position.y = 5.763
		wall.scale = Vector3(17., 29., 1.)
		return
	var tower: MeshInstance3D = ExitCast04.mount(section, _tower, _glass)
	tower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tower.position = Vector3(side * (26. + jitter * 2.8), 11., jitter * 3.1)
	tower.rotation.y = jitter * .141
	tower.scale = Vector3(1., .809 + .403 * sin(k * 7.61 + side), 1.)
