extends RefCounted
## Matching modules share their meshes. Scale and detail vary from street to street.
const BILL := preload("res://dev/field/exit/bill.gd")
const BRICK := preload("res://dev/field/exit/masonry.png")
const SKY := preload("res://dev/field/exit/skyline_light.png")
var _front := ShaderMaterial.new()
var _glass := ShaderMaterial.new()
var _printed := ShaderMaterial.new()
var _banner: Mesh
var _towers: Array[Mesh] = []
var _modules: Array[ArrayMesh] = []


func _init() -> void:
	_banner = BILL.new().silk()
	_printed.shader = preload("res://dev/field/exit/bill.gdshader")
	_printed.set_shader_parameter(&"silk", preload("res://dev/field/exit/billposters.png"))
	_glass.shader = preload("res://dev/field/exit/tower.gdshader")
	_front.shader = preload("res://dev/field/exit/facade.gdshader")
	_front.set_shader_parameter(&"masonry", BRICK)
	_front.set_shader_parameter(&"scene", preload("res://dev/field/exit/interiors.png"))
	_front.set_shader_parameter(&"skyline", SKY)
	for style: int in 4:
		for floors: int in [1, 3]:
			_modules.append(preload("res://dev/field/exit/arcade.gd").new().assemble(style, floors))
	_glass.set_shader_parameter(&"city", SKY)
	_glass.set_shader_parameter(&"brick", BRICK)
	for j: int in 3:
		_towers.append(preload("res://dev/field/exit/spire.gd").new().tower(j))


func sync(age: float) -> void:
	_printed.set_shader_parameter(&"time", age)
	_front.set_shader_parameter(&"time", age)
	_glass.set_shader_parameter(&"time", age)


func build(section: Node3D, side: int, k: int, s: int, outer: bool) -> void:
	var jitter: float = sin(k * 12.67 + side * 2.093)
	var slope: float = sin(k * 4.334 + side * .777)
	var district: int = 0
	if s > 485:
		district = 1 if s < 1047 else 2
	if s > 1760:
		district = 3 if s < 2180 else 1
	var style: int = (district + int(jitter > .441) + 2 * int(slope < -.699)) % 4
	var index: int = style * 2 + int(slope > .071)
	if outer and not (s > 1120 and s < 1540):
		var face := ExitCast04.mount(section, _modules[index], _front)
		face.position = Vector3(side * (13.509 + jitter), -.396, 0)
		if s in preload("res://dev/field/exit/procession.gd").SOLAR:
			face.position.x += 5.14 * side
		if BILL.SITES.has(s):
			var panel: int = BILL.SITES[s]
			if signi(panel) == side:
				face.position.x += 1.721 * side
				BILL.hang(section, s, side, _banner, _printed)
		face.rotation.y = -side * PI * .5 + slope * .123
		face.scale = Vector3(.989, .988 + jitter * .099, 1.)
		face.set_instance_shader_parameter(&"variation", .5 + .5 * slope)
	if not outer or posmod(k + side, 7) in [1, 3, 4, 6] or (s > 1120 and s < 1540):
		return
	var tower := place(section, posmod(k + side, 3), jitter)
	tower.position = Vector3(side * (32. + jitter * 3.8), -13., jitter * 3.1)
	tower.rotation.y = jitter * .141
	tower.scale = Vector3(.851, 1.041 + .331 * sin(k * 7.61 + side), .813)


func place(host: Node3D, style: int, jitter: float) -> MeshInstance3D:
	var office := ExitCast04.mount(host, _towers[style], _glass)
	office.set_instance_shader_parameter(&"variation", .5 + .5 * jitter)
	office.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return office
