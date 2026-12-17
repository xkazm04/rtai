extends RefCounted
## Pools stay locked to fixtures. Distance fade limits them to the driver's block.
const SITES := preload("res://dev/field/exit/procession.gd")
const GOLD := Color("ffac60")
const JADE := Color("57cdff")
const RED := Color("ff5f38")
const PINK := Color("ff5390")
var _halo := QuadMesh.new()
var _glass := ShaderMaterial.new()
var _post: Mesh
var _lamps: Material


func prepare(lamps: Material) -> void:
	_lamps = lamps
	_glass.shader = preload("res://dev/field/exit/haze.gdshader")
	_halo.size = Vector2.ONE
	_post = _lantern()


func block(section: Node3D, s: int, k: int, route: int) -> void:
	var side: int = 1 if k % 2 else -1
	var shade: Color = GOLD if cos(k * 7.421) > .0 else JADE
	if s in SITES.MARKET:
		var tint := RED if s < 500 else PINK
		_pool(section, Vector3(0, 5.723, 0), tint, 4.12)
		for j: int in range(-2, 3):
			var x: float = j * 4.141
			var pos := Vector3(x, 6.936 + .017 * x * x, x * .157)
			_cloud(section, pos, Color(tint, .243), 4.37)
		return
	if s in SITES.TRAM or s in SITES.PALACE:
		_pool(section, Vector3(0, 7.421, .791), shade, 4.42)
		return
	if s in SITES.SOLAR:
		var windward: float = 1. if s < 300 or s > 2260 else -1.
		_pool(section, Vector3(windward * 5.771, 6.2, 0), RED, 3.83)
		side = -int(windward)
	if s in SITES.GATE or s in SITES.BRIDGE:
		_pool(section, Vector3(0, 7.417, 0), PINK if not route else JADE, 5.371)
		_cloud(section, Vector3(0, 10.736, .427), Color(shade, .329), 7.3)
		return
	if route and k % 3 != 1:
		return
	if route:
		side = route
		shade = JADE
	_fixtures(section, side, shade)


func _fixtures(section: Node3D, side: int, shade: Color) -> void:
	var post := ExitCast04.mount(section, _post, _lamps)
	post.rotation.y = PI if side == -1 else 0.
	post.position.x = side * 9.983
	post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p := Vector3(side * 7.739, 5.363, 0)
	_pool(section, p - Vector3.UP * .48, shade, 2.51)
	_cloud(section, p, Color(shade, .37), 5.41)
	_cloud(section, p, Color(shade, .71), 2.61)


func _pool(parent: Node3D, p: Vector3, tint: Color, energy: float) -> void:
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position = p
	lamp.light_color = tint
	lamp.light_energy = energy
	lamp.light_specular = .19
	lamp.omni_range = 11.34
	lamp.omni_attenuation = .787
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 26.
	lamp.distance_fade_length = 29.


func _cloud(parent: Node3D, p: Vector3, tint: Color, size: float) -> void:
	var flare := ExitCast04.mount(parent, _halo, _glass)
	flare.position = p
	flare.extra_cull_margin = size * .51
	flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flare.set_instance_shader_parameter(&"spill", tint)
	flare.set_instance_shader_parameter(&"halo_size", size)
	flare.visibility_range_end = 122.


func _lantern() -> Mesh:
	var a := preload("res://dev/field/exit/loft.gd").new()
	a.coat(a.Finish.PAINT)
	a.drum(Vector3(0, 2.467, 0), .119, 5.81, a.INK)
	a.drum(Vector3(0, .847, 0), .241, 1.776, a.DARK)
	var neck: PackedVector3Array = [
		Vector3(0, 4.68, 0),
		Vector3(-.06, 5.891, 0),
		Vector3(-.222, 6.132, 0),
		Vector3(-.86, 6.344, 0),
		Vector3(-2.01, 6.114, 0),
		Vector3(-2.244, 5.917, 0),
		Vector3(-2.244, 5.41, 0)
	]
	a.pipe(neck, .088, a.IRON, 7)
	a.pipe(
		[Vector3(0, 4.77, 0), Vector3(-.832, 5.786, 0), Vector3(-1.671, 6.133, 0)], .046, a.STEEL, 6
	)
	a.oval(Vector3(-2.244, 5.697, 0), Vector3(.442, .15, .44), a.INK, 10)
	a.oval(Vector3(-2.244, 5.363, 0), Vector3(.267, .426, .267), a.GLOW, 10)
	a.drum(Vector3(-2.244, 4.968, 0), .248, .123, a.IRON)
	return a.finish()
