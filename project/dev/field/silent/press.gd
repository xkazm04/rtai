extends Node3D
## A suspended compressor, the casing and loose bearings share the same impact tick.
const ART := preload("res://dev/field/silent/kit.gd")
const IMPACT := SilentRecall06.IMPACT
var _ram: MeshInstance3D
var _spill: MeshInstance3D
var _scraps: Array[MeshInstance3D] = []
var _motion: bool


func build(paint: Material, moving: bool) -> void:
	_motion = moving
	visible = false
	var plate := ART.new()
	plate.box(Vector3(0., .12, 0.), Vector3(2.42, .24, 1.99), ART.COAL, .047)
	plate.box(Vector3(0., .49, 0.), Vector3(2.38, .52, 1.92), ART.SAFETY, .083)
	plate.stripe(Vector3(0., .489, .964), 7, .292, .483)
	plate.box(Vector3(0., .829, 0.), Vector3(2.27, .24, 1.815), ART.NAVY, .067)
	plate.drum(Vector3(0., 1.029, 0.), .64, .257, ART.ASH)
	plate.drum(Vector3(0., 6.563, 0.), .326, 11., ART.BOLT)
	for side: int in [-1, 1]:
		var edge := Vector3(.854 * side, 1.054, 0.)
		plate.drum(edge, .17, .216, ART.TANGERINE)
		plate.drum(edge + Vector3.UP * .135, .12, .079, ART.SHINE)
		plate.drum(edge + Vector3.BACK * .43 + Vector3.UP * 5.053, .049, 10.77, ART.COAL)
	_ram = ART.mount(self, plate.finish(), paint)
	var spill := ART.new()
	spill.drum(Vector3(0., .038, .0), 1.397, .04, Color("351626"))
	for i: int in 10:
		var ray := Vector3(cos(i * 2.4), 0., sin(i * 2.4))
		spill.drum(
			ray * (1.29 + .19 * (i % 3)) + Vector3.UP * .05,
			.08 + .053 * (i % 5),
			.031,
			Color("491727")
		)
	_spill = ART.mount(self, spill.finish(), paint)
	_cast(paint)


func _cast(paint: Material) -> void:
	for i: int in 15:
		var part := ART.new()
		if i == 0:
			part.drum(Vector3.ZERO, .277, .39, ART.NAVY, ART.FACE)
			part.drum(Vector3(.0, .0, .175), .242, .091, ART.SAFETY, ART.FACE)
			part.drum(Vector3(.0, .0, .235), .196, .066, ART.COAL, ART.FACE)
			part.drum(Vector3(.0, .0, .278), .084, .054, ART.ORANGE, ART.FACE)
		elif i % 2:
			part.box(Vector3.ZERO, Vector3(.273, .121, .132), ART.SAFETY, .026)
			part.drum(Vector3(0., .065, 0.), .049, .041, ART.COAL)
		else:
			part.drum(Vector3.ZERO, .116, .121, ART.BOLT)
			part.drum(Vector3.ZERO, .06, .149, ART.NAVY)
		_scraps.append(ART.mount(self, part.finish(), paint))


func sync(cue: SilentRecall06, crew: Array[SilentActor06]) -> void:
	visible = cue.target >= 0
	if not visible:
		return
	position = ART.world(cue.point)
	var t: int = cue.age - IMPACT
	var stroke: float = clampf((cue.age - 15.) / 27., 0., 1.)
	var lift: float = smoothstep(13., 49., t)
	_ram.visible = _motion and t < 49
	_ram.position.y = .227 + 8.5 * (1. - stroke * stroke + lift)
	var bot: SilentActor06 = crew[cue.target]
	bot.head.rotation.x = -.88 * smoothstep(6., 32., cue.age)
	bot.head.rotation.y = .806 * smoothstep(2., 18., cue.age)
	var crush: float = smoothstep(-4., 0., t)
	bot.paint.set_shader_parameter(&"crushed", crush)
	bot.paint.set_shader_parameter(&"panic", (1. - crush) * smoothstep(12., 22., cue.age))
	bot.scale = Vector3(1. + .43 * crush, 1. - .912 * crush, 1. + .394 * crush)
	_spill.visible = t >= 0
	_spill.scale = Vector3(1.16, 1., .81) * (.02 + smoothstep(-1., 28., t))
	for i: int in _scraps.size():
		var piece: MeshInstance3D = _scraps[i]
		piece.visible = t >= 0
		if piece.visible:
			_throw(piece, i, t if _motion else 88)


func _throw(part: MeshInstance3D, i: int, t: int) -> void:
	var age: float = minf(1., float(t) / (48 + (i % 6) * 7))
	var arc: float = minf(age * 1.47, 1.)
	var hop: float = maxf((age - .68) * 3.125, 0.)
	var axis: float = i * 2.396 + 1.44
	var rise: float = 4. * arc * (1. - arc) + .184 * 4. * hop * (1. - hop)
	var d: float = .685 + (2.12 - (i % 5) * .28) * (2. - age) * age
	var y: float = (.275 if i == 0 else .109) + (1.806 - (i % 7) * .18) * rise
	part.position = Vector3(cos(axis) * d, y, sin(axis) * d)
	part.rotation = Vector3(age * TAU, .356, age * TAU * (1. + i % 3))
