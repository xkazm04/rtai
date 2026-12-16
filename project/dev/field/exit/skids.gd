extends MeshInstance3D
## Short twin tread ribbons. Only road-contact samples connect, so jumps never leave bridges.
const HISTORY := 24

var _strip := ImmediateMesh.new()
var _origins: Array[Vector3] = []
var _axes: Array[Vector3] = []
var _strength := PackedFloat32Array()


func _ready() -> void:
	mesh = _strip
	var rubber := StandardMaterial3D.new()
	rubber.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rubber.vertex_color_use_as_albedo = true
	rubber.cull_mode = BaseMaterial3D.CULL_DISABLED
	rubber.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = rubber
	@warning_ignore("return_value_discarded")
	_strength.resize(HISTORY)
	@warning_ignore("return_value_discarded")
	_origins.resize(HISTORY)
	@warning_ignore("return_value_discarded")
	_axes.resize(HISTORY)


func sync(race: ExitChase04, car: Node3D) -> void:
	var index: int = race.tick % HISTORY
	var contact: bool = race.lift < .079
	var abrasion: float = maxf(race.grip.scrub, race.grip.pedal * .73)
	if race.impact > 5 or race.landing > 4:
		abrasion = maxf(abrasion, .76)
	_strength[index] = smoothstep(.16, .6, abrasion) if contact else 0.
	_origins[index] = car.to_global(Vector3(0, .039, 1.034))
	_axes[index] = car.basis.x
	_strip.clear_surfaces()
	if race.tick < 1:
		return
	if _strength[index] == 0. and _strength[posmod(index - 1, HISTORY)] == 0.:
		if _strength.count(0.) == HISTORY:
			return
	var count: int = mini(race.tick + 1, HISTORY)
	for side: int in [-1, 1]:
		_trail(index, count, 1.285 * side, .205)
		_trail(index, count, 1.533 * side, .027)


func _trail(index: int, count: int, shift: float, half: float) -> void:
	_strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i: int in count:
		var j: int = posmod(index - i, HISTORY)
		var axle: Vector3 = _axes[j]
		var point: Vector3 = _origins[j] + axle * shift
		var fade: float = 1. - smoothstep(HISTORY * .48, HISTORY - 1., i)
		var ink: float = _strength[j] * fade * (.47 + .062 * sin(j * 2.7))
		_strip.surface_set_color(Color(.084, .103, .207, ink))
		_strip.surface_add_vertex(point + axle * half)
		_strip.surface_add_vertex(point - axle * half)
	_strip.surface_end()
