extends Node3D
## Each nod lands on a bass pluck at 100 bpm.
const Band = preload("res://dev/field/shift/harbor.gd")

var _players: Array[MeshInstance3D] = []
var _sticks: Array[MeshInstance3D] = []
var _fiddle: MeshInstance3D
var _drape: MeshInstance3D
var _brass: MeshInstance3D
var _pluck: MeshInstance3D


func build(paint: Material) -> void:
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Band.new().stage(), paint)
	var legs: Mesh = Band.new().legs()
	_drape = ShiftKit01.mount(self, preload("res://dev/field/shift/velvet.gd").new().stage(), paint)
	for i: int in 3:
		var p := Vector3((i - 1) * 1.381, .0, -.271 if i != 1 else -.623)
		var lower := ShiftKit01.mount(self, legs, paint, p)
		lower.rotation.y = -.522 if i == 0 else .353 * (1 - i)
		var body := ShiftKit01.mount(lower, Band.new().player(i), paint, Vector3.UP * .812)
		_players.append(body)
	_brass = ShiftKit01.mount(_players[0], Band.new().trumpet(), paint)
	_pluck = ShiftKit01.mount(_players[2], Band.new().pluck(), paint, Vector3(-.351, .337, .216))
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Band.new().drums(), paint)
	for side: int in [-1, 1]:
		var arm := ShiftKit01.mount(
			_players[1], Band.new().stick(), paint, Vector3(.354 * side, .361, .147)
		)
		_sticks.append(arm)
	_fiddle = ShiftKit01.mount(self, Band.new().bass(), paint, Vector3(.957, .027, .338))


func sync(c: ShiftCase01) -> void:
	var tick := c.tick
	var shock := sin(PI * smoothstep(22., 88., c.aired))
	var t := tick / 60.
	var beat := tick * TAU / 36.
	position = Vector3(.958 + .067 * sin(t * .463), .143 + .052 * sin(t * 1.29), -.147)
	rotation.z = .023 * cos(.681 * t)
	rotation.y = -.088 + .036 * sin(t * .547)
	for i: int in 3:
		var body := _players[i]
		body.rotation.z = .051 * sin(beat * .5 + .84 * i)
		body.rotation.x = .066 + .114 * cos(beat + .35 * i) - .384 * shock
		body.position.y = .811 + .026 * sin(beat - .471 * i)
	_sticks[0].rotation.x = -.476 + .84 * cos(beat)
	_sticks[1].rotation.x = -.476 + .843 * cos(beat * 2. + .72)
	_fiddle.rotation.z = -.143 + .034 * cos(beat * .5)
	_drape.rotation.x = .017 * sin(t * .831)
	_brass.rotation.x = .108 + .082 * sin(beat * .434)
	_pluck.rotation.y = .247 * sin(beat)
	_pluck.rotation.x = -.119 * cos(beat * 2.)


## Clear the stage curtains where the line from lens to party crosses them.
## Include the poles down to deck level and a margin for the two followers.
static func cutaway(lens: Vector3, lead: Vector3) -> float:
	var depth := lens.z - lead.z
	if depth < .01:
		return 0.
	var at := (lens.z + 1.058) / depth
	if at <= 0. or at >= 1.:
		return 0.
	var point := lens.lerp(lead, at)
	var span := 1. - smoothstep(3.37, 5.23, absf(point.x - .958))
	var height := 1. - smoothstep(4.62, 5.96, point.y)
	return span * height * smoothstep(.0, .145, 1. - at)


func reveal(lens: Vector3, lead: Vector3) -> void:
	var conceal := cutaway(lens, lead)
	_drape.visible = conceal < .999
	_drape.transparency = conceal
