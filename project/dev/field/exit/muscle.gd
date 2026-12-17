extends "res://dev/field/exit/quarter.gd"
## Weathered sheet metal, bolt-on louvers, handmade chain, ribbed rear lenses.


func body(hull: Color = PLATE, player: bool = true) -> Mesh:
	press(hull, player)
	rear_panel()
	_window()
	for side: int in [-1, 1]:
		_tail(side)
		_door(side)
		_head(side)
		_fender(side)
		if driver:
			quarter(side)
	_kit()
	if driver:
		_hook()
	else:
		_wing()
	return finish()


func _window() -> void:
	for j: int in 7:
		var z: float = .479 + j * .146
		var h: float = cabin(z) + .049
		var rise: float = atan((cabin(z - .043) - cabin(z + .043)) / .086)
		var rot := Basis(Vector3.RIGHT, rise * .4)
		coat(Finish.ENAMEL)
		box(Vector3(0, h, z), Vector3(1.982, .043, .156), BLACK, .019, rot)
		coat(Finish.CHROME)
		box(Vector3(0, h + .016, z + .069), Vector3(1.956, .008, .013), TRIM, .002, rot)
	for side: int in [-1, 1]:
		for joint: float in [.478, .911]:
			var bar := PackedVector3Array()
			for i: int in 10:
				var z: float = .388 + i * .128
				var y: float = cabin(z) + .083
				var x: float = side * (joint + .057 * (z - .447))
				@warning_ignore("return_value_discarded")
				bar.append(Vector3(x, y, z))
				if i % 2 == 0:
					drum(Vector3(x, y + .017, z), .029, .064, IRON)
			coat(Finish.CHROME)
			pipe(bar, .028, STEEL)


func _door(side: int) -> void:
	coat(Finish.ENAMEL)
	var seam: PackedVector3Array = [
		Vector3(side * 1.392, 1.218, -.792),
		Vector3(side * 1.371, .778, -.742),
		Vector3(side * 1.251, .46, -.596),
		Vector3(side * 1.276, .443, .557),
		Vector3(side * 1.407, .683, .723),
		Vector3(side * 1.425, 1.231, .785)
	]
	pipe(seam, .013, BLACK)
	box(Vector3(side * 1.315, .396, .019), Vector3(.191, .096, 1.596), BLACK, .029)
	tube(Vector3(side * 1.408, .429, .868), Vector3(side * 1.367, .411, -.931), .043, TRIM)
	coat(Finish.CHROME)
	box(Vector3(side * 1.419, 1.028, .493), Vector3(.064, .061, .215), TRIM, .021)
	tube(Vector3(side * 1.23, 1.188, -.774), Vector3(side * 1.496, 1.371, -.807), .051, IRON)
	coat(Finish.PAINT)
	oval(Vector3(side * 1.486, 1.371, -.841), Vector3(.205, .092, .146), finish_color, 12)
	coat(Finish.GLASS)
	oval(Vector3(side * 1.482, 1.368, -.799), Vector3(.187, .076, .122), GLASS, 10)


func _fender(side: int) -> void:
	for j: int in 0 if driver else 6:
		var z: float = 1.139 + .206 * j
		var x: float = waist(z) - .063
		var h: float = deck_y(x, z)
		coat(Finish.CHROME)
		drum(Vector3(side * x, h + .006, z), .024, .028, TRIM)
		coat(Finish.ENAMEL)
		drum(Vector3(side * (x - .077), h + .009, z), .043, .014, BLACK)
	coat(Finish.CHROME)
	for j: int in 3:
		var z: float = -1.353 + .142 * j
		var y: float = deck_y(1., z) + .003
		box(Vector3(side * 1.035, y, z), Vector3(.37, .04, .055), IRON, .019)


