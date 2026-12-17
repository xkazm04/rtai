extends Node3D
## Each nod lands on a bass pluck at 100 bpm.
const Band = preload("res://dev/field/shift/harbor.gd")

var _players: Array[MeshInstance3D] = []
var _sticks: Array[MeshInstance3D] = []
var _fiddle: MeshInstance3D


func build(paint: Material) -> void:
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Band.new().stage(), paint)
	var legs: Mesh = Band.new().legs()
	for i: int in 3:
		var p := Vector3((i - 1) * 1.381, .0, -.271 if i != 1 else -.623)
		var lower := ShiftKit01.mount(self, legs, paint, p)
		lower.rotation.y = .353 * (1 - i)
		var body := ShiftKit01.mount(lower, Band.new().player(i), paint, Vector3.UP * .812)
		_players.append(body)
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(_players[0], Band.new().trumpet(), paint)
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Band.new().drums(), paint)
	for side: int in [-1, 1]:
		var arm := ShiftKit01.mount(
			_players[1], Band.new().stick(), paint, Vector3(.354 * side, .361, .147)
		)
		_sticks.append(arm)
	_fiddle = ShiftKit01.mount(self, Band.new().bass(), paint, Vector3(.957, .027, .338))


func sync(tick: int) -> void:
	var t := tick / 60.
	var beat := tick * TAU / 36.
	position = Vector3(.736 + .161 * sin(t * .463), -.167 + .052 * sin(t * 1.29), -.145)
	rotation.z = .023 * cos(.681 * t)
	rotation.y = -.088 + .036 * sin(t * .547)
	for i: int in 3:
		var body := _players[i]
		body.rotation.z = .051 * sin(beat * .5 + .84 * i)
		body.rotation.x = .066 + .114 * cos(beat + .35 * i)
		body.position.y = .811 + .026 * sin(beat - .471 * i)
	_sticks[0].rotation.x = -.476 + .84 * cos(beat)
	_sticks[1].rotation.x = -.476 + .843 * cos(beat * 2. + .72)
	_fiddle.rotation.z = -.143 + .034 * cos(beat * .5)
