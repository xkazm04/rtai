extends Node3D
## The Don offers a sealed case. His arm and the clasp follow the same
## contract clock. A handoff can be refused, accepted or blown wide open.

var _head: MeshInstance3D
var _chest: MeshInstance3D
var _lap: MeshInstance3D
var _reach: MeshInstance3D
var _hand: MeshInstance3D
var _case := preload("res://dev/field/shift/bond.gd").new()
var _knuckle: MeshInstance3D
var _support: MeshInstance3D
var _trip := preload("res://dev/field/shift/trip.gd").new()
var _seal: float = 0.
var _fury: float = 0.


func build(material: Material) -> void:
	const Robot = preload("res://dev/field/shift/foreman.gd")
	const Seat = preload("res://dev/field/shift/counter.gd")
	const Pool = preload("res://dev/field/shift/pool.gd")
	Pool.cast(self, Vector2(5.316, 4.472), Vector2(0, .847), .91)
	Pool.cast(self, Vector2(3.545, 1.429), Vector2(0, 1.966), .713)
	position = Vector3(2.628, 0., 6.649)
	rotation.y = -.473
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Seat.new().throne(), material)
	_chest = ShiftKit01.mount(self, Robot.new().torso(), material)
	_lap = ShiftKit01.mount(self, Robot.new().regalia(), material)
	const Stole = preload("res://dev/field/shift/ermine.gd")
	var stole := ShiftKit01.mount(_chest, Stole.new().stole(), material)
	stole.set_instance_shader_parameter(&"nap", 1.)
	_head = ShiftKit01.mount(_chest, Robot.new().head(), material, Vector3(0, 2.619, .388))
	_reach = ShiftKit01.mount(_chest, Robot.new().shoulder(), material, Vector3(-1.07, 1.874, .536))
	_hand = ShiftKit01.mount(_reach, Robot.new().palm(false), material, Vector3(0, -.99, 0))
	add_child(_case)
	_case.build(material)
	_support = ShiftKit01.mount(
		_chest, Robot.new().shoulder(), material, Vector3(1.075, 1.881, .37)
	)
	_support.rotation.x = -1.179
	_support.rotation.z = .355
	_knuckle = ShiftKit01.mount(_support, Robot.new().palm(true), material, Vector3(0, -.922, .057))
	add_child(_trip)
	_trip.build(material)


func animate(c: ShiftCase01, zoom: float, rivet: Node3D) -> void:
	var t: float = c.tick / 60.
	_portholes(c, t)
	if c.aired >= 0:
		_trip.animate(c.aired, _head, _chest, _reach)
		_case.handoff(c, _hand, rivet, 0.)
		_distress(c.aired)
		return
	var seal: bool = c.page in [ShiftCase01.Page.CLEARED, ShiftCase01.Page.BONDED]
	_seal = move_toward(_seal, 1. if seal else 0., .041)
	var breath := sin(t * 2.56)
	_chest.rotation.z = 0.
	_chest.rotation.y = -.041 + .037 * sin(t * 1.47)
	_chest.position.y = .016 * breath
	_lap.rotation.y = _chest.rotation.y
	_head.rotation = Vector3(
		.144 + .051 * cos(t * 5.), -.143 + .1 * sin(t * 1.1), .124 + .056 * breath
	)
	var extend := smoothstep(.1, 1.2, t) * (1. - zoom * .6)
	_reach.rotation.z = -.142 - .15 * sin(t * 1.365)
	_reach.rotation.x = -.754 - .28 * extend - .095 * sin(t * 2.3) - _seal * .294
	_hand.basis = _reach.basis.inverse() * Basis(Vector3.UP, -.316)
	_knuckle.rotation.x = 1.029 + .048 * sin(t * 2.13)
	_knuckle.rotation.z = -.194
	_reply(c)
	_case.handoff(c, _hand, rivet, _seal)


func _portholes(c: ShiftCase01, t: float) -> void:
	var risk := c.warned or c.count > 1
	var talk := c.mode == ShiftCase01.Mode.TALK and c.site == ShiftQuay01.Site.DESK
	var heat := 1. if talk and risk else .0
	if c.aired >= 0:
		heat = 1. - smoothstep(19., 89., c.aired)
	_fury = move_toward(_fury, heat, .041)
	_head.set_instance_shader_parameter(&"furnace", _fury)
	if c.aired < 0:
		var pulse := .873 + .189 * sin(t * 3.841) + .114 * sin(t * 6.713)
		var stress := .618 + .242 * sin(t * 11.)
		_head.set_instance_shader_parameter(&"power", pulse + stress * _fury)


func _distress(age: int) -> void:
	var shiver := smoothstep(0., 13., age) * (1. - smoothstep(17., 41., age))
	var slump := smoothstep(28., 71., age)
	_lap.position = Vector3(-.171, -.018, -.203) * slump
	_lap.scale = Vector3(1., 1. - .289 * slump, 1. - .181 * slump)
	_lap.rotation.y = _chest.rotation.y - .081 * slump
	_hand.basis = _reach.basis.inverse() * Basis(Vector3.UP, -.316)
	_hand.rotation.z += .487 * shiver - .312 * slump
	_hand.rotation.x += .173 * shiver + .577 * slump
	_support.rotation.x = -1.179 - .211 * slump - .253 * shiver
	_support.rotation.z = .355 + .157 * slump
	_support.rotation.y = -1.307 * slump
	_knuckle.rotation.x = 1.029 - .487 * shiver + .411 * slump
	_knuckle.rotation.z = -.194 + .119 * sin(age * .673) * shiver + .382 * slump


func _reply(c: ShiftCase01) -> void:
	if c.mode != ShiftCase01.Mode.TALK or c.site != ShiftQuay01.Site.DESK:
		return
	var lunge := sin(PI * smoothstep(0., 45., c.age))
	if c.page in [ShiftCase01.Page.WARNING, ShiftCase01.Page.DENIED]:
		_head.rotation.x += .347 * lunge
		_chest.rotation.z += lunge * .167
		_reach.rotation.x += lunge * .229
	elif c.page == ShiftCase01.Page.CROSS:
		_head.rotation.x -= .183 * lunge
		_head.rotation.y -= .319 * lunge
		_knuckle.rotation.x -= lunge * .384
	else:
		_head.rotation.x += .112 * sin(c.age * .124) * lunge
