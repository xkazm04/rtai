extends Node3D
## The side rooms and lounge share a clock with the central decks.
var _material: Material
var _lounge := preload("res://dev/field/shift/salon.gd").new()
var _cooler: MeshInstance3D
var _lift: MeshInstance3D
var _bar: MeshInstance3D
var _staff: MeshInstance3D
var _clock: MeshInstance3D
var _spools: Array[MeshInstance3D] = []


func build(paint: Material) -> void:
	const Bench = preload("res://dev/field/shift/workshop.gd")
	const Gate = preload("res://dev/field/shift/barrier.gd")
	_material = paint
	var clinic := _add(Bench.new().clinic(), Vector3(-19., 0., -9.814))
	clinic.rotation.y = .155
	_cooler = _add(Bench.new().monitor(), Vector3(-18.661, 1.949, -9.455))
	_cooler.rotation.y = .134
	@warning_ignore("return_value_discarded")
	_add(Bench.new().scales(), Vector3(-15., 0., -16.732))
	_lift = _add(Bench.new().tray(), Vector3(-15., .41, -16.734))
	_clock = _add(Bench.new().clock(), Vector3(3.691, 0., -18.747))
	_clock.rotation.y = -.235
	var reel := Bench.new().spool()
	for side: int in [-1, 1]:
		_spools.append(ShiftKit01.mount(_clock, reel, _material, Vector3(.641 * side, 2.411, .754)))
	@warning_ignore("return_value_discarded")
	_add(Gate.new().post(), Vector3(6.982, 0., -6.))
	_bar = _add(Gate.new().boom(), Vector3(6.994, 1.323, -7.781))
	var staff_post := _add(Gate.new().post(), Vector3(-13.5, 0., -4.45))
	staff_post.scale = Vector3(.81, .727, .831)
	staff_post.rotation.y = PI * .5
	_staff = _add(Gate.new().boom(), Vector3(-14.973, .972, -4.45))
	_staff.scale = Vector3(.81, .727, .831)
	_staff.rotation.y = PI * .5
	@warning_ignore("return_value_discarded")
	_add(Gate.new().zigzag(), Vector3.ZERO)
	add_child(_lounge)
	_lounge.build(paint)


func _add(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	return ShiftKit01.mount(self, mesh, _material, at)


func sync(c: ShiftCase01) -> void:
	var t: float = c.tick / 60.
	var swing: float = -smoothstep(0., 118., c.seal) * 1.566
	if c.debt:
		_staff.rotation.x = swing
	else:
		_bar.rotation.x = swing
	var active: bool = c.mode == ShiftCase01.Mode.WORK
	_cooler.rotation.z = .027 * sin(t * 4.5) if active and c.site == 1 else 0.
	_lift.position.y = .414 + (.861 if c.evidence[2] else 0.)
	if active and c.site == 2:
		_lift.position.y += .844 * c.trades.cursor
	for spindle: MeshInstance3D in _spools:
		spindle.rotation.z = -t * .719 - (c.trades.cursor * TAU if active and c.site == 3 else 0.)
	_lounge.sync(c)
