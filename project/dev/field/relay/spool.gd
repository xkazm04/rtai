class_name RelaySpool02
extends Node3D
## Two opposing arms brace the recall fork on a sprung carrier. The tines travel
## along their seats as the pulse leaves, then fan apart during a rewind.

var muzzle := Node3D.new()
var motion := RelayGesture02.new()
var _body := RelayPaint02.enamel(true)
var _reel := Node3D.new()
var _winding := ShaderMaterial.new()
var _cells := ShaderMaterial.new()
var _glass := ShaderMaterial.new()
var _support := Node3D.new()
var _heart: MeshInstance3D
var _inductors: MeshInstance3D
var _fins: Array[MeshInstance3D] = []
var _prongs: Array[MeshInstance3D] = []
var _left := RelayArmature02.new()
var _right := RelayArmature02.new()


func _ready() -> void:
	scale = Vector3.ONE * .225
	position = Vector3(-.004, -.027, -.058) * .225
	_body.shader = preload("tempered.gdshader")
	_cells.shader = preload("coil.gdshader")
	add_child(_support)
	_support.transform = RelayMagnet02.rest_pose()
	var model := RelayMagnet02.new()
	var shell := RelayPaint02.mount(_support, model.shell(), _body)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_inductors = RelayPaint02.mount(_support, RelayMagnet02.new().inductors(), _cells)
	_inductors.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lens()
	_fan()
	_assemble()
	_gates()
	_support.add_child(muzzle)
	muzzle.position = RelayMagnet02.HEART + Vector3(0, .036, -.041)
	add_child(_left)
	add_child(_right)
	_left.build(-1., _body)
	_right.build(1., _body)


func _gates() -> void:
	var orb := SphereMesh.new()
	orb.radius = .053
	orb.height = .106
	orb.radial_segments = 24
	orb.rings = 12
	_heart = RelayPaint02.mount(_support, orb, _cells, RelayMagnet02.HEART)
	_heart.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var model := RelayMagnet02.new().tine()
	for index: int in 2:
		var tine := RelayPaint02.mount(_support, model, _body)
		tine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_prongs.append(tine)


func _assemble() -> void:
	add_child(_reel)
	_winding.shader = _cells.shader
	var arbor := RelayPaint02.mount(_reel, RelayCassette02.new().shell(), _body)
	arbor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rotor := RelayPaint02.mount(_reel, RelayCassette02.new().rotor(), _winding)
	rotor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _fan() -> void:
	var vane := RelayMagnet02.new().shutter()
	for i: int in 4:
		var obj := RelayPaint02.mount(_support, vane, _body, Vector3(0, .112, -.157 + i * .032))
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fins.append(obj)


func _lens() -> void:
	var shroud := RelayPaint02.mount(_support, RelayMagnet02.new().display(), _body)
	shroud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shroud.scale = Vector3.ONE * RelayMagnet02.SCREEN
	shroud.position = RelayMagnet02.CAP * (1. - RelayMagnet02.SCREEN)
	var lens := QuadMesh.new()
	lens.size = Vector2(.147, .098)
	_glass.shader = preload("lens.gdshader")
	var port := RelayPaint02.mount(
		shroud, lens, _glass, RelayMagnet02.CAP + RelayMagnet02.GIMBAL.z * .018
	)
	port.basis = RelayMagnet02.GIMBAL
	port.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func pose(d: RelayRun02, turn: Vector2, calm: bool) -> void:
	motion.advance(d, turn, calm, PlayerSettings.shared().hit_reaction)
	var pivot := Vector3(.126, -.176, -.514)
	var root := motion.support
	root.origin += pivot - root.basis * pivot
	_support.transform = root * RelayMagnet02.rest_pose()
	var parcel := _meet(d.link.core) if motion.dock.x > .0 else Vector3.ZERO
	_left.pose(root * RelayMagnet02.grip(-1.), motion, parcel)
	_right.pose(root * RelayMagnet02.grip(1.), motion, Vector3.ZERO)
	_pressure(d)
	_cycle(d)
	_flip(root * RelayMagnet02.grip(-1.), d)


func _flip(slot: Transform3D, d: RelayRun02) -> void:
	var arc := motion.arc
	var hand := _left.seat if motion.pull > .0 else slot
	hand.origin += Vector3(-.084, .241, .046) * arc
	hand.basis = hand.basis * Basis.from_euler(Vector3(.29 * arc, .51 * arc, motion.turn_reel))
	_reel.transform = hand
	var fresh := smoothstep(.28, .65, motion.winding) if d.vent > 0 else 1.
	_winding.set_shader_parameter(&"charge", fresh)
	_winding.set_shader_parameter(&"phase", motion.spool)
	_winding.set_shader_parameter(&"bank", 1. if d.rewind.armed else .0)


func _pressure(d: RelayRun02) -> void:
	var charge := d.cells / float(RelayRun02.CELLS)
	var kick := motion.feedback + motion.dock.x * .27
	_body.set_shader_parameter(&"damage", motion.stagger)
	_body.set_shader_parameter(&"pulse", motion.feedback)
	_body.set_shader_parameter(&"ionized", d.rewind.amplified or d.rewind.armed)
	_glass.set_shader_parameter(&"damage", motion.stagger)
	var bank := 1. if d.rewind.armed else (.76 * kick if d.rewind.amplified else 0.)
	_cells.set_shader_parameter(&"bank", bank)
	_glass.set_shader_parameter(&"bank", bank)
	_cells.set_shader_parameter(&"flash", kick)
	_cells.set_shader_parameter(&"phase", motion.spool)
	_cells.set_shader_parameter(&"charge", charge + smoothstep(.76, .97, motion.winding) * .51)
	_glass.set_shader_parameter(&"rush", kick * .34)
	_glass.set_shader_parameter(&"scan", motion.spool * .1)
	_glass.set_shader_parameter(&"charge", charge)


func _cycle(d: RelayRun02) -> void:
	var stage := motion.slide
	var width := motion.released
	for i: int in _fins.size():
		var ripple := .071 * sin(motion.spool * 2. + i * .882)
		var flap := clampf(motion.squeeze + .34 * stage + width * 1.35, motion.lock * .331, 1.)
		_fins[i].rotation.x = 1.094 + ripple - (.758 - i * .076) * flap
	var swing := .046 * stage + .061 * width
	for index: int in 2:
		var side: float = -1. if index == 0 else 1.
		var tine := _prongs[index]
		tine.position = Vector3((.089 + swing * .36) * side, .0, -.199 + stage * .063)
		var tilt := .089 * stage + .137 * width
		if index == 0:
			# The inboard tip dips clear of the sight as its opposite number rises.
			tilt = -.21 - .102 * stage - .17 * width
			tine.position.z += .048
		var rot := Basis.from_euler(Vector3(tilt, -swing * side, .0))
		tine.basis = rot * Basis.from_scale(Vector3(side, 1, 1))
	_heart.position = RelayMagnet02.HEART + Vector3.UP * (.011 + .055 * width)
	_heart.position.z -= motion.feedback * .102
	var radius := 1. + .066 * sin(motion.spool * 2.) - .61 * motion.squeeze
	if d.vent > 0:
		radius *= .093 + .29 * width
	_heart.scale = Vector3.ONE * maxf(radius, .19)
	_inductors.position.z = sin(motion.feedback * 1.1) * .008


func _meet(core: Vector3) -> Vector3:
	var local := to_local(core)
	var end := local * (.581 / maxf(.2, -local.z))
	return Vector3(clampf(end.x, -.18, .16) - .069, clampf(end.y, -.141, .079) - .047, -.581)
