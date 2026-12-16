extends Node3D
## Crowds sit beyond the walking paths. Keep the table readable when the
## player gets close enough to negotiate with the union.
var _material: Material
var _patrons: Array[MeshInstance3D] = []
var _shades: Array[MeshInstance3D] = []
var _cooler: MeshInstance3D
var _lift: MeshInstance3D
var _bar: MeshInstance3D
var _staff: MeshInstance3D
var _clock: MeshInstance3D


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
	_tables()


func _add(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	return ShiftKit01.mount(self, mesh, _material, at)


func _tables() -> void:
	const Food = preload("res://dev/field/shift/canteen.gd")
	var table: Mesh = Food.new().lunch()
	var canopy: Mesh = Food.new().shade()
	var yellow: Mesh = Food.new().worker(ShiftKit01.BRASS)
	var cold: Mesh = Food.new().worker(ShiftKit01.JADE)
	var crew: Array[Mesh] = [yellow, cold, Food.new().worker(ShiftKit01.IVORY)]
	for pos: Vector3 in [
		Vector3(-4.64, 0., -11.874), Vector3(1.411, 0., -11.74), Vector3(-.74, 0., -18.28)
	]:
		@warning_ignore("return_value_discarded")
		_add(table, pos)
		_shades.append(_add(canopy, pos + Vector3.UP * 2.661))
		for i: int in 3:
			var p: Vector3 = pos + Vector3(-.59 + i * .559, 0., .78 if i == 1 else -.78)
			var npc: MeshInstance3D = _add(crew[i], p)
			npc.rotation.y = PI if i == 1 else (.54 if i == 0 else -.54)
			_patrons.append(npc)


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
	for i: int in _patrons.size():
		var dir: float = PI if i % 3 == 1 else (.54 if i % 3 == 0 else -.54)
		_patrons[i].rotation.y = dir + .21 * sin(i * 3.71 + t * 1.746)
		_patrons[i].rotation.x = .024 * cos(i * 4.19 + t * 3.13)
	for s: MeshInstance3D in _shades:
		var p := Vector2(s.position.x, s.position.z)
		var d: Vector2 = p - c.quay.at
		s.visible = not (absf(d.x) < 2.693 and d.y > -.51 and d.y < 4.2)
