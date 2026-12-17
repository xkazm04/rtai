extends "res://dev/field/exit/quarter.gd"
## Mechanical detail in the roll: differentials, drive shaft, petrol tank,
## wishbones, stamped floor pan channels, header pipes and mufflers.
const BRASS_TINT := Color("bd916c")


func undercarriage() -> void:
	coat(Finish.ENAMEL)
	box(Vector3(0, .224, .069), Vector3(1.979, .104, 3.825), DARK, .136)
	coat(Finish.CHROME)
	drum(Vector3(.0, .225, .346), .069, 2.48, STEEL, FACE)
	oval(Vector3(.0, .246, 1.623), Vector3(.269, .197, .282), IRON, 12)
	drum(Vector3(.0, .232, 1.413), .11, .211, TRIM, FACE)
	drum(Vector3(.0, .232, 1.242), .102, .078, TRIM, FACE)
	box(Vector3(.0, .178, -1.467), Vector3(.722, .233, .786), IRON, .127)
	box(Vector3(.0, .219, -.927), Vector3(.584, .261, .513), STEEL, .123)
	for j: int in 6:
		box(Vector3(.0, .061, -1.717 + j * .091), Vector3(.54, .043, .037), STEEL, .011)
	for side: int in [-1, 1]:
		_rail(side)
		for z: float in [1.71, -1.4]:
			_wishbone(side, z)
		_headers(side)
		_tank(side)


func _rail(side: int) -> void:
	coat(Finish.ENAMEL)
	box(Vector3(side * .991, .169, .223), Vector3(.169, .171, 3.814), IRON, .041)
	box(Vector3(side * 1.168, .298, .012), Vector3(.118, .136, 1.923), BLACK, .033)
	for j: int in 8:
		box(Vector3(side * .51, .164, -.742 + j * .212), Vector3(.728, .067, .056), INK, .023)
	coat(Finish.CHROME)
	for j: int in 6:
		drum(Vector3(side * .992, .081, -1.406 + j * .661), .042, .028, STEEL)


func _wishbone(side: int, z: float) -> void:
	var rim := Vector3(side * 1.281, .438, z)
	var hinge := Vector3(side * .267, .217, z)
	coat(Finish.CHROME)
	tube(rim, hinge, .061, TRIM)
	for offset: int in [-1, 1]:
		var root := Vector3(side * .476, .174, z + offset * .316)
		tube(root, rim, .053, IRON)
		drum(root, .086, .129, STEEL)
	coat(Finish.RUBBER)
	oval(hinge, Vector3(.147, .141, .174), BLACK)


func _headers(side: int) -> void:
	coat(Finish.CHROME)
	var tips: PackedVector3Array = [
		Vector3(.874 * side, .311, 2.411),
		Vector3(.853 * side, .196, 1.992),
		Vector3(.689 * side, .149, 1.438),
		Vector3(.729 * side, .117, .962),
		Vector3(.729 * side, .117, -.868),
		Vector3(.761 * side, .225, -1.166)
	]
	pipe(tips, .058, TRIM)
	drum(Vector3(side * .73, .133, .336), .122, .856, STEEL, FACE)
	for j: int in [-1, 1]:
		drum(Vector3(side * .73, .133, .336 + j * .285), .131, .062, IRON, FACE)
	for j: int in 4:
		var origin := Vector3(side * .276, .099, -1.716 + j * .128)
		pipe(
			[origin, origin + Vector3(side * .332, .033, .081), Vector3(.73 * side, .146, -.861)],
			.038,
			STEEL
		)


func _tank(side: int) -> void:
	coat(Finish.ENAMEL)
	box(Vector3(side * .418, .182, .199), Vector3(.423, .158, 1.062), IRON, .103)
	coat(Finish.CHROME)
	for j: int in 2:
		var p := Vector3(side * .417, .096, -.076 + .567 * j)
		box(p, Vector3(.399, .055, .073), TRIM, .018)
		drum(p + Vector3.RIGHT * side * .17, .026, .067, BRASS_TINT)
