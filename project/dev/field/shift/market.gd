extends Node3D
## The side rooms and lounge share a clock with the central decks.
const Pool = preload("res://dev/field/shift/pool.gd")

var _material: Material
var _lounge := preload("res://dev/field/shift/salon.gd").new()
var _cooler: MeshInstance3D
var _lift: MeshInstance3D
var _wheel: MeshInstance3D
var _bar: MeshInstance3D
var _cage: MeshInstance3D
var _stanchion: MeshInstance3D
var _fold: Array[MeshInstance3D] = []
var _staff: MeshInstance3D
var _clock: MeshInstance3D
var _spools: Array[MeshInstance3D] = []
var _needles: Array[MeshInstance3D] = []
var _load: MeshInstance3D
var _trace: MeshInstance3D
var _marks: Array[MeshInstance3D] = []


func build(paint: Material) -> void:
	const Bench = preload("res://dev/field/shift/workshop.gd")
	_material = paint
	_tables()
	Pool.cast(self, Vector2(5.74, 2.913), Vector2(-19., -9.691))
	Pool.cast(self, Vector2(6.012, 2.286), Vector2(-15., -16.461))
	Pool.cast(self, Vector2(4.611, 2.834), Vector2(3.683, -18.483))
	var clinic := _add(Bench.new().clinic(), Vector3(-19., 0., -9.814))
	clinic.rotation.y = .155
	_cooler = _add(Bench.new().monitor(), Vector3(-18.661, 1.949, -9.455))
	_cooler.rotation.y = .134
	_trace = ShiftKit01.mount(_cooler, Bench.new().scan(), paint, Vector3(0, 0, .318))
	_load = _add(Bench.new().needle(), Vector3(-15., 3.372, -16.594))
	var jaw := Bench.new().bracket()
	for i: int in 2:
		_marks.append(_add(jaw, _load.position + Vector3.BACK * .051))
	@warning_ignore("return_value_discarded")
	_add(Bench.new().scales(), Vector3(-15., 0., -16.732))
	_lift = _add(Bench.new().tray(), Vector3(-15., .41, -16.734))
	_clock = _add(Bench.new().clock(), Vector3(3.691, 0., -18.747))
	_clock.rotation.y = -.235
	var reel := Bench.new().spool()
	for side: int in [-1, 1]:
		_spools.append(ShiftKit01.mount(_clock, reel, _material, Vector3(.641 * side, 2.411, .754)))
	var pointer := Bench.new().radio_needle()
	for i: int in range(-1, 2):
		var p := Vector3(.782 * i, 1.294, .733)
		_needles.append(ShiftKit01.mount(_clock, pointer, paint, p))
	_gates()
	add_child(_lounge)
	_lounge.build(paint)


func _gates() -> void:
	const Gate = preload("res://dev/field/shift/barrier.gd")
	@warning_ignore("return_value_discarded")
	_add(Gate.new().post(-1), Vector3(6.982, 0., -6.))
	_stanchion = _add(Gate.new().post(1), Vector3(6.982, 0., -6.))
	_elevator()
	_bar = _add(Gate.new().boom(), Vector3(6.994, 1.323, -7.781))
	var staff_post := _add(Gate.new().post(), Vector3(-13.5, 0., -4.45))
	staff_post.scale = Vector3(.81, .727, .831)
	staff_post.rotation.y = PI * .5
	_staff = _add(Gate.new().boom(), Vector3(-14.973, .972, -4.45))
	_staff.scale = Vector3(.81, .727, .831)
	_staff.rotation.y = PI * .5
	@warning_ignore("return_value_discarded")
	_add(Gate.new().zigzag(), Vector3.ZERO)


func _elevator() -> void:
	const Lift = preload("res://dev/field/shift/elevator.gd")
	const Ride = preload("res://dev/field/shift/ride.gd")
	_cage = _add(Lift.new().cab(), Ride.BASE)
	_cage.rotation.y = Ride.ANGLE
	var grille := Lift.new().grille()
	for d: int in [-1, 1]:
		var place := Vector3(d * 1.339, 0, 1.288)
		var leaf := ShiftKit01.mount(_cage, grille, _material, place)
		if d > 0:
			leaf.rotation.y = PI
		_fold.append(leaf)


func _tables() -> void:
	const Table = preload("res://dev/field/shift/tables.gd")
	var house := _add(Table.new().house(), Vector3(-9.99, 0, -16.519))
	house.rotation.y = -.056
	_wheel = ShiftKit01.mount(house, Table.new().roulette(), _material, Vector3(-.564, 1.279, 0))
	Pool.cast(house, Vector2(4.91, 2.638))
	var tea := _add(Table.new().table(), Vector3(-6.081, 0, -7.006))
	tea.rotation.y = .186
	Pool.cast(tea, Vector2(1.957, 1.691))
	var consignment := _add(Table.new().manifest(), Vector3(-.761, 0, -18.398))
	consignment.rotation.y = .078
	Pool.cast(consignment, Vector2(3.819, 1.946))


func _add(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	return ShiftKit01.mount(self, mesh, _material, at)


func sync(c: ShiftCase01) -> void:
	var t: float = c.tick / 60.
	_wheel.rotation.y = t * 1.659 + .272 * sin(t * 2.087)
	var swing: float = -smoothstep(0., 118., c.seal) * 1.566
	if c.debt:
		_staff.rotation.x = swing
	else:
		_bar.rotation.x = swing
		_stanchion.scale.y = lerpf(1., .241, smoothstep(25., 86., c.seal))
		var distance := c.quay.at.distance_to(ShiftQuay01.SPOTS[ShiftQuay01.Site.EXIT])
		var opening := smoothstep(.0, 90., c.seal) * (1. - smoothstep(2.42, 5.86, distance))
		if c.ride.elapsed >= 0:
			_cage.position.y = c.ride.BASE.y + c.ride.height()
			opening = c.ride.doors()
		for leaf: MeshInstance3D in _fold:
			leaf.scale.x = 1. - .925 * opening
	var active: bool = c.mode == ShiftCase01.Mode.WORK
	_cooler.rotation.z = .027 * sin(t * 4.5) if active and c.site == 1 else 0.
	_lift.position.y = .414 + (.861 if c.evidence[2] else 0.)
	if active and c.site == 2:
		_lift.position.y += .844 * c.trades.cursor
	for spindle: MeshInstance3D in _spools:
		spindle.rotation.z = -t * .719 - (c.trades.cursor * TAU if active and c.site == 3 else 0.)
	_indicate(c, active, t)
	_lounge.sync(c)


func _indicate(c: ShiftCase01, active: bool, t: float) -> void:
	var reading := c.trades.cursor
	var phase := t * 1.617
	var working_radio := active and c.site == ShiftQuay01.Site.TRAM
	_trace.position.x = -.489 * cos(t * 2.04)
	if active and c.site == ShiftQuay01.Site.COLD:
		_trace.position.x = -.489 + reading * .978
	_load.rotation.z = .647 + .029 * sin(t * 1.94)
	for i: int in 2:
		_marks[i].visible = active and c.site == ShiftQuay01.Site.SCALE
		var edge := c.trades.target + c.trades.width * (2. * i - 1.)
		_marks[i].rotation.z = 1.77 - 3.54 * edge
	if active and c.site == ShiftQuay01.Site.SCALE:
		_load.rotation.z = 1.77 - 3.54 * reading
	elif c.evidence[2]:
		_load.rotation.z = -1.571
	for i: int in 3:
		var angle := .531 * sin(phase + i * 2.356)
		if working_radio and c.trades.count == i:
			angle = .721 - reading * 1.442
		_needles[i].rotation.z = angle
