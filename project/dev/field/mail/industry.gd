class_name MailIndustry
extends RefCounted
## Relics of a coal furnace, the working container terminal and the exhaust
## towers of the tidal generators. Steam has a separate transparent surface.

const Catwalk := preload("catwalk.gd")
const OXIDE := Color("bd5929")
const ALLOY := Color("818994")
const STONE := Color("a3a39c")
const ORANGE := Color("ff722c")
const SEA := Color("57f7d1")
const BOTTOM := Vector3.DOWN * 67.
var steam := ShaderMaterial.new()
var dock := MailBerth.new()
var _iron: ShaderMaterial


func build(block: MailBlock, steel: ShaderMaterial, host: Node3D) -> void:
	dock.setup(host, steel)
	_iron = steel
	steam.shader = preload("steam.gdshader")
	steam.set_shader_parameter(&"grain", MailMetal.GRAIN)
	steam.set_shader_parameter(&"clouds", MailMetal.SKY)
	var brick := _chimney()
	var crane := _crane()
	var tower := _cooler()
	for i: int in 8:
		var s := -1. if i % 2 else 1.
		var k := MailDistrict.variation(i, 2)
		var d := Vector3(s * (57. + k * 18.), 0., -1644. - i * 94.)
		block.add(brick, BOTTOM + d, Vector3(1., .787 + k * .481, 1.))
		block.add(brick, BOTTOM + d - Vector3.RIGHT * s * 165., Vector3(1., .794, 1.))
		if i % 3:
			var port := BOTTOM + Vector3(s * (114. + k * 37.), 0., -3229. - i * 121.)
			dock.add(block, crane, port, -.23 if s > 0 else PI + .237, i % 3 == 2)
			dock.add(block, crane, port + Vector3.FORWARD * 4486., PI if s < 0 else 0., i % 3 == 1)
		var p := BOTTOM + MailDistrict.cooler(i)
		block.add(tower, p, Vector3.ONE * (.82 + k * .333))
		block.add(tower, p + Vector3.FORWARD * 4923.)


func _chimney() -> ArrayMesh:
	var m := MailMetal.new()
	m.drum(Vector3.UP * 21., 10., 43., m.SLATE)
	m.drum(Vector3.UP * 78., 6., 102., OXIDE)
	for i: int in 7:
		var p := Vector3.UP * (36. + i * 15.)
		m.drum(p, 6.35, 4.7, STONE if i % 2 else m.TIRES)
		m.drum(p + Vector3.UP * 2.317, 6.91, .383, m.TIN)
		m.drum(p - Vector3.UP * 2.433, 6.61, .32, ORANGE)
	for s: float in [-1., 1.]:
		m.cuboid(Vector3(s * 6.74, 81., .0), Vector3(.45, 98., .8), m.IRON)
		m.cuboid(Vector3(s * 6.74, 130.4, .0), Vector3(.99, .61, .98), MailTower.DIODE)
	_gallery(m)
	m.drum(Vector3.UP * 129., 7.31, 1.88, m.SLATE)
	m.drum(Vector3.UP * 130., 6.32, .31, ORANGE)
	for i: int in 10:
		var step := Vector3(1.71, 63. + 6.1 * i, 6.71)
		m.cuboid(step, Vector3(2.741, .241, 1.951), m.IRON)
		m.cuboid(step + Vector3.UP * 1.22, Vector3(2.264, .129, 1.923), OXIDE)
		m.cuboid(step + Vector3.UP * 2.813, Vector3(.581, 6., .641), m.SLATE)
		m.girder(step + Vector3.LEFT, step + Vector3.RIGHT + Vector3.UP * 6.1, .251, m.TIN)
	return _plume(m, 130., 79., ORANGE)


func _gallery(m: MailMetal) -> void:
	# Two external maintenance decks bridge the ladder and the inspection rail.
	for y: float in [74., 118.]:
		m.drum(Vector3.UP * y, 8.372, .571, m.TIRES)
		for i: int in 18:
			var a := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 18.)
			var b := Vector3.RIGHT.rotated(Vector3.UP, (i + 1.) * TAU / 18.)
			var rail := a * 8.32 + Vector3.UP * (y + 1.52)
			m.girder(rail, rail - Vector3.UP * 1.632, .18, ALLOY)
			m.girder(rail, b * 8.32 + Vector3.UP * (y + 1.52), .231, ALLOY)
			if not i % 3:
				m.girder(
					rail - Vector3.UP * 1.77, a * 5.94 + Vector3.UP * (y - 3.617), .473, m.SLATE
				)
				m.cuboid(rail, Vector3(.43, .758, .48), ORANGE)