func _tail(side: int) -> void:
	var pos := Vector3(.874 * side, .836, 2.447)
	coat(Finish.ENAMEL)
	box(pos, Vector3(1.02, .413, .149), BLACK, .07)
	coat(Finish.CHROME)
	box(pos + Vector3.BACK * .056, Vector3(.972, .342, .085), TRIM, .039)
	coat(Finish.ENAMEL)
	box(pos + Vector3.BACK * .069, Vector3(.949, .309, .101), Color("600308"), .047)
	coat(Finish.SIGNAL)
	var lens := pos + Vector3.BACK * .136
	for j: int in 7:
		var p := lens + Vector3(.126 * j - .378, 0, 0)
		if driver:
			box(p, Vector3(.108, .214, .032), RED, .014)
		else:
			for dir: int in [-1, 1]:
				box(p + Vector3.UP * .068 * dir, Vector3(.129, .05, .024), RED, .009)
	coat(Finish.CHROME)
	for j: int in [-1, 1]:
		tube(
			lens + Vector3(-.478, j * .073, .027), lens + Vector3(.478, j * .073, .027), .011, IRON
		)
	var vent := Vector3(.894 * side, .30, 2.344)
	drum(vent, .164, .427, TRIM, FACE)
	coat(Finish.RUBBER)
	drum(vent + Vector3.BACK * .216, .127, .046, BLACK, FACE)
	coat(Finish.SIGNAL)
	drum(vent + Vector3.BACK * .234, .082, .022, RED, FACE)


func _head(side: int) -> void:
	var origin := Vector3(.911 * side, .776, -2.478)
	coat(Finish.ENAMEL)
	box(origin, Vector3(.79, .328, .13), SEAL, .063)
	for n: int in 2:
		var spot := origin + Vector3((n - .5) * .341, .0, -.074)
		coat(Finish.CHROME)
		drum(spot, .16, .108, TRIM, FACE)
		coat(Finish.LAMP)
		drum(spot + Vector3.FORWARD * .059, .129, .05, Color("ffdda5"), FACE)
	coat(Finish.CHROME)
	box(Vector3(side * .323, .764, -2.49), Vector3(.576, .292, .194), IRON, .047)
	for i: int in 6:
		box(Vector3(side * (.079 + i * .092), .766, -2.597), Vector3(.057, .234, .041), BLACK, .017)


func _kit() -> void:
	coat(Finish.ENAMEL)
	box(Vector3(0, .468, 2.416), Vector3(2.697, .195, .214), BLACK, .079)
	coat(Finish.CHROME)
	var bumper: PackedVector3Array = [
		Vector3(-1.392, .465, 2.328),
		Vector3(-1.204, .481, 2.532),
		Vector3(-.628, .493, 2.548),
		Vector3(.628, .493, 2.548),
		Vector3(1.204, .481, 2.532),
		Vector3(1.392, .465, 2.328)
	]
	pipe(bumper, .063, TRIM, 12)
	for dir: int in [-1, 1]:
		pipe([Vector3(dir * .876, .272, 2.48), Vector3(dir * .746, .164, -1.56)], .068, TRIM)
		box(Vector3(dir * .784, .199, .522), Vector3(.266, .202, .767), IRON, .061)
		tube(Vector3(-1.38, .29, dir * 1.327), Vector3(1.38, .29, dir * 1.327), .112, IRON)


func _hook() -> void:
	plate()
	_surface.set_uv2(Vector2(11., .0))
	for i: int in 16:
		var x: float = i * .076 - .572
		var center := Vector3(x, .217 + x * x * .799, 2.623)
		var spin := Basis(Vector3.BACK, x) * Basis(Vector3.RIGHT, PI * .5 * (i % 2))
		var link := PackedVector3Array()
		for j: int in 11:
			@warning_ignore("return_value_discarded")
			link.append(
				center + spin * Vector3(.064 * cos(TAU * j * .1), .042 * sin(TAU * j * .1), 0)
			)
		pipe(link, .016, STEEL, 6)


func _wing() -> void:
	coat(Finish.ENAMEL)
	for dir: int in [-1, 1]:
		box(Vector3(.892 * dir, 1.351, 2.098), Vector3(.073, .52, .279), BLACK, .027)
		box(Vector3(1.48 * dir, 1.603, 2.115), Vector3(.037, .232, .558), finish_color, .018)
	box(
		Vector3(0, 1.619, 2.094), Vector3(2.97, .087, .462), BLACK, .04, Basis(Vector3.RIGHT, -.124)
	)
	coat(Finish.SIGNAL)
	box(Vector3(0, 1.644, 2.31), Vector3(2.831, .021, .058), RED, .018)
