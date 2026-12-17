extends RefCounted
## Billets pass from the foundry into the rolling mill below the motorway.
## The whole assembly stays under the deck, even where the road swings out.
const WIDTH := 25.6
const BAY := 80.
const FRONT := 1584.
const FLOOR := -30.
const SCALE := Color("552a24")
const HOT := Color("ff6514")
const EMBER := Color("ffbc5f")
const OXIDE := Color("885143")
const SHALE := Color("53494f")
const IRON := Color("393543")
const LIME := Color("ffd773")
var _fire := ShaderMaterial.new()


func build(block: MailBlock, steel: ShaderMaterial) -> void:
	var shape := rollers(steel)
	for i: int in 10:
		var at := Vector3(0., FLOOR, -FRONT - (i + .5) * BAY)
		block.add(shape, at)


func update(t: float) -> void:
	_fire.set_shader_parameter(&"clock", t)


func rollers(steel: ShaderMaterial) -> ArrayMesh:
	_fire.shader = preload("billet.gdshader")
	_fire.set_shader_parameter(&"grain", MailMetal.GRAIN)
	var girder := MailMetal.new()
	var cargo := MailMetal.new()
	for side: int in [-1, 1]:
		var shift := Vector3.RIGHT * side * WIDTH
		_rack(girder, shift)
		_pipes(girder, shift, side)
		for j: int in 4:
			var z := (j - 1.5) * BAY * .25
			var billet := shift + Vector3(.0, 1.42, z)
			cargo.box(billet, Vector3(3.88, 1.18, 8.82), EMBER, .24)
			var frame := shift + Vector3(.0, .0, z - 10.)
			_trestle(girder, frame, side)
	return MailBlock.layer(girder, steel, MailBlock.layer(cargo, _fire))


func _rack(m: MailMetal, p: Vector3) -> void:
	m.cuboid(p + Vector3.DOWN * 2.16, Vector3(16., 3.91, BAY), IRON)
	for side: int in [-1, 1]:
		var centre := p + Vector3.RIGHT * side * 2.61
		m.cuboid(centre, Vector3(.666, 3.21, BAY), OXIDE)
		m.cuboid(centre + Vector3.UP * 1.614, Vector3(.312, .181, BAY), m.IRON)
		m.cuboid(centre + Vector3.RIGHT * side * 1.481, Vector3(1.47, 1.52, BAY), SHALE)
		m.cuboid(
			centre + Vector3.UP * .92 + Vector3.RIGHT * side * .43, Vector3(.223, .692, BAY), SCALE
		)
	for j: int in 40:
		var top := p + Vector3(.0, .271, j * 2. - 39.)
		m.cuboid(top, Vector3(5., .741, 1.284), m.SLATE)
		m.cuboid(top + Vector3.UP * .357, Vector3(4.41, .18, .632), m.TIN)
		if j % 4:
			continue
		for side: int in [-1, 1]:
			var stem := top + Vector3.RIGHT * 3.545 * side
			m.cuboid(stem + Vector3.UP, Vector3(.459, 1.8, .526), IRON)
			m.cuboid(stem + Vector3.UP * 1.65, Vector3(.63, .417, .664), HOT)


func _pipes(m: MailMetal, p: Vector3, side: int) -> void:
	for j: int in 3:
		var x := (5.71 + j * 2.67) * side
		var axis := p + Vector3(x, 1.61 - .681 * j, .0)
		m.drum(axis, 1.181, BAY, OXIDE if j != 1 else IRON, m.FACE)
		for k: int in 4:
			var rib := axis + Vector3.BACK * (k * 20. - 20.)
			m.drum(rib, 1.317, 1.047, SCALE, m.FACE)
			m.drum(rib, 1.354, .327, m.IRON, m.FACE)


func _trestle(m: MailMetal, p: Vector3, side: int) -> void:
	var rail := p + Vector3(2.61 * side, -3.622, .0)
	m.cuboid(rail, Vector3(24., 1.47, .984), OXIDE)
	var leg := rail + Vector3.DOWN * 17.842
	m.cuboid(leg, Vector3(3.17, 36., 4.231), IRON)
	for dir: int in [-1, 1]:
		var brace := rail + Vector3.RIGHT * dir * 11.6
		m.girder(brace, leg, 1.13, SHALE)
		m.cuboid(brace + Vector3.UP * 1.29, Vector3(1.14, 3.44, 1.179), OXIDE)
		m.cuboid(brace + Vector3.UP * 3.17, Vector3(1.23, .486, 1.278), LIME)
	m.cuboid(rail + Vector3.RIGHT * side * 11.51, Vector3(.41, 5.34, 2.16), IRON)
