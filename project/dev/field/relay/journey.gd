class_name RelayJourney02
extends Node3D
## Stations are fixed to the train. Bridge spans, oncoming expresses and the ferry
## use the world clock so the player can change pace independently.

var _station: Array[MeshInstance3D] = []
var _truss: Array[MeshInstance3D] = []
var _coaches: Array[MeshInstance3D] = []
var _boat: MeshInstance3D


func setup(mat: ShaderMaterial) -> void:
	var bay := RelayExpress02.new().station()
	var arch := RelayExpress02.new().truss()
	var passenger := RelayExpress02.new().coach()
	for i: int in 4:
		_station.append(RelayPaint02.mount(self, bay, mat))
	for i: int in 18:
		_truss.append(RelayPaint02.mount(self, arch, mat))
	for i: int in 9:
		_coaches.append(RelayPaint02.mount(self, passenger, mat))
	_boat = RelayPaint02.mount(self, RelayExpress02.new().ferry(), mat)


func scroll(meters: float, train: float, seconds: float) -> void:
	for i: int in _station.size():
		var bay := _station[i]
		var z := meters - 96. - i * 12.
		bay.visible = z < 12. and z > -89.
		if bay.visible:
			bay.position.z = z
	for i: int in _truss.size():
		var arch := _truss[i]
		var z := train - 1031. - i * 14.
		arch.visible = z < 12. and z > -207.
		if arch.visible:
			arch.position.z = z
	var transit := fposmod(train + seconds * 22. - 637., 1082.) - 672.
	for i: int in _coaches.size():
		var coach := _coaches[i]
		var z := transit - i * 20.
		coach.visible = z < 36. and z > -186.
		if coach.visible:
			coach.position = Vector3(38., 0, z)
	_boat.position = Vector3(-42., sin(seconds * 2.7) * .15, (train - 826.) * .57)
	_boat.rotation = Vector3(sin(seconds * .73) * .014, .14, .017 * cos(seconds * 1.82))
