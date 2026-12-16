extends Node3D
## Camera-mounted recovery magnet, isolated from the rolling deck.

const Run := preload("run.gd")
const Paint := preload("paint.gd")
const Magnet := preload("magnet.gd")
const Gauntlet := preload("gauntlet.gd")

var muzzle := Node3D.new()
var _cells := ShaderMaterial.new()
var _glass := ShaderMaterial.new()
var _sway: Vector2


func _ready() -> void:
	scale = Vector3.ONE * .225
	var mat := Paint.enamel(true)
	mat.set_shader_parameter(&"patina", 238.)
	mat.set_shader_parameter(&"emissive", 1.33)
	_cells.shader = preload("coil.gdshader")
	var support := Node3D.new()
	add_child(support)
	support.transform = Transform3D(
		Basis.from_euler(Vector3(.19, .42, -.038)), Vector3(.257, -.169, -.454)
	)
	_device(support, Magnet.new().shell(), mat)
	_device(support, Magnet.new().inductors(), _cells)
	_device(self, Gauntlet.new().build(), mat)
	var lens := SphereMesh.new()
	lens.radius = .057
	lens.height = .114
	lens.radial_segments = 36
	lens.rings = 16
	_glass.shader = preload("lens.gdshader")
	var port := Paint.mount(support, lens, _glass, Magnet.CAP + Magnet.GIMBAL.z * .014)
	port.basis = Magnet.GIMBAL
	port.scale = Vector3(1., 1., .51)
	port.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	support.add_child(muzzle)
	muzzle.position = Vector3.FORWARD * .376


func _device(parent: Node3D, model: Mesh, surface: Material) -> void:
	var piece := Paint.mount(parent, model, surface)
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func pose(d: Run, turn: Vector2, calm: bool) -> void:
	var phase := d.meters * 1.29
	var kick := pow(d.cooldown / float(Run.PULSE), 2.6)
	var sink := sin(d.vent * PI / Run.VENT)
	_sway = _sway.lerp(turn.limit_length(.1), .23)
	position.x = -.004 + .008 * sin(phase) - _sway.x * .14
	position.y = -.033 + .006 * sin(phase * 2.) - d.rise * .001 - sink * .068 - _sway.y * .12
	position.z = kick * .012 - .058
	position *= .225
	rotation = Vector3(kick * .032, d.slide * .003, sink * .29 + sin(phase) * .011)
	if calm:
		position = Vector3(-.004, -.033, -.058) * .225
		rotation = Vector3.ZERO
	_cells.set_shader_parameter(&"flash", kick)
	_cells.set_shader_parameter(&"phase", d.tick * .032)
	_cells.set_shader_parameter(&"charge", d.cells / float(Run.CELLS))
	_glass.set_shader_parameter(&"rush", kick * .34)
	_glass.set_shader_parameter(&"charge", d.cells / float(Run.CELLS))
