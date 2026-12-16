extends Node3D
## The foreman's gloved hand responds to testimony and seals the paperwork.
var _head: MeshInstance3D
var _chest: MeshInstance3D
var _reach: MeshInstance3D
var _glove: MeshInstance3D
var _knuckle: MeshInstance3D
var _arch: MeshInstance3D
var _desk: MeshInstance3D
var _trip := preload("res://dev/field/shift/trip.gd").new()
var _seal: float = 0.


func build(material: Material) -> void:
	const Robot = preload("res://dev/field/shift/foreman.gd")
	const Counter = preload("res://dev/field/shift/counter.gd")
	position = Vector3(2.937, 0., -1.008)
	rotation.y = -.567
	_desk = ShiftKit01.mount(self, Counter.new().desk(), material)
	_arch = ShiftKit01.mount(self, Counter.new().arch(), material)
	_arch.scale.y = 1.109
	_arch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chest = ShiftKit01.mount(self, Robot.new().torso(), material, Vector3(-.216, -.165, -1.195))
	_chest.scale = Vector3.ONE * 1.132
	_head = ShiftKit01.mount(_chest, Robot.new().head(), material, Vector3(0, 2.426, 0))
	_reach = ShiftKit01.mount(_chest, Robot.new().shoulder(), material, Vector3(-.788, 1.906, 0))
	_glove = ShiftKit01.mount(_reach, Robot.new().palm(true), material, Vector3(0, -.48, 0))
	var right := ShiftKit01.mount(_chest, Robot.new().shoulder(), material, Vector3(.793, 1.917, 0))
	right.rotation.z = .334
	add_child(_trip)
	_trip.build(material)
	_knuckle = ShiftKit01.mount(right, Robot.new().palm(false), material, Vector3(0, -.48, 0))


func animate(c: ShiftCase01, zoom: float) -> void:
	var t: float = c.tick / 60.
	_arch.visible = zoom < .62
	if c.aired >= 0:
		_trip.animate(c.aired, _head, _chest, _reach)
		return
	var seal: bool = c.page in [ShiftCase01.Page.CLEARED, ShiftCase01.Page.BONDED]
	_seal = move_toward(_seal, 1. if seal else 0., .041)
	_chest.rotation.y = -.2 + .034 * sin(t * 2.7)
	_chest.position.y = -.117 + .016 * sin(t * 2.8)
	_head.rotation = Vector3(
		.139 + .054 * cos(t * 6.66), -.142 + .067 * sin(t * 1.1), .093 + .027 * sin(t * 3.1)
	)
	_reach.rotation.z = -.709 + .082 * sin(t * 2.55)
	_reach.rotation.x = -.979 - .12 * sin(t * 3.15) + _seal * .445
	_glove.rotation = Vector3(.344, .014, .028)
	var aim := Vector3(-1.854, 1.543, -.364)
	if seal:
		aim = Vector3(-.119, 1.451, -.071)
	_glove.look_at(to_global(aim), Vector3.UP, true)
	_knuckle.rotation.x = .064 + .032 * sin(t * 3.9)
	_knuckle.rotation.y = -.048
