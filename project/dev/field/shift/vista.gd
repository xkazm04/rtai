extends Node3D
## Architectural depth is split into walkable decks, lock galleries, then a
## painted cyclorama. The towboat and sluices are sequenced by the same clock.

const Arcade = preload("res://dev/field/shift/arcades.gd")
const Porter = preload("res://dev/field/shift/lockers.gd")
const COOL := Color("45f6f7")
const NIGHT := Color("ac53ff")
const RED := Color("ff6c38")
const GOLD := Color("ffc162")

var _clock := ShaderMaterial.new()
var _current := ShaderMaterial.new()
var _aeration := ShaderMaterial.new()
var _froth: Mesh
var _paint: Material
var _bay: Mesh
var _stairs: Mesh
var _balcony: Mesh
var _swag: Mesh
var _sluice: Mesh
var _door: Mesh
var _string: Mesh
var _spokes: Mesh
var _sheet := QuadMesh.new()
var _staff: Mesh
var _party: Mesh
var _wheel: Array[MeshInstance3D] = []
var _traders: Array[MeshInstance3D] = []
var _skiff: MeshInstance3D


func build(paint: Material) -> void:
	var gallery := paint.duplicate() as ShaderMaterial
	gallery.set_shader_parameter(&"distant", .831)
	_paint = gallery
	_vault()
	_bay = Arcade.new().bay()
	_stairs = Arcade.new().stairs()
	_balcony = Arcade.new().balcony()
	_swag = preload("res://dev/field/shift/velvet.gd").new().balcony()
	_sluice = Arcade.new().sluice()
	_door = Arcade.new().door()
	_staff = Porter.new().trader(false)
	_party = Porter.new().trader(true)
	_string = Porter.new().cable()
	_spokes = Porter.new().wheel()
	_sheet.size = Vector2(2.952, 3.532)
	_sheet.subdivide_width = 56
	_sheet.subdivide_depth = 20
	_current.shader = preload("res://dev/field/shift/millrace.gdshader")
	_aeration.shader = preload("res://dev/field/shift/spray.gdshader")
	_froth = Porter.new().spray()
	_arcades()
	_skiff = _place(self, Porter.new().ferry())
	_skiff.position = Vector3(1., -.481, -22.4)
	_place(_skiff, _staff, Vector3(-.879, .489, .073)).rotation.y = .876
	_lamp(_skiff, Vector3(-.68, 1.968, .615), GOLD, 1.5)


func _vault() -> void:
	var vault := CylinderMesh.new()
	vault.top_radius = 44.
	vault.bottom_radius = 44.
	vault.height = 34.24
	vault.radial_segments = 120
	vault.cap_top = false
	vault.cap_bottom = false
	_clock.shader = preload("res://dev/field/shift/vault.gdshader")
	var wall := ShiftKit01.mount(self, vault, _clock, Vector3(-6, 16.28, -8))
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _arcades() -> void:
	# Sluice water, lock gate, gallery, stairs. Off-axis bays wrap west.
	var sequence: Array[int] = [2, 3, 2, 1, 0, 2, 0]
	for k: int in sequence.size():
		var bay := Vector3((k - 3.) * 6.487 - 6.833, 0, -29.85)
		_arch(bay, 0., sequence[k], k)
	_arch(Vector3(-31.766, 0, -28.098), .994, 0, 7)
	_arch(Vector3(18.06, 0, -28.098), -.994, 3, 8)
	for k: int in 6:
		_arch(Vector3(-33.566, 0, -22.297 + k * 6.487), PI * .5, (k + 2) % 4, 9 + k)
		_arch(Vector3(19.847, 0, -22.297 + k * 6.487), -PI * .5, (k + 1) % 4, 16 + k)


