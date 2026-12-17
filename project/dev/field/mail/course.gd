class_name MailCourse
extends Node3D
## Six lanes of wet tarmac. The centreline is shared with the traffic model.
## The night trains run across the expressway only where there is land.

const RUN := MailChart.RUN
const SECTIONS := 150
const Y := -22.
const EDGE := 13.6
const LINE := -19.406
const TRACK_HEIGHT := 1.67
const COACH_SCALE := .79
const MARKS: Array[float] = [
	91., 483., 1728., 2161., 2596., 3169., 4563., 5206., 5644., 6141., 6701., 8391., 9022., 9680.
]
var _tar := ShaderMaterial.new()
var _steel := MailMetal.iron()
var _barrier := MailMetal.iron()
var _commuters: Array[Node3D] = []
var _trains: Array[Node3D] = []


func _ready() -> void:
	var road := MailMetal.new()
	var frame := MailMetal.new()
	_barrier.set_shader_parameter(&"verge", true)
	_tar.shader = preload("asphalt.gdshader")
	_tar.set_shader_parameter(&"grain", MailMetal.GRAIN)
	_tar.set_shader_parameter(&"city", MailMetal.OFFICES)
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
	var beams := frame.finish()
	var roadbed := road.finish()
	for i: int in 12:
		var at := Vector3.FORWARD * (i * RUN)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(self, beams, _barrier, at)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(self, roadbed, _tar, at)
	_railway()
	_road_lamps()


static func center(z: float) -> float:
	var edge := minf(absf(1117. + z), absf(7257. + z))
	return MailChart.road(z) * smoothstep(450., 604., edge)


func update(f: MailFlight, t: float) -> void:
	for i: int in _trains.size():
		var tram := _trains[i]
		var sign_x := -1. if i % 2 else 1.
		var metro := MARKS[i]
		var at := Vector3(0., LINE + TRACK_HEIGHT, -metro)
		var along := fposmod((t - metro / 89.4) * 28. + 126. + i % 4 * 13., 262.) - 131.
		tram.position = at + tram.basis.x * along * sign_x
		tram.visible = absf(f.p.z + metro) < 481.
	_crossing(f.p.z, t)
	_barrier.set_shader_parameter(&"clock", t)
	_tar.set_shader_parameter(&"clock", t)
	_steel.set_shader_parameter(&"clock", t)


func _railway() -> void:
	var viaduct := _overpass()
	var local := express()
	for i: int in MARKS.size():
		var at := Vector3(0., LINE, -MARKS[i])
		var span := MailMetal.mount(self, viaduct, _steel, at)
		span.rotation.y = _azimuth(i)
		var tram := MailMetal.mount(self, local, _steel)
		tram.rotation.y = span.rotation.y
		tram.scale.y = COACH_SCALE
		_trains.append(tram)
	for i: int in 6:
		var tram := MailMetal.mount(self, local, _steel)
		tram.rotation.y = PI * .5
		_commuters.append(tram)


func _crossing(z: float, t: float) -> void:
	var mid := 1117. if z > -4240. else 7257.
	for i: int in _commuters.size():
		var side := 1. if i % 2 else -1.
		var at := fposmod(t * side * 32. + i * 154.6, 932.) - 466.
		var train := _commuters[i]
		train.position = Vector3(30.1 * side, -23.18, -mid - at)
		train.visible = absf(mid + z) < 893. and absf(at) < 436.


func _azimuth(i: int) -> float:
	return (-.41 if i % 2 else .288) + .13 * sin(i * 6.731)


func _clear(x: float, z: float) -> bool:
	for i: int in MARKS.size():
		if absf(z + MARKS[i] + x * tan(_azimuth(i))) < 7.64:
			return false
	return true


func _road_lamps() -> void:
	var m := MailMetal.new()
	m.cuboid(Vector3.UP * 2.421, Vector3(.156, 4.87, .167), m.SLATE)
	var bulb := Vector3(-.748, 4.77, .0)
	m.cuboid(bulb, Vector3(1.841, .227, .871), m.TIN)
	m.cuboid(bulb - Vector3.UP * .147, Vector3(1.127, .151, .748), Color("ffcc88"))
	var lamp := MailBlock.layer(m, _steel)
	var block := MailBlock.new()
	for i: int in range(0, SECTIONS * 12, 6):
		var z := -i * RUN / SECTIONS
		for side: int in [-1, 1]:
			var x := center(z) + EDGE * side
			if _clear(x, z):
				block.add(lamp, Vector3(x, Y, z), Vector3.ONE, PI if side < 0 else .0)
	block.mount(self)


