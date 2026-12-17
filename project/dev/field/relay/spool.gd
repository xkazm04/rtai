class_name RelaySpool02
extends Node3D
## Two sprung grips carry the whole launcher. Each shot pushes a pressure
## wave down the winding, rocks the jaws and briefly opens the side vents.

const RIM := Vector3(.057, .077, .0)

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
	position = Vector3.ZERO
	_body.shader = preload("tempered.gdshader")
	(_body.next_pass as ShaderMaterial).shader = preload("stroke.gdshader")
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
	muzzle.position = RelayMagnet02.HEART + Vector3(0, .011, -.013)
	add_child(_left)
	add_child(_right)
	_left.build(-1., _body)
	_right.build(1., _body)


func _gates() -> void:
	var orb := SphereMesh.new()
	orb.radius = .028
	orb.height = .056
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
		var obj := RelayPaint02.mount(
			_support, vane, _body, Vector3(-.108, -.004, -.104 + i * .022)
		)
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fins.append(obj)


func _lens() -> void:
	var lens := SphereMesh.new()
	lens.radius = .085
	lens.height = .17
	lens.radial_segments = 56
	lens.rings = 27
	_glass.shader = preload("lens.gdshader")
	var port := RelayPaint02.mount(_support, lens, _glass, Vector3(.0, .0, .017))
	port.scale.z = .462
	port.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func pose(d: RelayRun02, turn: Vector2, calm: bool) -> void:
	motion.advance(d, turn, calm, PlayerSettings.shared().hit_reaction)
	var pivot := Vector3(.126, -.176, -.514)
	var root := motion.support
	root.origin += pivot - root.basis * pivot + Vector3(.013, -.052, -.058)
	root = _clear_gauge(root)
	_support.transform = root * RelayMagnet02.rest_pose()
	var parcel := _meet(d.link.core) if motion.dock.x > .0 else Vector3.ZERO
	var lamp := (parcel + RIM) * scale.x
	_body.set_shader_parameter(&"tether", Vector4(lamp.x, lamp.y, lamp.z, motion.dock.x * .56))
	_left.pose(root * RelayMagnet02.grip(-1.), motion, parcel)
	_right.pose(root * RelayMagnet02.grip(1.), motion, Vector3.ZERO)
	_light(d)
	_pressure(d)
	_cycle(d)
	_flip(root * RelayMagnet02.grip(-1.), d)


## Ease the whole assembly inward before the glass crosses the charge dial.
## The dial sits 94px from the right, with a radius of 74px. The 66° FOV
## scales with height, so protect a little more room on a 4:3 canvas.
func _clear_gauge(root: Transform3D) -> Transform3D:
	var lens := root * RelayMagnet02.rest_pose() * Vector3(.0, .0, .042)
	var size := get_viewport().get_visible_rect().size
	var focal := maxf(1., size.y * .77)
	var bound := clampf((size.x * .5 - 189.) / focal, .607, .731)
	var spill := lens.x + .085 + lens.z * bound
	if spill > -.021:
		root.origin.x -= spill + .021 * exp(-(spill + .021) / .021)
	return root


func _flip(slot: Transform3D, d: RelayRun02) -> void:
	var arc := motion.arc
	var hand := _left.seat if motion.pull > .0 else slot
	hand.origin += Vector3(-.079, .254, .019) * arc
	var axis := Vector3(.25, .164, .934).normalized()
	var tilt := Basis.from_euler(Vector3(.19 * arc, .48 * arc, .0))
	hand.basis = Basis(axis, -motion.turn_reel) * tilt * hand.basis
	_reel.transform = hand
	var fresh := smoothstep(.28, .65, motion.winding) if d.vent > 0 else 1.
	_winding.set_shader_parameter(&"charge", fresh)
	_winding.set_shader_parameter(&"phase", motion.spool)
	_winding.set_shader_parameter(&"bank", 1. if d.rewind.armed else .0)


func _light(d: RelayRun02) -> void:
	# The sorting bays pass overhead between metre 90 and 138. Pan the
	# sunlight with the camera, and keep a cool rim from the inspection lamps.
	var roof := smoothstep(89., 93., d.meters) * (1. - smoothstep(136., 140., d.meters))
	var key := Basis.from_euler(Vector3(d.aim.y, -d.aim.x, .0)).inverse()
	var sun := key * Vector3(-.69, .75, .44)
	_body.set_shader_parameter(&"sun", sun)
	_body.set_shader_parameter(&"roof", roof)
	_glass.set_shader_parameter(&"roof", roof)
	_glass.set_shader_parameter(&"sun", sun)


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
	_glass.set_shader_parameter(&"scan", motion.spool)
	_glass.set_shader_parameter(&"charge", charge)


func _cycle(d: RelayRun02) -> void:
	var stage := motion.slide
	var width := motion.released
	for i: int in _fins.size():
		var ripple := .071 * sin(motion.spool * 2. + i * .882)
		var flap := clampf(motion.squeeze + .34 * stage + width * 1.35, motion.lock * .331, 1.)
		_fins[i].rotation.x = 1.094 + ripple - (.758 - i * .076) * flap
	var swing := .016 * stage + .023 * width
	for index: int in 2:
		var side: float = -1. if index == 0 else 1.
		var tine := _prongs[index]
		tine.position = Vector3((.031 + swing * .56) * side, .0, -.18 + stage * .036)
		var rot := Basis.from_euler(Vector3(.066 * stage, -swing * side, .0))
		tine.basis = rot * Basis.from_scale(Vector3(side, 1, 1))
	_heart.position = RelayMagnet02.HEART + Vector3.UP * (.002 + .019 * width)
	_heart.position.z -= motion.feedback * .021
	var radius := 1. + .066 * sin(motion.spool * 2.) - .61 * motion.squeeze
	if d.vent > 0:
		radius *= .093 + .29 * width
	_heart.scale = Vector3.ONE * maxf(radius, .19)
	_inductors.position.z = sin(motion.feedback * 1.1) * .008


func _meet(core: Vector3) -> Vector3:
	var local := to_local(core)
	var end := local * (.581 / maxf(.2, -local.z))
	return Vector3(clampf(end.x, -.18, .16), clampf(end.y, -.141, .079), -.581) - RIM
