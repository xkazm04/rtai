extends "res://dev/field/exit/loft.gd"
## Smooth crowned tread, chamfered sidewalls, slotted brake and dished wheel.
const CARBON := Color("17151a")
const GRAPHITE := Color("282934")
const CHROME := Color("b79d84")
const COPPER := Color("af6336")


func wheel() -> Mesh:
	coat(Finish.RUBBER)
	_surface.set_uv2(Vector2(1., 1.))
	_lathe(
		[
			Vector2(-.268, .302),
			Vector2(-.285, .403),
			Vector2(-.28, .473),
			Vector2(-.253, .514),
			Vector2(-.192, .535),
			Vector2(-.11, .541),
			Vector2(.11, .541),
			Vector2(.192, .535),
			Vector2(.253, .514),
			Vector2(.28, .473),
			Vector2(.285, .403),
			Vector2(.268, .302)
		],
		CARBON
	)
	for side: int in [-1, 1]:
		_rim(side)
	return finish()


func _rim(side: int) -> void:
	coat(Finish.RUBBER)
	_lathe(
		[
			Vector2(side * .271, .406),
			Vector2(side * .295, .43),
			Vector2(side * .292, .438),
			Vector2(side * .273, .451)
		],
		GRAPHITE,
		side < 0
	)
	coat(Finish.CHROME)
	_lathe(
		[
			Vector2(side * .259, .378),
			Vector2(side * .299, .376),
			Vector2(side * .317, .357),
			Vector2(side * .317, .341),
			Vector2(side * .294, .335),
			Vector2(side * .292, .326),
			Vector2(side * .204, .31)
		],
		CHROME,
		side < 0
	)
	_hub(side)


func _hub(side: int) -> void:
	coat(Finish.ENAMEL)
	drum(Vector3(side * .177, 0, 0), .339, .042, GRAPHITE, AXLE)
	coat(Finish.CHROME)
	drum(Vector3(side * .217, 0, 0), .249, .031, IRON, AXLE)
	drum(Vector3(side * .275, 0, 0), .134, .103, COPPER, AXLE)
	drum(Vector3(side * .331, 0, 0), .079, .024, GRAPHITE, AXLE)
	drum(Vector3(side * .349, 0, 0), .041, .019, CHROME, AXLE)
	for j: int in 10:
		var rot := Basis(Vector3.RIGHT, j * TAU / 10.)
		var brace := Vector3(side * .284, .221, 0)
		box(rot * brace, Vector3(.049, .238, .052), STEEL, .018, rot * Basis(Vector3.RIGHT, .192))
		drum(rot * Vector3(side * .328, .114, 0), .016, .031, STEEL, AXLE)
		for i: int in 2:
			var disc := rot * Vector3(side * .239, .196, i * .059)
			drum(disc, .016, .012, CARBON, AXLE)


func _lathe(path: Array[Vector2], hue: Color, flip: bool = false) -> void:
	var rows: Array[PackedVector3Array] = []
	for p: Vector2 in path:
		var ring := PackedVector3Array()
		for i: int in 48:
			var t: float = i * TAU / 48.
			@warning_ignore("return_value_discarded")
			ring.append(Vector3(p.x, p.y * cos(t), p.y * sin(t)))
		rows.append(ring)
	skin(rows, hue, true, flip)
