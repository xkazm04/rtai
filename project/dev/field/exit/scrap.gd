extends "res://dev/field/exit/loft.gd"
## Rigid fragments share finishes with the parent vehicle. Only their launch
## moments and trajectories depend on the simulation.
const WARN := Color("ed711b")


func cut(index: int) -> Mesh:
	coat(Finish.CHROME)
	match index:
		0:
			_section_plate()
		1:
			_broken_rim()
		2:
			_lamp()
		3:
			_bolt()
		4:
			_pipe()
	return finish()


func _section_plate() -> void:
	var fold := PackedVector3Array(
		[
			Vector3(-.278, .036, .03),
			Vector3(-.12, -.051, .0),
			Vector3(.181, .044, -.022),
			Vector3(.213, .006, .003)
		]
	)
	var edge := PackedVector3Array()
	var lip := PackedVector3Array()
	for i: int in fold.size():
		var tab: Vector3 = fold[i] + Vector3(.055, .014, .099 + .046 * (i % 2))
		@warning_ignore("return_value_discarded")
		edge.append(tab)
		@warning_ignore("return_value_discarded")
		lip.append(tab + Vector3(.011, .043, .03))
	skin([fold, edge], STEEL)
	skin([edge, lip], WARN)
	drum(fold[1], .034, .061, IRON)


func _broken_rim() -> void:
	var hoop := PackedVector3Array()
	for j: int in 9:
		var a: float = j * .36
		@warning_ignore("return_value_discarded")
		hoop.append(Vector3(cos(a), 0, sin(a)) * .227)
	pipe(hoop, .032, IRON)
	tube(hoop[1], Vector3.ZERO, .027, STEEL)
	tube(hoop[4], Vector3.ZERO, .032, STEEL)
	drum(Vector3.ZERO, .057, .086, IRON)


func _lamp() -> void:
	drum(Vector3.ZERO, .106, .086, STEEL)
	coat(Finish.RUBBER)
	drum(Vector3(0, .042, 0), .087, .064, DARK)
	coat(Finish.PAINT)
	oval(Vector3(0, .077, .0), Vector3(.075, .048, .077), FIRE, 8)
	coat(Finish.ENAMEL)
	tube(Vector3.ZERO, Vector3(.021, -.131, .022), .042, IRON)


func _bolt() -> void:
	drum(Vector3(0, -.116, 0), .077, .066, IRON)
	drum(Vector3.ZERO, .027, .221, STEEL)
	drum(Vector3(0, -.083, 0), .091, .02, STEEL)
	coat(Finish.ENAMEL)
	drum(Vector3(0, .06, 0), .057, .042, WARN)


func _pipe() -> void:
	var bend: PackedVector3Array = [
		Vector3(.071, -.127, .0),
		Vector3(.021, -.027, .0),
		Vector3(.0, .146, .008),
		Vector3(.048, .18, .043)
	]
	pipe(bend, .043, STEEL)
	coat(Finish.RUBBER)
	drum(Vector3(.0, .087, .0), .056, .061, IRON)
