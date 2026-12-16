class_name RelaySpool02
extends Node3D
## Two independent arm chains close on fixed sockets in a common carrier frame.

var muzzle := Node3D.new()
var motion := RelayGesture02.new()
var _body := RelayPaint02.enamel(true)
var _cells := ShaderMaterial.new()
var _glass := ShaderMaterial.new()
var _support := Node3D.new()
var _inductors: MeshInstance3D
var _left := RelayArmature02.new()
var _right := RelayArmature02.new()


func _ready() -> void:
	scale = Vector3.ONE * .225
	position = Vector3(-.004, -.027, -.058) * .225
	var mat := _body
	mat.set_shader_parameter(&"patina", 238.)
	mat.set_shader_parameter(&"emissive", 1.33)
	_cells.shader = preload("coil.gdshader")
	add_child(_support)
	_support.transform = RelayMagnet02.rest_pose()
	var model := RelayMagnet02.new()
	var shell := RelayPaint02.mount(_support, model.shell(), mat)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_inductors = RelayPaint02.mount(_support, RelayMagnet02.new().inductors(), _cells)
	_inductors.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lens()
	_support.add_child(muzzle)
	muzzle.position = Vector3.FORWARD * .376
	add_child(_left)
	add_child(_right)
	_left.build(-1., mat)
	_right.build(1., mat)


func _lens() -> void:
	var lens := SphereMesh.new()
	lens.radius = .057
	lens.height = .114
	lens.radial_segments = 36
	lens.rings = 16
	_glass.shader = preload("lens.gdshader")
	var port := RelayPaint02.mount(
		_support, lens, _glass, RelayMagnet02.CAP + RelayMagnet02.GIMBAL.z * .014
	)
	port.basis = RelayMagnet02.GIMBAL
	port.scale = Vector3(1., 1., .51)
	port.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func pose(d: RelayRun02, turn: Vector2, calm: bool) -> void:
	motion.advance(d, turn, calm, PlayerSettings.shared().hit_reaction)
	var pivot := Vector3(.12, -.17, -.55)
	var root := motion.support
	root.origin += pivot - root.basis * pivot
	_support.transform = root * RelayMagnet02.rest_pose()
	var parcel := _meet(d.link.core) if motion.dock.x > .0 else Vector3.ZERO
	var socket := root.translated_local(RelayMagnet02.PORT)
	_left.pose(socket, motion.released, motion.flex, parcel, motion.dock)
	_right.pose(root.translated_local(RelayMagnet02.STARBOARD), 0., motion.flex * .41)
	var charge := d.cells / float(RelayRun02.CELLS)
	var kick := motion.feedback + motion.dock.x * .27
	_body.set_shader_parameter(&"damage", motion.stagger)
	_glass.set_shader_parameter(&"damage", motion.stagger)
	var bank := 1. if d.rewind.armed else (.76 * kick if d.rewind.amplified else 0.)
	_cells.set_shader_parameter(&"bank", bank)
	_glass.set_shader_parameter(&"bank", bank)
	_inductors.position.z = sin(kick * 1.1) * .008
	_cells.set_shader_parameter(&"flash", kick)
	_cells.set_shader_parameter(&"phase", motion.spool)
	_cells.set_shader_parameter(&"charge", charge)
	_glass.set_shader_parameter(&"rush", kick * .34)
	_glass.set_shader_parameter(&"charge", charge)


func _meet(core: Vector3) -> Vector3:
	# Project the world-space core onto the free hand's reach. The jaw
	# closes around the lower rim while the other hand keeps tension.
	var local := to_local(core)
	var end := local * (.581 / maxf(.2, -local.z))
	return Vector3(clampf(end.x, -.18, .16) - .069, clampf(end.y, -.141, .079) - .047, -.581)