func _cooler() -> ArrayMesh:
	var m := MailMetal.new()
	for i: int in 32:
		var a := i * TAU / 32.
		var b := (i + 1) * TAU / 32.
		m.girder(_wall(a, 0), _wall(b, 1), 2.77, m.SLATE)
		m.girder(_wall(a, 1), _wall(b, 0), 2.77, m.SLATE)
		for j: int in range(1, 10):
			var base := _wall(a, j)
			var tip := _wall(a, j + 1)
			var tone := STONE.darkened(.042 * (i % 3) + .061 * (j % 2))
			m.quad(base, _wall(b, j), _wall(b, j + 1), tip, tone)
			if i % 4 == 0:
				m.girder(base, tip, .61, ALLOY)
			if j in [1, 8, 9]:
				m.girder(base, _wall(b, j), .892, SEA if j == 8 else m.TIRES)
		for level: int in [4, 8]:
			Catwalk.walk(m, _wall(a, level), _wall(b, level), i)
		m.girder(_wall(a, 10), _wall(b, 10), 2.917, m.SLATE)
		if i % 4 == 0:
			m.cuboid(_wall(a, 10) + Vector3.UP * 1.4, Vector3(1., .844, 1.), MailTower.DIODE)
	for i: int in 3:
		_hoops(m, i * TAU / 3. + .736)
	m.drum(Vector3.UP * 1.1, 52.3, 5., m.TIRES)
	m.drum(Vector3.UP * 3.73, 52.6, .436, OXIDE)
	return _plume(m, 148., 143., SEA)


func _hoops(m: MailMetal, a: float) -> void:
	var block := Basis(Vector3.UP, a)
	for j: int in range(1, 10):
		var p := _wall(a, j) + block.z * 1.414
		var q := _wall(a, j + 1) + block.z * 1.414
		for side: int in [-1, 1]:
			var rail := block.x * side * .961
			m.girder(p + rail, q + rail, .401, m.IRON)
		for i: int in 6:
			var rung := p.lerp(q, i / 6.)
			m.cuboid(rung, Vector3(2.041, .316, .376), OXIDE, block)
		m.cuboid(p, Vector3(5.5, .641, 3.8), m.TIRES, block)
		m.cuboid(p + block.z * 1.926, Vector3(5., .226, .413), MailTower.LINER, block)
		if j % 3 == 2:
			m.cuboid(p + block.x * 2.163, Vector3(1.61, 4., 1.16), m.SLATE, block)


func _wall(angle: float, section: int) -> Vector3:
	var t := section / 10.
	var r := 22. + (t - .731) * (t - .731) * 55.
	return Vector3(sin(angle) * r, t * 150., cos(angle) * r)


func _plume(m: MailMetal, y: float, h: float, ink: Color) -> ArrayMesh:
	var vapor := MailMetal.new()
	var a := Vector3.UP * y
	var b := a + Vector3(.269 * h, h, 0.)
	vapor.quad(a, a + Vector3.RIGHT * h, b + Vector3.RIGHT * h, b, ink)
	# The shader maps this stock quad to the width and leeward drift of the stack.
	return MailBlock.layer(vapor, steam, MailBlock.layer(m, _iron))


func _crane() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.ZERO, Vector3(74., 6., 111.), m.SLATE)
	for j: float in [-1., 1.]:
		var head := Vector3(4., 126., j * 7.)
		for s: float in [-1., 1.]:
			var p := Vector3(s * 26., 0., j * 15.)
			var k := Vector3(s * 17., 81., j * 7.)
			m.girder(p, k, 3.91, OXIDE)
			m.girder(k, head, 2.927, OXIDE)
			m.cuboid(p + Vector3.UP * 4., Vector3(11., 7., 8.), m.TIRES)
		for i: int in 3:
			var foot := Vector3((25. - i * 3.) * j, 4. + i * 25., j * (15. - i * 2.517))
			var peak := Vector3(-(22. - i * 3.) * j, 29. + i * 25., j * (12.48 - i * 2.517))
			m.girder(foot, peak, 1.157, OXIDE)
			m.girder(foot * Vector3(-1., 1., 1.), peak * Vector3(-1., 1., 1.), 1.157, OXIDE)
		m.girder(head, Vector3(-56., 81., j * 7.), .978, m.TIN)
		m.girder(head, Vector3(64., 81., j * 7.), .97, m.TIN)
		m.cuboid(head, Vector3(2., 2., 2.), MailTower.DIODE)
		_arm(m, j)
	Catwalk.gantry(m)
	m.cuboid(Vector3(38., 86., .0), Vector3(29., 11., 16.), STONE)
	m.cuboid(Vector3(38., 87., .0), Vector3(30., 2., 16.9), MailTower.LINER)
	for y: float in [21., 51., 79.]:
		m.cuboid(Vector3.UP * y, Vector3(48., 3., 22.), OXIDE)
	return MailBlock.layer(m, _iron)


func _arm(m: MailMetal, side: float) -> void:
	var p := Vector3(.0, 81., side * 7.)
	m.cuboid(p, Vector3(131., 2.7, 3.), OXIDE)
	m.cuboid(p + Vector3.UP * 5., Vector3(131., .88, 1.), STONE)
	m.cuboid(p - Vector3.UP * 1.349, Vector3(129., .27, 1.738), ORANGE)
	for j: int in 16:
		var a := p + Vector3.RIGHT * (j - 8.) * 8.
		var top := a + Vector3(4., 5., 0.)
		m.girder(a, top, .617, ALLOY)
		m.girder(a + Vector3.RIGHT * 8., top, .617, ALLOY)
		if j % 4 == 0:
			m.cuboid(a + Vector3.UP * 5., Vector3(1.69, .79, 1.22), MailTower.LINER)
