class_name MailCourse
extends Node3D
## Six lanes of wet tarmac. The centreline is shared with the traffic model.

const RUN := MailChart.RUN
const SECTIONS := 150
const Y := -22.
const EDGE := 13.6
var _root: Array[Node3D] = []
var _tar := ShaderMaterial.new()
var _trains: Array[Node3D] = []


func _ready() -> void:
	var road := MailMetal.new()
	var frame := MailMetal.new()
	var paint := ShaderMaterial.new()
	paint.shader = preload("lights.gdshader")
	_tar.shader = preload("asphalt.gdshader")
	for i: int in SECTIONS:
		var z := -i * RUN / SECTIONS
		var next := z - RUN / SECTIONS
		var a := Vector3(MailChart.road(z), Y, z)
		var b := Vector3(MailChart.road(next), Y, next)
		road.quad(
			a - Vector3.RIGHT * EDGE,
			a + Vector3.RIGHT * EDGE,
			b + Vector3.RIGHT * EDGE,
			b - Vector3.RIGHT * EDGE,
			road.INK
		)
		_details(frame, a, b, i)
	for i: int in 4:
		_overpass(frame, -91. - i * RUN / 4., -1. if i % 2 else 1.)
	frame.cuboid(Vector3(0., -72., -RUN * .5), Vector3(128., 1., RUN), Color("17182d"))
	var beams := frame.finish()
	var roadbed := road.finish()
	var local := _express()
	for i: int in 2:
		var node := Node3D.new()
		add_child(node)
		_root.append(node)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(node, beams, paint)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(node, roadbed, _tar)
		for j: int in 2:
			var tram := MailMetal.mount(node, local, paint)
			tram.rotation.y = .42
			_trains.append(tram)


func update(f: MailFlight, t: float) -> void:
	for i: int in 2:
		_root[i].position.z = MailChart.block(f.p.z, i)
	for i: int in _trains.size():
		var tram := _trains[i]
		var sign_x := -1. if i % 2 else 1.
		var along := sign_x * (fposmod((t - .85) * 31. + 137. + (i % 2) * 89., 274.) - 137.)
		var p := Vector3(0., -14.775, -91. - (i % 2) * RUN * .5)
		tram.position = p + tram.basis.x * along
	_tar.set_shader_parameter(&"clock", t)


func _details(m: MailMetal, a: Vector3, b: Vector3, i: int) -> void:
	for side: float in [-1., 1.]:
		var d := Vector3.RIGHT * EDGE * side
		m.girder(a + d + Vector3.DOWN, b + d + Vector3.DOWN, 1.88, m.TIRES)
		m.girder(a + d + Vector3.UP * .681, b + d + Vector3.UP * .681, .374, m.SLATE)
		m.girder(a + d + Vector3.UP * .906, b + d + Vector3.UP * .906, .067, Color("d9976f"))
		m.cuboid(a + d + Vector3.UP * .405, Vector3(.279, 1., .276), m.TIRES)
		if i % 6 == 0:
			m.cuboid(a + d + Vector3.UP * 2.821, Vector3(.167, 5.791, .167), m.SLATE)
			m.cuboid(a + d + Vector3.UP * 5.73, Vector3(1., .561, .791), Color("fff1cb"))
	if i % 8 == 0:
		m.cuboid(a + Vector3.DOWN * 26., Vector3(4., 51., 5.), m.TIRES)
		m.cuboid(a + Vector3.DOWN * 2., Vector3(22., 3., 5.), m.SLATE)


func _overpass(m: MailMetal, z: float, side: float) -> void:
	var p := Vector3(0., -16.5, z)
	var rot := Basis(Vector3.UP, side * .42)
	m.cuboid(p, Vector3(189., 2.474, 11.704), m.TIRES, rot)
	m.cuboid(p + Vector3.UP * 1.41, Vector3(189., .38, 11.994), m.SLATE, rot)
	m.cuboid(p + rot.z * 5.94, Vector3(184., .136, .186), Color("b446d1"), rot)
	for edge: float in [-1., 1.]:
		var curb := p + rot.z * edge * 5.762
		m.cuboid(curb + Vector3.UP * 2.347, Vector3(184., .209, .214), m.TIN, rot)
		var rails := p + rot.z * edge * 1.167
		m.cuboid(rails + Vector3.UP * 1.639, Vector3(185., .19, .166), m.INK, rot)
	for i: int in range(-9, 10):
		var s := p + rot.x * i * 8.
		if absf(s.x) > 36. and i % 3 == 0:
			m.cuboid(s + Vector3.DOWN * 26., Vector3(3., 52., 7.), m.TIRES, rot)
		for edge: float in [-1., 1.]:
			var rail := s + rot.z * 5.762 * edge
			m.cuboid(rail + Vector3.UP * 1.96, Vector3(.171, 1.131, .217), m.TIRES, rot)
			m.cuboid(rail + Vector3.UP * 2.571, Vector3(.228, .186, .538), Color("ff8735"), rot)
		var up := rot.x * 3.86 + rot.z * 5.96
		m.girder(s + up + Vector3.UP * .924, s + rot.z * 5.96 - Vector3.UP * 1.217, .318, m.SLATE)
		m.girder(
			s + up + Vector3.UP * .924,
			s + up * 2. - rot.z * 5.96 - Vector3.UP * 1.217,
			.318,
			m.SLATE
		)


func _express() -> ArrayMesh:
	var m := MailMetal.new()
	for i: int in 4:
		var at := Vector3((i - 1.5) * 12., 1.32, .0)
		m.box(at, Vector3(11.62, 2.51, 3.588), m.SLATE, .352)
		m.box(at + Vector3.UP * .337, Vector3(11.718, 1.241, 3.641), m.CARBON, .368)
		m.cuboid(at + Vector3.DOWN * .683, Vector3(11.157, .183, 3.712), Color("f73736"))
		m.cuboid(at + Vector3.UP * 1.319, Vector3(7.424, .347, 2.437), m.TIRES)
		for j: int in 7:
			var d := at + Vector3((j - 3) * 1.48, .346, .0)
			m.cuboid(d, Vector3(1.284, .863, 3.679), Color("ffcc87"))
	for side: float in [-1., 1.]:
		var p := Vector3(side * 23.831, .867, .0)
		m.cuboid(p, Vector3(.311, .291, 2.816), Color("ffe39d"))
	return m.finish()