func _details(m: MailMetal, a: Vector3, b: Vector3, i: int) -> void:
	for side: float in [-1., 1.]:
		var d := Vector3.RIGHT * EDGE * side
		m.girder(a + d + Vector3.DOWN, b + d + Vector3.DOWN, 1.88, m.TIRES)
		m.girder(a + d + Vector3.UP * .681, b + d + Vector3.UP * .681, .374, m.SLATE)
		m.girder(a + d + Vector3.UP * .906, b + d + Vector3.UP * .906, .083, Color("d9976f"))
		m.cuboid(a + d + Vector3.UP * .405, Vector3(.279, 1., .276), m.TIRES)
	if i % 8 == 0:
		m.cuboid(a + Vector3.DOWN * 26., Vector3(4., 51., 5.), m.TIRES)
		m.cuboid(a + Vector3.DOWN * 2., Vector3(22., 3., 5.), m.SLATE)
		for s: float in [-1., 1.]:
			m.girder(a + Vector3.DOWN * 11., a + Vector3(s * 9., -3., 0.), 2.46, m.SLATE)


func _overpass() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.UP * .647, Vector3(192., 1.262, 8.), m.TIRES)
	m.cuboid(Vector3.UP * 1.31, Vector3(192., .38, 8.52), m.SLATE)
	for edge: float in [-1., 1.]:
		var curb := Vector3.BACK * edge * 4.12
		m.cuboid(curb + Vector3.UP * 2.347, Vector3(192., .209, .214), m.TIN)
		m.cuboid(curb + Vector3.UP * .873, Vector3(192., .241, .339), m.SLATE)
		var rails := Vector3.BACK * edge * 1.167
		m.cuboid(rails + Vector3.UP * 1.639, Vector3(192., .19, .166), m.INK)
	for i: int in range(-12, 12):
		var s := Vector3.RIGHT * i * 8.
		if i in [-6, 6]:
			m.cuboid(s + Vector3.DOWN * 26., Vector3(3., 52., 7.), m.TIRES)
		for edge: float in [-1., 1.]:
			var rail := s + Vector3.BACK * edge * 4.12
			m.cuboid(rail + Vector3.UP * 1.96, Vector3(.171, 1.131, .217), m.TIRES)
			m.cuboid(rail + Vector3.UP * 2.571, Vector3(.228, .186, .538), Color("d97336"))
		var p := s + Vector3.BACK * 4.078
		m.girder(p + Vector3(0., .926, 0.), p + Vector3(4., .111, 0.), .274, m.IRON)
		m.girder(p + Vector3(4., .111, 0.), p + Vector3(8., .926, 0.), .274, m.IRON)
	return m.finish()


static func express() -> ArrayMesh:
	var m := MailMetal.new()
	for i: int in 5:
		var at := Vector3((i - 2.) * 10., 1.312, .0)
		m.box(at, Vector3(9.8, 2.411, 3.588), m.TIN, .352)
		m.box(at + Vector3.UP * .337, Vector3(9.891, 1.241, 3.641), m.CARBON, .368)
		m.cuboid(at + Vector3.DOWN * .683, Vector3(9.343, .283, 3.713), Color("c14a36"))
		m.cuboid(at + Vector3.UP * 1.319, Vector3(6.346, .347, 2.437), m.TIRES)
		for j: int in 8:
			var d := at + Vector3((j - 3.5) * 1.063, .346, .0)
			var on := MailDistrict.variation(i, j + 1)
			var tone := Color("daf4ff") if i == 2 else Color("f6c575")
			var window := tone.darkened(.031 + .326 * on)
			m.cuboid(d, Vector3(.894, .812, 3.691), window)
			m.cuboid(d + Vector3.UP * .47, Vector3(.947, .041, 3.708), m.TIN)
			if on < .42:
				m.cuboid(d + Vector3.DOWN * .192, Vector3(.241, .48, 3.707), m.CARBON)
	for side: float in [-1., 1.]:
		var p := Vector3(side * 25., .917, .0)
		m.box(p, Vector3(.591, 1.217, 3.449), m.TIN, .17)
		m.cuboid(p + Vector3.RIGHT * side * .343, Vector3(.118, .168, 2.816), Color("ffe39d"))
	return m.finish()