func _arch(pos: Vector3, yaw: float, kind: int, index: int) -> void:
	var base := _place(self, _bay, pos)
	base.rotation.y = yaw
	var sizes: Array[float] = [1.046, .956, 1., 1.078]
	base.scale.y = sizes[index % 4]
	_gallery(base, index)
	match kind:
		0:
			_overflow(base)
		1:
			@warning_ignore("return_value_discarded")
			_place(base, _door)
			_wheel.append(_place(base, _spokes, Vector3(0, 1.983, 1.194)))
			_lamp(base, Vector3(.986, 3.574, 2.411), RED, 4.055)
		2:
			@warning_ignore("return_value_discarded")
			_place(base, _balcony)
			@warning_ignore("return_value_discarded")
			_place(base, _swag)
			_traders.append(_place(base, _staff, Vector3(.689, 1.035, .788)))
			_traders.append(_place(base, _party, Vector3(-.623, 1.035, .557)))
			_lamp(base, Vector3(.167, 3.247, 1.431), GOLD if index % 2 else NIGHT, 4.931)
		3:
			@warning_ignore("return_value_discarded")
			_place(base, _stairs)
			_traders.append(_place(base, _staff, Vector3(-.42, 1.492, 1.966)))
			_lamp(base, Vector3(-1.48, 2.912, 3.467), GOLD, 4.327)
	if index in [1, 3, 5, 8, 11, 18]:
		_lamp(base, Vector3(-1.315, 4.753, 3.717), GOLD if index % 3 else RED, 8.67)
	if kind > 0 and index % 3 != 1:
		_place(base, _string).scale.y = .716 + .073 * (index % 5)


func _gallery(base: MeshInstance3D, index: int) -> void:
	if index % 4 == 1:
		return
	var edge := Vector3(.74, 7.678, .074)
	_traders.append(_place(base, _party if index % 3 else _staff, edge))
	if index % 2:
		_traders.append(_place(base, _staff, edge - Vector3.RIGHT * 1.039))
	if index in [0, 2, 4, 6, 8, 10, 16]:
		var lamps := _place(base, _string, Vector3(0, 5.231, -1.834))
		lamps.scale.y = .743
		_lamp(base, Vector3(-1.741, 9.233, 2.837), GOLD if index % 4 else RED, 4.038)


func _overflow(base: MeshInstance3D) -> void:
	@warning_ignore("return_value_discarded")
	_place(base, _sluice)
	var fall := ShiftKit01.mount(base, _sheet, _current, Vector3(0, .979, 1.983))
	fall.scale.y = 1.062
	fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var froth := ShiftKit01.mount(base, _froth, _aeration, Vector3(0, -.636 / base.scale.y, 3.054))
	froth.custom_aabb = AABB(Vector3(-2, -.341, -.529), Vector3(4., 1.491, 2.073))
	froth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamp(base, Vector3(0, 1.134, 3.376), COOL, 4.935)


func _lamp(parent: Node3D, p: Vector3, tone: Color, strength: float) -> void:
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position = p
	lamp.light_color = tone
	lamp.omni_range = 6.097
	lamp.light_energy = strength
	lamp.light_specular = .246


func _place(parent: Node3D, shape: Mesh, p: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := ShiftKit01.mount(parent, shape, _paint, p)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh


func sync(tick: int) -> void:
	var t: float = tick / 60.
	_clock.set_shader_parameter(&"beat", t)
	_current.set_shader_parameter(&"beat", t)
	_aeration.set_shader_parameter(&"beat", t)
	for k: int in _wheel.size():
		_wheel[k].rotation.z = t * (.637 + .048 * k)
	for k: int in _traders.size():
		var worker := _traders[k]
		worker.rotation.y = (.73 if k % 2 else -.86) + .374 * sin(t * .812 + k * 2.559)
		worker.rotation.x = .112 * sin(t * 1.378 + k * 3.79)
	var route := t * .073 - 1.36
	_skiff.position = Vector3(
		-7.3 + 18.47 * sin(route), -.565 + .049 * sin(t * 2.854), -22.39 + .623 * cos(route)
	)
	_skiff.rotation.z = .034 * cos(t * 1.939)
	_skiff.rotation.x = .073 * cos(t * 1.17)
	_skiff.rotation.y = atan2(.62 * sin(route), 18.47 * cos(route))


func surface(vault: Texture2D) -> void:
	_clock.set_shader_parameter(&"pane", vault)
